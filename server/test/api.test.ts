import { createHmac } from 'node:crypto';
import { createServer, type Server } from 'node:http';
import { afterAll, beforeAll, describe, expect, it } from 'vitest';
import { createApp } from '../src/app.js';
import { loadConfig } from '../src/config.js';
import type { AppDeps } from '../src/ctx.js';
import { Db } from '../src/db.js';
import { MailNotConfigured, type Mailer } from '../src/mail.js';

function feedXml(title: string, items: [string, string][]): string {
  const body = items
    .map(
      ([headline, url], i) => `<item><title>${headline}</title><link>${url}</link>
        <guid>${url}</guid><pubDate>Sat, 12 Dec 2026 ${10 + i}:00:00 -0300</pubDate>
        <description>Resumo de ${headline} com texto suficiente para leitura e resumo.</description>
        <content:encoded><![CDATA[<p>${headline}. Texto coletado da fonte com detalhes ` +
        `suficientes para o resumo e para a leitura offline no aparelho do leitor.</p>]]></content:encoded></item>`,
    )
    .join('');
  return `<?xml version="1.0"?><rss version="2.0" xmlns:content="http://purl.org/rss/1.0/modules/content/">
    <channel><title>${title}</title><link>https://fonte.example.com</link>${body}</channel></rss>`;
}

let feedServer: Server;
let feedBase = '';
const sentMail: { to: string; subject: string; text: string }[] = [];
let mailerWorks = true;

const mailer: Mailer = {
  async send(to, subject, text) {
    if (!mailerWorks) throw new MailNotConfigured();
    sentMail.push({ to, subject, text });
  },
};

function makeDeps(env: Record<string, string> = {}): AppDeps {
  const config = loadConfig({
    ALLOW_PRIVATE_FEEDS: '1',
    PIX_KEY: 'leitor@exemplo.com',
    PIX_NAME: 'NALIRA',
    PIX_CITY: 'RIO',
    PIX_WEBHOOK_SECRET: 'pix-secret',
    STRIPE_WEBHOOK_SECRET: 'whsec_test',
    MERCADOPAGO_WEBHOOK_SECRET: 'mp-secret',
    ...env,
  } as NodeJS.ProcessEnv);
  return { config, db: new Db(':memory:'), mailer };
}

async function call(
  app: ReturnType<typeof createApp>, method: string, path: string,
  body?: unknown, token?: string, headers: Record<string, string> = {},
) {
  const res = await app.request(path, {
    method,
    headers: {
      'content-type': 'application/json',
      ...(token ? { authorization: `Bearer ${token}` } : {}),
      ...headers,
    },
    body: body === undefined ? undefined : JSON.stringify(body),
  });
  const data = (await res.json().catch(() => ({}))) as Record<string, any>;
  return { status: res.status, data };
}

beforeAll(async () => {
  feedServer = createServer((req, res) => {
    if (req.url !== '/cidade.xml' && req.url !== '/mundo.xml') {
      res.writeHead(404).end('nada');
      return;
    }
    res.writeHead(200, { 'content-type': 'application/rss+xml' });
    if (req.url === '/cidade.xml') {
      res.end(feedXml('Jornal da Cidade', [
        ['Feira do centro abre no sábado', 'https://fonte.example.com/feira'],
        ['Ponte nova entra em obra', 'https://fonte.example.com/ponte'],
      ]));
    } else if (req.url === '/mundo.xml') {
      res.end(feedXml('Fio do Mundo', [
        ['Feira do centro abre no sábado', 'https://outra.example.com/feira'],
        ['Cúpula fecha acordo do clima', 'https://outra.example.com/cupula'],
      ]));
    }
  });
  await new Promise<void>((resolve) => feedServer.listen(0, resolve));
  const address = feedServer.address() as { port: number };
  feedBase = `http://127.0.0.1:${address.port}`;
});

afterAll(() => feedServer.close());

