import { Hono } from 'hono';
import { fail, requireUser, type AppDeps, type Env } from './ctx.js';
import type { Row } from './db.js';
import {
  ProviderNotConfigured, mercadoPagoCheckout, pixPayload, stripeCheckout,
  verifyMercadoPagoSignature, verifyPixSignature, verifyStripeSignature,
} from './payments.js';
import { cleanText, id, nowIso } from './util.js';

export const PLANS = [
  {
    id: 'free', priceCents: 0, sources: 5, summariesPerMonth: 0,
    features: ['5 sources', 'Daily edition', 'Favorites and offline reading'],
  },
  {
    id: 'pro', priceCents: 1990, sources: 100, summariesPerMonth: 300,
    features: [
      '100 sources', 'AI summaries with source link', 'E-mail digest',
      'Favorites and offline reading', 'Priority collection',
    ],
  },
];

function publicPayment(row: Row): Row {
  return {
    id: row.id, provider: row.provider, plan: row.plan,
    amountCents: row.amount_cents, paidCents: row.paid_cents,
    remainingCents: Number(row.amount_cents) - Number(row.paid_cents),
    installments: row.installments, status: row.status,
    checkoutUrl: row.checkout_url, pixPayload: row.pix_payload,
    createdAt: row.created_at, updatedAt: row.updated_at,
  };
}

/** Marks money as received; the plan turns on only when fully paid. */
export function applyPayment(deps: AppDeps, paymentId: string, paidCents: number): Row | null {
  const payment = deps.db.one('SELECT * FROM payments WHERE id = ?', paymentId);
  if (!payment) return null;
  const totalPaid = Math.min(Number(payment.amount_cents), Number(payment.paid_cents) + paidCents);
  const status = totalPaid >= Number(payment.amount_cents) ? 'paid' : 'partially_paid';
  deps.db.run(
    'UPDATE payments SET paid_cents = ?, status = ?, updated_at = ? WHERE id = ?',
    totalPaid, status, nowIso(), paymentId,
  );
  if (status === 'paid') {
    const until = new Date(Date.now() + 30 * 24 * 3600 * 1000).toISOString();
    deps.db.run(
      'UPDATE users SET plan = ?, plan_until = ? WHERE id = ?',
      String(payment.plan), until, String(payment.user_id),
    );
  }
  return deps.db.one('SELECT * FROM payments WHERE id = ?', paymentId) ?? null;
}

