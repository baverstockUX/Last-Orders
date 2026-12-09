// Loads a debug web export built with "--input-probe" in GODOT_CONFIG.args,
// fakes an Xbox pad the way one browser reports it, presses every button and
// pulls every axis one at a time, and prints what the engine delivered
// (the PROBE lines from src/debug/input_probe.gd) under each press.
// Usage: node xbox_probe.js <url> <profile> [screenshot dir]
// Profiles are the ways real browsers report an Xbox pad (see
// production/qa/evidence/input/xbox-mapping.md).
const { chromium } = require('/opt/node22/lib/node_modules/playwright');

const PROFILES = {
  // Chrome and Edge on Windows (XInput), any Xbox pad.
  chrome_win: { id: 'Xbox 360 Controller (XInput STANDARD GAMEPAD)', mapping: 'standard', buttons: 17, axes: 4 },
  // Chrome on macOS, Xbox Series pad over Bluetooth.
  chrome_mac_bt: { id: 'Xbox Wireless Controller (STANDARD GAMEPAD Vendor: 045e Product: 0b13)', mapping: 'standard', buttons: 17, axes: 4 },
  // Safari on macOS (Apple Game Controller framework).
  safari_mac: { id: 'Xbox Wireless Controller Extended Gamepad', mapping: 'standard', buttons: 17, axes: 4 },
  // Firefox on Windows (XInput).
  firefox_win: { id: 'xinput', mapping: 'standard', buttons: 17, axes: 4 },
  // Firefox on macOS, Bluetooth Series pad that Firefox does not remap.
  firefox_mac_bt_raw: { id: '45e-b13-Xbox Wireless Controller', mapping: '', buttons: 16, axes: 6, ua: 'Macintosh' },
  // Firefox on Linux, wired Series pad through xpad, not remapped.
  firefox_linux_raw: { id: '045e-0b12-Microsoft Xbox Series S|X Controller', mapping: '', buttons: 11, axes: 8, ua: 'Linux' },
};

(async () => {
  const [url, profileName, shotDir] = process.argv.slice(2);
  const prof = PROFILES[profileName];
  if (!prof) { console.log('unknown profile; one of ' + Object.keys(PROFILES).join(', ')); process.exit(2); }
  const browser = await chromium.launch({ args: ['--use-gl=angle', '--use-angle=swiftshader', '--enable-unsafe-swiftshader'] });
  const ua = prof.ua === 'Linux' ? 'Mozilla/5.0 (X11; Linux x86_64; rv:133.0) Gecko/20100101 Firefox/133.0'
    : prof.ua === 'Macintosh' ? 'Mozilla/5.0 (Macintosh; Intel Mac OS X 14.6; rv:133.0) Gecko/20100101 Firefox/133.0' : undefined;
  const page = await browser.newPage({ viewport: { width: 1280, height: 720 }, userAgent: ua });
  const logs = [];
  page.on('console', m => logs.push(m.text()));
  await page.addInitScript(p => {
    const mk = () => ({ pressed: false, touched: false, value: 0 });
    const pad = {
      id: p.id, index: 0, connected: true, mapping: p.mapping, timestamp: 0,
      axes: Array.from({ length: p.axes }, () => 0), buttons: Array.from({ length: p.buttons }, mk),
    };
    window.__padOn = false;
    navigator.getGamepads = () => (window.__padOn ? [pad, null, null, null] : [null, null, null, null]);
    window.__setButton = (i, v) => { pad.buttons[i] = { pressed: v > 0.5, touched: v > 0, value: v }; pad.timestamp = performance.now(); };
    window.__setAxis = (i, v) => { pad.axes[i] = v; pad.timestamp = performance.now(); };
    window.__connectPad = () => {
      window.__padOn = true;
      const ev = new Event('gamepadconnected');
      Object.defineProperty(ev, 'gamepad', { value: pad });
      window.dispatchEvent(ev);
    };
  }, prof);
  await page.goto(url);
  for (let i = 0; i < 120 && !logs.some(l => l.includes('PROBE ready')); i++) await page.waitForTimeout(1000);
  await page.waitForTimeout(3000);
  // Raw Linux xpad pads rest their triggers at -1.
  const restAxis = (i) => (profileName === 'firefox_linux_raw' && (i === 2 || i === 5)) ? -1 : 0;
  for (let i = 0; i < prof.axes; i++) await page.evaluate(([a, v]) => window.__setAxis(a, v), [i, restAxis(i)]);
  await page.evaluate(() => window.__connectPad());
  await page.waitForTimeout(1500);
  if (shotDir) await page.screenshot({ path: `${shotDir}/xbox_${profileName}_connected.png` });
  const mark = () => logs.length;
  const since = (n) => logs.slice(n).filter(l => l.startsWith('PROBE') && !l.includes('pressed=false') && !/value=(-?0\.00)/.test(l));
  console.log(logs.filter(l => l.startsWith('PROBE pad')).join('\n'));
  for (let b = 0; b < prof.buttons; b++) {
    const n = mark();
    await page.evaluate(x => window.__setButton(x, 1), b);
    await page.waitForTimeout(250);
    await page.evaluate(x => window.__setButton(x, 0), b);
    await page.waitForTimeout(250);
    console.log(`button ${b}: ` + (since(n).join(' | ') || 'NOTHING'));
  }
  for (let a = 0; a < prof.axes; a++) {
    for (const v of [1, -1]) {
      const n = mark();
      await page.evaluate(([x, y]) => window.__setAxis(x, y), [a, v]);
      await page.waitForTimeout(250);
      await page.evaluate(([x, y]) => window.__setAxis(x, y), [a, restAxis(a)]);
      await page.waitForTimeout(250);
      console.log(`axis ${a} ${v > 0 ? '+' : '-'}: ` + (since(n).join(' | ') || 'NOTHING'));
    }
  }
  const errs = logs.filter(l => /error/i.test(l) && !l.startsWith('PROBE'));
  if (errs.length) console.log('console errors:\n' + errs.slice(0, 10).join('\n'));
  await browser.close();
})();
