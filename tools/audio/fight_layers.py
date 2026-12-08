"""Builds the fight layers: a percussion loop per act track that the game
fades in while enemies are alive (src/audio/fight_layer_state.gd).

The music is full mixes without stems, so the layer is made here. For each
act track (the built .ogg, so the loop join and the twin are already in it):

  1. Grid. The eighth-note grid is tracked on the 2.5 ms onset envelope with
     the loop tool's beat tracker (tools/audio/music_loops.py), nine times
     (three tempo guesses, three tightnesses). The songs drift in tempo, so
     the grid is a list of times, never a fixed bpm. Where the nine runs
     disagree by more than AGREE_S for RUN_BAD or more eighths in a row the
     grid is not trusted and the layer is SILENT there. Each trusted segment
     is smoothed (Savitzky-Golay) to take out the tracker's 2.5 ms steps.
  2. Beats. Which eighths are the beats comes from the quarter-note tracker
     per segment (the run at the pinned tempo, confirmed by one of two runs
     started 3 % off), checked against the track's low band (bass and kick
     land on beats). A segment where they disagree keeps only its
     eighth-note parts (shaker, ticks); its beat-level drums are silent.
  3. Sounds. Synthesised here with numpy (no samples, no services): Act 1 dry
     barrel and wood, Act 2 a roomy taiko, clap and drips, Act 3 shaker and
     rimshots. Patterns repeat every one or two bars and are written so that
     a wrong bar count still sounds in time. The Act 3 song plays straight
     eighths (measured), so its swing feel is in the accents (3+3+2), not in
     the timing.
  4. Loop. The layer has the track's exact sample length and loop_offset.
     Its last blend+twin seconds repeat the events of the same span before
     loop_offset, so its end twin equals its start twin like the track's, and
     the game's splice (web) and the engine's loop (desktop) are seamless.
  5. Checks. Each sound is placed so that its peak on the onset envelope
     falls on the grid time (the same detector that tracked the song, so the
     detector's own delay cancels). After encoding, the layer is decoded and
     measured: sample length against the track, every hit against the grid,
     the grid against the track's own onsets, and the lag of the layer's
     envelope against the track's in 10 s windows over the whole loop.
     A track that fails SHIP ships no layer: its file is removed again and
     balance.audio.fight_layer.tracks gives its cue an empty layer.

Usage (from the repo root; needs ffmpeg with libvorbis, numpy, scipy; plots
need matplotlib):
  python3 -I tools/audio/fight_layers.py            build all, write evidence
  python3 -I tools/audio/fight_layers.py cellar     build some
  python3 -I tools/audio/fight_layers.py --check    measure the built files only
                                                    (a track with no layer file is skipped,
                                                    and then the evidence is left as it is)

Writes assets/audio/music/<name>_fight.ogg and its .import (loop and
loop_offset copied from the track; run the Godot import after), and
production/qa/evidence/polish-b/p7-tavern/music/{measurements.md,
measurements.json, <name>.png}. It does not edit the data files: the cue and
balance.audio.fight_layer entries are kept by hand from the verdicts here.
"""
import json
import os
import re
import subprocess
import sys

import numpy as np
from scipy import signal

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import music_loops as ml  # noqa: E402

SR = ml.SR
FPS = SR / ml.FINE_HOP
ROOT = ml.ROOT
DST = ml.DST
EVIDENCE = os.path.join(ROOT, "production", "qa", "evidence", "polish-b", "p7-tavern", "music")
SUFFIX = "_fight"
TARGET_LUFS = -26.0   # the tracks are at -16: the layer sits 10 dB under
PEAK = 0.9
BITRATE = "96k"
AGREE_S = 0.012       # tracker runs further apart than this disagree
RUN_BAD = 3           # this many disagreeing eighths in a row end a segment
MIN_SEGMENT = 16      # eighths; shorter trusted segments stay silent
SMOOTH = 9            # eighths in the smoothing window
PARITY_SHARE = 0.9    # share of a segment's beats that must agree on the beat phase

# What a track must reach to ship its layer.
SHIP = {
    "coverage_min": 0.6,          # share of the loop with a trusted grid
    "hit_vs_grid_p95_ms": 3.0,    # decoded layer hits against the grid
    "grid_vs_track_median_ms": 4.0,   # |median| of grid against the track's onsets
    "grid_vs_track_iqr_ms": 16.0,
    "window_lag_max_ms": 8.0,     # layer envelope against track envelope, per 10 s
    "window_lag_share": 0.95,     # share of windows inside window_lag_max_ms
}

