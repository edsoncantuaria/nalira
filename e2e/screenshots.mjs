import { chromium } from '@playwright/test';
import { mkdirSync } from 'node:fs';
import { API, seedDemo, startStack } from './harness.mjs';

const outDir = new URL('../capturas', import.meta.url).pathname;
mkdirSync(outDir, { recursive: true });

const stack = await startStack();
const demo = await seedDemo();
const browser = await chromium.launch({ channel: 'chrome', headless: true });

async function shot(name, width, height, actions) {
  const page = await browser.newPage({ viewport: { width, height } });
  await page.addInitScript(() => {
    localStorage.setItem('flutter.locale', JSON.stringify('pt-BR'));
  });
  page.on('response', (r) => {
    if (r.url().includes('/api/') && r.status() >= 400) {
      process.stdout.write(`API ${r.status()} ${r.url()}\n`);
    }
  });
  await page.goto(`${API}/?semantics=1`);
  await page.getByText('Notícias escolhidas, numa edição por dia.').waitFor({ timeout: 30_000 });
  await page.waitForTimeout(700);
  if (actions) await actions(page);
  await page.waitForTimeout(700);
  await page.screenshot({ path: `${outDir}/${name}-${width}.png` });
  await page.close();
  process.stdout.write(`capturas/${name}-${width}.png\n`);
}

async function login(page) {
  await page.getByText('Já tem conta').click();
  await page.getByText('Abrir edição').waitFor({ timeout: 30_000 });
  const fields = page.locator('input');
  await page.waitForTimeout(900);
  await fields.nth(0).fill(demo.email);
  await page.waitForTimeout(400);
  await fields.nth(1).fill(demo.password);
  await page.waitForTimeout(500);
  await page.getByRole('button', { name: 'Entrar' }).click();
  await page.waitForFunction(
    () => [...document.querySelectorAll('flt-semantics')]
      .some((el) => (el.getAttribute('aria-label') ?? '').includes('Cúpula')),
    null, { timeout: 45_000 },
  );
  await page.waitForTimeout(900);
}

async function clickText(page, text) {
  await page.evaluate((label) => {
    const nodes = [...document.querySelectorAll('flt-semantics')].filter((el) =>
      (el.getAttribute('aria-label') ?? '').includes(label)
      || (el.textContent ?? '').includes(label));
    const leaf = nodes.find((el) => !el.querySelector('flt-semantics'))
      ?? nodes[nodes.length - 1];
    leaf?.click();
  }, text);
  await page.waitForTimeout(1100);
}

await shot('landing', 1440, 900);
await shot('landing', 390, 844);
await shot('edicao', 1440, 900, login);
await shot('edicao', 390, 844, login);
await shot('leitura', 390, 844, async (page) => {
  await login(page);
  await clickText(page, 'Cúpula fecha acordo');
});
await shot('fontes', 1440, 900, async (page) => {
  await login(page);
  await clickText(page, 'Fontes');
  await page.waitForTimeout(1200);
});
await shot('salvos', 390, 844, async (page) => {
  await login(page);
  await clickText(page, 'Salvos');
  await page.waitForTimeout(1200);
});
await shot('conta', 1440, 900, async (page) => {
  await login(page);
  await clickText(page, 'Conta');
  await page.waitForTimeout(1200);
});

await browser.close();
await stack.stop();