describe('account, sources, collection and edition', () => {
  it('runs the full reader flow with deduplication', async () => {
    const app = createApp(makeDeps());
    const registered = await call(app, 'POST', '/api/auth/register', {
      name: 'Marina Leitora', email: 'marina@exemplo.com',
      password: 'senha-forte-1', locale: 'pt-BR',
    });
    expect(registered.status).toBe(201);
    const token = registered.data.token as string;

    const duplicate = await call(app, 'POST', '/api/auth/register', {
      name: 'Outra', email: 'marina@exemplo.com', password: 'senha-forte-1',
    });
    expect(duplicate.status).toBe(409);

    const validated = await call(app, 'POST', '/api/sources/validate',
      { feedUrl: `${feedBase}/cidade.xml` }, token);
    expect(validated.data.valid).toBe(true);
    expect(validated.data.name).toBe('Jornal da Cidade');
    expect(validated.data.itemCount).toBe(2);

    const invalid = await call(app, 'POST', '/api/sources/validate',
      { feedUrl: `${feedBase}/nada.xml` }, token);
    expect(invalid.status).toBe(422);
    expect(invalid.data.valid).toBe(false);

    const first = await call(app, 'POST', '/api/sources',
      { feedUrl: `${feedBase}/cidade.xml`, topic: 'Cidade' }, token);
    expect(first.status).toBe(201);
    expect(first.data.collected.inserted).toBe(2);

    // Same headline from another source is a duplicate by normalized title.
    const second = await call(app, 'POST', '/api/sources',
      { feedUrl: `${feedBase}/mundo.xml`, topic: 'Mundo' }, token);
    expect(second.data.collected.inserted).toBe(1);
    expect(second.data.collected.duplicates).toBe(1);

    const recollected = await call(app, 'POST', '/api/collect', {}, token);
    expect(recollected.data.inserted).toBe(0);
    expect(recollected.data.duplicates).toBe(4);

    const edition = await call(app, 'GET', '/api/edition', undefined, token);
    expect(edition.data.total).toBe(3);
    expect(edition.data.lead.title).toBeTruthy();
    expect(edition.data.sections.length).toBeGreaterThan(0);

    const articles = await call(app, 'GET', '/api/articles', undefined, token);
    const articleId = articles.data.articles[0].id as string;
    const detail = await call(app, 'GET', `/api/articles/${articleId}`, undefined, token);
    expect(detail.data.article.content).toContain('Texto coletado');

    const state = await call(app, 'PATCH', `/api/articles/${articleId}/state`,
      { favorite: true, offline: true, read: true }, token);
    expect(state.data.article.favorite).toBe(true);
    expect(state.data.article.offline).toBe(true);
    expect(state.data.article.read).toBe(true);

    const favorites = await call(app, 'GET', '/api/articles?favorite=1', undefined, token);
    expect(favorites.data.articles).toHaveLength(1);

    await call(app, 'PUT', '/api/topics/followed', { topics: ['Cidade'] }, token);
    const topics = await call(app, 'GET', '/api/topics', undefined, token);
    expect(topics.data.followed).toEqual(['Cidade']);

    // Another reader cannot see Marina's articles.
    const other = await call(app, 'POST', '/api/auth/register', {
      name: 'João', email: 'joao@exemplo.com', password: 'senha-forte-2',
    });
    const stolen = await call(app, 'GET', `/api/articles/${articleId}`,
      undefined, other.data.token);
    expect(stolen.status).toBe(404);
  });

  it('blocks private feed urls without the test flag', async () => {
    const app = createApp(makeDeps({ ALLOW_PRIVATE_FEEDS: '0' }));
    const registered = await call(app, 'POST', '/api/auth/register', {
      name: 'Ana', email: 'ana@exemplo.com', password: 'senha-forte-1',
    });
    const validated = await call(app, 'POST', '/api/sources/validate',
      { feedUrl: 'http://127.0.0.1:9/feed.xml' }, registered.data.token);
    expect(validated.status).toBe(422);
    expect(validated.data.error).toBe('url_privada');
  });

  it('password recovery sends mail and reset works once', async () => {
    const app = createApp(makeDeps());
    await call(app, 'POST', '/api/auth/register', {
      name: 'Bia', email: 'bia@exemplo.com', password: 'senha-forte-1',
    });
    sentMail.length = 0;
    const forgot = await call(app, 'POST', '/api/auth/forgot', { email: 'bia@exemplo.com' });
    expect(forgot.status).toBe(200);
    expect(sentMail).toHaveLength(1);
    const token = sentMail[0].text.match(/reset=([a-f0-9]+)/)?.[1] ?? '';
    expect(token).toBeTruthy();
    const reset = await call(app, 'POST', '/api/auth/reset',
      { token, password: 'nova-senha-2' });
    expect(reset.status).toBe(200);
    const again = await call(app, 'POST', '/api/auth/reset',
      { token, password: 'outra-senha-3' });
    expect(again.status).toBe(422);
    const login = await call(app, 'POST', '/api/auth/login',
      { email: 'bia@exemplo.com', password: 'nova-senha-2' });
    expect(login.status).toBe(200);
  });

  it('forgot fails clearly without SMTP', async () => {
    const app = createApp(makeDeps());
    await call(app, 'POST', '/api/auth/register', {
      name: 'Caio', email: 'caio@exemplo.com', password: 'senha-forte-1',
    });
    mailerWorks = false;
    const forgot = await call(app, 'POST', '/api/auth/forgot', { email: 'caio@exemplo.com' });
    mailerWorks = true;
    expect(forgot.status).toBe(503);
    expect(forgot.data.error).toBe('smtp_nao_configurado');
  });
});