# name -> act flavour. Steps are eighths; a cycle is 8 steps (two bars of 2/4,
# one of 4/4). "beat": needs the beat phase; without it the part is silent.
LAYERS = {
    "cellar": {"cue": "music_act1", "kit": "cellar", "pattern": [
        (0, "barrel", 1.0, True), (4, "barrel", 0.9, True), (2, "barrel", 0.5, True), (6, "barrel", 0.5, True),
        (2, "knock", 0.8, True), (6, "knock", 0.9, True),
        (1, "tick", 0.45, False), (3, "tick", 0.6, False), (5, "tick", 0.45, False), (7, "tick", 0.6, False),
        (7, "tom", 0.6, True)]},
    "drowned_cellar": {"cue": "music_act2", "kit": "cistern", "pattern": [
        (0, "taiko", 1.0, True), (3, "taiko", 0.5, True),
        (4, "clap", 0.8, True),
        (2, "drip", 0.5, False), (6, "drip", 0.6, False), (7, "drip", 0.35, False)]},
    "battling_the_shadow": {"cue": "music_act3", "kit": "hall", "pattern": [
        (0, "shaker", 0.6, False), (1, "shaker", 0.9, False), (2, "shaker", 0.55, False), (3, "shaker", 1.0, False),
        (4, "shaker", 0.6, False), (5, "shaker", 0.9, False), (6, "shaker", 0.7, False), (7, "shaker", 0.9, False),
        (3, "rim", 0.9, True), (6, "rim", 1.0, True),
        (0, "thump", 1.0, True), (4, "thump", 0.7, True)]},
}


# ------------------------------------------------------------------- sounds

def _env(n: int, attack_s: float, decay_s: float) -> np.ndarray:
    t = np.arange(n) / SR
    a = np.clip(t / max(attack_s, 1e-5), 0.0, 1.0)
    return a * np.exp(-np.maximum(0.0, t - attack_s) / decay_s)


def _sweep(n: int, f0: float, f1: float, tau: float) -> np.ndarray:
    t = np.arange(n) / SR
    f = f1 + (f0 - f1) * np.exp(-t / tau)
    return np.sin(2 * np.pi * np.cumsum(f) / SR)


def _noise(n: int, rng: np.random.Generator, lo: float, hi: float) -> np.ndarray:
    x = rng.standard_normal(n)
    if lo <= 0:
        sos = signal.butter(2, hi, "lowpass", fs=SR, output="sos")
    elif hi >= SR / 2 - 1:
        sos = signal.butter(2, lo, "highpass", fs=SR, output="sos")
    else:
        sos = signal.butter(2, [lo, hi], "bandpass", fs=SR, output="sos")
    return signal.sosfilt(sos, x)


def _tail(x: np.ndarray) -> np.ndarray:
    k = min(len(x), int(0.01 * SR))
    x = x.copy()
    x[-k:] *= np.linspace(1.0, 0.0, k)
    return x / (np.abs(x).max() + 1e-9)


def _room(x: np.ndarray, rng: np.random.Generator, rt60: float, wet: float, length_s: float) -> np.ndarray:
    """A synthetic room: the dry sound plus itself through decaying noise
    (20 ms pre-delay, dark), cut at length_s."""
    n = int(length_s * SR)
    t = np.arange(n) / SR
    ir = _noise(n, rng, 150.0, 3500.0) * np.exp(-6.9 * t / rt60)
    ir = np.concatenate([np.zeros(int(0.02 * SR)), ir])
    w = signal.fftconvolve(x, ir)[:n]
    w = w / (np.abs(w).max() + 1e-9)
    out = np.zeros(n)
    out[:len(x)] += x[:n]
    return _tail(out + wet * w)


