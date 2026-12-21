export interface Config {
  port: number;
  dbPath: string;
  publicBaseUrl: string;
  smtp: { host: string; port: number; user: string; pass: string; from: string } | null;
  openRouterKey: string;
  openRouterModel: string;
  openRouterBaseUrl: string;
  mercadoPagoToken: string;
  mercadoPagoWebhookSecret: string;
  mercadoPagoBaseUrl: string;
  stripeSecretKey: string;
  stripeWebhookSecret: string;
  stripeBaseUrl: string;
  pixKey: string;
  pixName: string;
  pixCity: string;
  pixWebhookSecret: string;
  allowPrivateFeeds: boolean;
  collectIntervalMinutes: number;
}

export function loadConfig(env: NodeJS.ProcessEnv = process.env): Config {
  const smtpHost = env.SMTP_HOST ?? '';
  return {
    port: Number(env.PORT ?? 8787),
    dbPath: env.DB_PATH ?? 'data/nalira.db',
    publicBaseUrl: (env.PUBLIC_BASE_URL ?? 'http://localhost:8787').replace(/\/$/, ''),
    smtp: smtpHost
      ? {
          host: smtpHost,
          port: Number(env.SMTP_PORT ?? 587),
          user: env.SMTP_USER ?? '',
          pass: env.SMTP_PASS ?? '',
          from: env.SMTP_FROM ?? env.SMTP_USER ?? 'nalira@localhost',
        }
      : null,
    openRouterKey: env.OPENROUTER_API_KEY ?? '',
    openRouterModel: env.OPENROUTER_MODEL ?? 'openai/gpt-4o-mini',
    openRouterBaseUrl: (env.OPENROUTER_BASE_URL ?? 'https://openrouter.ai/api/v1').replace(/\/$/, ''),
    mercadoPagoToken: env.MERCADOPAGO_ACCESS_TOKEN ?? '',
    mercadoPagoWebhookSecret: env.MERCADOPAGO_WEBHOOK_SECRET ?? '',
    mercadoPagoBaseUrl: (env.MERCADOPAGO_BASE_URL ?? 'https://api.mercadopago.com').replace(/\/$/, ''),
    stripeSecretKey: env.STRIPE_SECRET_KEY ?? '',
    stripeWebhookSecret: env.STRIPE_WEBHOOK_SECRET ?? '',
    stripeBaseUrl: (env.STRIPE_BASE_URL ?? 'https://api.stripe.com').replace(/\/$/, ''),
    pixKey: env.PIX_KEY ?? '',
    pixName: env.PIX_NAME ?? 'NALIRA',
    pixCity: env.PIX_CITY ?? 'BRASIL',
    pixWebhookSecret: env.PIX_WEBHOOK_SECRET ?? '',
    // Only for automated tests with a local feed double; never set in production.
    allowPrivateFeeds: env.ALLOW_PRIVATE_FEEDS === '1',
    collectIntervalMinutes: Number(env.COLLECT_INTERVAL_MINUTES ?? 30),
  };
}
