import { Hono } from 'hono';
import { fail, rateLimit, requireUser, type AppDeps, type Env } from './ctx.js';
import type { Row } from './db.js';
import { fetchFeed, type ParsedFeed } from './feed.js';
import { buildOpml, parseOpml } from './opml.js';
import {
  articleHash, canonicalUrl, cleanText, id, nowIso, titleHash, validImageDataUrl,
} from './util.js';

export const SUGGESTED_SOURCES = [
  { name: 'Agência Brasil', feedUrl: 'https://agenciabrasil.ebc.com.br/rss/ultimasnoticias/feed.xml', topic: 'Brasil' },
  { name: 'BBC News World', feedUrl: 'https://feeds.bbci.co.uk/news/world/rss.xml', topic: 'World' },
  { name: 'The Guardian World', feedUrl: 'https://www.theguardian.com/world/rss', topic: 'World' },
  { name: 'El País', feedUrl: 'https://feeds.elpais.com/mrss-s/pages/ep/site/elpais.com/portada', topic: 'Mundo' },
  { name: 'Hacker News', feedUrl: 'https://hnrss.org/frontpage', topic: 'Tech' },
  { name: 'NASA', feedUrl: 'https://www.nasa.gov/rss/dyn/breaking_news.rss', topic: 'Science' },
];

function publicSource(row: Row): Row {
  return {
    id: row.id, name: row.name, siteUrl: row.site_url, feedUrl: row.feed_url,
    logo: row.logo, topic: row.topic, folderId: row.folder_id ?? '',
    lastFetchAt: row.last_fetch_at,
    lastError: row.last_error, articleCount: row.article_count, createdAt: row.created_at,
  };
}

const ARTICLE_SELECT = `
  SELECT a.*, s.name AS source_name, s.logo AS source_logo, s.topic AS source_topic,
    COALESCE(st.favorite, 0) AS favorite, st.read_at AS read_at,
    COALESCE(st.offline, 0) AS offline
  FROM articles a
  JOIN sources s ON s.id = a.source_id
  LEFT JOIN article_state st ON st.article_id = a.id AND st.user_id = a.user_id`;

export function publicArticle(row: Row, withContent = false): Row {
  const article: Row = {
    id: row.id, sourceId: row.source_id, sourceName: row.source_name,
    sourceLogo: row.source_logo, topic: row.source_topic, url: row.url,
    title: row.title, summary: row.summary, imageUrl: row.image_url,
    author: row.author, categories: JSON.parse(String(row.categories ?? '[]')),
    publishedAt: row.published_at, favorite: row.favorite === 1,
    read: row.read_at != null, offline: row.offline === 1,
  };
  if (withContent) article.content = row.content;
  return article;
}

/** Collects one source: inserts new items, skips duplicates by canonical URL
 *  hash and by normalized title across all of the reader's sources. */
export function collectInto(deps: AppDeps, source: Row, feed: ParsedFeed) {
  const userId = String(source.user_id);
  let inserted = 0;
  let duplicates = 0;
  for (const item of feed.items) {
    const hash = articleHash(item.url, item.title);
    const tHash = titleHash(item.title);
    const existing = deps.db.one(
      'SELECT id FROM articles WHERE user_id = ? AND (hash = ? OR title_hash = ?)',
      userId, hash, tHash,
    );
    if (existing) {
      duplicates += 1;
      continue;
    }
    deps.db.run(
      `INSERT INTO articles (id, user_id, source_id, guid, url, canonical_url, hash,
        title_hash, title, summary, content, image_url, author, categories,
        published_at, collected_at)
       VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)`,
      id('art'), userId, String(source.id), item.guid, item.url, canonicalUrl(item.url),
      hash, tHash, item.title, item.summary, item.content, item.imageUrl, item.author,
      JSON.stringify(item.categories), item.publishedAt, nowIso(),
    );
    inserted += 1;
  }
  const count = deps.db.one(
    'SELECT COUNT(*) AS n FROM articles WHERE source_id = ?', String(source.id),
  );
  deps.db.run(
    'UPDATE sources SET last_fetch_at = ?, last_error = ?, article_count = ? WHERE id = ?',
    nowIso(), '', Number(count?.n ?? 0), String(source.id),
  );
  return { inserted, duplicates, total: feed.items.length };
}