describe('summary and digest', () => {
  async function readerWithArticle(env: Record<string, string> = {}, fetchImpl?: typeof fetch) {
    const deps = makeDeps(env);
    if (fetchImpl) deps.fetchImpl = fetchImpl;
    const app = createApp(deps);
    const registered = await call(app, 'POST', '/api/auth/register', {
      name: 'Duda', email: 'duda@exemplo.com', password: 'senha-forte-1',
    });
    const token = registered.data.token as string;
    await call(app, 'POST', '/api/sources',
      { feedUrl: `${feedBase}/cidade.xml`, topic: 'Cidade' }, token);
    const articles = await call(app, 'GET', '/api/articles', undefined, token);
    return { app, token, articleId: articles.data.articles[0].id as string };
  }

  it('summary without OpenRouter key is a clear error, never invented', async () => {
    const { app, token, articleId } = await readerWithArticle();
    const summary = await call(app, 'POST', `/api/articles/${articleId}/summary`, {}, token);
    expect(summary.status).toBe(503);
    expect(summary.data.error).toBe('resumo_nao_configurado');
  });

  it('summary sends only collected text and returns the source link', async () => {
    let sentBody = '';
    const stub = (async (url: string, init?: RequestInit) => {
      if (String(url).includes('openrouter')) {
        sentBody = String(init?.body ?? '');
        return new Response(JSON.stringify({
          model: 'modelo-teste',
          choices: [{ message: { content: '- Ponto um\n- Ponto dois' } }],
        }), { status: 200, headers: { 'content-type': 'application/json' } });
      }
      return fetch(url, init);
    }) as typeof fetch;
    const { app, token, articleId } = await readerWithArticle(
      { OPENROUTER_API_KEY: 'chave-teste', OPENROUTER_BASE_URL: 'https://openrouter.example/v1' },
      stub,
    );
    const summary = await call(app, 'POST', `/api/articles/${articleId}/summary`, {}, token);
    expect(summary.status).toBe(200);
    expect(summary.data.summary).toContain('Ponto um');
    expect(summary.data.sourceUrl).toContain('fonte.example.com');
    expect(sentBody).toContain('Texto coletado da fonte');
    const cached = await call(app, 'POST', `/api/articles/${articleId}/summary`, {}, token);
    expect(cached.data.cached).toBe(true);
  });

  it('digest e-mail lists unread stories with source links', async () => {
    const { app, token } = await readerWithArticle();
    sentMail.length = 0;
    const digest = await call(app, 'POST', '/api/digest/send', {}, token);
    expect(digest.status).toBe(200);
    expect(digest.data.articles).toBe(2);
    expect(sentMail[0].subject).toContain('edition of');
    expect(sentMail[0].text).toContain('https://fonte.example.com/');
  });
});

