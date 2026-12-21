import { Hono } from 'hono';
import { fail, rateLimit, requireUser, type AppDeps, type Env } from './ctx.js';
import { nowIso } from './util.js';

/**
 * Summary of one collected article via OpenRouter. The model only receives
 * the text Nalira collected from the feed, and the response always carries
 * the original source link. Without OPENROUTER_API_KEY the endpoint fails
 * with a clear, named error instead of inventing a summary.
 */
export function summaryRoutes(deps: AppDeps): Hono<Env> {
  const app = new Hono<Env>();
  app.use('*', requireUser(deps));

  app.post('/articles/:id/summary', async (c) => {
    const user = c.get('user');
    const article = deps.db.one(
      `SELECT a.*, s.name AS source_name FROM articles a
       JOIN sources s ON s.id = a.source_id
       WHERE a.id = ? AND a.user_id = ?`,
      c.req.param('id'), String(user.id),
    );
    if (!article) return fail(c, 404, 'materia_nao_encontrada');
    const cached = deps.db.one(
      'SELECT * FROM summaries WHERE article_id = ?', String(article.id),
    );
    if (cached) {
      return c.json({
        summary: cached.text, model: cached.model, cached: true,
        sourceUrl: article.url, sourceName: article.source_name,
      });
    }
    if (!deps.config.openRouterKey) return fail(c, 503, 'resumo_nao_configurado');
    if (!rateLimit(`summary:${String(user.id)}`, 60, 3600_000)) {
      return fail(c, 429, 'muitas_tentativas');
    }
    const collected = [String(article.summary), String(article.content)]
      .filter(Boolean)
      .join('\n\n')
      .slice(0, 12_000);
    if (collected.length < 80) return fail(c, 422, 'texto_curto_para_resumo');
    const doFetch = deps.fetchImpl ?? fetch;
    let res: Response;
    try {
      res = await doFetch(`${deps.config.openRouterBaseUrl}/chat/completions`, {
        method: 'POST',
        headers: {
          'content-type': 'application/json',
          authorization: `Bearer ${deps.config.openRouterKey}`,
          'x-title': 'Nalira',
        },
        body: JSON.stringify({
          model: deps.config.openRouterModel,
          messages: [
            {
              role: 'system',
              content:
                'I summarize only the article text I receive. I never add facts ' +
                'that are not in the text. I answer in the language of the article, ' +
                'in at most 5 short bullet points, plain text.',
            },
            {
              role: 'user',
              content: `Title: ${String(article.title)}\nSource: ${String(article.source_name)}\n\n${collected}`,
            },
          ],
          temperature: 0.2,
        }),
      });
    } catch {
      return fail(c, 502, 'resumo_falhou');
    }
    if (!res.ok) return fail(c, 502, 'resumo_falhou');
    const data = (await res.json().catch(() => null)) as {
      choices?: { message?: { content?: string } }[];
      model?: string;
    } | null;
    const text = data?.choices?.[0]?.message?.content?.trim() ?? '';
    if (!text) return fail(c, 502, 'resumo_falhou');
    const model = data?.model ?? deps.config.openRouterModel;
    deps.db.run(
      'INSERT OR REPLACE INTO summaries (article_id, model, text, created_at) VALUES (?, ?, ?, ?)',
      String(article.id), model, text, nowIso(),
    );
    return c.json({
      summary: text, model, cached: false,
      sourceUrl: article.url, sourceName: article.source_name,
    });
  });

  return app;
}
