import { describe, expect, it } from 'vitest';
import { parseFeed, stripHtml } from '../src/feed.js';
import { canonicalUrl, normalizeTitle } from '../src/util.js';

const RSS = `<?xml version="1.0" encoding="UTF-8"?>
<rss version="2.0" xmlns:dc="http://purl.org/dc/elements/1.1/"
     xmlns:content="http://purl.org/rss/1.0/modules/content/"
     xmlns:media="http://search.yahoo.com/mrss/">
  <channel>
    <title>Jornal da Cidade</title>
    <link>https://jornal.example.com</link>
    <image><url>https://jornal.example.com/logo.png</url></image>
    <item>
      <title><![CDATA[Feira &amp; festa no centro]]></title>
      <link>https://jornal.example.com/feira?utm_source=rss</link>
      <guid>feira-1</guid>
      <pubDate>Sat, 12 Dec 2026 10:00:00 -0300</pubDate>
      <dc:creator>Ana Repórter</dc:creator>
      <category>Cidade</category>
      <description>&lt;p&gt;A feira abre &amp;eacute; cedo.&lt;/p&gt;</description>
      <content:encoded><![CDATA[<p>A feira abre cedo.</p><p>Produtores da região ocupam a praça.</p>]]></content:encoded>
      <media:content url="https://jornal.example.com/feira.jpg" medium="image"/>
    </item>
    <item>
      <title>Sem link não entra</title>
      <description>orfã</description>
    </item>
  </channel>
</rss>`;

const ATOM = `<?xml version="1.0" encoding="utf-8"?>
<feed xmlns="http://www.w3.org/2005/Atom">
  <title>World Wire</title>
  <link rel="self" href="https://wire.example.com/feed.atom"/>
  <link rel="alternate" href="https://wire.example.com"/>
  <logo>https://wire.example.com/logo.svg</logo>
  <entry>
    <title>Summit reaches a deal</title>
    <link rel="alternate" href="https://wire.example.com/summit"/>
    <id>urn:summit-1</id>
    <published>2026-12-12T12:00:00Z</published>
    <author><name>Jo Wire</name></author>
    <category term="World"/>
    <summary>Delegates agreed.</summary>
    <content type="html">&lt;p&gt;Delegates agreed after a long night.&lt;/p&gt;</content>
  </entry>
</feed>`;

describe('feed parser', () => {
  it('parses RSS 2.0 with CDATA, namespaces and media', () => {
    const feed = parseFeed(RSS);
    expect(feed.title).toBe('Jornal da Cidade');
    expect(feed.siteUrl).toBe('https://jornal.example.com');
    expect(feed.logoUrl).toBe('https://jornal.example.com/logo.png');
    expect(feed.items).toHaveLength(1);
    const item = feed.items[0];
    expect(item.title).toBe('Feira & festa no centro');
    expect(item.author).toBe('Ana Repórter');
    expect(item.categories).toEqual(['Cidade']);
    expect(item.imageUrl).toBe('https://jornal.example.com/feira.jpg');
    expect(item.content).toContain('Produtores da região');
    expect(item.publishedAt).toBe('2026-12-12T13:00:00.000Z');
  });

  it('parses Atom with link relations and category terms', () => {
    const feed = parseFeed(ATOM);
    expect(feed.title).toBe('World Wire');
    expect(feed.siteUrl).toBe('https://wire.example.com');
    expect(feed.items[0].url).toBe('https://wire.example.com/summit');
    expect(feed.items[0].author).toBe('Jo Wire');
    expect(feed.items[0].categories).toEqual(['World']);
    expect(feed.items[0].content).toContain('long night');
  });

  it('rejects non-feed documents', () => {
    expect(() => parseFeed('<html><body>oi</body></html>')).toThrow('feed_invalido');
  });

  it('strips html and decodes entities', () => {
    expect(stripHtml('<p>Caf&eacute; &amp; pão</p><p>Segunda linha</p>'))
      .toBe('Café & pão\n\nSegunda linha');
  });

  it('canonicalizes urls and titles for deduplication', () => {
    expect(canonicalUrl('HTTPS://Exemplo.com/a/?utm_source=x&b=1#topo'))
      .toBe('https://exemplo.com/a?b=1');
    expect(normalizeTitle('Feira & Festa no Centro!')).toBe('feira festa no centro');
  });
});