def kit(name: str) -> dict:
    """The sounds of a kit: name -> (mono samples, level). Deterministic."""
    rng = np.random.default_rng(20261207)
    s = {}
    if name == "cellar":
        n = int(0.32 * SR)
        s["barrel"] = (_tail(_sweep(n, 120, 62, 0.03) * _env(n, 0.002, 0.11) + 0.35 * np.sin(2 * np.pi * 151 * np.arange(n) / SR)
                             * _env(n, 0.001, 0.05) + 0.25 * _noise(n, rng, 0, 900) * _env(n, 0.0005, 0.012)), 1.0)
        n = int(0.12 * SR)
        t = np.arange(n) / SR
        s["knock"] = (_tail((np.sin(2 * np.pi * 830 * t) + 0.6 * np.sin(2 * np.pi * 1270 * t)) * _env(n, 0.0005, 0.022)
                            + 0.3 * _noise(n, rng, 1000, 3200) * _env(n, 0.0003, 0.006)), 0.45)
        n = int(0.06 * SR)
        s["tick"] = (_tail(_noise(n, rng, 2200, 6000) * _env(n, 0.0005, 0.009)), 0.22)
        n = int(0.4 * SR)
        s["tom"] = (_tail(_sweep(n, 150, 96, 0.05) * _env(n, 0.002, 0.14) + 0.15 * _noise(n, rng, 0, 600) * _env(n, 0.0005, 0.01)), 0.7)
    elif name == "cistern":
        n = int(0.7 * SR)
        dry = _sweep(n, 84, 47, 0.06) * _env(n, 0.003, 0.26) + 0.3 * _noise(n, rng, 0, 320) * _env(n, 0.001, 0.03)
        s["taiko"] = (_room(dry, rng, 0.9, 0.35, 1.3), 1.0)
        n = int(0.08 * SR)
        dry = _noise(n, rng, 700, 2600) * _env(n, 0.001, 0.016)
        s["clap"] = (_room(dry, rng, 1.0, 0.8, 1.2), 0.5)
        n = int(0.05 * SR)
        dry = _sweep(n, 1500, 2500, 0.01) * _env(n, 0.001, 0.012)
        s["drip"] = (_room(dry, rng, 0.8, 0.9, 1.0), 0.22)
    elif name == "hall":
        n = int(0.09 * SR)
        s["shaker"] = (_tail(_noise(n, rng, 5200, 11000) * _env(n, 0.006, 0.022)), 0.3)
        n = int(0.11 * SR)
        t = np.arange(n) / SR
        s["rim"] = (_tail((np.sin(2 * np.pi * 1720 * t) + 0.7 * np.sin(2 * np.pi * 470 * t)) * _env(n, 0.0004, 0.02)
                          + 0.5 * _noise(n, rng, 1800, 7000) * _env(n, 0.0003, 0.005)), 0.5)
        n = int(0.2 * SR)
        s["thump"] = (_tail(_sweep(n, 110, 58, 0.02) * _env(n, 0.002, 0.07)), 0.85)
    return s


# ----------------------------------------------------------------- analysis

def fine_env(mono: np.ndarray) -> np.ndarray:
    return ml._onset(ml._stft_mag(mono.astype(np.float32), ml.FINE_NFFT, ml.FINE_HOP), ml.FINE_NFFT, ml.FINE_HOP)


def low_env(mono: np.ndarray) -> np.ndarray:
    """Onset envelope of the band under 200 Hz (bass and kick)."""
    sos = signal.butter(4, 200.0, "lowpass", fs=SR, output="sos")
    return fine_env(signal.sosfilt(sos, mono))


def peak_near(env: np.ndarray, t: float, half_s: float) -> tuple:
    """(time, height) of the envelope's highest point within half_s of t,
    with a parabola through its neighbours for the time."""
    i0 = max(1, int(round((t - half_s) * FPS)))
    i1 = min(len(env) - 1, int(round((t + half_s) * FPS)) + 1)
    if i1 <= i0:
        return t, 0.0
    i = i0 + int(np.argmax(env[i0:i1]))
    a, b, c = env[i - 1], env[i], env[min(i + 1, len(env) - 1)]
    d = a - 2 * b + c
    frac = 0.5 * (a - c) / d if abs(d) > 1e-9 else 0.0
    return (i + float(np.clip(frac, -0.5, 0.5))) / FPS, float(b)


def sound_delay(samples: np.ndarray) -> float:
    """Where the onset envelope peaks for a sound that starts at 0.5 s,
    measured from its first sample (the detector's delay for this sound)."""
    x = np.zeros(SR + len(samples))
    start = SR // 2
    x[start:start + len(samples)] = samples
    x += 1e-4 * np.random.default_rng(1).standard_normal(len(x))
    t, _ = peak_near(fine_env(x), start / SR, 0.06)
    return t - start / SR


