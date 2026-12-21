import { spawn } from 'node:child_process';
import { createServer } from 'node:http';
import { mkdtempSync, readFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';

export const API_PORT = 18797;
export const FEED_PORT = 18798;
export const API = `http://localhost:${API_PORT}`;
export const FEED = `http://127.0.0.1:${FEED_PORT}`;

const IMAGES = {
  '/img/cidade.png': readFileSync(new URL('./fixtures/cidade.png', import.meta.url)),
  '/img/mundo.png': readFileSync(new URL('./fixtures/mundo.png', import.meta.url)),
  '/img/tech.png': readFileSync(new URL('./fixtures/tech.png', import.meta.url)),
  '/img/logo.png': readFileSync(new URL('./fixtures/logo.png', import.meta.url)),
};

function rss(title, items) {
  const body = items.map(([headline, slug, hour, image, summary]) => `
    <item>
      <title>${headline}</title>
      <link>https://fonte.example.com/${slug}</link>
      <guid>https://fonte.example.com/${slug}</guid>
      <pubDate>Sat, 12 Dec 2026 ${hour}:00:00 -0300</pubDate>
      <description>${summary}</description>
      <content:encoded><![CDATA[<p>${summary}</p><p>O texto coletado traz os detalhes que eu leio aqui, salvo para offline e resumo sem sair da minha edição.</p>]]></content:encoded>
      <media:content url="${FEED}/img/${image}" medium="image"/>
    </item>`).join('');
  return `<?xml version="1.0" encoding="UTF-8"?>
<rss version="2.0" xmlns:content="http://purl.org/rss/1.0/modules/content/"
     xmlns:media="http://search.yahoo.com/mrss/">
  <channel>
    <title>${title}</title>
    <link>https://fonte.example.com</link>
    <image><url>${FEED}/img/logo.png</url></image>
    ${body}
  </channel>
</rss>`;
}

const FEEDS = {
  '/cidade.xml': () => rss('Jornal da Cidade', [
    ['Feira do centro abre no sábado com produtores da região', 'feira', '11', 'cidade.png',
      'A feira do centro abre no sábado com produtores da região, bancas de comida e a rua fechada para pedestres até o meio-dia.'],
    ['Ponte nova entra em obra e muda o trânsito da margem', 'ponte', '10', 'cidade.png',
      'A obra da ponte nova começa na segunda e muda o trânsito da margem por seis meses, com desvio sinalizado pela avenida.'],
    ['Biblioteca pública amplia horário e abre sala de leitura', 'biblioteca', '09', 'cidade.png',
      'A biblioteca pública passa a fechar às dez da noite e abre uma sala de leitura com acervo de jornais antigos da cidade.'],
  ]),
  '/mundo.xml': () => rss('Fio do Mundo', [
    ['Cúpula fecha acordo do clima após noite de negociação', 'cupula', '12', 'mundo.png',
      'Delegados fecharam o acordo do clima após uma noite de negociação, com metas novas para energia e florestas.'],
    ['Feira do centro abre no sábado com produtores da região', 'feira-repetida', '11', 'mundo.png',
      'A mesma manchete vinda de outra fonte, para a deduplicação mostrar uma vez só na minha edição.'],
    ['Trem noturno volta a ligar as capitais do continente', 'trem', '08', 'mundo.png',
      'O trem noturno volta a ligar as capitais com vagões-leito reformados e bilhete único para toda a rota.'],
  ]),
  '/tech.xml': () => rss('Circuito', [
    ['Leitores de feed voltam a crescer com a fadiga das redes', 'leitores', '11', 'tech.png',
      'Aplicativos de leitura por RSS voltam a crescer entre quem quer escolher as próprias fontes e fugir do algoritmo.'],
    ['Baterias de estado sólido chegam aos primeiros notebooks', 'baterias', '07', 'tech.png',
      'Os primeiros notebooks com bateria de estado sólido prometem o dobro de autonomia e recarga em minutos.'],
  ]),
};

async function api(path, { method = 'GET', token, body } = {}) {
  const res = await fetch(`${API}${path}`, {
    method,
    headers: {
      ...(body ? { 'content-type': 'application/json' } : {}),
      ...(token ? { authorization: `Bearer ${token}` } : {}),
    },
    body: body ? JSON.stringify(body) : undefined,
  });
  if (!res.ok) throw new Error(`${method} ${path} -> ${res.status} ${await res.text()}`);
  return res.json();
}

export async function startStack() {
  const feedServer = createServer((req, res) => {
    const url = new URL(req.url, FEED);
    if (IMAGES[url.pathname]) {
      res.writeHead(200, { 'content-type': 'image/png', 'access-control-allow-origin': '*' });
      res.end(IMAGES[url.pathname]);
      return;
    }
    const feed = FEEDS[url.pathname];
    if (!feed) {
      res.writeHead(404).end('nada');
      return;
    }
    res.writeHead(200, { 'content-type': 'application/rss+xml' });
    res.end(feed());
  });
  await new Promise((resolve) => feedServer.listen(FEED_PORT, resolve));

  const dir = mkdtempSync(join(tmpdir(), 'nalira-e2e-'));
  const webRoot = new URL('../app/build/web', import.meta.url).pathname;
  const server = spawn('npx', ['tsx', 'src/index.ts'], {
    cwd: new URL('../server', import.meta.url).pathname,
    env: {
      ...process.env,
      PORT: String(API_PORT),
      DB_PATH: join(dir, 'e2e.db'),
      ALLOW_PRIVATE_FEEDS: '1',
      PIX_KEY: 'leitor@exemplo.com',
      PIX_NAME: 'NALIRA',
      PIX_CITY: 'RIO',
      PUBLIC_BASE_URL: API,
      WEB_ROOT: webRoot,
    },
    stdio: 'pipe',
    detached: true,
  });
  process.on('exit', () => {
    try { process.kill(-server.pid, 'SIGKILL'); } catch { /* ja morreu */ }
  });
  for (let i = 0; i < 60; i += 1) {
    try {
      const res = await fetch(`${API}/api/health`);
      if (res.ok) break;
    } catch { /* sobe em instantes */ }
    await new Promise((r) => setTimeout(r, 500));
  }
  return {
    async stop() {
      try { process.kill(-server.pid, 'SIGTERM'); } catch { server.kill('SIGTERM'); }
      feedServer.close();
    },
  };
}

/** Registers a reader and fills my edition from the local feed double. */
export async function seedDemo() {
  const email = `marina-${Date.now()}@exemplo.com`;
  const password = 'senha-demonstracao-1';
  const { token } = await api('/api/auth/register', {
    method: 'POST',
    body: { name: 'Marina Duarte', email, password, locale: 'pt-BR' },
  });
  for (const [feedUrl, topic] of [
    [`${FEED}/cidade.xml`, 'Cidade'],
    [`${FEED}/mundo.xml`, 'Mundo'],
    [`${FEED}/tech.xml`, 'Tecnologia'],
  ]) {
    await api('/api/sources', { method: 'POST', token, body: { feedUrl, topic } });
  }
  await api('/api/topics/followed', {
    method: 'PUT', token, body: { topics: ['Cidade', 'Mundo'] },
  });
  const { articles } = await api('/api/articles?limit=20', { token });
  const lead = articles.find((a) => a.title.startsWith('Cúpula'));
  const favorite = articles.find((a) => a.title.startsWith('Feira'));
  if (favorite) {
    await api(`/api/articles/${favorite.id}/state`, {
      method: 'PATCH', token, body: { favorite: true, offline: true },
    });
  }
  return { email, password, token, articles, lead };
}
