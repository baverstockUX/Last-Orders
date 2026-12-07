"""Reads a web music check run (check.js: meta.json and music.s16, the music
voices recorded in headless Chromium after each voice's own gain) and
measures every splice the game made: gaps (runs of digital silence), the
level either side, how far into the twin the new voice started, how often
it was realigned, and the slip (how far the heard song moved, from the
recorded audio matched against the file it was playing). check2.js is the
recorder used for the shipped evidence (AudioWorklet taps that keep frame
indices); check.js was the first, ScriptProcessor, version; check_act3.js
records an Act 3 room. output_rms gives the output level between each mark
and the next.

Usage (from the repo root; needs numpy, matplotlib and ffmpeg):
  python3 -I production/qa/evidence/audio/loops/scripts/web_seams.py RUN_DIR OUT_DIR
"""
import json
import os
import subprocess
import sys

import numpy as np

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), *[".."] * 6))
MUSIC = os.path.join(ROOT, "assets", "audio", "music")
FILES = ["title", "tavern_lute", "tavern_lute_2", "cellar", "elites", "drowned_cellar", "last_stand",
         "battling_the_shadow", "dark_lords_tavern", "tavern_lute_1to2", "tavern_lute_2to1"]
SILENT = 2.0 / 32767.0
GAP_MIN_S = 0.0005


def decode(path: str, rate: int) -> np.ndarray:
    raw = subprocess.run(["ffmpeg", "-v", "error", "-i", path, "-ac", "1", "-ar", str(rate), "-f", "f32le", "-"],
                         check=True, capture_output=True).stdout
    return np.frombuffer(raw, np.float32)


def lengths(rate: int) -> dict:
    out = {}
    for n in FILES:
        p = os.path.join(MUSIC, n + ".ogg")
        if os.path.exists(p):
            out[n] = len(decode(p, rate)) / rate
    return out


def loop_offsets() -> dict:
    """loop_offset of each music file, from its .import."""
    out = {}
    for n in FILES:
        p = os.path.join(MUSIC, n + ".ogg.import")
        if os.path.exists(p):
            for line in open(p, encoding="utf-8"):
                if line.startswith("loop_offset="):
                    out[n] = float(line.split("=", 1)[1])
    return out


def exit_points() -> dict:
    """(from file, transition file) -> at_s, from the shipped data."""
    cues = json.load(open(os.path.join(ROOT, "data", "audio.json"), encoding="utf-8"))["cues"]
    file_of = {c["id"]: os.path.splitext(os.path.basename(c["stream"]))[0] for c in cues if "stream" in c}
    ml = json.load(open(os.path.join(ROOT, "data", "balance", "audio.json"), encoding="utf-8"))["audio"]["music_loop"]
    out = {}
    for frm, to in ml.get("exits", {}).items():
        for _nxt, ex in to.items():
            out[(file_of.get(frm, ""), file_of.get(ex["via"], ""))] = float(ex["at_s"])
    return out


def name_for(dur: float, lens: dict) -> str:
    best = min(lens, key=lambda n: abs(lens[n] - dur))
    return best if abs(lens[best] - dur) < 0.06 else ""


def gaps(x: np.ndarray, rate: int) -> list:
    quiet = np.abs(x) < SILENT
    runs, start = [], None
    for i, q in enumerate(quiet):
        if q and start is None:
            start = i
        elif not q and start is not None:
            if i - start >= GAP_MIN_S * rate:
                runs.append((start, i - start))
            start = None
    return runs


def match(seg: np.ndarray, ref: np.ndarray, guess: int, span: int) -> tuple:
    """Index in ref where seg fits best near guess, and the normalised score."""
    lo, hi = max(0, guess - span), min(len(ref) - len(seg), guess + span)
    if hi < lo:
        return lo, -1.0
    best, at = -2.0, lo
    n = len(seg)
    segn = (seg - seg.mean()) / (seg.std() + 1e-12)
    from numpy.fft import irfft, rfft
    win = ref[lo:hi + n]
    size = 1 << int(np.ceil(np.log2(len(win) + n)))
    c = irfft(rfft(win, size) * np.conj(rfft(segn, size)), size)[:hi - lo + 1]
    cs = np.concatenate([[0.0], np.cumsum(win ** 2)])
    cm = np.concatenate([[0.0], np.cumsum(win)])
    k = np.arange(hi - lo + 1)
    s2 = cs[k + n] - cs[k]
    s1 = cm[k + n] - cm[k]
    sd = np.sqrt(np.maximum(s2 / n - (s1 / n) ** 2, 1e-18))
    score = c / (n * sd)
    i = int(np.argmax(score))
    return lo + i, float(score[i])


