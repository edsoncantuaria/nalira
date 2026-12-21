import { Hono } from 'hono';
import { requireUser, type AppDeps, type Env } from './ctx.js';

/** Reading report and full data export, both scoped to the signed-in reader. */
export function statsRoutes(deps: AppDeps): Hono<Env> {
  const app = new Hono<Env>();
  app.use('*', requireUser(deps));

  app.get('/stats', (c) => {
    const userId = String(c.get('user').id);
    const total = deps.db.one('SELECT COUNT(*) AS n FROM articles WHERE user_id = ?', userId);
    const read = deps.db.one(
      `SELECT COUNT(*) AS n FROM article_state st
       JOIN articles a ON a.id = st.article_id
       WHERE a.user_id = ? AND st.read_at IS NOT NULL`, userId,
    );
    const favorites = deps.db.one(
      `SELECT COUNT(*) AS n FROM article_state st
       JOIN articles a ON a.id = st.article_id
       WHERE a.user_id = ? AND st.favorite = 1`, userId,
    );
    const offline = deps.db.one(
      `SELECT COUNT(*) AS n FROM article_state st
       JOIN articles a ON a.id = st.article_id
       WHERE a.user_id = ? AND st.offline = 1`, userId,
    );
    const sources = deps.db.one('SELECT COUNT(*) AS n FROM sources WHERE user_id = ?', userId);
    const folders = deps.db.one('SELECT COUNT(*) AS n FROM folders WHERE user_id = ?', userId);
    const last7: { date: string; collected: number; read: number }[] = [];
    for (let day = 6; day >= 0; day -= 1) {
      const date = new Date(Date.now() - day * 24 * 3600 * 1000).toISOString().slice(0, 10);
      const collected = deps.db.one(
        `SELECT COUNT(*) AS n FROM articles
         WHERE user_id = ? AND substr(collected_at, 1, 10) = ?`, userId, date,
      );
      const readOn = deps.db.one(
        `SELECT COUNT(*) AS n FROM article_state st
         JOIN articles a ON a.id = st.article_id
         WHERE a.user_id = ? AND substr(st.read_at, 1, 10) = ?`, userId, date,
      );
      last7.push({
        date,
        collected: Number(collected?.n ?? 0),
        read: Number(readOn?.n ?? 0),
      });
    }
    const topics = deps.db.all(
      `SELECT s.topic AS topic, COUNT(a.id) AS total,
        SUM(CASE WHEN st.read_at IS NOT NULL THEN 1 ELSE 0 END) AS read_count
       FROM articles a
       JOIN sources s ON s.id = a.source_id
       LEFT JOIN article_state st ON st.article_id = a.id AND st.user_id = a.user_id
       WHERE a.user_id = ? AND s.topic <> ''
       GROUP BY s.topic ORDER BY total DESC LIMIT 12`,
      userId,
    );
    return c.json({
      articles: Number(total?.n ?? 0),
      read: Number(read?.n ?? 0),
      unread: Number(total?.n ?? 0) - Number(read?.n ?? 0),
      favorites: Number(favorites?.n ?? 0),
      offline: Number(offline?.n ?? 0),
      sources: Number(sources?.n ?? 0),
      folders: Number(folders?.n ?? 0),
      last7,
      topics: topics.map((row) => ({
        topic: String(row.topic), total: Number(row.total), read: Number(row.read_count ?? 0),
      })),
    });
  });

  /** Full export: profile, folders, sources, states and payments. */
  app.get('/export', (c) => {
    const user = c.get('user');
    const userId = String(user.id);
    const folders = deps.db.all('SELECT id, name, position, created_at FROM folders WHERE user_id = ?', userId);
    const sources = deps.db.all(
      'SELECT id, name, site_url, feed_url, topic, folder_id, created_at FROM sources WHERE user_id = ?',
      userId,
    );
    const articles = deps.db.all(
      `SELECT a.id, a.title, a.url, a.source_id, a.published_at,
        COALESCE(st.favorite, 0) AS favorite, st.read_at, COALESCE(st.offline, 0) AS offline
       FROM articles a
       LEFT JOIN article_state st ON st.article_id = a.id AND st.user_id = a.user_id
       WHERE a.user_id = ?`, userId,
    );
    const payments = deps.db.all(
      `SELECT id, provider, plan, amount_cents, paid_cents, installments, status, created_at
       FROM payments WHERE user_id = ?`, userId,
    );
    return c.json({
      exportedAt: new Date().toISOString(),
      profile: {
        name: user.name, email: user.email, locale: user.locale,
        plan: user.plan, digestEnabled: Number(user.digest_enabled) === 1,
        digestHour: user.digest_hour,
      },
      folders: folders.map((row) => ({
        id: row.id, name: row.name, position: row.position, createdAt: row.created_at,
      })),
      sources: sources.map((row) => ({
        id: row.id, name: row.name, siteUrl: row.site_url, feedUrl: row.feed_url,
        topic: row.topic, folderId: row.folder_id ?? '', createdAt: row.created_at,
      })),
      articles: articles.map((row) => ({
        id: row.id, title: row.title, url: row.url, sourceId: row.source_id,
        publishedAt: row.published_at, favorite: row.favorite === 1,
        readAt: row.read_at ?? null, offline: row.offline === 1,
      })),
      followed: deps.db.all('SELECT topic FROM followed_topics WHERE user_id = ?', userId)
        .map((row) => String(row.topic)),
      payments: payments.map((row) => ({
        id: row.id, provider: row.provider, plan: row.plan,
        amountCents: row.amount_cents, paidCents: row.paid_cents,
        installments: row.installments, status: row.status, createdAt: row.created_at,
      })),
    });
  });

  return app;
}
