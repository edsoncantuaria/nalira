import { existsSync, readFileSync, statSync } from 'node:fs';
import { extname, join, normalize } from 'node:path';
import { Hono } from 'hono';
import { cors } from 'hono/cors';
import { authRoutes } from './auth.js';
import { billingRoutes, webhookRoutes } from './billing.js';
import type { AppDeps, Env } from './ctx.js';
import { digestRoutes } from './digest.js';
import { newsRoutes } from './news.js';
import { statsRoutes } from './stats.js';
import { summaryRoutes } from './summary.js';

const MIME: Record<string, string> = {
  '.html': 'text/html; charset=utf-8',
  '.js': 'text/javascript',
  '.css': 'text/css',
  '.json': 'application/json',
  '.png': 'image/png',
  '.jpg': 'image/jpeg',
  '.svg': 'image/svg+xml',
  '.wasm': 'application/wasm',
  '.ttf': 'font/ttf',
  '.woff2': 'font/woff2',
  '.ico': 'image/x-icon',
};

export function createApp(deps: AppDeps): Hono<Env> {
  const app = new Hono<Env>();
  app.use('/api/*', cors());
  app.get('/api/health', (c) => c.json({ ok: true, service: 'nalira' }));
  // Signed webhooks first: they carry no reader session.
  app.route('/api/webhooks', webhookRoutes(deps));
  app.route('/api/auth', authRoutes(deps));
  app.route('/api', newsRoutes(deps));
  app.route('/api', summaryRoutes(deps));
  app.route('/api', digestRoutes(deps));
  app.route('/api', billingRoutes(deps));
  app.route('/api', statsRoutes(deps));

  // Serves the Flutter web build when present (same origin in production).
  const webRoot = process.env.WEB_ROOT ?? join(process.cwd(), '..', 'app', 'build', 'web');
  app.get('*', (c) => {
    if (c.req.path.startsWith('/api/')) return c.json({ error: 'nao_encontrado' }, 404);
    const index = join(webRoot, 'index.html');
    if (!existsSync(index)) {
      return c.text('Nalira API. Build the web app with: npm run build:web', 200);
    }
    const requested = normalize(join(webRoot, c.req.path));
    if (requested.startsWith(webRoot) && existsSync(requested) && statSync(requested).isFile()) {
      return new Response(readFileSync(requested), {
        headers: { 'content-type': MIME[extname(requested)] ?? 'application/octet-stream' },
      });
    }
    return new Response(readFileSync(index), {
      headers: { 'content-type': MIME['.html'] },
    });
  });
  return app;
}
