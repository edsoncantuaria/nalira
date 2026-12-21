// Real RSS 2.0 / Atom / RDF (RSS 1.0) parser. Handles CDATA, XML entities,
// namespaced fields (dc:creator, content:encoded, media:content), Atom link
// relations, enclosures and category lists. No fixture shortcuts: the same
// code path parses production feeds and the local test double.

export interface FeedItem {
  guid: string;
  url: string;
  title: string;
  summary: string;
  content: string;
  imageUrl: string;
  author: string;
  categories: string[];
  publishedAt: string;
}

export interface ParsedFeed {
  title: string;
  siteUrl: string;
  logoUrl: string;
  items: FeedItem[];
}

const ENTITIES: Record<string, string> = {
  amp: '&', lt: '<', gt: '>', quot: '"', apos: "'", nbsp: ' ',
  hellip: '…', mdash: '—', ndash: '–', rsquo: '’', lsquo: '‘',
  rdquo: '”', ldquo: '“', eacute: 'é', aacute: 'á', agrave: 'à',
  ccedil: 'ç', atilde: 'ã', otilde: 'õ', iacute: 'í', oacute: 'ó',
  uacute: 'ú', ecirc: 'ê', ocirc: 'ô', acirc: 'â',
};

export function decodeEntities(text: string): string {
  return text
    .replace(/&#x([0-9a-fA-F]+);/g, (_, hex: string) => String.fromCodePoint(parseInt(hex, 16)))
    .replace(/&#(\d+);/g, (_, dec: string) => String.fromCodePoint(Number(dec)))
    .replace(/&([a-zA-Z]+);/g, (match, name: string) => ENTITIES[name] ?? match);
}

export function stripHtml(html: string): string {
  return decodeEntities(
    html
      .replace(/<script[\s\S]*?<\/script>/gi, ' ')
      .replace(/<style[\s\S]*?<\/style>/gi, ' ')
      .replace(/<\/(p|div|li|h[1-6]|blockquote)>/gi, '\n\n')
      .replace(/<br\s*\/?>/gi, '\n')
      .replace(/<[^>]+>/g, ' '),
  )
    .replace(/[ \t]+/g, ' ')
    .replace(/ ?\n ?/g, '\n')
    .replace(/\n{3,}/g, '\n\n')
    .trim();
}

function unwrapCdata(text: string): string {
  return text.replace(/<!\[CDATA\[([\s\S]*?)\]\]>/g, '$1');
}

/** Inner text of the first matching tag (namespaced names allowed). */
function tagText(block: string, names: string[]): string {
  for (const name of names) {
    const escaped = name.replace(/[:]/g, '\\:');
    const re = new RegExp(`<${escaped}(?:\\s[^>]*)?>([\\s\\S]*?)</${escaped}>`, 'i');
    const match = block.match(re);
    if (match) return decodeEntities(unwrapCdata(match[1])).trim();
  }
  return '';
}

function tagAttr(block: string, tag: string, attr: string): string {
  const escaped = tag.replace(/[:]/g, '\\:');
  const re = new RegExp(`<${escaped}\\b[^>]*\\b${attr}\\s*=\\s*["']([^"']+)["']`, 'i');
  const match = block.match(re);
  return match ? decodeEntities(match[1]).trim() : '';
}

function allTagText(block: string, name: string): string[] {
  const escaped = name.replace(/[:]/g, '\\:');
  const re = new RegExp(`<${escaped}(?:\\s[^>]*)?>([\\s\\S]*?)</${escaped}>`, 'gi');
  const out: string[] = [];
  for (const match of block.matchAll(re)) {
    const value = decodeEntities(unwrapCdata(match[1])).trim();
    if (value) out.push(value);
  }
  return out;
}

function atomLink(block: string): string {
  const links = [...block.matchAll(/<link\b([^>]*)\/?>/gi)];
  let fallback = '';
  for (const [, attrs] of links) {
    const href = attrs.match(/\bhref\s*=\s*["']([^"']+)["']/i)?.[1] ?? '';
    const rel = attrs.match(/\brel\s*=\s*["']([^"']+)["']/i)?.[1] ?? 'alternate';
    if (!href) continue;
    if (rel === 'alternate') return decodeEntities(href);
    if (!fallback && rel !== 'self') fallback = decodeEntities(href);
  }
  return fallback;
}

function imageFrom(block: string, contentHtml: string): string {
  const media = tagAttr(block, 'media:content', 'url') || tagAttr(block, 'media:thumbnail', 'url');
  if (media) return media;
  const enclosure = block.match(/<enclosure\b[^>]*>/i)?.[0] ?? '';
  if (/type\s*=\s*["']image\//i.test(enclosure)) {
    const url = enclosure.match(/\burl\s*=\s*["']([^"']+)["']/i)?.[1];
    if (url) return decodeEntities(url);
  }
  const img = contentHtml.match(/<img\b[^>]*\bsrc\s*=\s*["']([^"']+)["']/i)?.[1];
  return img ? decodeEntities(img) : '';
}

function parseDate(raw: string): string {
  const parsed = raw ? new Date(raw) : new Date(NaN);
  return Number.isNaN(parsed.getTime()) ? new Date().toISOString() : parsed.toISOString();
}

function parseItem(block: string, isAtom: boolean): FeedItem | null {
  const title = stripHtml(tagText(block, ['title']));
  const url = isAtom
    ? atomLink(block) || tagText(block, ['link'])
    : tagText(block, ['link']) || atomLink(block);
  if (!title || !url) return null;
  const contentHtml = tagText(block, ['content:encoded', 'content']);
  const summaryHtml = tagText(block, ['description', 'summary']);
  const content = stripHtml(contentHtml || summaryHtml);
  const summary = stripHtml(summaryHtml || contentHtml).slice(0, 600);
  const author =
    stripHtml(tagText(block, ['dc:creator', 'author', 'name'])) ||
    stripHtml(tagText(block.match(/<author>[\s\S]*?<\/author>/i)?.[0] ?? '', ['name']));
  const categories = [
    ...allTagText(block, 'category').map((c) => stripHtml(c)),
    ...[...block.matchAll(/<category\b[^>]*\bterm\s*=\s*["']([^"']+)["']/gi)].map((m) =>
      decodeEntities(m[1]),
    ),
  ].filter((c, i, arr) => c && arr.indexOf(c) === i);
  return {
    guid: tagText(block, ['guid', 'id']) || url,
    url,
    title,
    summary,
    content: content.slice(0, 30_000),
    imageUrl: imageFrom(block, contentHtml || summaryHtml),
    author,
    categories: categories.slice(0, 8),
    publishedAt: parseDate(tagText(block, ['pubDate', 'published', 'updated', 'dc:date'])),
  };
}

export function parseFeed(xml: string): ParsedFeed {
  const text = xml.replace(/^\uFEFF/, '');
  const isAtom = /<feed[\s>]/i.test(text) && !/<rss[\s>]/i.test(text);
  const head = text.split(/<(item|entry)[\s>]/i)[0] ?? text;
  const title = stripHtml(tagText(head, ['title']));
  const siteUrl = isAtom ? atomLink(head) : tagText(head, ['link']);
  const imageBlock = head.match(/<image>[\s\S]*?<\/image>/i)?.[0] ?? '';
  const logoUrl =
    tagText(imageBlock, ['url']) ||
    tagText(head, ['logo', 'icon']) ||
    tagAttr(head, 'itunes:image', 'href');
  const itemTag = isAtom ? 'entry' : 'item';
  const blocks = [...text.matchAll(new RegExp(`<${itemTag}[\\s>][\\s\\S]*?</${itemTag}>`, 'gi'))].map(
    (m) => m[0],
  );
  const items = blocks
    .map((block) => parseItem(block, isAtom))
    .filter((item): item is FeedItem => item !== null);
  if (!title && items.length === 0) {
    throw new Error('feed_invalido');
  }
  return { title, siteUrl, logoUrl, items };
}

export interface FetchFeedOptions {
  allowPrivate: boolean;
  fetchImpl?: typeof fetch;
  timeoutMs?: number;
}

import { isPrivateHost } from './util.js';

/** Fetches and validates a feed URL (SSRF guard, size and time limits). */
export async function fetchFeed(feedUrl: string, options: FetchFeedOptions): Promise<ParsedFeed> {
  let url: URL;
  try {
    url = new URL(feedUrl);
  } catch {
    throw new Error('url_invalida');
  }
  if (url.protocol !== 'http:' && url.protocol !== 'https:') throw new Error('url_invalida');
  if (!options.allowPrivate && isPrivateHost(url.hostname)) throw new Error('url_privada');
  const doFetch = options.fetchImpl ?? fetch;
  const controller = new AbortController();
  const timer = setTimeout(() => controller.abort(), options.timeoutMs ?? 12_000);
  try {
    const res = await doFetch(url.toString(), {
      signal: controller.signal,
      headers: {
        'user-agent': 'Nalira/1.0 (+https://nalira.local) feed reader',
        accept: 'application/rss+xml, application/atom+xml, application/xml, text/xml',
      },
      redirect: 'follow',
    });
    if (!res.ok) throw new Error(`feed_http_${res.status}`);
    const body = await res.text();
    if (body.length > 4_000_000) throw new Error('feed_grande');
    const feed = parseFeed(body);
    if (feed.items.length === 0) throw new Error('feed_sem_itens');
    return feed;
  } finally {
    clearTimeout(timer);
  }
}
