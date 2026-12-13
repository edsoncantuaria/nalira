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
  await expect(page.getByText('Eu leio as notícias que eu escolhi'))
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

async function clickLabel(page: Page, label: string) {
  await page.evaluate((text) => {
    const node = [...document.querySelectorAll('flt-semantics')]
      .find((el) => (el.getAttribute('aria-label') ?? '').includes(text));
    node?.click();
  }, label);
  await page.waitForTimeout(900);
}


async function expectLabel(page: Page, label: string) {
  await page.waitForFunction(
    (text) => [...document.querySelectorAll('flt-semantics')]
      .some((el) => (el.getAttribute('aria-label') ?? '').includes(text) || (el.textContent ?? '').includes(text)),
    label, { timeout: 30_000 },
  );
}

test('my full flow: register, add source, read, summary error, pix checkout', async ({ page }) => {
  await openApp(page);
  await page.getByText('Eu começo minha edição').click();
  await expect(page.getByText('Eu crio minha conta')).toBeVisible();
  await page.waitForTimeout(900);
  await fillField(page, 0, 'Marina Duarte');
  await fillField(page, 1, `marina-e2e-${Date.now()}@exemplo.com`);
  await fillField(page, 2, 'senha-demonstracao-1');
  await page.getByRole('button', { name: 'Criar minha conta' }).click();
  await expectLabel(page, 'Minha edição do dia');

  await page.mouse.click(42, 205); await page.waitForTimeout(1000);
  await expectLabel(page, 'Minhas fontes');
  await page.getByRole('button', { name: 'Adicionar fonte' }).first().click();
  await expect(page.getByRole('textbox', { name: /Endereço do feed/ })).toBeVisible();
  await page.waitForTimeout(500);
  await fillByLabel(page, /Endereço do feed/, `${FEED}/cidade.xml`);
  await page.getByRole('button', { name: 'Validar meu feed' }).click();
  await page.waitForTimeout(2000);
  await page.mouse.move(720, 200);
  await expectLabel(page, 'Feed conferido');
  await fillByLabel(page, /Tópico/, 'Cidade');
  await page.getByRole('button', { name: 'Salvar minha fonte' }).click();
  await page.waitForTimeout(2500);
  await page.mouse.move(720, 300);
  await page.waitForTimeout(800);

  await page.mouse.click(42, 140); await page.waitForTimeout(1000);
  await expectLabel(page, 'Feira do centro abre');
  await clickLabel(page, 'Feira do centro abre');
  await expect(page.getByRole('button', { name: 'Resumir para mim' })).toBeVisible();
  await page.getByRole('button', { name: 'Resumir para mim' }).click();
  await expectLabel(page, 'resumos ainda não estão configurados');

  await page.goBack();
  await page.waitForTimeout(800);
  await page.mouse.click(42, 400); await page.waitForTimeout(1000);
  await expectLabel(page, 'Minha conta');
  await page.getByRole('button', { name: /Meu plano e pagamentos/ }).click(); await page.waitForTimeout(1000);
  await expectLabel(page, 'Eu pago com');
  await page.getByRole('button', { name: 'Começar meu pagamento' }).click();
  await expect(page.getByRole('button', { name: 'Copiar' })).toBeVisible({ timeout: 30_000 });
});

test('seeded edition deduplicates the repeated headline', async ({ page }) => {
  const demo = await seedDemo();
  const titles = demo.articles.map((a: { title: string }) => a.title);
  expect(titles.filter((t: string) => t.startsWith('Feira do centro'))).toHaveLength(1);
  await openApp(page);
  await page.getByText('Já tenho conta').click();
  await page.waitForTimeout(500);
  await fillField(page, 0, demo.email);
  await fillField(page, 1, demo.password);
  await page.getByRole('button', { name: 'Entrar' }).click();
  await expectLabel(page, 'Cúpula fecha acordo');
});