def main(run: str, out: str) -> None:
    meta = json.load(open(os.path.join(run, "meta.json"), encoding="utf-8"))
    rate = int(meta["rate"])
    x = np.fromfile(os.path.join(run, "music.s16"), np.int16).astype(np.float32) / 32767.0
    if "frames" in meta:
        # AudioWorklet recorder: every chunk carries its first frame.
        frames = np.asarray(meta["frames"], np.int64)
        steps = np.diff(frames)
        chunk = int(np.median(steps)) if len(steps) else 0
        t0 = float(frames[0]) / rate
        # A chunk is 16384 frames; the first one may start mid-block.
        lost = int(np.sum(steps[1:] != chunk))
    else:
        # ScriptProcessor recorder (first runs): its timestamps arrive in
        # batches, so the time axis is the sample count from the median start.
        chunk = 2048
        times = np.asarray(meta["times"])
        ideal = np.arange(len(times)) * chunk / rate
        t0 = float(np.median(times - ideal))
        lost = int(np.sum(np.abs(times - ideal - t0) > 0.25))
    lens = lengths(rate)
    offs = loop_offsets()
    exits = exit_points()
    refs = {}
    starts = [e for e in meta["events"] if e.get("music") and not e.get("stop")]
    for e in starts:
        e["file"] = name_for(e["dur"], lens)
    if starts and "frames" in meta:
        # The recorder counts frames from its own first block, not from the
        # context's start: find where the first song is heard 10 s into the
        # recording and line the recording up with the context's clock. The
        # first song is the fresh start that matches best (a debug route
        # starts the act 1 cue at the scene change and replaces it in the
        # same frame, so the first start is not always the one heard).
        r = 10.0
        seg = x[int(r * rate):int((r + 0.5) * rate)]
        best = None
        for e0 in [e for e in starts if e["offset"] == 0.0 and e["file"]]:
            ref0 = decode(os.path.join(MUSIC, e0["file"] + ".ogg"), rate)
            p0, s0 = match(seg, ref0, len(ref0) // 2, len(ref0))
            if best is None or s0 > best[0]:
                best = (s0, e0["t"] + (p0 / rate - e0["offset"]) - r, e0["file"])
        t0 = best[1]
    # Group the starts: a splice is a start with an offset while another
    # music voice plays; a start of the same file within 0.8 s of the last
    # is that splice's realignment (the new voice moved while still silent).
    groups = []
    for i, e in enumerate(starts):
        # The two transitions are the same length: the one that leaves the
        # song playing now is the one that started.
        same = [n for n in lens if abs(lens[n] - e["dur"]) < 0.06]
        if len(same) > 1 and groups:
            last = groups[-1]["new"]
            if last["file"] in same and e["t"] - last["t"] < 0.8:
                e["file"] = last["file"]
            else:
                e["file"] = next((n for n in same if (last["file"], n) in exits), e["file"])
        if i > 0 and e["offset"] > 0.0 and groups and groups[-1]["new"]["file"] == e["file"] and e["t"] - groups[-1]["new"]["t"] < 0.8 \
                and groups[-1]["old"] is not None:
            groups[-1]["new"] = e
            groups[-1]["realigns"] += 1
            continue
        old = groups[-1]["new"] if groups else None
        groups.append({"old": old if (i > 0 and e["offset"] > 0.0) else None, "new": e, "realigns": 0})
    rows = []
    for g_ in groups:
        if g_["old"] is None:
            continue
        old, e = g_["old"]["file"], g_["new"]
        for n in (old, e["file"]):
            if n not in refs:
                refs[n] = decode(os.path.join(MUSIC, n + ".ogg"), rate)
        ts = e["t"]
        k = int(round((ts - t0) * rate))
        if k - rate < 0 or k + int(1.5 * rate) > len(x):
            continue
        # Where the old voice should be when the new one starts: its splice
        # point plus as far into the twin as the new voice starts.
        old_at = exits.get((old, e["file"]), lens[old] - 1.0)
        to = 0.0 if (old, e["file"]) in exits else offs.get(e["file"], 1.0) - 1.0
        into = e["offset"] - to
        pre = x[k - int(0.6 * rate):k - int(0.1 * rate)]
        post = x[k + int(0.3 * rate):k + int(0.8 * rate)]
        a, sa = match(pre, refs[old], int((old_at + into - 0.6) * rate), int(0.3 * rate))
        b, sb = match(post, refs[e["file"]], int((to + into + 0.3) * rate), int(0.3 * rate))
        # Heard position = recorded time + c, in the new voice's file (the
        # twin makes old_at + u in the old file the same audio as to + u in
        # the new one); slip is the change in c across the splice.
        c_pre = a / rate - old_at + to - (ts - 0.6)
        c_post = b / rate - (ts + 0.3)
        win = x[k - int(1.0 * rate):k + int(1.5 * rate)]
        g = gaps(win, rate)
        r_pre = 20 * np.log10(np.sqrt(np.mean(x[k - int(0.3 * rate):k] ** 2)) + 1e-9)
        r_post = 20 * np.log10(np.sqrt(np.mean(x[k + int(0.3 * rate):k + int(0.6 * rate)] ** 2)) + 1e-9)
        rows.append({"at_s": round(ts, 3), "from": old, "to": e["file"], "start_offset_s": round(e["offset"], 4),
                     "into_twin_s": round(into, 4), "realigns": g_["realigns"],
                     "slip_ms": round((c_post - c_pre) * 1000.0, 2), "match_before": round(sa, 3),
                     "match_after": round(sb, 3), "gaps": [(round(s / rate - 1.0, 4), round(n / rate * 1000, 2)) for s, n in g],
                     "level_before_db": round(float(r_pre), 1), "level_after_db": round(float(r_post), 1)})
        plot(out, len(rows), x, k, rate, old, e["file"], rows[-1])
    # Whole-run gap scan while music plays (after the first start, before the end mark).
    m0 = int((starts[0]["t"] - t0 + 3.0) * rate) if starts else 0
    all_gaps = gaps(x[m0:], rate)
    out_rms = meta["out"]
    marks = [(m["name"], m["t"]) for m in meta["marks"]]

    def level(a: float, b: float) -> float:
        v = [r for t, r in out_rms if a <= t < b]
        return round(float(np.mean(v)), 4) if v else 0.0
    summary = {"rate": rate, "recorded_s": round(len(x) / rate, 1), "lost_chunks": lost, "recording_starts_at_s": round(t0, 4),
               "music_starts": [{"t": round(e["t"], 3), "file": e["file"], "offset": round(e["offset"], 4)} for e in starts],
               "splices": rows, "gaps_while_music_plays": [(round((m0 + s) / rate + t0, 3), round(n / rate * 1000, 2)) for s, n in all_gaps][:50],
               "output_rms": {marks[i][0]: level(marks[i][1], marks[i + 1][1]) for i in range(len(marks) - 1)}}
    os.makedirs(out, exist_ok=True)
    with open(os.path.join(out, "web_seams.json"), "w", encoding="utf-8") as f:
        json.dump(summary, f, indent=1)
    print(json.dumps(summary, indent=1))


def plot(out: str, n: int, x: np.ndarray, k: int, rate: int, old: str, new: str, row: dict) -> None:
    import matplotlib
    matplotlib.use("Agg")
    import matplotlib.pyplot as plt
    a, b = k - int(0.4 * rate), k + int(0.6 * rate)
    seg = x[a:b]
    t = (np.arange(len(seg)) + a - k) / rate * 1000.0
    w = int(0.001 * rate)
    m = len(seg) // w
    env = np.abs(seg[:m * w]).reshape(m, w).max(1)
    fig, ax = plt.subplots(2, 1, figsize=(12, 4.6))
    ax[0].plot(t[::2], seg[::2], lw=0.3, color="#444")
    ax[0].axvline(0, color="#b03030", lw=0.6, ls="--")
    ax[0].set_title("web build, recorded music voices: %s -> %s, second voice started at 0 ms; slip %.2f ms, gaps: %s"
                    % (old, new, row["slip_ms"], row["gaps"] or "none"), fontsize=8)
    ax[0].set_ylabel("wave")
    ax[1].plot((np.arange(m) + 0.5) * 1.0 + (a - k) / rate * 1000.0, 20 * np.log10(env + 1e-6), lw=0.6, color="#b03030")
    ax[1].axvline(0, color="#b03030", lw=0.6, ls="--")
    ax[1].set_ylim(-90, 0)
    ax[1].set_ylabel("1 ms peak, dB")
    ax[1].set_xlabel("ms from the second voice's start (it runs silent, then a short linear crossfade)")
    fig.tight_layout()
    fig.savefig(os.path.join(out, "web_seam_%d_%s.png" % (n, old)), dpi=80)
    plt.close(fig)


if __name__ == "__main__":
    main(sys.argv[1], sys.argv[2])
