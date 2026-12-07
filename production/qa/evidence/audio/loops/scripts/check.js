// Web music check: loads the export in headless Chromium, records the music
// voices (tapped after each voice's own gain, before the bus volume) and the
// whole output level, stays on the title across its first loop seam, then
// starts a night and stays in the tavern across Tobin's first seam.
const { chromium } = require('/opt/node22/lib/node_modules/playwright');
const fs = require('fs');
(async () => {
  const [url, outDir, titleS, tavernS] = process.argv.slice(2);
  const browser = await chromium.launch({ args: ['--autoplay-policy=no-user-gesture-required', '--use-gl=angle', '--use-angle=swiftshader', '--enable-unsafe-swiftshader'] });
  const page = await browser.newPage({ viewport: { width: 1280, height: 720 } });
  const logs = [];
  page.on('console', m => logs.push(`[${m.type()}] ${m.text()}`));
  page.on('pageerror', e => logs.push(`[pageerror] ${e.message}`));
  await page.addInitScript(() => {
    const MUSIC = [155.963, 175.882, 157.465, 154.947, 184.14, 172.28, 156.162, 3.4];
    const edges = new WeakMap();
    const oc = AudioNode.prototype.connect;
    AudioNode.prototype.connect = function (dest, ...r) {
      const res = oc.call(this, dest, ...r);
      if (dest instanceof AudioNode) {
        let l = edges.get(this); if (!l) { l = []; edges.set(this, l); } l.push(dest);
        if (dest instanceof AudioDestinationNode) tapOut(this);
      }
      return res;
    };
    const R = window.__rec = { chunks: [], times: [], events: [], out: [], ctx: null, node: null, outNode: null, tapped: new WeakSet(), outTapped: new WeakSet() };
    function rec(ctx) {
      if (R.node && R.ctx === ctx) return R.node;
      R.ctx = ctx;
      const sp = ctx.createScriptProcessor(2048, 2, 1);
      sp.onaudioprocess = e => {
        const a = e.inputBuffer.getChannelData(0), b = e.inputBuffer.getChannelData(1);
        const m = new Float32Array(a.length);
        for (let i = 0; i < a.length; i++) m[i] = 0.5 * (a[i] + b[i]);
        R.chunks.push(m); R.times.push(e.playbackTime);
      };
      const z = ctx.createGain(); z.gain.value = 0;
      oc.call(sp, z); oc.call(z, ctx.destination);
      R.node = sp;
      return sp;
    }
    function tapOut(node) {
      if (node === R.node || R.outTapped.has(node)) return;
      const ctx = node.context;
      if (!R.outNode) {
        const sp = ctx.createScriptProcessor(4096, 2, 1);
        sp.onaudioprocess = e => {
          const a = e.inputBuffer.getChannelData(0), b = e.inputBuffer.getChannelData(1);
          let s = 0; for (let i = 0; i < a.length; i++) { const v = 0.5 * (a[i] + b[i]); s += v * v; }
          R.out.push([e.playbackTime, Math.sqrt(s / a.length)]);
        };
        const z = ctx.createGain(); z.gain.value = 0;
        oc.call(sp, z); oc.call(z, ctx.destination);
        R.outNode = sp;
      }
      R.outTapped.add(node);
      oc.call(node, R.outNode);
    }
    const os = AudioBufferSourceNode.prototype.start;
    AudioBufferSourceNode.prototype.start = function (when, offset, dur) {
      const res = os.call(this, when, offset, dur);
      try {
        const d = this.buffer ? this.buffer.duration : 0;
        const music = MUSIC.some(m => Math.abs(m - d) < 0.06);
        R.events.push({ t: this.context.currentTime, when: when || 0, offset: offset || 0, dur: d, music });
        if (music) {
          let frontier = [this];
          for (let depth = 0; depth < 4 && frontier.length; depth++) {
            const next = [];
            for (const n of frontier) for (const m of (edges.get(n) || [])) {
              if (m instanceof ChannelMergerNode) { if (!R.tapped.has(m)) { R.tapped.add(m); oc.call(m, rec(m.context)); } }
              else next.push(m);
            }
            frontier = next;
          }
        }
      } catch (e) { R.events.push({ err: String(e) }); }
      return res;
    };
    const ostop = AudioBufferSourceNode.prototype.stop;
    AudioBufferSourceNode.prototype.stop = function (when) {
      try { R.events.push({ t: this.context.currentTime, stop: true, dur: this.buffer ? this.buffer.duration : 0 }); } catch (e) {}
      return ostop.call(this, when);
    };
  });
  await page.goto(url);
  for (let i = 0; i < 120; i++) {
    await page.waitForTimeout(1000);
    if (logs.some(l => l.includes('Boot: data errors='))) break;
  }
  await page.waitForTimeout(4000);
  await page.screenshot({ path: `${outDir}/web_title.png` });
  const mark = async name => R(await page.evaluate(n => { const c = window.__rec.ctx; return { name: n, t: c ? c.currentTime : -1 }; }, name));
  const marks = [];
  const R = m => { marks.push(m); return m; };
  await mark('title');
  await page.waitForTimeout(Number(titleS) * 1000);
  await page.screenshot({ path: `${outDir}/web_title_after_seam.png` });
  await mark('new_night');
  await page.keyboard.press('Enter');
  await page.waitForTimeout(6000);
  await page.screenshot({ path: `${outDir}/web_tavern.png` });
  // Walk right towards Tobin for a moment, then wait.
  await page.keyboard.down('ArrowRight'); await page.waitForTimeout(1500); await page.keyboard.up('ArrowRight');
  await page.waitForTimeout(1000);
  await page.screenshot({ path: `${outDir}/web_tavern_by_tobin.png` });
  await mark('tavern');
  await page.waitForTimeout(Number(tavernS) * 1000);
  await mark('end');
  await page.screenshot({ path: `${outDir}/web_tavern_end.png` });
  const meta = await page.evaluate(() => {
    const R = window.__rec;
    return { rate: R.ctx ? R.ctx.sampleRate : 0, n: R.chunks.length, times: R.times, events: R.events, out: R.out };
  });
  meta.marks = marks;
  fs.writeFileSync(`${outDir}/meta.json`, JSON.stringify(meta));
  // Music recording as 16-bit PCM, in parts.
  const fd = fs.openSync(`${outDir}/music.s16`, 'w');
  const per = 200;
  for (let i = 0; i < meta.n; i += per) {
    const b64 = await page.evaluate(([a, b]) => {
      const R = window.__rec;
      const parts = R.chunks.slice(a, b);
      let len = 0; for (const p of parts) len += p.length;
      const out = new Int16Array(len);
      let k = 0;
      for (const p of parts) for (let j = 0; j < p.length; j++) out[k++] = Math.max(-32768, Math.min(32767, Math.round(p[j] * 32767)));
      const u8 = new Uint8Array(out.buffer);
      let s = '';
      for (let j = 0; j < u8.length; j += 0x8000) s += String.fromCharCode.apply(null, u8.subarray(j, j + 0x8000));
      return btoa(s);
    }, [i, i + per]);
    fs.writeSync(fd, Buffer.from(b64, 'base64'));
  }
  fs.closeSync(fd);
  fs.writeFileSync(`${outDir}/console.txt`, logs.join('\n'));
  console.log('done chunks=' + meta.n + ' rate=' + meta.rate + ' events=' + meta.events.length);
  await browser.close();
})();
