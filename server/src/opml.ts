// OPML import/export for the reader's sources. Nested folders come in as
// outline groups; every feed entry is validated by the normal source flow.
import { escapeHtml } from './util.js';

export interface OpmlEntry {
  title: string;
  xmlUrl: string;
  htmlUrl: string;
  folder: string;
}

function attrs(raw: string): Record<string, string> {
  const out: Record<string, string> = {};
  for (const match of raw.matchAll(/([a-zA-Z:]+)\s*=\s*"([^"]*)"/g)) {
    out[match[1].toLowerCase()] = match[2];
  }
  for (const match of raw.matchAll(/([a-zA-Z:]+)\s*=\s*'([^']*)'/g)) {
    if (!(match[1].toLowerCase() in out)) out[match[1].toLowerCase()] = match[2];
  }
  return out;
}

/** Parses an OPML document into feed entries, tracking folder outlines. */
export function parseOpml(xml: string): OpmlEntry[] {
  const entries: OpmlEntry[] = [];
  const folders: string[] = [];
  for (const match of xml.matchAll(/<outline\b([^>]*?)(\/?)>|<\/outline>/gi)) {
    const [full, rawAttrs, selfClose] = match;
    if (full.startsWith('</')) {
      folders.pop();
      continue;
    }
    const a = attrs(rawAttrs ?? '');
    const text = (a.text ?? a.title ?? '').trim();
    if (a.xmlurl) {
      entries.push({
        title: text,
        xmlUrl: a.xmlurl.trim(),
        htmlUrl: (a.htmlurl ?? '').trim(),
        folder: folders.length ? folders[folders.length - 1] : '',
      });
      if (!selfClose) folders.push('');
    } else if (!selfClose) {
      folders.push(text);
    }
  }
  return entries.filter((entry) => /^https?:\/\//i.test(entry.xmlUrl));
}

export interface OpmlSource {
  name: string;
  feedUrl: string;
  siteUrl: string;
  folder: string;
}

/** Builds an OPML 2.0 document from the reader's sources. */
export function buildOpml(sources: OpmlSource[], ownerTitle: string): string {
  const grouped = new Map<string, OpmlSource[]>();
  for (const source of sources) {
    const key = source.folder || '';
    if (!grouped.has(key)) grouped.set(key, []);
    grouped.get(key)!.push(source);
  }
  const outline = (source: OpmlSource): string =>
    `    <outline type="rss" text="${escapeHtml(source.name)}" title="${escapeHtml(source.name)}"` +
    ` xmlUrl="${escapeHtml(source.feedUrl)}" htmlUrl="${escapeHtml(source.siteUrl)}"/>`;
  const groups: string[] = [];
  for (const [folder, items] of grouped) {
    if (folder) {
      groups.push(
        `   <outline text="${escapeHtml(folder)}" title="${escapeHtml(folder)}">\n` +
          `${items.map(outline).join('\n')}\n   </outline>`,
      );
    } else {
      groups.push(items.map(outline).join('\n'));
    }
  }
  const date = new Date().toUTCString();
  return `<?xml version="1.0" encoding="UTF-8"?>
<opml version="2.0">
 <head>
  <title>${escapeHtml(ownerTitle)}</title>
  <dateCreated>${date}</dateCreated>
  <docs>http://opml.org/spec2.opml</docs>
 </head>
 <body>
${groups.join('\n')}
 </body>
</opml>
`;
}