describe('billing', () => {
  async function reader(env: Record<string, string> = {}) {
    const app = createApp(makeDeps(env));
    const registered = await call(app, 'POST', '/api/auth/register', {
      name: 'Elisa', email: 'elisa@exemplo.com', password: 'senha-forte-1',
    });
    return { app, token: registered.data.token as string };
  }

  it('pix checkout supports partial payment and signed webhook settles it', async () => {
    const { app, token } = await reader();
    const checkout = await call(app, 'POST', '/api/billing/checkout',
      { provider: 'pix', plan: 'pro', installments: 3, amountCents: 1000 }, token);
    expect(checkout.status).toBe(201);
    expect(checkout.data.payment.pixPayload).toContain('br.gov.bcb.pix');
    expect(checkout.data.dueNowCents).toBe(1000);
    expect(checkout.data.remainingAfterCents).toBe(990);
    const paymentId = checkout.data.payment.id as string;
    const txid = paymentId.replace('pay_', '');

    const unsigned = await call(app, 'POST', '/api/webhooks/pix',
      { eventId: 'e1', txid, amountCents: 1000 });
    expect(unsigned.status).toBe(401);

    const body = JSON.stringify({ eventId: 'e1', txid, amountCents: 1000 });
    const signature = createHmac('sha256', 'pix-secret').update(body).digest('hex');
    const res = await app.request('/api/webhooks/pix', {
      method: 'POST',
      headers: { 'content-type': 'application/json', 'x-pix-signature': signature },
      body,
    });
    expect(res.status).toBe(200);

    const payments = await call(app, 'GET', '/api/billing/payments', undefined, token);
    expect(payments.data.payments[0].status).toBe('partially_paid');
    expect(payments.data.payments[0].remainingCents).toBe(990);
    const me = await call(app, 'GET', '/api/auth/me', undefined, token);
    expect(me.data.user.plan).toBe('free');

    const remainder = await call(app, 'POST',
      `/api/billing/payments/${paymentId}/pay-remainder`, {}, token);
    expect(remainder.data.dueNowCents).toBe(990);

    const body2 = JSON.stringify({ eventId: 'e2', txid, amountCents: 990 });
    const signature2 = createHmac('sha256', 'pix-secret').update(body2).digest('hex');
    await app.request('/api/webhooks/pix', {
      method: 'POST',
      headers: { 'content-type': 'application/json', 'x-pix-signature': signature2 },
      body: body2,
    });
    const meAfter = await call(app, 'GET', '/api/auth/me', undefined, token);
    expect(meAfter.data.user.plan).toBe('pro');
  });

  it('validates installments 1-12 and unconfigured providers', async () => {
    const { app, token } = await reader();
    const bad = await call(app, 'POST', '/api/billing/checkout',
      { provider: 'pix', plan: 'pro', installments: 13 }, token);
    expect(bad.status).toBe(422);
    const stripe = await call(app, 'POST', '/api/billing/checkout',
      { provider: 'stripe', plan: 'pro', installments: 12 }, token);
    expect(stripe.status).toBe(503);
    expect(stripe.data.error).toBe('provedor_nao_configurado');
  });

  it('stripe webhook requires a valid signature', async () => {
    const { app, token } = await reader({ STRIPE_SECRET_KEY: 'sk_test' });
    void token;
    const body = JSON.stringify({ id: 'evt_1', type: 'checkout.session.completed' });
    const bad = await app.request('/api/webhooks/stripe', {
      method: 'POST', headers: { 'stripe-signature': 't=1,v1=abc' }, body,
    });
    expect(bad.status).toBe(401);
    const ts = '1700000000';
    const signature = createHmac('sha256', 'whsec_test').update(`${ts}.${body}`).digest('hex');
    const good = await app.request('/api/webhooks/stripe', {
      method: 'POST',
      headers: { 'stripe-signature': `t=${ts},v1=${signature}` }, body,
    });
    expect(good.status).toBe(200);
  });

  it('mercado pago webhook requires a valid signature', async () => {
    const { app } = await reader();
    const body = JSON.stringify({ id: 99, type: 'payment', data: { id: '123' } });
    const bad = await app.request('/api/webhooks/mercadopago?data.id=123&type=payment', {
      method: 'POST', headers: { 'x-signature': 'ts=1,v1=abc', 'x-request-id': 'r1' }, body,
    });
    expect(bad.status).toBe(401);
    const manifest = 'id:123;request-id:r1;ts:1700000000;';
    const signature = createHmac('sha256', 'mp-secret').update(manifest).digest('hex');
    const good = await app.request('/api/webhooks/mercadopago?data.id=123&type=payment', {
      method: 'POST',
      headers: { 'x-signature': `ts=1700000000,v1=${signature}`, 'x-request-id': 'r1' },
      body,
    });
    expect(good.status).toBe(200);
  });
});

