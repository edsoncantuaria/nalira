import { expect, test, type Page } from '@playwright/test';
// @ts-expect-error plain JS harness
import { API, FEED, seedDemo, startStack } from './harness.mjs';

let stack: { stop: () => Promise<void> };

test.beforeAll(async () => {
  stack = await startStack();
});

test.afterAll(async () => {
  await stack.stop();
});

async function openApp(page: Page) {
  await page.addInitScript(() => {
    localStorage.setItem('flutter.locale', JSON.stringify('pt-BR'));
  });
  await page.goto(`${API}/?semantics=1`);
  await expect(page.getByText('Notícias escolhidas, numa edição por dia.'))
    .toBeVisible({ timeout: 30_000 });
}

async function fillField(page: Page, index: number, value: string) {
  const field = page.locator('input').nth(index);
  await page.waitForTimeout(300);
  await field.fill(value);
  await page.waitForTimeout(400);
  if ((await field.evaluate((el) => (el as HTMLInputElement).value)) !== value) {
    await field.fill('');
    await field.pressSequentially(value, { delay: 8 });
    await page.waitForTimeout(400);
  }
}

async function fillByLabel(page: Page, label: RegExp, value: string) {
  const field = page.getByRole('textbox', { name: label });
  await page.waitForTimeout(900);
  await field.fill(value);
  await page.waitForTimeout(700);
  if ((await field.evaluate((el) => (el as HTMLInputElement).value)) !== value) {
    await field.fill('');
    await field.pressSequentially(value, { delay: 8 });
    await page.waitForTimeout(700);
  }
}

/** Clicks the deepest semantics node whose label contains the text. */
async function clickLabel(page: Page, label: string) {
  await page.evaluate((text) => {
    const nodes = [...document.querySelectorAll('flt-semantics')].filter((el) =>
      (el.getAttribute('aria-label') ?? '').includes(text) ||
      (el.textContent ?? '').includes(text));
    const leaf = nodes.find((el) => !el.querySelector('flt-semantics'))
      ?? nodes[nodes.length - 1];
    leaf?.click();
  }, label);
  await page.waitForTimeout(1000);
}

async function expectLabel(page: Page, label: string) {
  await page.waitForFunction(
    (text) => [...document.querySelectorAll('[aria-label]')]
      .some((el) => (el.getAttribute('aria-label') ?? '').includes(text)) ||
      [...document.querySelectorAll('flt-semantics')]
        .some((el) => (el.textContent ?? '').includes(text)),
    label, { timeout: 30_000 },
  );
}

test('full flow: register, add source, read, summary error, pix checkout', async ({ page }) => {
  await openApp(page);
  await page.getByText('Começar edição').click();
  await expect(page.getByRole('button', { name: 'Criar conta' })).toBeVisible();
  await page.waitForTimeout(900);
  await fillField(page, 0, 'Marina Duarte');
  await fillField(page, 1, `marina-e2e-${Date.now()}@exemplo.com`);
  await fillField(page, 2, 'senha-demonstracao-1');
  await page.getByRole('button', { name: 'Criar conta' }).click();
  await expectLabel(page, 'Edição do dia');

  await clickLabel(page, 'Fontes');
  await expectLabel(page, 'Adicionar fonte');
  await page.getByRole('button', { name: 'Adicionar fonte' }).first().click();
  await expect(page.getByRole('textbox', { name: /Endereço do feed/ })).toBeVisible();
  await page.waitForTimeout(500);
  await fillByLabel(page, /Endereço do feed/, `${FEED}/cidade.xml`);
  await page.getByRole('button', { name: 'Validar feed' }).click();
  await page.waitForTimeout(2000);
  await page.mouse.move(720, 200);
  await expectLabel(page, 'Feed conferido');
  await page.getByRole('textbox', { name: /Tópico/ }).click();
  await page.waitForTimeout(800);
  await page.getByText('Novo tópico').click();
  await page.waitForTimeout(800);
  await fillByLabel(page, /Novo tópico/, 'Cidade');
  await page.getByRole('button', { name: 'Salvar fonte' }).click();
  await page.waitForTimeout(2500);
  await page.mouse.move(720, 300);
  await page.waitForTimeout(800);

  await clickLabel(page, 'Edição');
  await expectLabel(page, 'Feira do centro abre');
  await clickLabel(page, 'Feira do centro abre');
  await expect(page.getByRole('button', { name: 'Resumir' })).toBeVisible();
  await page.getByRole('button', { name: 'Resumir' }).click();
  await expectLabel(page, 'resumos ainda não estão configurados');
  await clickLabel(page, 'Fechar leitura');
  await page.waitForTimeout(600);

  await clickLabel(page, 'Conta');
  await expectLabel(page, 'Plano e pagamentos');
  await page.getByRole('button', { name: /Plano e pagamentos/ }).click();
  await page.waitForTimeout(1000);
  await expectLabel(page, 'Forma de pagamento');
  await page.getByRole('button', { name: 'Começar pagamento' }).click();
  await expect(page.getByRole('button', { name: 'Copiar' })).toBeVisible({ timeout: 30_000 });
});

test('fontes: menu por linha, sugeridas recolhíveis e badge de não lidas', async ({ page }) => {
  const demo = await seedDemo();
  await openApp(page);
  await page.getByText('Já tem conta').click();
  await page.waitForTimeout(500);
  await fillField(page, 0, demo.email);
  await fillField(page, 1, demo.password);
  await page.getByRole('button', { name: 'Entrar' }).click();
  await expectLabel(page, 'Cúpula fecha acordo');
  await expectLabel(page, 'não lidas');
  await clickLabel(page, 'não lidas');
  await page.waitForTimeout(900);
  await expectLabel(page, 'Cúpula fecha acordo');
  await clickLabel(page, 'Fontes');
  await expectLabel(page, 'Mais ações');
  await page.getByRole('button', { name: 'Mais ações' }).first().click();
  await expectLabel(page, 'Coletar agora');
  await expectLabel(page, 'Editar');
  await expectLabel(page, 'Remover fonte');
  await page.keyboard.press('Escape');
  await page.waitForTimeout(600);
  await expectLabel(page, 'FONTES PARA ADICIONAR NUM TOQUE');
});

test('seeded edition deduplicates the repeated headline', async ({ page }) => {
  const demo = await seedDemo();
  const titles = demo.articles.map((a: { title: string }) => a.title);
  expect(titles.filter((t: string) => t.startsWith('Feira do centro'))).toHaveLength(1);
  await openApp(page);
  await page.getByText('Já tem conta').click();
  await page.waitForTimeout(500);
  await fillField(page, 0, demo.email);
  await fillField(page, 1, demo.password);
  await page.getByRole('button', { name: 'Entrar' }).click();
  await expectLabel(page, 'Cúpula fecha acordo');
});
