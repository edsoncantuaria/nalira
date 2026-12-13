// Optional seed: creates my account from SEED_EMAIL/SEED_PASSWORD and adds
// the suggested public feeds, collecting them for real. Nothing runs unless
// I call `npm run seed` with those variables set.
import { loadConfig } from './config.js';
import type { AppDeps } from './ctx.js';
import { Db } from './db.js';
import { fetchFeed } from './feed.js';
import { createMailer } from './mail.js';
import { SUGGESTED_SOURCES, collectInto } from './news.js';
import { hashPassword, id, nowIso } from './util.js';

const email = process.env.SEED_EMAIL ?? '';
const password = process.env.SEED_PASSWORD ?? '';
const name = process.env.SEED_NAME ?? 'Reader';
if (!email || password.length < 8) {
  process.stderr.write('Set SEED_EMAIL and SEED_PASSWORD (8+ chars) to seed.\n');
  process.exit(1);
}

const config = loadConfig();
const deps: AppDeps = { config, db: new Db(config.dbPath), mailer: createMailer(config) };

let user = deps.db.one('SELECT * FROM users WHERE email = ?', email.toLowerCase());
if (!user) {
  const userId = id('usr');
  deps.db.run(
    'INSERT INTO users (id, name, email, password_hash, locale, created_at) VALUES (?, ?, ?, ?, ?, ?)',
    userId, name, email.toLowerCase(), hashPassword(password), 'pt-BR', nowIso(),
  );
  user = deps.db.one('SELECT * FROM users WHERE id = ?', userId)!;
}

for (const suggested of SUGGESTED_SOURCES) {
  const existing = deps.db.one(
    'SELECT * FROM sources WHERE user_id = ? AND feed_url = ?',
    String(user.id), suggested.feedUrl,
  );
  if (existing) continue;
  try {
    const feed = await fetchFeed(suggested.feedUrl, { allowPrivate: false });
    const sourceId = id('src');
    deps.db.run(
      `INSERT INTO sources (id, user_id, name, site_url, feed_url, logo, topic, created_at)
       VALUES (?, ?, ?, ?, ?, ?, ?, ?)`,
      sourceId, String(user.id), feed.title || suggested.name, feed.siteUrl,
      suggested.feedUrl, feed.logoUrl, suggested.topic, nowIso(),
    );
    const source = deps.db.one('SELECT * FROM sources WHERE id = ?', sourceId)!;
    const result = collectInto(deps, source, feed);
    process.stdout.write(`${suggested.name}: ${result.inserted} stories\n`);
  } catch (error) {
    process.stderr.write(`${suggested.name}: ${error instanceof Error ? error.message : 'failed'}\n`);
  }
}
