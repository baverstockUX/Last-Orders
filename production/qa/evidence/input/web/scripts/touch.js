// Phone-sized touch check: the title on a touchscreen, a tap on New night,
// the tavern with touch controls (and no hint strip). Dumps the console.
const { chromium } = require('/opt/node22/lib/node_modules/playwright');
(async () => {
  const [url, outDir] = process.argv.slice(2);
  const browser = await chromium.launch({ args: ['--use-gl=angle', '--use-angle=swiftshader', '--enable-unsafe-swiftshader'] });
  const ctx = await browser.newContext({ viewport: { width: 844, height: 390 }, hasTouch: true, isMobile: true, deviceScaleFactor: 1 });
  const page = await ctx.newPage();
  const logs = [];
  page.on('console', m => logs.push(`[${m.type()}] ${m.text()}`));
  page.on('pageerror', e => logs.push(`[pageerror] ${e.message}`));
  await page.goto(url);
  for (let i = 0; i < 90; i++) {
    await page.waitForTimeout(1000);
    if (logs.some(l => l.includes('Boot: data errors='))) break;
  }
  await page.waitForTimeout(6000);
  await page.screenshot({ path: `${outDir}/touch_title.png` });
  // New night is the top button of the oak menu, bottom right.
  const box = await page.evaluate(() => { const c = document.querySelector('canvas'); const r = c.getBoundingClientRect(); return { x: r.x, y: r.y, w: r.width, h: r.height }; });
  await page.touchscreen.tap(box.x + box.w * 0.90, box.y + box.h * 0.825);
  await page.waitForTimeout(5000);
  await page.screenshot({ path: `${outDir}/touch_after_tap.png` });
  for (const l of logs) console.log(l);
  await browser.close();
})();
