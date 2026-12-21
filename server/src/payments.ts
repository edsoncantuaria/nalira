import { createHmac, timingSafeEqual } from 'node:crypto';
import type { Config } from './config.js';

export class ProviderNotConfigured extends Error {
  constructor(public provider: string) {
    super('provedor_nao_configurado');
  }
}

function emv(id: string, value: string): string {
  return `${id}${String(value.length).padStart(2, '0')}${value}`;
}

function crc16(payload: string): string {
  let crc = 0xffff;
  for (let i = 0; i < payload.length; i += 1) {
    crc ^= payload.charCodeAt(i) << 8;
    for (let bit = 0; bit < 8; bit += 1) {
      crc = crc & 0x8000 ? ((crc << 1) ^ 0x1021) & 0xffff : (crc << 1) & 0xffff;
    }
  }
  return crc.toString(16).toUpperCase().padStart(4, '0');
}

function ascii(value: string, max: number): string {
  return value
    .normalize('NFD')
    .replace(/[\u0300-\u036f]/g, '')
    .replace(/[^A-Za-z0-9 ]/g, '')
    .trim()
    .slice(0, max)
    .toUpperCase();
}

/** Static Pix BR Code (copia e cola) with amount and transaction id. */
export function pixPayload(config: Config, amountCents: number, txid: string): string {
  if (!config.pixKey) throw new ProviderNotConfigured('pix');
  const merchant = emv('00', 'br.gov.bcb.pix') + emv('01', config.pixKey);
  const amount = (amountCents / 100).toFixed(2);
  const body =
    emv('00', '01') +
    emv('26', merchant) +
    emv('52', '0000') +
    emv('53', '986') +
    emv('54', amount) +
    emv('58', 'BR') +
    emv('59', ascii(config.pixName || 'NALIRA', 25)) +
    emv('60', ascii(config.pixCity || 'BRASIL', 15)) +
    emv('62', emv('05', ascii(txid, 25) || 'NALIRA'));
  const withCrcTag = `${body}6304`;
  return withCrcTag + crc16(withCrcTag);
}

export interface CheckoutResult {
  externalId: string;
  checkoutUrl: string;
}

interface CheckoutInput {
  paymentId: string;
  amountCents: number;
  installments: number;
  description: string;
  payerEmail: string;
}

/** Mercado Pago checkout preference with the installment cap the reader chose. */
export async function mercadoPagoCheckout(
  config: Config,
  input: CheckoutInput,
  fetchImpl: typeof fetch = fetch,
): Promise<CheckoutResult> {
  if (!config.mercadoPagoToken) throw new ProviderNotConfigured('mercadopago');
  const res = await fetchImpl(`${config.mercadoPagoBaseUrl}/checkout/preferences`, {
    method: 'POST',
    headers: {
      'content-type': 'application/json',
      authorization: `Bearer ${config.mercadoPagoToken}`,
    },
    body: JSON.stringify({
      items: [
        {
          title: input.description,
          quantity: 1,
          currency_id: 'BRL',
          unit_price: input.amountCents / 100,
        },
      ],
      payer: { email: input.payerEmail },
      external_reference: input.paymentId,
      payment_methods: { installments: input.installments },
      notification_url: `${config.publicBaseUrl}/api/webhooks/mercadopago`,
      back_urls: { success: config.publicBaseUrl, failure: config.publicBaseUrl },
    }),
  });
  if (!res.ok) throw new Error(`mercadopago_http_${res.status}`);
  const data = (await res.json()) as { id?: string; init_point?: string };
  if (!data.id || !data.init_point) throw new Error('mercadopago_resposta_invalida');
  return { externalId: data.id, checkoutUrl: data.init_point };
}

/** Stripe Checkout session (card, BRL). Installments are recorded on our side
 *  and capped in the plan; Stripe collects the chosen amount in one session. */
export async function stripeCheckout(
  config: Config,
  input: CheckoutInput,
  fetchImpl: typeof fetch = fetch,
): Promise<CheckoutResult> {
  if (!config.stripeSecretKey) throw new ProviderNotConfigured('stripe');
  const form = new URLSearchParams({
    mode: 'payment',
    success_url: config.publicBaseUrl,
    cancel_url: config.publicBaseUrl,
    customer_email: input.payerEmail,
    'line_items[0][quantity]': '1',
    'line_items[0][price_data][currency]': 'brl',
    'line_items[0][price_data][unit_amount]': String(input.amountCents),
    'line_items[0][price_data][product_data][name]': input.description,
    'metadata[payment_id]': input.paymentId,
    'metadata[installments]': String(input.installments),
  });
  const res = await fetchImpl(`${config.stripeBaseUrl}/v1/checkout/sessions`, {
    method: 'POST',
    headers: {
      'content-type': 'application/x-www-form-urlencoded',
      authorization: `Bearer ${config.stripeSecretKey}`,
    },
    body: form.toString(),
  });
  if (!res.ok) throw new Error(`stripe_http_${res.status}`);
  const data = (await res.json()) as { id?: string; url?: string };
  if (!data.id || !data.url) throw new Error('stripe_resposta_invalida');
  return { externalId: data.id, checkoutUrl: data.url };
}

function safeEqualHex(a: string, b: string): boolean {
  const left = Buffer.from(a);
  const right = Buffer.from(b);
  return left.length === right.length && timingSafeEqual(left, right);
}

/** Stripe-Signature: t=<ts>,v1=<hmac of "<ts>.<body>"> */
export function verifyStripeSignature(secret: string, header: string, body: string): boolean {
  if (!secret || !header) return false;
  const parts = Object.fromEntries(
    header.split(',').map((part) => {
      const [k, ...rest] = part.split('=');
      return [k.trim(), rest.join('=')];
    }),
  );
  if (!parts.t || !parts.v1) return false;
  const expected = createHmac('sha256', secret).update(`${parts.t}.${body}`).digest('hex');
  return safeEqualHex(expected, parts.v1);
}

/** Mercado Pago x-signature: ts=<ts>,v1=<hmac of "id:<dataId>;request-id:<rid>;ts:<ts>;"> */
export function verifyMercadoPagoSignature(
  secret: string,
  header: string,
  requestId: string,
  dataId: string,
): boolean {
  if (!secret || !header) return false;
  const parts = Object.fromEntries(
    header.split(',').map((part) => {
      const [k, ...rest] = part.split('=');
      return [k.trim(), rest.join('=')];
    }),
  );
  if (!parts.ts || !parts.v1) return false;
  const manifest = `id:${dataId.toLowerCase()};request-id:${requestId};ts:${parts.ts};`;
  const expected = createHmac('sha256', secret).update(manifest).digest('hex');
  return safeEqualHex(expected, parts.v1);
}

/** Pix webhook from the reader's bank/PSP: HMAC-SHA256 of the raw body. */
export function verifyPixSignature(secret: string, header: string, body: string): boolean {
  if (!secret || !header) return false;
  const expected = createHmac('sha256', secret).update(body).digest('hex');
  return safeEqualHex(expected, header.replace(/^sha256=/, ''));
}