export async function collectSource(deps: AppDeps, source: Row) {
  try {
    const feed = await fetchFeed(String(source.feed_url), {
      allowPrivate: deps.config.allowPrivateFeeds,
      fetchImpl: deps.fetchImpl,
    });
    return { ok: true as const, ...collectInto(deps, source, feed) };
  } catch (error) {
    const code = error instanceof Error ? error.message : 'coleta_falhou';
    deps.db.run(
      'UPDATE sources SET last_fetch_at = ?, last_error = ? WHERE id = ?',
      nowIso(), code, String(source.id),
    );
    return { ok: false as const, error: code };
  }
}

export function newsRoutes(deps: AppDeps): Hono<Env> {
  const app = new Hono<Env>();
  const auth = requireUser(deps);
  app.use('*', auth);

  app.get('/suggested-sources', (c) => c.json({ sources: SUGGESTED_SOURCES }));

  // ---- Pastas (folders grouping sources) --------------------------------

  app.get('/folders', (c) => {
    const rows = deps.db.all(
      `SELECT f.*, (SELECT COUNT(*) FROM sources s WHERE s.folder_id = f.id) AS source_count
       FROM folders f WHERE f.user_id = ? ORDER BY f.position, f.name`,
      String(c.get('user').id),
    );
    return c.json({
      folders: rows.map((row) => ({
        id: row.id, name: row.name, position: row.position,
        sourceCount: row.source_count, createdAt: row.created_at,
      })),
    });
  });

  app.post('/folders', async (c) => {
    const user = c.get('user');
    const body = await c.req.json().catch(() => ({}));
    const name = cleanText(body.name, 60);
    if (!name) return fail(c, 422, 'dados_invalidos');
    if (deps.db.one('SELECT id FROM folders WHERE user_id = ? AND name = ?', String(user.id), name)) {
      return fail(c, 409, 'pasta_duplicada');
    }
    const folderId = id('fld');
    deps.db.run(
      'INSERT INTO folders (id, user_id, name, position, created_at) VALUES (?, ?, ?, ?, ?)',
      folderId, String(user.id), name,
      Number(deps.db.one(
        'SELECT COALESCE(MAX(position), 0) + 1 AS p FROM folders WHERE user_id = ?', String(user.id),
      )?.p ?? 1),
      nowIso(),
    );
    const folder = deps.db.one('SELECT * FROM folders WHERE id = ?', folderId)!;
    return c.json({ folder: { id: folder.id, name: folder.name, position: folder.position, sourceCount: 0, createdAt: folder.created_at } }, 201);
  });

  app.patch('/folders/:id', async (c) => {
    const user = c.get('user');
    const folder = deps.db.one(
      'SELECT * FROM folders WHERE id = ? AND user_id = ?', c.req.param('id'), String(user.id),
    );
    if (!folder) return fail(c, 404, 'pasta_nao_encontrada');
    const body = await c.req.json().catch(() => ({}));
    const name = cleanText(body.name, 60);
    if (!name) return fail(c, 422, 'dados_invalidos');
    const clash = deps.db.one(
      'SELECT id FROM folders WHERE user_id = ? AND name = ? AND id <> ?',
      String(user.id), name, String(folder.id),
    );
    if (clash) return fail(c, 409, 'pasta_duplicada');
    deps.db.run('UPDATE folders SET name = ? WHERE id = ?', name, String(folder.id));
    return c.json({ ok: true });
  });

  /** Removing a folder never touches the sources: they keep collecting
   *  and stay in the reader without a folder. */
  app.delete('/folders/:id', (c) => {
    const user = c.get('user');
    const folder = deps.db.one(
      'SELECT id FROM folders WHERE id = ? AND user_id = ?', c.req.param('id'), String(user.id),
    );
    if (!folder) return fail(c, 404, 'pasta_nao_encontrada');
    deps.db.run('UPDATE sources SET folder_id = NULL WHERE folder_id = ?', String(folder.id));
    deps.db.run('DELETE FROM folders WHERE id = ?', String(folder.id));
    return c.json({ ok: true });
  });

  // ---- OPML -------------------------------------------------------------

  app.get('/sources/opml', (c) => {
    const user = c.get('user');
    const rows = deps.db.all(
      `SELECT s.*, f.name AS folder_name FROM sources s
       LEFT JOIN folders f ON f.id = s.folder_id
       WHERE s.user_id = ? ORDER BY s.name`,
      String(user.id),
    );
    const xml = buildOpml(
      rows.map((row) => ({
        name: String(row.name), feedUrl: String(row.feed_url),
        siteUrl: String(row.site_url), folder: String(row.folder_name ?? ''),
      })),
      'Nalira sources',
    );
    return new Response(xml, {
      headers: {
        'content-type': 'text/x-opml; charset=utf-8',
        'content-disposition': 'attachment; filename="nalira-fontes.opml"',
      },
    });
  });

  /** Import: validates every feed before saving; a broken feed fails
   *  alone and comes back in the failed list. */
  app.post('/sources/opml', async (c) => {
    const user = c.get('user');
    if (!rateLimit(`opml:${String(user.id)}`, 5, 3600_000)) {
      return fail(c, 429, 'muitas_tentativas');
    }
    const body = await c.req.json().catch(() => ({}));
    const xml = typeof body.opml === 'string' ? body.opml : '';
    if (!xml.trim().startsWith('<?xml') && !/<opml[\s>]/i.test(xml)) {
      return fail(c, 422, 'opml_invalido');
    }
    if (xml.length > 2_000_000) return fail(c, 422, 'opml_grande');
    const entries = parseOpml(xml).slice(0, 20);
    let imported = 0;
    let duplicated = 0;
    const failed: { url: string; error: string }[] = [];
    for (const entry of entries) {
      if (deps.db.one('SELECT id FROM sources WHERE user_id = ? AND feed_url = ?', String(user.id), entry.xmlUrl)) {
        duplicated += 1;
        continue;
      }
      try {
        const feed = await fetchFeed(entry.xmlUrl, {
          allowPrivate: deps.config.allowPrivateFeeds, fetchImpl: deps.fetchImpl,
        });
        let folderId: string | null = null;
        const folderName = cleanText(entry.folder, 60);
        if (folderName) {
          const existing = deps.db.one(
            'SELECT id FROM folders WHERE user_id = ? AND name = ?', String(user.id), folderName,
          );
          if (existing) folderId = String(existing.id);
          else {
            folderId = id('fld');
            deps.db.run(
              'INSERT INTO folders (id, user_id, name, position, created_at) VALUES (?, ?, ?, ?, ?)',
              folderId, String(user.id), folderName,
              Number(deps.db.one(
                'SELECT COALESCE(MAX(position), 0) + 1 AS p FROM folders WHERE user_id = ?', String(user.id),
              )?.p ?? 1),
              nowIso(),
            );
          }
        }
        const sourceId = id('src');
        deps.db.run(
          `INSERT INTO sources (id, user_id, name, site_url, feed_url, logo, topic, folder_id, created_at)
           VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)`,
          sourceId, String(user.id), cleanText(entry.title, 120) || feed.title || entry.xmlUrl,
          feed.siteUrl || entry.htmlUrl, entry.xmlUrl, feed.logoUrl, folderName, folderId, nowIso(),
        );
        collectInto(deps, deps.db.one('SELECT * FROM sources WHERE id = ?', sourceId)!, feed);
        imported += 1;
      } catch (error) {
        failed.push({ url: entry.xmlUrl, error: error instanceof Error ? error.message : 'feed_invalido' });
      }
    }
    return c.json({ imported, duplicated, failed });
  });

  app.get('/sources', (c) => {
    const rows = deps.db.all(
      'SELECT * FROM sources WHERE user_id = ? ORDER BY name', String(c.get('user').id),
    );
    return c.json({ sources: rows.map(publicSource) });
  });

  app.post('/sources/validate', async (c) => {
    const body = await c.req.json().catch(() => ({}));
    const feedUrl = cleanText(body.feedUrl, 600);
    if (!feedUrl) return fail(c, 422, 'url_invalida');
    if (!rateLimit(`validate:${String(c.get('user').id)}`, 30, 3600_000)) {
      return fail(c, 429, 'muitas_tentativas');
    }
    try {
      const feed = await fetchFeed(feedUrl, {
        allowPrivate: deps.config.allowPrivateFeeds, fetchImpl: deps.fetchImpl,
      });
      return c.json({
        valid: true, name: feed.title, siteUrl: feed.siteUrl, logoUrl: feed.logoUrl,
        itemCount: feed.items.length,
        latestTitle: feed.items[0]?.title ?? '',
      });
    } catch (error) {
      const code = error instanceof Error ? error.message : 'feed_invalido';
      return c.json({ valid: false, error: code }, 422);
    }
  });

  app.post('/sources', async (c) => {
    const user = c.get('user');
    const body = await c.req.json().catch(() => ({}));
    const feedUrl = cleanText(body.feedUrl, 600);
    const topic = cleanText(body.topic, 60);
    if (!feedUrl) return fail(c, 422, 'url_invalida');
    if (deps.db.one('SELECT id FROM sources WHERE user_id = ? AND feed_url = ?', String(user.id), feedUrl)) {
      return fail(c, 409, 'fonte_duplicada');
    }
    let feed: ParsedFeed;
    try {
      feed = await fetchFeed(feedUrl, {
        allowPrivate: deps.config.allowPrivateFeeds, fetchImpl: deps.fetchImpl,
      });
    } catch (error) {
      const code = error instanceof Error ? error.message : 'feed_invalido';
      return c.json({ error: code }, 422);
    }
    const name = cleanText(body.name, 120) || feed.title || feedUrl;
    let logo = feed.logoUrl;
    if (body.logo) {
      const valid = validImageDataUrl(body.logo);
      if (!valid) return fail(c, 422, 'imagem_invalida');
      logo = valid;
    }
    let folderId: string | null = null;
    if (body.folderId) {
      const folder = deps.db.one(
        'SELECT id FROM folders WHERE id = ? AND user_id = ?', cleanText(body.folderId, 40), String(user.id),
      );
      if (!folder) return fail(c, 422, 'pasta_invalida');
      folderId = String(folder.id);
    }
    const sourceId = id('src');
    deps.db.run(
      `INSERT INTO sources (id, user_id, name, site_url, feed_url, logo, topic, folder_id, created_at)
       VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)`,
      sourceId, String(user.id), name, feed.siteUrl, feedUrl, logo, topic, folderId, nowIso(),
    );
    const source = deps.db.one('SELECT * FROM sources WHERE id = ?', sourceId)!;
    const collected = collectInto(deps, source, feed);
    const updated = deps.db.one('SELECT * FROM sources WHERE id = ?', sourceId)!;
    return c.json({ source: publicSource(updated), collected }, 201);
  });

  app.patch('/sources/:id', async (c) => {
    const user = c.get('user');
    const source = deps.db.one(
      'SELECT * FROM sources WHERE id = ? AND user_id = ?', c.req.param('id'), String(user.id),
    );
    if (!source) return fail(c, 404, 'fonte_nao_encontrada');
    const body = await c.req.json().catch(() => ({}));
    const name = body.name === undefined ? String(source.name) : cleanText(body.name, 120);
    const topic = body.topic === undefined ? String(source.topic) : cleanText(body.topic, 60);
    let logo = String(source.logo);
    if (body.logo !== undefined) {
      if (body.logo === '') logo = '';
      else if (typeof body.logo === 'string' && body.logo.startsWith('http')) logo = body.logo.slice(0, 600);
      else {
        const valid = validImageDataUrl(body.logo);
        if (!valid) return fail(c, 422, 'imagem_invalida');
        logo = valid;
      }
    }
    if (!name) return fail(c, 422, 'dados_invalidos');
    let folderId: string | null = body.folderId === undefined
      ? (source.folder_id == null ? null : String(source.folder_id))
      : cleanText(body.folderId, 40) || null;
    if (folderId) {
      const folder = deps.db.one(
        'SELECT id FROM folders WHERE id = ? AND user_id = ?', folderId, String(user.id),
      );
      if (!folder) return fail(c, 422, 'pasta_invalida');
    }
    deps.db.run(
      'UPDATE sources SET name = ?, topic = ?, logo = ?, folder_id = ? WHERE id = ?',
      name, topic, logo, folderId, String(source.id),
    );
    const updated = deps.db.one('SELECT * FROM sources WHERE id = ?', String(source.id))!;
    return c.json({ source: publicSource(updated) });
  });

  app.delete('/sources/:id', (c) => {
    const user = c.get('user');
    const source = deps.db.one(
      'SELECT id FROM sources WHERE id = ? AND user_id = ?', c.req.param('id'), String(user.id),
    );
    if (!source) return fail(c, 404, 'fonte_nao_encontrada');
    deps.db.run('DELETE FROM sources WHERE id = ?', String(source.id));
    return c.json({ ok: true });
  });

  app.post('/sources/:id/collect', async (c) => {
    const user = c.get('user');
    const source = deps.db.one(
      'SELECT * FROM sources WHERE id = ? AND user_id = ?', c.req.param('id'), String(user.id),
    );
    if (!source) return fail(c, 404, 'fonte_nao_encontrada');
    if (!rateLimit(`collect:${String(user.id)}`, 60, 3600_000)) {
      return fail(c, 429, 'muitas_tentativas');
    }
    const result = await collectSource(deps, source);
    if (!result.ok) return c.json({ error: result.error }, 502);
    return c.json(result);
  });

  app.post('/collect', async (c) => {
    const user = c.get('user');
    if (!rateLimit(`collect:${String(user.id)}`, 60, 3600_000)) {
      return fail(c, 429, 'muitas_tentativas');
    }
    const sources = deps.db.all('SELECT * FROM sources WHERE user_id = ?', String(user.id));
    let inserted = 0;
    let duplicates = 0;
    const errors: string[] = [];
    for (const source of sources) {
      const result = await collectSource(deps, source);
      if (result.ok) {
        inserted += result.inserted;
        duplicates += result.duplicates;
      } else {
        errors.push(`${String(source.name)}: ${result.error}`);
      }
    }
    return c.json({ inserted, duplicates, errors, sources: sources.length });
  });

  app.get('/articles', (c) => {
    const user = c.get('user');
    const q = c.req.query();
    const where = ['a.user_id = ?'];
    const params: (string | number)[] = [String(user.id)];
    if (q.sourceId) { where.push('a.source_id = ?'); params.push(q.sourceId); }
    if (q.topic) { where.push('s.topic = ?'); params.push(q.topic); }
    if (q.folderId) {
      where.push('(s.folder_id = ? OR s.id IN (SELECT id FROM sources WHERE user_id = a.user_id AND folder_id = ?))');
      params.push(q.folderId, q.folderId);
    }
    if (q.favorite === '1') where.push('COALESCE(st.favorite, 0) = 1');
    if (q.offline === '1') where.push('COALESCE(st.offline, 0) = 1');
    if (q.unread === '1') where.push('st.read_at IS NULL');
    if (q.search) {
      where.push('(a.title LIKE ? OR a.summary LIKE ?)');
      params.push(`%${q.search}%`, `%${q.search}%`);
    }
    const limit = Math.min(100, Math.max(1, Number(q.limit ?? 50) || 50));
    const offset = Math.max(0, Number(q.offset ?? 0) || 0);
    const rows = deps.db.all(
      `${ARTICLE_SELECT} WHERE ${where.join(' AND ')}
       ORDER BY a.published_at DESC LIMIT ? OFFSET ?`,
      ...params, limit, offset,
    );
    return c.json({ articles: rows.map((row) => publicArticle(row)) });
  });

  app.get('/articles/:id', (c) => {
    const row = deps.db.one(
      `${ARTICLE_SELECT} WHERE a.id = ? AND a.user_id = ?`,
      c.req.param('id'), String(c.get('user').id),
    );
    if (!row) return fail(c, 404, 'materia_nao_encontrada');
    return c.json({ article: publicArticle(row, true) });
  });

  app.patch('/articles/:id/state', async (c) => {
    const user = c.get('user');
    const article = deps.db.one(
      'SELECT id FROM articles WHERE id = ? AND user_id = ?',
      c.req.param('id'), String(user.id),
    );
    if (!article) return fail(c, 404, 'materia_nao_encontrada');
    const body = await c.req.json().catch(() => ({}));
    const current = deps.db.one(
      'SELECT * FROM article_state WHERE user_id = ? AND article_id = ?',
      String(user.id), String(article.id),
    );
    const favorite = body.favorite === undefined
      ? Number(current?.favorite ?? 0) : body.favorite ? 1 : 0;
    const offline = body.offline === undefined
      ? Number(current?.offline ?? 0) : body.offline ? 1 : 0;
    const readAt = body.read === undefined
      ? (current?.read_at as string | null) ?? null
      : body.read ? nowIso() : null;
    deps.db.run(
      `INSERT INTO article_state (user_id, article_id, favorite, read_at, offline)
       VALUES (?, ?, ?, ?, ?)
       ON CONFLICT(user_id, article_id) DO UPDATE SET
         favorite = excluded.favorite, read_at = excluded.read_at, offline = excluded.offline`,
      String(user.id), String(article.id), favorite, readAt, offline,
    );
    const row = deps.db.one(
      `${ARTICLE_SELECT} WHERE a.id = ? AND a.user_id = ?`,
      String(article.id), String(user.id),
    )!;
    return c.json({ article: publicArticle(row, true) });
  });

  /** Marks every unread story in the scope as read. The undo endpoint
   *  restores exactly the stories that were unread before. */
  app.post('/articles/read-all', async (c) => {
    const user = c.get('user');
    if (!rateLimit(`read-all:${String(user.id)}`, 20, 3600_000)) {
      return fail(c, 429, 'muitas_tentativas');
    }
    const body = await c.req.json().catch(() => ({}));
    const where = ['a.user_id = ?', 'st.read_at IS NULL'];
    const params: (string | number)[] = [String(user.id)];
    if (body.sourceId) { where.push('a.source_id = ?'); params.push(cleanText(body.sourceId, 40)); }
    if (body.topic) { where.push('s.topic = ?'); params.push(cleanText(body.topic, 60)); }
    if (body.folderId) {
      where.push('s.folder_id = ?');
      params.push(cleanText(body.folderId, 40));
    }
    const rows = deps.db.all(
      `SELECT a.id FROM articles a
       JOIN sources s ON s.id = a.source_id
       LEFT JOIN article_state st ON st.article_id = a.id AND st.user_id = a.user_id
       WHERE ${where.join(' AND ')}`,
      ...params,
    );
    const stamp = nowIso();
    for (const row of rows) {
      deps.db.run(
        `INSERT INTO article_state (user_id, article_id, favorite, read_at, offline)
         VALUES (?, ?, 0, ?, 0)
         ON CONFLICT(user_id, article_id) DO UPDATE SET read_at = excluded.read_at`,
        String(user.id), String(row.id), stamp,
      );
    }
    return c.json({ count: rows.length, ids: rows.map((row) => String(row.id)) });
  });

  app.post('/articles/read-all/undo', async (c) => {
    const user = c.get('user');
    const body = await c.req.json().catch(() => ({}));
    const ids = Array.isArray(body.ids)
      ? body.ids.map((v: unknown) => cleanText(v, 40)).filter(Boolean).slice(0, 500)
      : [];
    if (!ids.length) return fail(c, 422, 'dados_invalidos');
    for (const articleId of ids) {
      deps.db.run(
        `UPDATE article_state SET read_at = NULL
         WHERE user_id = ? AND article_id = ? AND read_at IS NOT NULL`,
        String(user.id), articleId,
      );
    }
    return c.json({ count: ids.length });
  });

  app.get('/topics', (c) => {
    const user = c.get('user');
    const fromSources = deps.db.all(
      `SELECT s.topic AS topic, COUNT(a.id) AS articles FROM sources s
       LEFT JOIN articles a ON a.source_id = s.id
       WHERE s.user_id = ? AND s.topic <> '' GROUP BY s.topic ORDER BY s.topic`,
      String(user.id),
    );
    const followed = deps.db.all(
      'SELECT topic FROM followed_topics WHERE user_id = ?', String(user.id),
    ).map((row) => String(row.topic));
    return c.json({
      topics: fromSources.map((row) => ({
        topic: row.topic, articles: row.articles, followed: followed.includes(String(row.topic)),
      })),
      followed,
    });
  });

  app.put('/topics/followed', async (c) => {
    const user = c.get('user');
    const body = await c.req.json().catch(() => ({}));
    const topics = Array.isArray(body.topics)
      ? body.topics.map((t: unknown) => cleanText(t, 60)).filter(Boolean).slice(0, 40)
      : [];
    deps.db.run('DELETE FROM followed_topics WHERE user_id = ?', String(user.id));
    for (const topic of topics) {
      deps.db.run(
        'INSERT OR IGNORE INTO followed_topics (user_id, topic) VALUES (?, ?)',
        String(user.id), topic,
      );
    }
    return c.json({ followed: topics });
  });

  /** My edition of the day: lead story plus sections by topic. */
  app.get('/edition', (c) => {
    const user = c.get('user');
    const followed = deps.db.all(
      'SELECT topic FROM followed_topics WHERE user_id = ?', String(user.id),
    ).map((row) => String(row.topic));
    const rows = deps.db.all(
      `${ARTICLE_SELECT} WHERE a.user_id = ? ORDER BY a.published_at DESC LIMIT 120`,
      String(user.id),
    );
    const articles = rows.map((row) => publicArticle(row));
    const leadPool = followed.length
      ? articles.filter((a) => followed.includes(String(a.topic)))
      : articles;
    const lead = leadPool[0] ?? articles[0] ?? null;
    const sections = new Map<string, Row[]>();
    for (const article of articles) {
      if (lead && article.id === lead.id) continue;
      const topic = String(article.topic || '—');
      if (!sections.has(topic)) sections.set(topic, []);
      if (sections.get(topic)!.length < 8) sections.get(topic)!.push(article);
    }
    const unread = articles.filter((a) => !a.read).length;
    const sourceCount = deps.db.one(
      'SELECT COUNT(*) AS n FROM sources WHERE user_id = ?', String(user.id),
    );
    return c.json({
      date: new Date().toISOString().slice(0, 10),
      lead,
      sections: [...sections.entries()].map(([topic, items]) => ({ topic, articles: items })),
      unread,
      total: articles.length,
      sources: Number(sourceCount?.n ?? 0),
      followed,
    });
  });

  return app;
}
