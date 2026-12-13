import type { Context } from 'hono';
import type { Config } from './config.js';
import type { Db, Row } from './db.js';
import type { Mailer } from './mail.js';
import { sha256 } from './util.js';

export interface AppDeps {
  config: Config;
  db: Db;
  mailer: Mailer;
  fetchImpl?: typeof fetch;
}

export type Env = { Variables: { user: Row } };

export function fail(c: Context, status: 400 | 401 | 403 | 404 | 409 | 422 | 429 | 502 | 503, error: string) {
  return c.json({ error }, status);
}

export function requireUser(deps: AppDeps) {
  return async (c: Context<Env>, next: () => Promise<void>) => {
    const header = c.req.header('authorization') ?? '';
    const token = header.startsWith('Bearer ') ? header.slice(7) : '';
    if (!token) return fail(c, 401, 'nao_autenticado');
    const session = deps.db.one(
      'SELECT user_id, expires_at FROM sessions WHERE token_hash = ?',
      sha256(token),
    );
    if (!session || String(session.expires_at) < new Date().toISOString()) {
      return fail(c, 401, 'sessao_expirada');
    }
    const user = deps.db.one('SELECT * FROM users WHERE id = ?', String(session.user_id));
    if (!user) return fail(c, 401, 'nao_autenticado');
    c.set('user', user);
    await next();
  };
}

const buckets = new Map<string, { count: number; resetAt: number }>();

export function rateLimit(key: string, limit: number, windowMs: number): boolean {
  const now = Date.now();
  const bucket = buckets.get(key);
  if (!bucket || bucket.resetAt < now) {
    buckets.set(key, { count: 1, resetAt: now + windowMs });
    return true;
  }
  bucket.count += 1;
  return bucket.count <= limit;
}

export function publicUser(user: Row): Row {
  return {
    id: user.id,
    name: user.name,
    email: user.email,
    avatar: user.avatar,
    locale: user.locale,
    plan: user.plan,
    planUntil: user.plan_until,
    digestEnabled: user.digest_enabled === 1,
    digestHour: user.digest_hour,
    createdAt: user.created_at,
  };
}
