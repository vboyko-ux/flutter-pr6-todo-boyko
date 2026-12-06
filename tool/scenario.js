// Сценарій для скриншотів і журналу перебудов (debugPrint('build: …') з консолі браузера).
// Запуск: STAGE=1|2 node flutter_run_shots.js <проєкт> tool/scenario.js
const fs = require('fs'), path = require('path');
module.exports = async ({ page, shot, wait, proj }) => {
  try { await run({ page, shot, wait, proj }); } finally { fs.writeFileSync(path.join(proj, `docs/rebuilds_stage${process.env.STAGE || '2'}.log`), LOG.join('\n')); }
};
const LOG = [];
async function run({ page, shot, wait, proj }) {
  const st = process.env.STAGE || '2', log = LOG;
  page.on('console', m => { const t = m.text(); if (t.startsWith('build:')) log.push(t); });
  const mark = s => log.push('--- ' + s);
  const btn = (name) => page.getByRole('button', { name, exact: true }).first();
  const field = () => page.getByRole('textbox', { name: /Нова справа/ });
  const add = async (title) => {
    await page.mouse.click(200, 700); await wait(500); // зняти фокус, щоб клік по полю спрацював щоразу
    await field().click(); await wait(900); await page.keyboard.press('Control+A'); await page.keyboard.type(title, { delay: 35 }); await wait(700);
    await btn('Додати').click(); await wait(1600);
  };

  await wait(1500); mark('старт'); await shot(`s${st}_01_empty`);
  await btn('Додати').click(); await wait(800); await shot(`s${st}_02_validation`);
  await add('Здати ПР6 з мобільних');
  await add('Повторити лекцію 6: InheritedNotifier');
  await add('Купити зошит');
  mark('введення тексту в поле нової справи (ефемерний стан)');
  await page.mouse.click(200, 700); await wait(500);
  await field().click(); await wait(900); await page.keyboard.type('Чернетка', { delay: 40 }); await wait(800);
  mark('позначення однієї справи «виконано» (стан застосунку)');
  await page.getByRole('checkbox', { name: /Здати ПР6/ }).click(); await wait(1200);
  await shot(`s${st}_03_list`);
  mark('перемикання фільтра «Активні» (ефемерний стан екрана)');
  await btn('Активні').click(); await wait(1000); await shot(`s${st}_04_filter_active`);
  await btn('Усі').click(); await wait(800);
  mark('свайп-видалення справи');
  const row = () => page.getByRole('button', { name: /Купити зошит/ }).or(page.getByText(/Купити зошит/)).first();
  const box = await row().boundingBox({ timeout: 5000 }).catch(() => null);
  if (box) {
    await page.mouse.move(box.x + 150, box.y + box.height / 2); await page.mouse.down();
    for (let i = 1; i <= 12; i++) { await page.mouse.move(box.x + 150 - i * 30, box.y + box.height / 2); await wait(16); }
    await page.mouse.up(); await wait(1300); await shot(`s${st}_05_undo_snackbar`);
    mark('«Скасувати» у SnackBar'); await btn('Скасувати').click().catch(() => {}); await wait(1200);
  }
  mark('відкриття екрана редагування');
  await row().click(); await wait(1500);
  const title = page.getByRole('textbox', { name: /Назва/ });
  await title.click(); await wait(300); await page.keyboard.press('End'); await page.keyboard.type(' і ручки', { delay: 30 }); await wait(500);
  await shot(`s${st}_06_edit`);
  mark('«Зберегти» на екрані редагування');
  await btn('Зберегти').click(); await wait(1500);
  await shot(`s${st}_07_after_edit`);
}