def analyse(name: str) -> dict:
    """The trusted eighth-note grid of a track and which eighths are beats."""
    spec = ml.TRACKS[name]
    x = ml.decode(os.path.join(DST, name + ".ogg"))
    mono = x.mean(1)
    env = fine_env(mono)
    pulse = float(spec.get("pulse", spec["bpm"]))
    runs = {}
    for tight in (50.0, 100.0, 200.0):
        for g in (0.97, 1.0, 1.03):
            runs[(tight, g)] = ml.track_beats(env, 2 * pulse * g, tight, hop=ml.FINE_HOP)
    ref = runs[(100.0, 1.0)]
    worst = np.zeros(len(ref))
    for b in runs.values():
        worst = np.maximum(worst, np.abs(ref[:, None] - b[None, :]).min(1))
    bad = worst > AGREE_S
    # Segments of trusted grid: cut at runs of RUN_BAD or more bad eighths.
    cut = np.zeros(len(ref), bool)
    i = 0
    while i < len(ref):
        if bad[i]:
            j = i
            while j < len(ref) and bad[j]:
                j += 1
            if j - i >= RUN_BAD:
                cut[max(0, i - 1):min(len(ref), j + 1)] = True
            i = j
        else:
            i += 1
    quarters = [ml.track_beats(env, pulse * g, 100.0, hop=ml.FINE_HOP) for g in (1.0, 0.97, 1.03)]
    lenv = low_env(mono)
    segments = []
    i = 0
    while i < len(ref):
        if cut[i]:
            i += 1
            continue
        j = i
        while j < len(ref) and not cut[j]:
            j += 1
        if j - i >= MIN_SEGMENT:
            raw = ref[i:j]
            times = signal.savgol_filter(raw, SMOOTH, 2) if len(raw) >= SMOOTH else raw
            segments.append(_segment(times, quarters, lenv))
        i = j
    n = len(x)
    covered = sum(float(s["times"][-1] - s["times"][0]) for s in segments)
    ibi = np.concatenate([np.diff(s["times"]) for s in segments]) if segments else np.array([60 / (2 * pulse)])
    return {"name": name, "samples": n, "env": env, "segments": segments, "pulse_bpm": pulse,
            "coverage": covered / (n / SR), "all_agree": float((~bad).mean()),
            "eighth_s_median": float(np.median(ibi)), "eighth_s_min": float(ibi.min()), "eighth_s_max": float(ibi.max()),
            "beat_segments": sum(1 for s in segments if s["parity"] >= 0)}


def _segment(times: np.ndarray, quarters: list, lenv: np.ndarray) -> dict:
    """One trusted segment: its eighth times and the index parity of its
    beats (-1 when the beat phase is not trusted)."""
    votes = []
    for q in quarters:
        q = q[(q >= times[0] - 0.02) & (q <= times[-1] + 0.02)]
        if len(q) < 4:
            votes.append((-1, 0.0))
            continue
        idx = np.abs(q[:, None] - times[None, :]).argmin(1)
        near = np.abs(q - times[idx]) < 0.03
        par = idx[near] % 2
        if len(par) < 4:
            votes.append((-1, 0.0))
            continue
        p = int(np.bincount(par, minlength=2).argmax())
        votes.append((p, float((par == p).mean())))
    parity = votes[0][0]
    # The first run decides; one of the two others (tempo guesses 3 % off)
    # must confirm it.
    ok = parity >= 0 and votes[0][1] >= PARITY_SHARE \
        and sum(1 for v in votes[1:] if v[0] == parity and v[1] >= PARITY_SHARE) >= 1
    # The low band agrees: more bass onsets on the beats than between them.
    low = [float(np.mean([peak_near(lenv, t, 0.03)[1] for t in times[p::2]])) for p in (0, 1)]
    if ok and low[parity] < low[1 - parity]:
        ok = False
    return {"times": times, "parity": parity if ok else -1, "low_on": low[parity] if parity >= 0 else 0.0,
            "low_off": low[1 - parity] if parity >= 0 else 0.0}


# ------------------------------------------------------------------- events

