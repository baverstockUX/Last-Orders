// Loads the web export in headless Chromium with a fake Bluetooth pad (a
// DualSense as Chromium reports it), checks the title asks for a press, then
// presses pad buttons only and screenshots the result. Dumps the console.
const { chromium } = require('/opt/node22/lib/node_modules/playwright');
(async () => {
  const [url, outDir, mode] = process.argv.slice(2);
  const browser = await chromium.launch({ args: ['--use-gl=angle', '--use-angle=swiftshader', '--enable-unsafe-swiftshader'] });
  const page = await browser.newPage({ viewport: { width: 1280, height: 720 } });
  const logs = [];
  page.on('console', m => logs.push(`[${m.type()}] ${m.text()}`));
  page.on('pageerror', e => logs.push(`[pageerror] ${e.message}`));
  page.on('requestfailed', r => logs.push(`[requestfailed] ${r.url()} ${r.failure() && r.failure().errorText}`));
  await page.addInitScript(() => {
    const mk = () => ({ pressed: false, touched: false, value: 0 });
    const pad = {
      id: 'DualSense Wireless Controller (STANDARD GAMEPAD Vendor: 054c Product: 0ce6)',
      index: 0, connected: true, mapping: 'standard', timestamp: 0,
      axes: [0, 0, 0, 0], buttons: Array.from({ length: 17 }, mk),
      vibrationActuator: { type: 'dual-rumble', playEffect: (t, p) => { window.__rumbles = (window.__rumbles || 0) + 1; return Promise.resolve('complete'); } },
    };
    window.__padOn = false;
    navigator.getGamepads = () => (window.__padOn ? [pad, null, null, null] : [null, null, null, null]);
    window.__setButton = (i, down) => { pad.buttons[i] = { pressed: down, touched: down, value: down ? 1 : 0 }; pad.timestamp = performance.now(); };
    window.__connectPad = () => {
      window.__padOn = true;
      const ev = new Event('gamepadconnected');
      Object.defineProperty(ev, 'gamepad', { value: pad });
      window.dispatchEvent(ev);
    };
  });
  await page.goto(url);
  let booted = false;
  for (let i = 0; i < 90; i++) {
    await page.waitForTimeout(1000);
    if (logs.some(l => l.includes('Boot: data errors='))) { booted = true; break; }
  }
  await page.waitForTimeout(6000);
  await page.screenshot({ path: `${outDir}/web_title_before_pad.png` });
  if (mode !== 'baseline') {
    const tap = async (i, ms = 250) => {
      await page.evaluate(b => window.__setButton(b, true), i);
      await page.waitForTimeout(ms);
      await page.evaluate(b => window.__setButton(b, false), i);
      await page.waitForTimeout(400);
    };
    // The first press is what makes the browser report the pad.
    await page.evaluate(() => window.__setButton(13, true));
    await page.evaluate(() => window.__connectPad());
    await page.waitForTimeout(300);
    await page.evaluate(() => window.__setButton(13, false));
    await page.waitForTimeout(2500);
    await page.screenshot({ path: `${outDir}/web_title_pad_seen.png` });
    await tap(0);  // Cross on Settings
    await page.waitForTimeout(1500);
    for (let i = 0; i < 3; i++) await tap(5);  // R1 to the Controls tab
    await page.waitForTimeout(800);
    await page.screenshot({ path: `${outDir}/web_settings_controls_pad.png` });
    // Rumble off and on again: turning it on buzzes the pad through the
    // Gamepad API's vibrationActuator (counted in window.__rumbles).
    await tap(12); await tap(12);
    await tap(0); await tap(0);
    await page.waitForTimeout(500);
    await page.screenshot({ path: `${outDir}/web_settings_rumble_toggled.png` });
    console.log('rumbles_after_toggle=' + await page.evaluate(() => window.__rumbles || 0));
    await tap(1);  // Circle closes Settings
    await page.waitForTimeout(1200);
    await page.screenshot({ path: `${outDir}/web_title_after_back.png` });
    const modal = await page.evaluate(() => JSON.stringify(window.lastOrdersModal || null));
    console.log('modal_after_back=' + modal);
    console.log('rumbles_total=' + await page.evaluate(() => window.__rumbles || 0));
  }
  console.log('booted=' + booted);
  for (const l of logs) console.log(l);
  await browser.close();
})();
