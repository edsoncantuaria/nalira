import { serve } from '@hono/node-server';
import { createApp } from './app.js';
import { loadConfig } from './config.js';
import type { AppDeps } from './ctx.js';
import { Db } from './db.js';
import { runDueDigests } from './digest.js';
import { createMailer } from './mail.js';
import { collectSource } from './news.js';

const config = loadConfig();
const deps: AppDeps = { config, db: new Db(config.dbPath), mailer: createMailer(config) };
const app = createApp(deps);

serve({ fetch: app.fetch, port: config.port }, (info) => {
  process.stdout.write(`nalira listening on ${info.port}\n`);
});

// Background collection of every reader source on a fixed interval.
const collectMs = Math.max(5, config.collectIntervalMinutes) * 60_000;
setInterval(() => {
  void (async () => {
    const sources = deps.db.all('SELECT * FROM sources');
    for (const source of sources) await collectSource(deps, source);
  })();
}, collectMs).unref();

// E-mail digests are checked hourly against each reader's chosen hour (UTC).
setInterval(() => {
  void runDueDigests(deps);
}, 3600_000).unref();
