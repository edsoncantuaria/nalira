import { describe, expect, it } from 'vitest';
import { buildOpml, parseOpml } from '../src/opml.js';

describe('opml', () => {
  const sample = `<?xml version="1.0" encoding="UTF-8"?>
<opml version="2.0">
 <head><title>Assinaturas</title></head>
 <body>
  <outline text="Notícias" title="Notícias">
   <outline type="rss" text="Jornal da Cidade" xmlUrl="https://cidade.example.com/rss" htmlUrl="https://cidade.example.com"/>
   <outline type="rss" text="Fio do Mundo" xmlUrl="https://mundo.example.com/feed"/>
  </outline>
  <outline type="rss" text="Circuito" xmlUrl='https://tech.example.com/atom'/>
 </body>
</opml>`;

  it('parseia pastas aninhadas e feeds soltos', () => {
    const entries = parseOpml(sample);
    expect(entries).toHaveLength(3);
    expect(entries[0].folder).toBe('Notícias');
    expect(entries[0].title).toBe('Jornal da Cidade');
    expect(entries[0].htmlUrl).toBe('https://cidade.example.com');
    expect(entries[1].folder).toBe('Notícias');
    expect(entries[2].folder).toBe('');
    expect(entries[2].xmlUrl).toBe('https://tech.example.com/atom');
  });

  it('rejeita entradas sem url de feed', () => {
    expect(parseOpml('<opml><body><outline text="vazio"/></body></opml>')).toHaveLength(0);
  });

  it('exporta agrupado por pasta e volta a parsear', () => {
    const xml = buildOpml([
      { name: 'Jornal <da> Cidade', feedUrl: 'https://cidade.example.com/rss', siteUrl: 'https://cidade.example.com', folder: 'Rotina' },
      { name: 'Circuito', feedUrl: 'https://tech.example.com/atom', siteUrl: '', folder: '' },
    ], 'Nalira sources');
    expect(xml).toContain('<opml version="2.0">');
    expect(xml).toContain('text="Jornal &lt;da&gt; Cidade"');
    expect(xml).toContain('text="Rotina"');
    const back = parseOpml(xml);
    expect(back).toHaveLength(2);
    expect(back[0].folder).toBe('Rotina');
    expect(back[1].folder).toBe('');
  });
});