def events(name: str, an: dict) -> list:
    """(grid time, sound, velocity) for the whole file: the pattern on every
    trusted segment, then the end of the file replaced by a copy of the span
    before loop_offset (see the module notes, 4)."""
    spec = LAYERS[name]
    rng = np.random.default_rng(7)
    out = []
    step = 0          # position in the 8-step cycle, carried across gaps
    last_t = None
    for seg in an["segments"]:
        times = seg["times"]
        period = float(np.median(np.diff(times)))
        if last_t is not None:
            step = (step + int(round((times[0] - last_t) / period))) % 8
        first = 0
        if seg["parity"] >= 0:
            # Start the count on a beat: steps 0, 2, 4, 6 are beats.
            first = seg["parity"]
            if step % 2 == 1:
                step = (step + 1) % 8
        for k in range(first, len(times)):
            st = (step + (k - first)) % 8
            for (ps, snd, vel, needs_beat) in spec["pattern"]:
                if ps != st or (needs_beat and seg["parity"] < 0):
                    continue
                out.append((float(times[k]), snd, vel * float(rng.uniform(0.88, 1.0))))
        step = (step + (len(times) - first)) % 8
        last_t = float(times[-1]) + period
    off, span = loop_facts(name)
    length = an["samples"] / SR
    body = [e for e in out if e[0] < length - span]
    head = [(t + (length - off), s, v) for (t, s, v) in out if off - span <= t < off]
    return sorted(body + head)


def loop_facts(name: str) -> tuple:
    """(loop_offset, blend + twin) of a track, seconds in its file."""
    with open(os.path.join(DST, name + ".ogg.import"), encoding="utf-8") as f:
        text = f.read()
    off = float(re.search(r"(?m)^loop_offset=(.*)$", text).group(1))
    return off, float(ml.TRACKS[name]["X"]) + ml.twin_s()


def render(name: str, an: dict, evs: list) -> np.ndarray:
    """The layer (mono, the track's length): each sound placed so its onset
    envelope peak sits on its grid time."""
    sounds = kit(LAYERS[name]["kit"])
    delay = {k: sound_delay(v[0]) for k, v in sounds.items()}
    off, span = loop_facts(name)
    longest = max(len(v[0]) for v in sounds.values()) / SR
    assert longest <= float(ml.TRACKS[name]["X"]), "a sound rings longer than the blend: the twin would not match"
    n = an["samples"]
    out = np.zeros(n)
    for (t, snd, vel) in evs:
        smp, level = sounds[snd]
        i = int(round((t - delay[snd]) * SR))
        if i < 0:
            continue
        k = min(len(smp), n - i)
        if k > 0:
            out[i:i + k] += smp[:k] * level * vel
    return out


# ---------------------------------------------------------------- measuring

def measure(name: str, an: dict, evs: list, layer: np.ndarray) -> dict:
    """Sync of a decoded layer against its track (see the module notes, 5)."""
    env_t = an["env"]
    env_l = fine_env(layer)
    half = 0.25 * an["eighth_s_median"]
    hit = np.array([peak_near(env_l, t, 0.012)[0] - t for (t, _s, _v) in evs]) * 1000
    grid = []
    for (t, _s, _v) in evs:
        pt, h = peak_near(env_t, t, half)
        if h > 1.0:   # a real onset in the track (the envelope is in standard deviations)
            grid.append(pt - t)
    grid = np.array(grid) * 1000
    lags, wins = [], []
    w, hop = int(10 * FPS), int(5 * FPS)
    m = min(len(env_t), len(env_l))
    maxlag = int(0.06 * FPS)
    for i0 in range(0, m - w, hop):
        a, b = env_l[i0:i0 + w], env_t[i0:i0 + w]
        if a.max() <= 0 or (a > 0.5).sum() < 8:
            continue   # the layer is silent here
        a = a - a.mean()
        b = b - b.mean()
        cc = np.array([float((a[max(0, -k):w - max(0, k)] * b[max(0, k):w - max(0, -k)]).sum()) for k in range(-maxlag, maxlag + 1)])
        j = int(np.argmax(cc))
        frac = 0.0
        if 0 < j < len(cc) - 1:
            d = cc[j - 1] - 2 * cc[j] + cc[j + 1]
            frac = 0.5 * (cc[j - 1] - cc[j + 1]) / d if abs(d) > 1e-9 else 0.0
        # Positive: the track's onsets come after the layer's (layer early).
        lags.append((j - maxlag + frac) / FPS * 1000)
        wins.append(i0 / FPS)
    lags = np.array(lags)
    off, span = loop_facts(name)
    # The twin: the layer's last second against the second before loop_offset.
    d = int(ml.twin_s() * SR)
    o = int(round(off * SR))
    twin_err = float(np.abs(layer[len(layer) - d:] - layer[o - d:o]).max()) if o >= d else float("nan")
    return {
        "events": len(evs),
        "hit_vs_grid_ms": {"median": _r(np.median(hit)), "p95_abs": _r(np.percentile(np.abs(hit), 95)), "max_abs": _r(np.abs(hit).max())},
        "grid_vs_track_ms": {"n": int(len(grid)), "median": _r(np.median(grid)), "iqr": _r(np.subtract(*np.percentile(grid, [75, 25]))),
                             "p95_abs": _r(np.percentile(np.abs(grid), 95))},
        "window_lag_ms": {"n": int(len(lags)), "median": _r(np.median(lags)), "max_abs": _r(np.abs(lags).max()),
                          "share_inside": _r(float((np.abs(lags) <= SHIP["window_lag_max_ms"]).mean())),
                          "by_window": [[_r(t), _r(v)] for t, v in zip(wins, lags)]},
        "twin_max_abs_diff": _r(twin_err, 5),
    }