describe('pastas, OPML, marcar todos, relatorio e exportacao', () => {
  async function leitorComFontes() {
    const app = createApp(makeDeps());
    const registered = await call(app, 'POST', '/api/auth/register', {
      name: 'Lia', email: 'lia@exemplo.com', password: 'senha-forte-1',
    });
    const token = registered.data.token as string;
    await call(app, 'POST', '/api/sources', { feedUrl: `${feedBase}/cidade.xml`, topic: 'Cidade' }, token);
    const articles = await call(app, 'GET', '/api/articles', undefined, token);
    return { app, token, articles: articles.data.articles as { id: string }[] };
  }

  it('pastas agrupam fontes e a exclusao preserva as fontes', async () => {
    const { app, token } = await leitorComFontes();
    const created = await call(app, 'POST', '/api/folders', { name: 'Rotina da manhã' }, token);
    expect(created.status).toBe(201);
    const folderId = created.data.folder.id as string;
    const dup = await call(app, 'POST', '/api/folders', { name: 'Rotina da manhã' }, token);
    expect(dup.status).toBe(409);

    const sources = await call(app, 'GET', '/api/sources', undefined, token);
    const sourceId = sources.data.sources[0].id as string;
    const moved = await call(app, 'PATCH', `/api/sources/${sourceId}`, { folderId }, token);
    expect(moved.data.source.folderId).toBe(folderId);

    const listed = await call(app, 'GET', '/api/folders', undefined, token);
    expect(listed.data.folders[0].sourceCount).toBe(1);

    const inFolder = await call(app, 'GET', `/api/articles?folderId=${folderId}`, undefined, token);
    expect(inFolder.data.articles.length).toBeGreaterThan(0);

    const removed = await call(app, 'DELETE', `/api/folders/${folderId}`, undefined, token);
    expect(removed.status).toBe(200);
    const after = await call(app, 'GET', '/api/sources', undefined, token);
    expect(after.data.sources[0].folderId).toBe('');
    expect(after.data.sources.length).toBe(1);
  });

  it('marcar todos como lidos volta com desfazer', async () => {
    const { app, token, articles } = await leitorComFontes();
    expect(articles.length).toBe(2);
    const markAll = await call(app, 'POST', '/api/articles/read-all', {}, token);
    expect(markAll.data.count).toBe(2);
    expect(markAll.data.ids.length).toBe(2);
    const edition = await call(app, 'GET', '/api/edition', undefined, token);
    expect(edition.data.unread).toBe(0);

    const undo = await call(app, 'POST', '/api/articles/read-all/undo',
      { ids: markAll.data.ids }, token);
    expect(undo.data.count).toBe(2);
    const editionAfter = await call(app, 'GET', '/api/edition', undefined, token);
    expect(editionAfter.data.unread).toBe(2);
  });

  it('OPML exporta e importa de volta com validacao de feed', async () => {
    const { app, token } = await leitorComFontes();
    const exportRes = await app.request('/api/sources/opml', {
      headers: { authorization: `Bearer ${token}` },
    });
    expect(exportRes.status).toBe(200);
    const xml = await exportRes.text();
    expect(xml).toContain('<opml');
    expect(xml).toContain('xmlUrl=');
    expect(xml).toContain('fonte.example.com');

    const importRes = await call(app, 'POST', '/api/sources/opml', { opml: xml }, token);
    expect(importRes.status).toBe(200);
    expect(importRes.data.duplicated).toBe(1);

    const bad = await call(app, 'POST', '/api/sources/opml', { opml: 'isso nao e opml' }, token);
    expect(bad.status).toBe(422);

    const fresh = await call(app, 'POST', '/api/auth/register', {
      name: 'Nina', email: 'nina@exemplo.com', password: 'senha-forte-1',
    });
    const imported = await call(app, 'POST', '/api/sources/opml', { opml: xml }, fresh.data.token);
    expect(imported.data.imported).toBe(1);
    const sources = await call(app, 'GET', '/api/sources', undefined, fresh.data.token);
    expect(sources.data.sources[0].feedUrl).toContain('cidade.xml');
    expect(sources.data.sources[0].name).toBe('Jornal da Cidade');
  });

  it('relatorio de leitura e exportacao completa ficam no proprio leitor', async () => {
    const { app, token, articles } = await leitorComFontes();
    await call(app, 'PATCH', `/api/articles/${articles[0].id}/state`,
      { favorite: true, read: true }, token);
    const stats = await call(app, 'GET', '/api/stats', undefined, token);
    expect(stats.data.articles).toBe(2);
    expect(stats.data.read).toBe(1);
    expect(stats.data.favorites).toBe(1);
    expect(stats.data.last7).toHaveLength(7);
    expect(stats.data.topics.length).toBeGreaterThan(0);

    const exported = await call(app, 'GET', '/api/export', undefined, token);
    expect(exported.data.profile.email).toBe('lia@exemplo.com');
    expect(exported.data.sources).toHaveLength(1);
    expect(exported.data.articles).toHaveLength(2);
    expect(exported.data.articles[0].readAt ?? exported.data.articles[1].readAt).toBeTruthy();
  });
});
