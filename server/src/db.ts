import { mkdirSync } from 'node:fs';
import { dirname } from 'node:path';
import { DatabaseSync } from 'node:sqlite';

export type Row = Record<string, unknown>;

export class Db {
  readonly raw: DatabaseSync;

  constructor(path: string) {
    if (path !== ':memory:') mkdirSync(dirname(path), { recursive: true });
    this.raw = new DatabaseSync(path);
    this.raw.exec('PRAGMA journal_mode = WAL; PRAGMA foreign_keys = ON;');
    this.migrate();
  }

  private migrate(): void {
    this.raw.exec(`
      CREATE TABLE IF NOT EXISTS users (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        email TEXT NOT NULL UNIQUE,
        password_hash TEXT NOT NULL,
        avatar TEXT NOT NULL DEFAULT '',
        locale TEXT NOT NULL DEFAULT 'en',
        plan TEXT NOT NULL DEFAULT 'free',
        plan_until TEXT,
        digest_enabled INTEGER NOT NULL DEFAULT 0,
        digest_hour INTEGER NOT NULL DEFAULT 7,
        last_digest_on TEXT,
        created_at TEXT NOT NULL
      );
      CREATE TABLE IF NOT EXISTS sessions (
        token_hash TEXT PRIMARY KEY,
        user_id TEXT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
        expires_at TEXT NOT NULL
      );
      CREATE TABLE IF NOT EXISTS password_resets (
        token_hash TEXT PRIMARY KEY,
        user_id TEXT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
        expires_at TEXT NOT NULL,
        used_at TEXT
      );
      CREATE TABLE IF NOT EXISTS sources (
        id TEXT PRIMARY KEY,
        user_id TEXT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
        name TEXT NOT NULL,
        site_url TEXT NOT NULL DEFAULT '',
        feed_url TEXT NOT NULL,
        logo TEXT NOT NULL DEFAULT '',
        topic TEXT NOT NULL DEFAULT '',
        last_fetch_at TEXT,
        last_error TEXT NOT NULL DEFAULT '',
        article_count INTEGER NOT NULL DEFAULT 0,
        created_at TEXT NOT NULL,
        UNIQUE(user_id, feed_url)
      );
      CREATE TABLE IF NOT EXISTS articles (
        id TEXT PRIMARY KEY,
        user_id TEXT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
        source_id TEXT NOT NULL REFERENCES sources(id) ON DELETE CASCADE,
        guid TEXT NOT NULL DEFAULT '',
        url TEXT NOT NULL,
        canonical_url TEXT NOT NULL,
        hash TEXT NOT NULL,
        title_hash TEXT NOT NULL,
        title TEXT NOT NULL,
        summary TEXT NOT NULL DEFAULT '',
        content TEXT NOT NULL DEFAULT '',
        image_url TEXT NOT NULL DEFAULT '',
        author TEXT NOT NULL DEFAULT '',
        categories TEXT NOT NULL DEFAULT '[]',
        published_at TEXT NOT NULL,
        collected_at TEXT NOT NULL,
        UNIQUE(user_id, hash)
      );
      CREATE INDEX IF NOT EXISTS idx_articles_user_pub ON articles(user_id, published_at DESC);
      CREATE INDEX IF NOT EXISTS idx_articles_title_hash ON articles(user_id, title_hash);
      CREATE TABLE IF NOT EXISTS article_state (
        user_id TEXT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
        article_id TEXT NOT NULL REFERENCES articles(id) ON DELETE CASCADE,
        favorite INTEGER NOT NULL DEFAULT 0,
        read_at TEXT,
        offline INTEGER NOT NULL DEFAULT 0,
        PRIMARY KEY(user_id, article_id)
      );
      CREATE TABLE IF NOT EXISTS followed_topics (
        user_id TEXT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
        topic TEXT NOT NULL,
        PRIMARY KEY(user_id, topic)
      );
      CREATE TABLE IF NOT EXISTS folders (
        id TEXT PRIMARY KEY,
        user_id TEXT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
        name TEXT NOT NULL,
        position INTEGER NOT NULL DEFAULT 0,
        created_at TEXT NOT NULL,
        UNIQUE(user_id, name)
      );
      CREATE TABLE IF NOT EXISTS summaries (
        article_id TEXT PRIMARY KEY REFERENCES articles(id) ON DELETE CASCADE,
        model TEXT NOT NULL,
        text TEXT NOT NULL,
        created_at TEXT NOT NULL
      );
      CREATE TABLE IF NOT EXISTS payments (
        id TEXT PRIMARY KEY,
        user_id TEXT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
        provider TEXT NOT NULL,
        plan TEXT NOT NULL,
        amount_cents INTEGER NOT NULL,
        paid_cents INTEGER NOT NULL DEFAULT 0,
        installments INTEGER NOT NULL DEFAULT 1,
        status TEXT NOT NULL DEFAULT 'pending',
        external_id TEXT NOT NULL DEFAULT '',
        checkout_url TEXT NOT NULL DEFAULT '',
        pix_payload TEXT NOT NULL DEFAULT '',
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      );
      CREATE TABLE IF NOT EXISTS webhook_events (
        id TEXT PRIMARY KEY,
        provider TEXT NOT NULL,
        received_at TEXT NOT NULL
      );
    `);
    // Older databases gain the folder column without losing their sources.
    const columns = this.all('PRAGMA table_info(sources)').map((row) => String(row.name));
    if (!columns.includes('folder_id')) {
      this.raw.exec('ALTER TABLE sources ADD COLUMN folder_id TEXT REFERENCES folders(id) ON DELETE SET NULL');
    }
  }

  one(sql: string, ...params: (string | number | null)[]): Row | undefined {
    return this.raw.prepare(sql).get(...params) as Row | undefined;
  }

  all(sql: string, ...params: (string | number | null)[]): Row[] {
    return this.raw.prepare(sql).all(...params) as Row[];
  }

  run(sql: string, ...params: (string | number | null)[]): void {
    this.raw.prepare(sql).run(...params);
  }
}