def _r(v: float, nd: int = 2) -> float:
    return round(float(v), nd)


def verdict(an: dict, m: dict, same_length: bool) -> tuple:
    why = []
    if not same_length:
        why.append("sample length differs from the track")
    if an["coverage"] < SHIP["coverage_min"]:
        why.append("trusted grid covers only %.0f %% of the loop" % (100 * an["coverage"]))
    if m["hit_vs_grid_ms"]["p95_abs"] > SHIP["hit_vs_grid_p95_ms"]:
        why.append("layer hits are off the grid")
    if abs(m["grid_vs_track_ms"]["median"]) > SHIP["grid_vs_track_median_ms"] or m["grid_vs_track_ms"]["iqr"] > SHIP["grid_vs_track_iqr_ms"]:
        why.append("the grid does not sit on the track's onsets")
    if m["window_lag_ms"]["share_inside"] < SHIP["window_lag_share"]:
        why.append("windowed lag outside %.0f ms" % SHIP["window_lag_max_ms"])
    return (len(why) == 0), why


# ----------------------------------------------------------------- building

def decode_mono(path: str) -> np.ndarray:
    raw = subprocess.run(["ffmpeg", "-v", "error", "-i", path, "-vn", "-ac", "1", "-ar", str(SR), "-f", "f32le", "-"],
                         check=True, capture_output=True).stdout
    return np.frombuffer(raw, dtype=np.float32).astype(np.float64)


def encode_mono(x: np.ndarray, dst: str) -> None:
    subprocess.run(["ffmpeg", "-v", "error", "-y", "-f", "f32le", "-ar", str(SR), "-ac", "1", "-i", "-",
                    "-c:a", "libvorbis", "-b:a", BITRATE, "-map_metadata", "-1", dst],
                   input=x.astype(np.float32).tobytes(), check=True)


def write_import(name: str) -> None:
    """The layer's .import: the track's, with the layer's file name (so loop
    and loop_offset are the same). An existing one keeps its uid."""
    off, _span = loop_facts(name)
    file = name + SUFFIX + ".ogg"
    if not os.path.exists(os.path.join(DST, file + ".import")):
        with open(os.path.join(DST, file + ".import"), "w", encoding="utf-8") as f:
            f.write(ml.IMPORT_TEMPLATE.format(file=file, loop="true", offset="0"))
    ml.set_import_loop(file, True, off)


def build(name: str, check_only: bool = False) -> dict:
    an = analyse(name)
    evs = events(name, an)
    dst = os.path.join(DST, name + SUFFIX + ".ogg")
    gain_db = None
    if not check_only:
        x = render(name, an, evs)
        level = ml.lufs(np.stack([x, x], 1))
        g = 10 ** ((TARGET_LUFS - level) / 20)
        g = min(g, PEAK / float(np.abs(x).max()))
        gain_db = 20 * np.log10(g)
        encode_mono(x * g, dst)
        write_import(name)
    layer = decode_mono(dst)
    same = len(layer) == an["samples"]
    m = measure(name, an, evs, layer[:an["samples"]] if len(layer) >= an["samples"] else np.pad(layer, (0, an["samples"] - len(layer))))
    ship, why = verdict(an, m, same)
    off, span = loop_facts(name)
    res = {"name": name, "cue": LAYERS[name]["cue"], "file": os.path.relpath(dst, ROOT), "ship": ship, "why_not": why,
           "track_samples": an["samples"], "layer_samples": int(len(layer)), "loop_offset_s": off,
           "lufs_layer": _r(ml.lufs(np.stack([layer, layer], 1)), 1), "peak": _r(float(np.abs(layer).max()), 3),
           "bytes": os.path.getsize(dst), "pulse_bpm": an["pulse_bpm"],
           "eighth_s": {"median": _r(an["eighth_s_median"], 4), "min": _r(an["eighth_s_min"], 4), "max": _r(an["eighth_s_max"], 4)},
           "bar_s": _r(8 * an["eighth_s_median"], 3),
           "tracker_runs_agree": _r(an["all_agree"], 3), "coverage": _r(an["coverage"], 3),
           "segments": [{"from_s": _r(s["times"][0]), "to_s": _r(s["times"][-1]), "beats_trusted": s["parity"] >= 0,
                         "low_band_on_beat": _r(s["low_on"]), "low_band_off_beat": _r(s["low_off"])} for s in an["segments"]]}
    if gain_db is not None:
        res["gain_db"] = _r(gain_db)
    res.update(m)
    res["_an"], res["_evs"], res["_layer"] = an, evs, layer
    if not ship and not check_only:
        # Not shipped: the measurements stay in the evidence, the file goes.
        for path in (dst, dst + ".import"):
            if os.path.exists(path):
                os.remove(path)
        res["file"] = ""
    return res


