import { Hono } from 'hono';
import { fail, rateLimit, requireUser, type AppDeps, type Env } from './ctx.js';
import type { Row } from './db.js';
import { MailNotConfigured } from './mail.js';
import { escapeHtml, nowIso } from './util.js';

interface DigestArticle {
  title: string;
  url: string;
  source: string;
  topic: string;
  summary: string;
}

export function digestArticles(deps: AppDeps, userId: string, limit = 12): DigestArticle[] {
  const followed = deps.db.all(
    'SELECT topic FROM followed_topics WHERE user_id = ?', userId,
  ).map((row) => String(row.topic));
  const rows = deps.db.all(
    `SELECT a.title, a.url, a.summary, s.name AS source, s.topic AS topic
     FROM articles a
     JOIN sources s ON s.id = a.source_id
     LEFT JOIN article_state st ON st.article_id = a.id AND st.user_id = a.user_id
     WHERE a.user_id = ? AND st.read_at IS NULL
     ORDER BY a.published_at DESC LIMIT 60`,
    userId,
  );
  const ranked = followed.length
    ? [...rows].sort((a, b) =>
        Number(followed.includes(String(b.topic))) - Number(followed.includes(String(a.topic))))
    : rows;
  return ranked.slice(0, limit).map((row) => ({
    title: String(row.title), url: String(row.url), summary: String(row.summary),
    source: String(row.source), topic: String(row.topic),
  }));
}

export async function sendDigest(deps: AppDeps, user: Row): Promise<number> {
  const articles = digestArticles(deps, String(user.id));
  const date = new Date().toISOString().slice(0, 10);
  const subject = `Verla — my edition of ${date}`;
  const lines = articles.map(
    (a, i) => `${i + 1}. [${a.topic || a.source}] ${a.title}\n   ${a.source} — ${a.url}`,
  );
  const text = articles.length
    ? `My Verla edition of ${date}:\n\n${lines.join('\n\n')}\n\nI open Verla to read offline and mark what I read.`
    : `My Verla edition of ${date} is empty: I have no unread stories. I add a source or collect again.`;
  const items = articles
    .map(
      (a) =>
        `<li><strong>[${escapeHtml(a.topic || a.source)}]</strong> ` +
        `<a href="${escapeHtml(a.url)}">${escapeHtml(a.title)}</a><br>` +
        `<small>${escapeHtml(a.source)}</small></li>`,
    )
    .join('');
  const html = `<h1>My Verla edition of ${date}</h1><ol>${items}</ol>`;
  await deps.mailer.send(String(user.email), subject, text, html);
  deps.db.run('UPDATE users SET last_digest_on = ? WHERE id = ?', date, String(user.id));
  return articles.length;
}

/** Hourly job: sends the digest to readers whose chosen hour is now. */
export async function runDueDigests(deps: AppDeps, at = new Date()): Promise<number> {
  const today = at.toISOString().slice(0, 10);
  const due = deps.db.all(
    `SELECT * FROM users WHERE digest_enabled = 1 AND digest_hour = ?
     AND (last_digest_on IS NULL OR last_digest_on <> ?)`,
    at.getUTCHours(), today,
  );
  let sent = 0;
  for (const user of due) {
    try {
      await sendDigest(deps, user);
      sent += 1;
    } catch {
      // A broken mailbox must not stop the other digests; the reader sees
      // the failure when sending manually from settings.
    }
  }
  return sent;
}

export function digestRoutes(deps: AppDeps): Hono<Env> {
  const app = new Hono<Env>();
  app.use('*', requireUser(deps));

  app.post('/digest/send', async (c) => {
    const user = c.get('user');
    if (!rateLimit(`digest:${String(user.id)}`, 10, 3600_000)) {
      return fail(c, 429, 'muitas_tentativas');
    }
    try {
      const count = await sendDigest(deps, user);
      return c.json({ ok: true, articles: count, sentAt: nowIso() });
    } catch (error) {
      if (error instanceof MailNotConfigured) return fail(c, 503, 'smtp_nao_configurado');
      return fail(c, 502, 'email_falhou');
    }
  });

  app.get('/digest/preview', (c) => {
    const articles = digestArticles(deps, String(c.get('user').id));
    return c.json({ articles });
  });

  return app;
}
