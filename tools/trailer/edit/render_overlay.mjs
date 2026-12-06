// node render_overlay.mjs cues.json outdir fps duration [from] [to]
import { createRequire } from 'module';
const { chromium } = createRequire(import.meta.url)('playwright');
import fs from 'fs';
import path from 'path';
const [cuesPath, outDir, fpsS, durS, fromS, toS] = process.argv.slice(2);
const fps = +fpsS, dur = +durS, from = fromS ? +fromS : 0, to = toS ? +toS : dur;
fs.mkdirSync(outDir, { recursive: true });
const cues = JSON.parse(fs.readFileSync(cuesPath, 'utf8'));
const browser = await chromium.launch();
const page = await browser.newPage({ viewport: { width: 1920, height: 1080 }, deviceScaleFactor: 1 });
await page.goto('file://' + path.resolve('overlay.html'));
await page.evaluate(c => { window.CUES = c; }, cues);
await page.evaluate(() => document.fonts.ready);
await page.evaluate(() => new Promise(r => { const f = new FontFace('Rocker', 'url(NewRocker-Regular.ttf)'); f.load().then(x => { document.fonts.add(x); r(); }); }));
const blank = path.join(outDir, 'blank.png');
await page.evaluate(() => window.seek(-10));
await page.screenshot({ path: blank, omitBackground: true });
const n0 = Math.round(from * fps), n1 = Math.round(to * fps);
let drawn = 0;
for (let i = n0; i < n1; i++) {
  const t = i / fps;
  const any = await page.evaluate(t => window.seek(t), t);
  const p = path.join(outDir, `ov_${String(i).padStart(5, '0')}.png`);
  if (fs.existsSync(p)) fs.unlinkSync(p);
  if (any) { await page.screenshot({ path: p, omitBackground: true }); drawn++; }
  else fs.symlinkSync('blank.png', p);
}
console.log(`frames ${n1 - n0}, drawn ${drawn}`);
await browser.close();
