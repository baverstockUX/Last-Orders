// Act 3 web music check (a copy of check2.js's recorder): loads a debug web
// export page that routes straight into an Act 3 room (combat.html: --route=
// combat_room --act=3 --kind=fight; boss.html: --route=boss_room --act=3
// --kind=boss), records the music voices and the output level for STAY
// seconds (long enough to cross the track's first loop seam if wanted), with
// screenshots on the way. Writes meta.json, music.s16 and console.txt for
// web_seams.py.
// Usage: node check_act3.js URL OUT_DIR STAY_S
const { chromium } = require('/opt/node22/lib/node_modules/playwright');
const fs = require('fs');
(async () => {
  const [url, outDir, stayS] = process.argv.slice(2);
  const browser = await chromium.launch({ args: ['--autoplay-policy=no-user-gesture-required', '--use-gl=angle', '--use-angle=swiftshader', '--enable-unsafe-swiftshader'] });
  const page = await browser.newPage({ viewport: { width: 1280, height: 720 } });
  const logs = [];
  page.on('console', m => logs.push(`[${m.type()}] ${m.text()}`));
  page.on('pageerror', e => logs.push(`[pageerror] ${e.message}`));
  await page.addInitScript(() => {
    const MUSIC = [155.963, 175.882, 157.465, 154.947, 184.14, 172.28, 156.162, 3.4, 126.458, 125.093];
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
    const R = window.__rec = { chunks: [], frames: [], out: [], events: [], ctx: null, node: null, outNode: null, pending: [], tapped: new WeakSet(), outTapped: new WeakSet() };
    // Recorders run on the audio thread (AudioWorklet), so a busy main
    // thread cannot drop samples; each chunk carries its first frame.
    const CODE = `
      class Rec extends AudioWorkletProcessor {
        constructor() { super(); this.buf = new Float32Array(16384); this.n = 0; this.start = 0; this.frames = 0; }
        process(inputs) {
          const i = inputs[0];
          const a = i.length > 0 ? i[0] : null, b = i.length > 1 ? i[1] : a;
          for (let k = 0; k < 128; k++) {
            if (this.n === 0) this.start = currentFrame + k;
            this.buf[this.n++] = a ? 0.5 * (a[k] + b[k]) : 0;
            if (this.n === this.buf.length) { this.port.postMessage({ f: this.start, d: this.buf }); this.buf = new Float32Array(16384); this.n = 0; }
          }
          this.frames += 128;
          return true;
        }
      }
      class Rms extends AudioWorkletProcessor {
        constructor() { super(); this.s = 0; this.n = 0; this.frames = 0; }
        process(inputs) {
          const i = inputs[0];
          const a = i.length > 0 ? i[0] : null, b = i.length > 1 ? i[1] : a;
          for (let k = 0; k < 128; k++) { const v = a ? 0.5 * (a[k] + b[k]) : 0; this.s += v * v; }
          this.n += 128; this.frames += 128;
          if (this.n >= 4096) { this.port.postMessage([this.frames, Math.sqrt(this.s / this.n)]); this.s = 0; this.n = 0; }
          return true;
        }
      }
      registerProcessor('rec-tap', Rec);
      registerProcessor('rms-tap', Rms);`;
    const OrigAC = window.AudioContext;
    window.AudioContext = function (...args) {
      const ctx = new OrigAC(...args);
      R.ctx = ctx;
      const url = URL.createObjectURL(new Blob([CODE], { type: 'application/javascript' }));
      ctx.audioWorklet.addModule(url).then(() => {
        const mk = name => {
          const n = new AudioWorkletNode(ctx, name, { numberOfInputs: 1, numberOfOutputs: 1, outputChannelCount: [1], channelCount: 2, channelCountMode: 'explicit' });
          const z = ctx.createGain(); z.gain.value = 0; oc.call(n, z); oc.call(z, ctx.destination);
          return n;
        };
        R.node = mk('rec-tap');
        R.node.port.onmessage = e => { R.chunks.push(e.data.d); R.frames.push(e.data.f); };
        R.outNode = mk('rms-tap');
        R.outNode.port.onmessage = e => { R.out.push([e.data[0] / ctx.sampleRate, e.data[1]]); };
        for (const [m, which] of R.pending) oc.call(m, which === 'out' ? R.outNode : R.node);
        R.pending = [];
      });
      return ctx;
    };
    window.AudioContext.prototype = OrigAC.prototype;
    function tapTo(node, which) {
      const dest = which === 'out' ? R.outNode : R.node;
      if (dest) oc.call(node, dest); else R.pending.push([node, which]);
    }
    function tapOut(node) {
      if (node === R.node || node === R.outNode || R.outTapped.has(node)) return;
      if (node instanceof GainNode && node.gain.value === 0) return;
      R.outTapped.add(node);
      tapTo(node, 'out');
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
              if (m instanceof ChannelMergerNode) { if (!R.tapped.has(m)) { R.tapped.add(m); tapTo(m, 'rec'); } }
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
  const marks = [];
  const mark = async name => { const m = await page.evaluate(n => { const c = window.__rec.ctx; return { name: n, t: c ? c.currentTime : -1 }; }, name); marks.push(m); return m; };
  await page.waitForTimeout(8000);
  await page.screenshot({ path: `${outDir}/web_room_start.png` });
  await mark('room');
  const stay = Number(stayS) * 1000;
  const shots = [0.25, 0.5, 0.75].map(f => Math.round(f * stay));
  let waited = 0;
  for (const [i, s] of shots.entries()) {
    await page.waitForTimeout(s - waited); waited = s;
    await page.screenshot({ path: `${outDir}/web_room_${i + 1}.png` });
  }
  await page.waitForTimeout(stay - waited);
  await mark('end');
  await page.screenshot({ path: `${outDir}/web_room_end.png` });
  const meta = await page.evaluate(() => {
    const R = window.__rec;
    return { rate: R.ctx ? R.ctx.sampleRate : 0, n: R.chunks.length, frames: R.frames, events: R.events, out: R.out };
  });
  meta.marks = marks;
  fs.writeFileSync(`${outDir}/meta.json`, JSON.stringify(meta));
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