# ------------------------------------------------------------------ evidence

def plot(res: dict) -> None:
    import matplotlib
    matplotlib.use("Agg")
    import matplotlib.pyplot as plt
    an, evs, layer = res["_an"], res["_evs"], res["_layer"]
    track = ml.decode(os.path.join(DST, res["name"] + ".ogg")).mean(1)
    env_l = fine_env(layer)
    fig, ax = plt.subplots(4, 1, figsize=(15, 11))
    t = np.arange(0, len(track), 480) / SR
    ax[0].plot(t, track[::480], lw=0.3, color="0.4", label="track")
    ax[0].plot(np.arange(0, len(layer), 480) / SR, layer[::480], lw=0.3, color="C3", label="fight layer")
    for s in an["segments"]:
        ax[0].axvspan(s["times"][0], s["times"][-1], color="C2" if s["parity"] >= 0 else "C1", alpha=0.12)
    ax[0].set_title("%s: whole file (green: grid and beats trusted, orange: grid only, white: layer silent)" % res["name"])
    ax[0].legend(loc="upper right")
    mid = an["segments"][len(an["segments"]) // 2]["times"]
    for a, (t0, title) in zip(ax[1:3], [(float(mid[len(mid) // 2]), "middle"), (res["track_samples"] / SR - 6.0, "end of the file (blend and twin)")]):
        i0, i1 = int(t0 * FPS), min(int((t0 + 6.0) * FPS), len(an["env"]), len(env_l))
        tt = np.arange(i0, i1) / FPS
        a.plot(tt, an["env"][i0:i1], color="0.3", lw=0.8, label="track onset envelope")
        a.plot(tt, -env_l[i0:i1], color="C3", lw=0.8, label="layer onset envelope (mirrored)")
        for (et, _s, _v) in evs:
            if t0 <= et <= t0 + 6.0:
                a.axvline(et, color="C0", lw=0.4, alpha=0.6)
        a.set_title("6 s, %s: grid times (blue) against both onset envelopes" % title)
        a.legend(loc="upper right")
    w = res["window_lag_ms"]["by_window"]
    ax[3].plot([p[0] for p in w], [p[1] for p in w], "o-", ms=3)
    ax[3].axhline(SHIP["window_lag_max_ms"], color="C3", lw=0.6)
    ax[3].axhline(-SHIP["window_lag_max_ms"], color="C3", lw=0.6)
    ax[3].set_ylim(-20, 20)
    ax[3].set_title("lag of the track's onsets behind the layer's, 10 s windows (ms)")
    ax[3].set_xlabel("seconds into the file")
    fig.tight_layout()
    fig.savefig(os.path.join(EVIDENCE, res["name"] + ".png"), dpi=70)
    plt.close(fig)


def write_evidence(results: list) -> None:
    os.makedirs(EVIDENCE, exist_ok=True)
    clean = [{k: v for k, v in r.items() if not k.startswith("_")} for r in results]
    with open(os.path.join(EVIDENCE, "measurements.json"), "w", encoding="utf-8") as f:
        f.write(json.dumps({"ship_rules": SHIP, "tracks": clean}, indent=1) + "\n")
    lines = ["# Fight layers: sync measurements", "",
             "Made by `tools/audio/fight_layers.py` (its header explains the method). **Nobody has listened to these files.**",
             "Every number below is measured on the encoded .ogg, decoded again.", "",
             "| track | ships | samples track / layer | loop_offset s | trusted grid | hits vs grid p95 / max ms | grid vs track onsets median / IQR ms | 10 s window lag median / max ms (inside %.0f ms) | twin diff | layer LUFS |" % SHIP["window_lag_max_ms"],
             "|---|---|---|---|---|---|---|---|---|---|"]
    for r in clean:
        lines.append("| %s | %s | %d / %d | %s | %.0f %% | %.2f / %.2f | %.2f / %.2f (n %d) | %.2f / %.2f (%.0f %%, n %d) | %s | %.1f |" % (
            r["name"], "yes" if r["ship"] else "NO: " + "; ".join(r["why_not"]), r["track_samples"], r["layer_samples"], r["loop_offset_s"],
            100 * r["coverage"], r["hit_vs_grid_ms"]["p95_abs"], r["hit_vs_grid_ms"]["max_abs"],
            r["grid_vs_track_ms"]["median"], r["grid_vs_track_ms"]["iqr"], r["grid_vs_track_ms"]["n"],
            r["window_lag_ms"]["median"], r["window_lag_ms"]["max_abs"], 100 * r["window_lag_ms"]["share_inside"], r["window_lag_ms"]["n"],
            r["twin_max_abs_diff"], r["lufs_layer"]))
    lines += ["", "What the columns mean:", "",
              "- samples: decoded length of the track and of its layer at 48 kHz (must be equal).",
              "- trusted grid: share of the file where nine beat-tracker runs agree on the eighth-note grid within %.0f ms; the layer is silent elsewhere." % (AGREE_S * 1000),
              "- hits vs grid: where each layer hit peaks on the onset envelope against its grid time.",
              "- grid vs track onsets: where the track's own nearest onset peaks against each grid time (the songs are played loosely, so this spreads by a few ms; the median shows there is no steady offset).",
              "- window lag: cross-correlation of the two onset envelopes in 10 s windows across the whole loop (positive: layer early). Flat near 0 means no drift.",
              "- twin diff: largest sample difference between the layer's last second and the second before loop_offset (0 is identical before encoding; the codec leaves a little).",
              "", "Ship rules: `%s`" % json.dumps(SHIP), ""]
    for r in clean:
        lines += ["## %s (%s)" % (r["name"], r["cue"]), "",
                  "Eighth note: median %.4f s (%.1f bpm), from %.4f to %.4f s. Bar (8 eighths): %.3f s. Tracker runs agree on %.0f %% of eighths. %d hits." % (
                      r["eighth_s"]["median"], 30 / r["eighth_s"]["median"], r["eighth_s"]["min"], r["eighth_s"]["max"], r["bar_s"],
                      100 * r["tracker_runs_agree"], r["events"]), "",
                  "| segment s | beat-level drums | low band on / off beat |", "|---|---|---|"]
        for s in r["segments"]:
            lines.append("| %.1f to %.1f | %s | %.2f / %.2f |" % (s["from_s"], s["to_s"], "yes" if s["beats_trusted"] else "silent (beat phase not trusted)",
                                                                 s["low_band_on_beat"], s["low_band_off_beat"]))
        lines += ["", "![%s](%s.png)" % (r["name"], r["name"]), ""]
    with open(os.path.join(EVIDENCE, "measurements.md"), "w", encoding="utf-8") as f:
        f.write("\n".join(lines))


def main() -> None:
    args = [a for a in sys.argv[1:] if not a.startswith("--")]
    check = "--check" in sys.argv
    names = args or list(LAYERS)
    results = []
    skipped = []
    for name in names:
        if check and not os.path.exists(os.path.join(DST, name + SUFFIX + ".ogg")):
            # Not shipped (the full build removed it): nothing to measure.
            print(json.dumps({"name": name, "ship": False, "note": "no layer file; its measurements are in the last full build's evidence"}))
            skipped.append(name)
            continue
        r = build(name, check)
        results.append(r)
        print(json.dumps({k: v for k, v in r.items() if not k.startswith("_") and k not in ("segments",)
                          and not (k == "window_lag_ms")}, indent=None))
        print("  window lag", {k: v for k, v in r["window_lag_ms"].items() if k != "by_window"})
    if not args and not skipped:
        # A --check with a track skipped would drop that track's record, so
        # only a run that measured every track rewrites the evidence.
        write_evidence(results)
        for r in results:
            plot(r)


if __name__ == "__main__":
    main()
