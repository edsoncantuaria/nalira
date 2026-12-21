import { randomBytes } from 'node:crypto';
import { Hono } from 'hono';
import { fail, publicUser, rateLimit, requireUser, type AppDeps, type Env } from './ctx.js';
import { MailNotConfigured } from './mail.js';
import {
  cleanText, hashPassword, id, isEmail, nowIso, sha256, validImageDataUrl, verifyPassword,
} from './util.js';

function newSession(deps: AppDeps, userId: string): string {
  const token = randomBytes(32).toString('hex');
  const expires = new Date(Date.now() + 30 * 24 * 3600 * 1000).toISOString();
  deps.db.run(
    'INSERT INTO sessions (token_hash, user_id, expires_at) VALUES (?, ?, ?)',
    sha256(token), userId, expires,
  );
  return token;
}

export function authRoutes(deps: AppDeps): Hono<Env> {
  const app = new Hono<Env>();
  const auth = requireUser(deps);

  app.post('/register', async (c) => {
    if (!rateLimit(`register:${c.req.header('x-forwarded-for') ?? 'local'}`, 20, 3600_000)) {
      return fail(c, 429, 'muitas_tentativas');
    }
    const body = await c.req.json().catch(() => ({}));
    const name = cleanText(body.name, 80);
    const email = cleanText(body.email, 160).toLowerCase();
    const password = typeof body.password === 'string' ? body.password : '';
    const locale = ['en', 'pt-BR', 'es'].includes(body.locale) ? body.locale : 'en';
    if (!name || !isEmail(email)) return fail(c, 422, 'dados_invalidos');
    if (password.length < 8) return fail(c, 422, 'senha_curta');
    if (deps.db.one('SELECT id FROM users WHERE email = ?', email)) {
      return fail(c, 409, 'email_em_uso');
    }
    const userId = id('usr');
    deps.db.run(
      'INSERT INTO users (id, name, email, password_hash, locale, created_at) VALUES (?, ?, ?, ?, ?, ?)',
      userId, name, email, hashPassword(password), locale, nowIso(),
    );
    const user = deps.db.one('SELECT * FROM users WHERE id = ?', userId)!;
    return c.json({ token: newSession(deps, userId), user: publicUser(user) }, 201);
  });

  app.post('/login', async (c) => {
    const body = await c.req.json().catch(() => ({}));
    const email = cleanText(body.email, 160).toLowerCase();
    const password = typeof body.password === 'string' ? body.password : '';
    if (!rateLimit(`login:${email}`, 30, 900_000)) return fail(c, 429, 'muitas_tentativas');
    const user = deps.db.one('SELECT * FROM users WHERE email = ?', email);
    if (!user || !verifyPassword(password, String(user.password_hash))) {
      return fail(c, 401, 'credenciais_invalidas');
    }
    return c.json({ token: newSession(deps, String(user.id)), user: publicUser(user) });
  });

  app.post('/logout', auth, (c) => {
    const token = (c.req.header('authorization') ?? '').slice(7);
    deps.db.run('DELETE FROM sessions WHERE token_hash = ?', sha256(token));
    return c.json({ ok: true });
  });

  app.get('/me', auth, (c) => c.json({ user: publicUser(c.get('user')) }));

  app.patch('/me', auth, async (c) => {
    const user = c.get('user');
    const body = await c.req.json().catch(() => ({}));
    const name = body.name === undefined ? String(user.name) : cleanText(body.name, 80);
    if (!name) return fail(c, 422, 'dados_invalidos');
    let avatar = String(user.avatar);
    if (body.avatar !== undefined) {
      if (body.avatar === '') avatar = '';
      else {
        const valid = validImageDataUrl(body.avatar);
        if (!valid) return fail(c, 422, 'imagem_invalida');
        avatar = valid;
      }
    }
    const locale = ['en', 'pt-BR', 'es'].includes(body.locale) ? body.locale : String(user.locale);
    const digestEnabled =
      body.digestEnabled === undefined ? Number(user.digest_enabled) : body.digestEnabled ? 1 : 0;
    const digestHour =
      body.digestHour === undefined
        ? Number(user.digest_hour)
        : Math.min(23, Math.max(0, Math.trunc(Number(body.digestHour)) || 0));
    deps.db.run(
      'UPDATE users SET name = ?, avatar = ?, locale = ?, digest_enabled = ?, digest_hour = ? WHERE id = ?',
      name, avatar, locale, digestEnabled, digestHour, String(user.id),
    );
    const updated = deps.db.one('SELECT * FROM users WHERE id = ?', String(user.id))!;
    return c.json({ user: publicUser(updated) });
  });

  app.post('/change-password', auth, async (c) => {
    const user = c.get('user');
    const body = await c.req.json().catch(() => ({}));
    const current = typeof body.currentPassword === 'string' ? body.currentPassword : '';
    const next = typeof body.newPassword === 'string' ? body.newPassword : '';
    if (!verifyPassword(current, String(user.password_hash))) {
      return fail(c, 401, 'credenciais_invalidas');
    }
    if (next.length < 8) return fail(c, 422, 'senha_curta');
    deps.db.run('UPDATE users SET password_hash = ? WHERE id = ?', hashPassword(next), String(user.id));
    deps.db.run('DELETE FROM sessions WHERE user_id = ?', String(user.id));
    return c.json({ token: newSession(deps, String(user.id)) });
  });

  app.post('/forgot', async (c) => {
    const body = await c.req.json().catch(() => ({}));
    const email = cleanText(body.email, 160).toLowerCase();
    if (!isEmail(email)) return fail(c, 422, 'dados_invalidos');
    if (!rateLimit(`forgot:${email}`, 5, 3600_000)) return fail(c, 429, 'muitas_tentativas');
    const user = deps.db.one('SELECT * FROM users WHERE email = ?', email);
    if (!user) return c.json({ ok: true });
    const token = randomBytes(32).toString('hex');
    deps.db.run(
      'INSERT INTO password_resets (token_hash, user_id, expires_at) VALUES (?, ?, ?)',
      sha256(token), String(user.id), new Date(Date.now() + 3600_000).toISOString(),
    );
    const link = `${deps.config.publicBaseUrl}/?reset=${token}`;
    try {
      await deps.mailer.send(
        email,
        'Nalira — reset password',
        `Password reset requested for a Nalira account. Recovery link (valid for 1 hour): ${link}\nIf not requested, ignore this e-mail.`,
      );
    } catch (error) {
      if (error instanceof MailNotConfigured) return fail(c, 503, 'smtp_nao_configurado');
      return fail(c, 502, 'email_falhou');
    }
    return c.json({ ok: true });
  });

  app.post('/reset', async (c) => {
    const body = await c.req.json().catch(() => ({}));
    const token = typeof body.token === 'string' ? body.token : '';
    const password = typeof body.password === 'string' ? body.password : '';
    if (password.length < 8) return fail(c, 422, 'senha_curta');
    const reset = deps.db.one(
      'SELECT * FROM password_resets WHERE token_hash = ? AND used_at IS NULL',
      sha256(token),
    );
    if (!reset || String(reset.expires_at) < nowIso()) return fail(c, 422, 'token_invalido');
    deps.db.run(
      'UPDATE users SET password_hash = ? WHERE id = ?',
      hashPassword(password), String(reset.user_id),
    );
    deps.db.run('UPDATE password_resets SET used_at = ? WHERE token_hash = ?', nowIso(), sha256(token));
    deps.db.run('DELETE FROM sessions WHERE user_id = ?', String(reset.user_id));
    return c.json({ ok: true });
  });

  app.delete('/me', auth, async (c) => {
    const user = c.get('user');
    const body = await c.req.json().catch(() => ({}));
    const password = typeof body.password === 'string' ? body.password : '';
    if (!verifyPassword(password, String(user.password_hash))) {
      return fail(c, 401, 'credenciais_invalidas');
    }
    deps.db.run('DELETE FROM users WHERE id = ?', String(user.id));
    return c.json({ ok: true });
  });

  return app;
}