export function billingRoutes(deps: AppDeps): Hono<Env> {
  const app = new Hono<Env>();
  app.use('*', requireUser(deps));

  app.get('/billing/plans', (c) => {
    const user = c.get('user');
    return c.json({
      plans: PLANS, currentPlan: user.plan, planUntil: user.plan_until,
      providers: {
        mercadopago: Boolean(deps.config.mercadoPagoToken),
        stripe: Boolean(deps.config.stripeSecretKey),
        pix: Boolean(deps.config.pixKey),
      },
    });
  });

  app.get('/billing/payments', (c) => {
    const rows = deps.db.all(
      'SELECT * FROM payments WHERE user_id = ? ORDER BY created_at DESC LIMIT 50',
      String(c.get('user').id),
    );
    return c.json({ payments: rows.map(publicPayment) });
  });

  /**
   * Starts a checkout for the Pro plan. The reader picks 1–12 installments
   * and may pay part now (amountCents below the plan price); the remainder
   * stays open on the same payment and can be settled later.
   */
  app.post('/billing/checkout', async (c) => {
    const user = c.get('user');
    const body = await c.req.json().catch(() => ({}));
    const provider = cleanText(body.provider, 20);
    const plan = PLANS.find((p) => p.id === cleanText(body.plan, 20)) ?? PLANS[1];
    if (plan.priceCents === 0) return fail(c, 422, 'plano_gratuito');
    const installments = Math.trunc(Number(body.installments ?? 1));
    if (!Number.isFinite(installments) || installments < 1 || installments > 12) {
      return fail(c, 422, 'parcelas_invalidas');
    }
    const amountCents = body.amountCents === undefined
      ? plan.priceCents
      : Math.trunc(Number(body.amountCents));
    if (!Number.isFinite(amountCents) || amountCents < 100 || amountCents > plan.priceCents) {
      return fail(c, 422, 'valor_invalido');
    }
    if (!['mercadopago', 'stripe', 'pix'].includes(provider)) {
      return fail(c, 422, 'provedor_invalido');
    }
    const paymentId = id('pay');
    const description = `Nalira ${plan.id} — 30 days`;
    let externalId = '';
    let checkoutUrl = '';
    let pix = '';
    try {
      if (provider === 'pix') {
        pix = pixPayload(deps.config, amountCents, paymentId.replace('pay_', ''));
      } else if (provider === 'mercadopago') {
        const result = await mercadoPagoCheckout(deps.config, {
          paymentId, amountCents, installments, description,
          payerEmail: String(user.email),
        }, deps.fetchImpl);
        externalId = result.externalId;
        checkoutUrl = result.checkoutUrl;
      } else {
        const result = await stripeCheckout(deps.config, {
          paymentId, amountCents, installments, description,
          payerEmail: String(user.email),
        }, deps.fetchImpl);
        externalId = result.externalId;
        checkoutUrl = result.checkoutUrl;
      }
    } catch (error) {
      if (error instanceof ProviderNotConfigured) {
        return c.json({ error: 'provedor_nao_configurado', provider }, 503);
      }
      return fail(c, 502, 'checkout_falhou');
    }
    // amount_cents is the full plan price; a partial checkout pays part of it.
    deps.db.run(
      `INSERT INTO payments (id, user_id, provider, plan, amount_cents, installments,
        status, external_id, checkout_url, pix_payload, created_at, updated_at)
       VALUES (?, ?, ?, ?, ?, ?, 'pending', ?, ?, ?, ?, ?)`,
      paymentId, String(user.id), provider, plan.id, plan.priceCents, installments,
      externalId, checkoutUrl, pix, nowIso(), nowIso(),
    );
    const payment = deps.db.one('SELECT * FROM payments WHERE id = ?', paymentId)!;
    return c.json({
      payment: publicPayment(payment),
      dueNowCents: amountCents,
      remainingAfterCents: plan.priceCents - amountCents,
    }, 201);
  });

  /** Settles (part of) the remaining balance of an open payment via Pix. */
  app.post('/billing/payments/:id/pay-remainder', async (c) => {
    const user = c.get('user');
    const payment = deps.db.one(
      'SELECT * FROM payments WHERE id = ? AND user_id = ?',
      c.req.param('id'), String(user.id),
    );
    if (!payment) return fail(c, 404, 'pagamento_nao_encontrado');
    const remaining = Number(payment.amount_cents) - Number(payment.paid_cents);
    if (remaining <= 0) return fail(c, 409, 'pagamento_quitado');
    const body = await c.req.json().catch(() => ({}));
    const amountCents = body.amountCents === undefined
      ? remaining : Math.trunc(Number(body.amountCents));
    if (!Number.isFinite(amountCents) || amountCents < 100 || amountCents > remaining) {
      return fail(c, 422, 'valor_invalido');
    }
    try {
      const pix = pixPayload(deps.config, amountCents, String(payment.id).replace('pay_', ''));
      deps.db.run(
        'UPDATE payments SET pix_payload = ?, updated_at = ? WHERE id = ?',
        pix, nowIso(), String(payment.id),
      );
      return c.json({ pixPayload: pix, dueNowCents: amountCents, remainingCents: remaining });
    } catch (error) {
      if (error instanceof ProviderNotConfigured) {
        return c.json({ error: 'provedor_nao_configurado', provider: 'pix' }, 503);
      }
      return fail(c, 502, 'checkout_falhou');
    }
  });

  return app;
}

function alreadySeen(deps: AppDeps, eventId: string, provider: string): boolean {
  if (deps.db.one('SELECT id FROM webhook_events WHERE id = ?', eventId)) return true;
  deps.db.run(
    'INSERT INTO webhook_events (id, provider, received_at) VALUES (?, ?, ?)',
    eventId, provider, nowIso(),
  );
  return false;
}

/** Signed webhooks. Unsigned or badly signed calls are rejected. */
export function webhookRoutes(deps: AppDeps): Hono {
  const app = new Hono();

  app.post('/stripe', async (c) => {
    const body = await c.req.text();
    const signature = c.req.header('stripe-signature') ?? '';
    if (!verifyStripeSignature(deps.config.stripeWebhookSecret, signature, body)) {
      return fail(c, 401, 'assinatura_invalida');
    }
    const event = JSON.parse(body) as {
      id?: string; type?: string;
      data?: { object?: { amount_total?: number; metadata?: { payment_id?: string } } };
    };
    if (event.id && alreadySeen(deps, `stripe:${event.id}`, 'stripe')) {
      return c.json({ ok: true, duplicate: true });
    }
    if (event.type === 'checkout.session.completed') {
      const object = event.data?.object;
      const paymentId = object?.metadata?.payment_id ?? '';
      if (paymentId && object?.amount_total) applyPayment(deps, paymentId, object.amount_total);
    }
    return c.json({ ok: true });
  });

  app.post('/mercadopago', async (c) => {
    const body = await c.req.text();
    const parsed = JSON.parse(body || '{}') as {
      id?: string | number; type?: string;
      data?: { id?: string | number };
    };
    const dataId = String(c.req.query('data.id') ?? parsed.data?.id ?? '');
    const signature = c.req.header('x-signature') ?? '';
    const requestId = c.req.header('x-request-id') ?? '';
    if (!verifyMercadoPagoSignature(
      deps.config.mercadoPagoWebhookSecret, signature, requestId, dataId,
    )) {
      return fail(c, 401, 'assinatura_invalida');
    }
    const eventId = `mp:${String(parsed.id ?? dataId)}`;
    if (alreadySeen(deps, eventId, 'mercadopago')) return c.json({ ok: true, duplicate: true });
    if ((parsed.type === 'payment' || c.req.query('type') === 'payment') && dataId && deps.config.mercadoPagoToken) {
      const doFetch = deps.fetchImpl ?? fetch;
      const res = await doFetch(`${deps.config.mercadoPagoBaseUrl}/v1/payments/${dataId}`, {
        headers: { authorization: `Bearer ${deps.config.mercadoPagoToken}` },
      });
      if (res.ok) {
        const payment = (await res.json()) as {
          status?: string; transaction_amount?: number; external_reference?: string;
        };
        if (payment.status === 'approved' && payment.external_reference) {
          applyPayment(
            deps, payment.external_reference,
            Math.round((payment.transaction_amount ?? 0) * 100),
          );
        }
      }
    }
    return c.json({ ok: true });
  });

  app.post('/pix', async (c) => {
    const body = await c.req.text();
    const signature = c.req.header('x-pix-signature') ?? '';
    if (!verifyPixSignature(deps.config.pixWebhookSecret, signature, body)) {
      return fail(c, 401, 'assinatura_invalida');
    }
    const parsed = JSON.parse(body || '{}') as {
      eventId?: string; txid?: string; amountCents?: number; valor?: string;
    };
    const eventId = `pix:${parsed.eventId ?? parsed.txid ?? ''}`;
    if (alreadySeen(deps, eventId, 'pix')) return c.json({ ok: true, duplicate: true });
    const payment = deps.db.one(
      'SELECT * FROM payments WHERE id = ?', `pay_${parsed.txid ?? ''}`,
    );
    const amountCents = parsed.amountCents ??
      (parsed.valor ? Math.round(Number(parsed.valor) * 100) : 0);
    if (payment && amountCents > 0) applyPayment(deps, String(payment.id), amountCents);
    return c.json({ ok: true });
  });

  return app;
}
