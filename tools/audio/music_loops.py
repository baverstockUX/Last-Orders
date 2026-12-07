"""Builds the loop-ready music files from the Suno originals.

Owner request (2026-12-06): every looping track must flow from its end back
into its start with no audible stop. This tool bakes that join into the files
and writes the loop data the game reads.

How a track is built (all times in seconds of the decoded original, 48 kHz):

  S  the anchor: the opening bar the loop returns to (the song's first
     downbeat; after the swell for tracks that open with one).
  a  pre-roll: how much of the blend sits before the anchor (0 when the song
     starts at S, so the blend runs into the opening bars).
  X  blend length (one or two bars).
  C  the join: a bar late in the song, away from the natural ending, that
     sits on the same bar position as S and sounds most like the opening
     (chroma, timbre and onset rhythm, then aligned to about 2.5 ms on the
     onset envelope).
  D  twin length (balance.audio.music_loop.twin_s): a run of identical audio
     at both ends of the loop, used by the game to splice the loop by hand
     where the engine cannot (see below).

  file = song[lead : C-a]                       the song as written
       + blend(song[C-a : C-a+X], song[S-a : S-a+X])   (shape: see blend)
       + song[S-a+X : S-a+X+D]                  the twin
  loop_offset = S-a+X+D - lead

so the file's last D seconds are the same audio as the D seconds before
loop_offset, and a native loop (desktop: the .import's loop and loop_offset)
continues without a seam. The loop is C-S seconds long.

Why the twin: Godot 4.7's web build plays music as Web Audio samples and
ignores loop_offset; it restarts the buffer from the start after the
"ended" event, which leaves a gap of 1 to 11 ms (measured, see
production/qa/evidence/audio/loops/notes.md). The game therefore splices
loops itself on the web (src/audio/music_loop.gd): inside the twin it starts
the second player on the same audio and crossfades a few tens of ms, so any
timing error is a slip of a few ms between identical sounds, never a gap.

Transitions (Tobin's two songs): a short file that starts with D seconds of
the old song (identical to the old file at the exit), blends into the new
song's opening exactly like a loop, and ends with the new song's twin. The
game splices into it and out of it, so the change of song is baked too.

Loudness: every file is set to TARGET_LUFS integrated (static gain, sample
peak capped at PEAK). Encoded with libvorbis at BITRATE, like before.

Usage (from the repo root; needs ffmpeg with libvorbis and numpy):
  python3 -I tools/audio/music_loops.py                 build everything
  python3 -I tools/audio/music_loops.py title cellar    build some tracks
  python3 -I tools/audio/music_loops.py --search NAME   list join candidates
  python3 -I tools/audio/music_loops.py --search-transition NAME
                                                        song change candidates
  python3 -I tools/audio/music_loops.py --check         seam metrics, JSON
  python3 -I tools/audio/music_loops.py --grid NAME [C]  eighth-note grids at a join

Build writes assets/audio/music/<name>.ogg, sets loop and loop_offset in
<name>.ogg.import (a new track gets a fresh .import; run the Godot import
after), adds a cue per transition file to data/audio.json, and writes the
exits and then of the song changes to balance.audio.music_loop. Plots for
the evidence: tools/audio/music_loop_plots.py.
"""
import json
import os
import re
import subprocess
import sys
import tempfile

import numpy as np

SR = 48000
ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
SRC = os.path.join(ROOT, "assets", "audio", "music", "source")
DST = os.path.join(ROOT, "assets", "audio", "music")
CUES_JSON = os.path.join(ROOT, "data", "audio.json")
BALANCE_JSON = os.path.join(ROOT, "data", "balance", "audio.json")
LEAD_THRESHOLD_DB = -50.0
LEAD_MARGIN_S = 0.010
HEAD_FADE_S = 0.004
TARGET_LUFS = -16.0
PEAK = 0.98
BITRATE = "128k"

# Pinned results of --search (see the loop table in
# production/qa/evidence/audio/loops/). bpm is the measured tempo near the
# anchor (Suno tempos drift a little), for the record and the lute's strum.
TRACKS = {
    "title": {"src": "title.mp3", "cue": "music_title", "shape": "hit", "S": 0.125, "a": 0.0, "X": 2.5, "C": 152.463, "bpm": 95.0},
    "tavern_lute": {"src": "tavern_lute.mp3", "cue": "music_tavern", "shape": "hit", "S": 0.1, "a": 0.0, "X": 1.4, "C": 173.482,
                    "bpm": 177.0},
    "tavern_lute_2": {"src": "tavern_lute_2.mp3", "cue": "music_tavern_2", "shape": "hit", "S": 0.105, "a": 0.0, "X": 1.4,
                      "C": 155.065, "bpm": 178.0},
    "cellar": {"src": "cellar.mp3", "cue": "music_act1", "shape": "hit", "S": 0.145, "a": 0.0, "X": 2.5, "C": 151.447, "bpm": 95.3},
    "elites": {"src": "elites.mp3", "cue": "music_elite", "shape": "hit", "S": 0.09, "a": 0.0, "X": 1.9, "C": 181.33, "bpm": 127.0},
    "drowned_cellar": {"src": "drowned_cellar.mp3", "cue": "music_act2", "shape": "power", "S": 1.9, "a": 1.5, "X": 1.85, "C": 171.285,
                       "bpm": 128.0},
    "last_stand": {"src": "last_stand.mp3", "cue": "music_elite_act2", "shape": "power", "S": 2.01, "a": 1.5, "X": 1.85, "C": 154.812,
                   "bpm": 129.0},
    # Act 3 (2026-12-06). Both open with a one-beat pickup (a drum roll, a
    # riser) into a downbeat hit; the pre-roll keeps the pickup in the loop.
    # Both joins sit on bar 100 (at the full tempo), where each song drops
    # into a breakdown that sounds like its intro, so the intro takes its
    # place. C is where the song's eighth-note grid meets the opening's
    # (--grid: between the tracked and the fitted estimate, 124.745 to
    # 124.768 and 123.243 to 123.245), towards the earlier because the
    # opening is slower (about 188 against 195 to 197 bpm), which keeps the
    # offset smallest on the beats where the old song is still loud. The
    # search's onset alignment (centred on the blend's middle) put
    # Battling 18 to 26 ms early: the intro's onsets correlate only weakly
    # with the song's.
    "battling_the_shadow": {"src": "battling_the_shadow.mp3", "cue": "music_act3", "shape": "hit", "S": 0.562, "a": 0.3, "X": 1.27,
                            "C": 124.75, "bpm": 188.5, "pulse": 188.5},
    "dark_lords_tavern": {"src": "dark_lords_tavern.mp3", "cue": "music_elite_act3", "shape": "hit", "S": 0.41, "a": 0.3, "X": 1.26,
                          "C": 123.243, "bpm": 191.0, "pulse": 191.0},
}

# Song changes for Tobin: from one song's late bar into the other's opening.
# The blend uses the target's S, a and X, so it lands on the target's twin.
TRANSITIONS = {
    "tavern_lute_1to2": {"from": "tavern_lute", "to": "tavern_lute_2", "cue": "music_tavern_1to2", "C": 156.2525},
    "tavern_lute_2to1": {"from": "tavern_lute_2", "to": "tavern_lute", "cue": "music_tavern_2to1", "C": 129.985},
}


# ------------------------------------------------------------------ audio io

def decode(path: str) -> np.ndarray:
    """Decodes any file ffmpeg reads to float32 stereo at SR."""
    raw = subprocess.run(["ffmpeg", "-v", "error", "-i", path, "-vn", "-ac", "2", "-ar", str(SR), "-f", "f32le", "-"],
                         check=True, capture_output=True).stdout
    return np.frombuffer(raw, dtype=np.float32).reshape(-1, 2).copy()


def encode(x: np.ndarray, dst: str) -> None:
    subprocess.run(["ffmpeg", "-v", "error", "-y", "-f", "f32le", "-ar", str(SR), "-ac", "2", "-i", "-",
                    "-c:a", "libvorbis", "-b:a", BITRATE, "-map_metadata", "-1", dst],
                   input=x.astype(np.float32).tobytes(), check=True)


def lufs(x: np.ndarray) -> float:
    """Integrated loudness (EBU R128) via ffmpeg's ebur128 filter."""
    with tempfile.NamedTemporaryFile(suffix=".f32") as f:
        f.write(x.astype(np.float32).tobytes())
        f.flush()
        out = subprocess.run(["ffmpeg", "-hide_banner", "-nostats", "-f", "f32le", "-ar", str(SR), "-ac", "2",
                              "-i", f.name, "-af", "ebur128", "-f", "null", "-"],
                             capture_output=True, text=True).stderr
    m = re.findall(r"I:\s+(-?[\d.]+) LUFS", out)
    return float(m[-1]) if m else float("nan")


def lead_index(x: np.ndarray) -> int:
    thr = 10 ** (LEAD_THRESHOLD_DB / 20)
    first = int(np.argmax(np.abs(x).max(1) > thr))
    return max(0, first - int(LEAD_MARGIN_S * SR))


def sec(t: float) -> int:
    return int(round(t * SR))


# --------------------------------------------------------------- features

HOP = 480          # 10 ms
NFFT = 2048
FINE_HOP = 120     # 2.5 ms
FINE_NFFT = 1024


def _stft_mag(m: np.ndarray, nfft: int, hop: int) -> np.ndarray:
    n = 1 + (len(m) - nfft) // hop
    w = np.hanning(nfft).astype(np.float32)
    out = np.empty((n, nfft // 2 + 1), np.float32)
    step = 4000
    for i in range(0, n, step):
        k = min(step, n - i)
        idx = (np.arange(nfft)[None, :] + hop * (np.arange(k)[:, None] + i))
        out[i:i + k] = np.abs(np.fft.rfft(m[idx] * w, axis=1))
    return out


def _band_matrix(nfft: int, nb: int = 40, fmin: float = 30.0, fmax: float = 16000.0) -> np.ndarray:
    f = np.fft.rfftfreq(nfft, 1 / SR)
    edges = np.geomspace(fmin, fmax, nb + 1)
    mat = np.zeros((len(f), nb), np.float32)
    for b in range(nb):
        mat[(f >= edges[b]) & (f < edges[b + 1]), b] = 1
    return mat


def _chroma_matrix(nfft: int) -> np.ndarray:
    f = np.fft.rfftfreq(nfft, 1 / SR)
    mat = np.zeros((len(f), 12), np.float32)
    for i, fi in enumerate(f):
        if 55 < fi < 5000:
            mat[i, int(round(12 * np.log2(fi / 440.0))) % 12] = 1
    return mat


def _norm_rows(a: np.ndarray) -> np.ndarray:
    a = a - a.mean(1, keepdims=True)
    return a / (np.linalg.norm(a, axis=1, keepdims=True) + 1e-9)


def _onset(spec: np.ndarray, nfft: int, hop: int) -> np.ndarray:
    lb = np.log1p(100 * (spec @ _band_matrix(nfft)))
    d = np.concatenate([[0.0], np.maximum(0, np.diff(lb, axis=0)).sum(1)])
    k = max(1, int(1.0 * SR / hop))
    o = np.maximum(0, d - np.convolve(d, np.ones(k) / k, mode="same"))
    return (o / (o.std() + 1e-9)).astype(np.float32)


class Feats:
    """Frame features of one decoded song (10 ms frames) plus a 2.5 ms onset envelope."""

    def __init__(self, x: np.ndarray):
        m = x.mean(1)
        spec = _stft_mag(m, NFFT, HOP)
        self.chroma = _norm_rows(np.log1p(1000 * ((spec ** 2) @ _chroma_matrix(NFFT)) /
                                          ((spec ** 2) @ _chroma_matrix(NFFT)).sum(1, keepdims=True).clip(1e-9)))
        self.logband = np.log1p(100 * (spec @ _band_matrix(NFFT)))
        self.timbre = _norm_rows(self.logband)
        self.onset = _onset(spec, NFFT, HOP)
        self.fine = _onset(_stft_mag(m, FINE_NFFT, FINE_HOP), FINE_NFFT, FINE_HOP)
        w = SR // 20
        n = len(m) // w
        self.rms_db = 20 * np.log10(np.sqrt((m[:n * w].reshape(n, w) ** 2).mean(1)) + 1e-9)  # 50 ms


def frame(t: float) -> int:
    return int(round(t * SR / HOP))


def track_beats(onset: np.ndarray, bpm: float, tightness: float = 100.0, hop: int = HOP) -> np.ndarray:
    """Beat times (s) by dynamic programming (Ellis 2007): the onset envelope
    plus a penalty for beat gaps away from the expected period, so the track
    follows the song's slow tempo drift. hop: the envelope's hop (FINE_HOP
    for Feats.fine)."""
    fps = SR / hop
    period = fps * 60 / bpm
    n = len(onset)
    score = onset.astype(np.float64).copy()
    back = -np.ones(n, int)
    lags = np.arange(int(round(period / 2)), int(round(2 * period)) + 1)
    pen = -tightness * np.log(lags / period) ** 2
    for t in range(lags[-1], n):
        cand = score[t - lags] + pen
        k = int(np.argmax(cand))
        score[t] = onset[t] + cand[k]
        back[t] = t - lags[k]
    t = n - lags[-1] + int(np.argmax(score[n - lags[-1]:]))
    beats = [t]
    while back[beats[-1]] > 0:
        beats.append(back[beats[-1]])
    return np.array(beats[::-1]) / fps


def beat_sync(f: "Feats", beats: np.ndarray) -> tuple:
    """Per-beat chroma, timbre and a 12-step onset pattern, each row normalised."""
    fps, ffps = SR / HOP, SR / FINE_HOP
    ch, tb, rh = [], [], []
    for b0, b1 in zip(beats[:-1], beats[1:]):
        i0, i1 = frame(b0), max(frame(b0) + 1, frame(b1))
        ch.append(f.chroma[i0:i1].mean(0))
        tb.append(f.logband[i0:i1].mean(0))
        j = np.linspace(b0 * ffps, b1 * ffps, 13)
        rh.append([f.fine[int(j[k]):max(int(j[k]) + 1, int(j[k + 1]))].max() for k in range(12)])
    return _norm_rows(np.array(ch)), _norm_rows(np.array(tb)), _norm_rows(np.array(rh, dtype=np.float64))


def _beat_spectrum(o: np.ndarray, t: np.ndarray, bpms: np.ndarray) -> np.ndarray:
    return np.array([(o * np.exp(2j * np.pi * t * b / 60)).sum() for b in bpms])


def beat_grid(onset: np.ndarray, tempo_span: tuple, phase_span: tuple, bpm_guess: float) -> tuple:
    """Local tempo (bpm within 6 % of bpm_guess, from tempo_span, which should
    be 15 s or more for a fine estimate) and the time of the beat nearest the
    middle of phase_span (a short span next to the point of interest)."""
    fps = SR / HOP

    def span(t0: float, t1: float) -> tuple:
        i0, i1 = max(0, frame(t0)), min(len(onset), frame(t1))
        o = onset[i0:i1] - onset[i0:i1].mean()
        return o, np.arange(i0, i1) / fps

    o, t = span(*tempo_span)
    bpms = np.arange(bpm_guess * 0.94, bpm_guess * 1.06, 0.01)
    bpm = float(bpms[np.argmax(np.abs(_beat_spectrum(o, t, bpms)))])
    period = 60 / bpm
    o, t = span(*phase_span)
    z = _beat_spectrum(o, t, np.array([bpm]))[0]
    phase = (np.angle(z) / (2 * np.pi)) * period % period
    mid = 0.5 * (phase_span[0] + phase_span[1])
    return bpm, phase + round((mid - phase) / period) * period


# ------------------------------------------------------------------ the bake

HIT_ATTACK_S = 0.015


def blend(out_part: np.ndarray, in_part: np.ndarray, shape: str = "power") -> np.ndarray:
    """Crossfade over len(out_part) samples. "power": equal power, the old
    passage fades out (cos) while the new fades in (sin). "hit": for an
    opening that starts on a hit, the new passage comes in at full level after
    a 15 ms ramp, so the opening's first beat is heard, while the old passage
    fades out with the same equal-power curve under it."""
    n = len(out_part)
    t = (np.arange(n, dtype=np.float64) + 0.5) / n
    g_out = np.cos(0.5 * np.pi * t)[:, None]
    if shape == "hit":
        k = min(n, int(HIT_ATTACK_S * SR))
        g_in = np.ones(n)
        g_in[:k] = 0.5 - 0.5 * np.cos(np.pi * (np.arange(k) + 0.5) / k)
        g_in = g_in[:, None]
    else:
        g_in = np.sin(0.5 * np.pi * t)[:, None]
    return (out_part * g_out + in_part * g_in).astype(np.float32)


def twin_s() -> float:
    try:
        with open(BALANCE_JSON, encoding="utf-8") as f:
            return float(json.load(f)["audio"]["music_loop"]["twin_s"])
    except (OSError, KeyError, ValueError):
        return 1.0


def assemble(x: np.ndarray, spec: dict, d: float) -> tuple:
    """The track's file (before gain) and its loop_offset in samples."""
    s, a, xl, c = sec(spec["S"]), sec(spec["a"]), sec(spec["X"]), sec(spec["C"])
    # The file starts at the first sound, or at the blend's start if that is earlier.
    lead = min(lead_index(x), s - a)
    dn = sec(d)
    assert s - a >= 0, "pre-roll runs past the song's start"
    assert c - a + xl <= len(x), "join past the end"
    body = x[lead:c - a]
    mix = blend(x[c - a:c - a + xl], x[s - a:s - a + xl], spec.get("shape", "power"))
    twin = x[s - a + xl:s - a + xl + dn]
    out = np.concatenate([body, mix, twin])
    k = sec(HEAD_FADE_S)
    out[:k] *= np.linspace(0.0, 1.0, k, dtype=np.float32)[:, None]
    return out, (s - a + xl + dn) - lead, lead


def gain_for(out: np.ndarray) -> tuple:
    level = lufs(out)
    g = 10 ** ((TARGET_LUFS - level) / 20)
    peak = float(np.abs(out).max())
    if peak * g > PEAK:
        g = PEAK / peak
    return g, level


def build_track(name: str, spec: dict, d: float) -> dict:
    x = decode(os.path.join(SRC, spec["src"]))
    out, off, lead = assemble(x, spec, d)
    g, before = gain_for(out)
    out = out * g
    dst = os.path.join(DST, name + ".ogg")
    encode(out, dst)
    set_import_loop(name + ".ogg", True, off / SR)
    dec = decode(dst)
    return {"name": name, "cue": spec["cue"], "bpm": spec["bpm"], "lead_s": round(lead / SR, 4),
            "anchor_s": spec["S"], "preroll_s": spec["a"], "join_s": spec["C"], "blend_s": spec["X"],
            "twin_s": d, "loop_offset_s": round(off / SR, 6), "length_s": round(len(out) / SR, 6),
            "loop_s": round(spec["C"] - spec["S"], 4), "gain_db": round(20 * np.log10(g), 2),
            "lufs_source": round(before, 1), "lufs_file": round(lufs(dec), 1), "bytes": os.path.getsize(dst),
            "_gain": g, "_lead": lead}


def build_transition(name: str, spec: dict, d: float, built: dict) -> dict:
    """Old song's last D seconds before the exit, the blend into the new song's
    opening, then the new song's twin."""
    src, tgt = TRACKS[spec["from"]], TRACKS[spec["to"]]
    xa = decode(os.path.join(SRC, src["src"])) * built[spec["from"]]["_gain"]
    xb = decode(os.path.join(SRC, tgt["src"])) * built[spec["to"]]["_gain"]
    c, s, a, xl, dn = sec(spec["C"]), sec(tgt["S"]), sec(tgt["a"]), sec(tgt["X"]), sec(d)
    assert c - a <= sec(src["C"]) - sec(src["a"]), "exit after the old song's own loop blend"
    head = xa[c - a - dn:c - a]
    mix = blend(xa[c - a:c - a + xl], xb[s - a:s - a + xl], tgt.get("shape", "power"))
    tail = xb[s - a + xl:s - a + xl + dn]
    out = np.concatenate([head, mix, tail]).astype(np.float32)
    dst = os.path.join(DST, name + ".ogg")
    encode(out, dst)
    set_import_loop(name + ".ogg", False, 0.0)
    exit_at = (c - a - dn - built[spec["from"]]["_lead"]) / SR
    return {"name": name, "cue": spec["cue"], "from": src["cue"], "to": tgt["cue"], "join_s": spec["C"],
            "exit_at_s": round(exit_at, 6), "length_s": round(len(out) / SR, 6), "bytes": os.path.getsize(dst)}


IMPORT_TEMPLATE = """[remap]

importer="oggvorbisstr"
type="AudioStreamOggVorbis"

[deps]

source_file="res://assets/audio/music/{file}"

[params]

loop={loop}
loop_offset={offset}
bpm=0
beat_count=0
bar_beats=4
"""


def set_import_loop(file: str, loop: bool, offset: float) -> None:
    """Sets loop and loop_offset in the file's .import (bpm and beat_count stay
    0 so the engine loops at the file end)."""
    path = os.path.join(DST, file + ".import")
    loop_s = "true" if loop else "false"
    off_s = ("%.6f" % offset).rstrip("0").rstrip(".") or "0"
    if not os.path.exists(path):
        with open(path, "w", encoding="utf-8") as f:
            f.write(IMPORT_TEMPLATE.format(file=file, loop=loop_s, offset=off_s))
        return
    with open(path, encoding="utf-8") as f:
        text = f.read()
    text = re.sub(r"(?m)^loop=.*$", "loop=" + loop_s, text)
    text = re.sub(r"(?m)^loop_offset=.*$", "loop_offset=" + off_s, text)
    with open(path, "w", encoding="utf-8") as f:
        f.write(text)


def write_cue_data(built: dict, trans: dict) -> None:
    """Writes the song changes: a cue per transition file in data/audio.json
    (one cue per line, other cues kept as they are), and the exits (where a
    song can change, and through which cue) and then (the song a transition
    lands in) to balance.audio.music_loop in data/balance/audio.json."""
    with open(CUES_JSON, encoding="utf-8") as f:
        data = json.load(f)
    cues = data["cues"]
    by_id = {c["id"]: c for c in cues}
    for t in trans.values():
        src = by_id[t["from"]]
        entry = {"id": t["cue"], "stream": "res://assets/audio/music/%s.ogg" % t["name"], "bus": "Music",
                 "volume_db": src.get("volume_db", 0.0), "loop": False}
        if t["cue"] in by_id:
            by_id[t["cue"]].update(entry)
        else:
            cues.append(entry)
            by_id[t["cue"]] = entry
    lines = ['{', '  "schema_version": %d,' % data.get("schema_version", 1),
             '  "_comment": %s,' % json.dumps(data.get("_comment", ""), ensure_ascii=False), '  "cues": [']
    for i, c in enumerate(cues):
        lines.append("    " + json.dumps(c, ensure_ascii=False) + ("," if i < len(cues) - 1 else ""))
    lines += ["  ]", "}", ""]
    with open(CUES_JSON, "w", encoding="utf-8") as f:
        f.write("\n".join(lines))
    with open(BALANCE_JSON, encoding="utf-8") as f:
        bal = json.load(f)
    ml = bal["audio"].setdefault("music_loop", {})
    exits, then = ml.get("exits", {}), ml.get("then", {})
    for t in trans.values():
        exits.setdefault(t["from"], {})[t["to"]] = {"at_s": t["exit_at_s"], "via": t["cue"]}
        then[t["cue"]] = t["to"]
    ml["exits"], ml["then"] = exits, then
    with open(BALANCE_JSON, "w", encoding="utf-8") as f:
        f.write(json.dumps(bal, indent=2, ensure_ascii=False) + "\n")


# ------------------------------------------------------------------ search

def _sliding_dot(seq: np.ndarray, tmpl: np.ndarray) -> np.ndarray:
    """Sum over the window of row dot products: out[t] = sum_k seq[t+k].tmpl[k]."""
    from numpy.fft import irfft, rfft
    n, w = len(seq), len(tmpl)
    size = 1 << int(np.ceil(np.log2(n + w)))
    acc = np.zeros(size)
    for dim in range(seq.shape[1]):
        acc += irfft(rfft(seq[:, dim], size) * np.conj(rfft(tmpl[:, dim], size)), size)
    return acc[:n - w + 1] / w


def _sliding_ncc(sig: np.ndarray, tmpl: np.ndarray) -> np.ndarray:
    w = len(tmpl)
    t = (tmpl - tmpl.mean()) / (tmpl.std() * np.sqrt(w) + 1e-9)
    num = _sliding_dot(sig[:, None], t[:, None]) * w
    cs = np.cumsum(np.concatenate([[0.0], sig]))
    cs2 = np.cumsum(np.concatenate([[0.0], sig ** 2]))
    s1 = cs[w:] - cs[:-w]
    s2 = cs2[w:] - cs2[:-w]
    sd = np.sqrt(np.maximum(s2 - s1 ** 2 / w, 1e-9))
    return num[:len(sd)] / sd


def _onset_window(fi: Feats, s: float, a: float, xl: float) -> tuple:
    """The in-coming side's fine onset window, centred on the middle of the
    blend (2 s either side, clipped at the song start), and where its centre is."""
    fps = SR / FINE_HOP
    mid = s - a + xl / 2
    t0 = max(0.0, mid - 2.0)
    return int(round(t0 * fps)), int(round((mid + 2.0) * fps)), mid - t0


def onset_match(fo: Feats, fi: Feats, s: float, a: float, xl: float, c: float, period: float) -> tuple:
    """Correlation of the two sides' onsets around the middle of the blend at
    this join (fo: the song being left, fi: the song whose opening comes in),
    and its contrast against the off-beat lags (a quarter to three quarters of
    a beat either way). High and contrasted: the beats line up."""
    fps = SR / FINE_HOP
    i0, i1, back = _onset_window(fi, s, a, xl)
    tmpl = fi.fine[i0:i1]

    def ncc(lag_s: float) -> float:
        j = int(round((c - a + xl / 2 - back + lag_s) * fps))
        seg = fo.fine[j:j + len(tmpl)]
        return float(np.corrcoef(seg, tmpl)[0, 1]) if len(seg) == len(tmpl) else -1.0

    at = ncc(0.0)
    off = max(ncc(sgn * period * q) for sgn in (-1, 1) for q in (0.25, 0.375, 0.5, 0.625, 0.75))
    return at, at - off


def fine_align(fo: Feats, fi: Feats, s: float, a: float, xl: float, c0: float, span: float = 0.04) -> float:
    """Moves the join by up to span seconds so the onsets around the middle of
    the blend line up with the opening's (beat-matching; with a tempo drift
    between the two passages the middle is where they meet exactly)."""
    fps = SR / FINE_HOP
    i0, i1, back = _onset_window(fi, s, a, xl)
    tmpl = fi.fine[i0:i1]
    best = (-2.0, c0)
    base = int(round((c0 - a + xl / 2 - back) * fps))
    for lag in range(-int(span * fps), int(span * fps) + 1):
        seg = fo.fine[base + lag:base + lag + len(tmpl)]
        if len(seg) < len(tmpl):
            continue
        v = float(np.corrcoef(seg, tmpl)[0, 1])
        if v > best[0]:
            best = (v, c0 + lag / fps)
    return best[1]


def ending_start(f: Feats) -> float:
    """Where the natural ending starts: the last time the 50 ms level is within
    6 dB of the song's median before the final fade or chord."""
    r = f.rms_db
    med = np.median(r)
    loud = np.nonzero(r > med - 6)[0]
    return loud[-1] * 0.05 - 4.0


def _mean_db(rms_db: np.ndarray, t0: float, t1: float) -> float:
    seg = rms_db[max(0, int(t0 * 20)):int(t1 * 20)]
    return float(20 * np.log10(np.mean(10 ** (seg / 20)) + 1e-9))


def _min_db(sig: np.ndarray) -> float:
    w = SR // 20
    n = len(sig) // w
    return float((20 * np.log10(np.sqrt((sig[:n * w].reshape(n, w) ** 2).mean(1)) + 1e-9)).min())


def seam_metrics(xo: np.ndarray, fo: Feats, xi: np.ndarray, fi: Feats, spec: dict, c: float) -> dict:
    """Listens to the join in the numbers (xo/fo: the song being left at c,
    xi/fi: the song whose opening comes in, with spec's S, a, X and shape):
    level either side of the blend, any dip inside it beyond the song's own,
    the spectral step against the song's usual 2 s to 2 s change, the onset
    match across the blend and how alike the blended passages are in harmony."""
    s, a, xl, bpm = spec["S"], spec["a"], spec["X"], spec["bpm"]
    fps = SR / HOP
    lvl_pre = _mean_db(fo.rms_db, c - a - 2.0, c - a)
    lvl_post = _mean_db(fi.rms_db, s - a + xl, s - a + xl + 2.0)
    mix = blend(xo[sec(c - a):sec(c - a + xl)], xi[sec(s - a):sec(s - a + xl)], spec.get("shape", "power")).mean(1)
    orig = xo[sec(c - a):sec(c - a + xl)].mean(1)
    dip = (_min_db(mix) - 0.5 * (lvl_pre + lvl_post)) - (_min_db(orig) - _mean_db(fo.rms_db, c - a - 2.0, c - a + xl + 2.0))
    sp_a = fo.logband[frame(c - a - 2.0):frame(c - a)].mean(0)
    sp_b = fi.logband[frame(s - a + xl):frame(s - a + xl + 2.0)].mean(0)
    spec_dist = float(1 - np.dot(sp_a, sp_b) / (np.linalg.norm(sp_a) * np.linalg.norm(sp_b)))
    dists = []
    for t in np.arange(4, len(fo.logband) / fps - 4, 1.0):
        u = fo.logband[frame(t - 2):frame(t)].mean(0)
        v = fo.logband[frame(t):frame(t + 2)].mean(0)
        dists.append(1 - np.dot(u, v) / (np.linalg.norm(u) * np.linalg.norm(v)))
    pulse = bpm if bpm < 150 else bpm / 2
    om, oc = onset_match(fo, fi, s, a, xl, c, 60 / pulse)
    n = frame(xl)
    harm = float((fo.chroma[frame(c - a):frame(c - a) + n] * fi.chroma[frame(s - a):frame(s - a) + n]).sum(1).mean())
    return {"level_step_db": round(lvl_post - lvl_pre, 2), "dip_excess_db": round(float(dip), 2),
            "spectral_step": round(spec_dist, 4), "spectral_song_p90": round(float(np.percentile(dists, 90)), 4),
            "onset_match": round(om, 3), "onset_contrast": round(oc, 3), "harmony_match": round(harm, 3)}


def search(name: str, top: int = 14, beats_ahead: int = 16) -> list:
    """Join candidates for a track. The song's beats come from a DP beat
    tracker; a join must sit a whole number of bars (4 beats) after the
    anchor's beat, between half way and the natural ending. Each is scored by
    how the next beats_ahead beats match the opening's, beat for beat (chroma,
    timbre and onset pattern, so the song's tempo drift does not blur it),
    with a bonus for whole 4-bar phrases; the best get a small onset
    alignment (20 ms) and the seam metrics. The final pick is made by ear for
    the numbers: see the loop table in production/qa/evidence/audio/loops/.

    A spec may pin "pulse" (bpm), the beat level to count in. Without it the
    tracker follows bpm, halved above 150, which suits most of the songs; the
    Act 3 songs (about 190 bpm) need the full tempo, because the half-tempo
    track slips by an eighth note now and then. With "pulse" the anchor's
    beat is also placed from the grid of the 4 to 12 beats after it (where
    the tracker has settled) instead of the first tracked beat, and a bar is
    4 beats of that pulse, so the score looks twice as many beats ahead."""
    spec = dict(TRACKS[name])
    x = decode(os.path.join(SRC, spec["src"]))
    f = Feats(x)
    s, a, xl, bpm = spec["S"], spec["a"], spec["X"], spec["bpm"]
    pulse = spec.get("pulse", bpm if bpm < 150 else bpm / 2)
    beats = track_beats(f.onset, pulse)
    ch, tb, rh = beat_sync(f, beats)
    i_s = int(np.argmin(np.abs(beats - s)))
    lead_off = s - beats[i_s]
    k = beats_ahead
    if "pulse" in spec:
        period = float(np.median(np.diff(beats[i_s + 4:i_s + 13])))
        lead_off = s - (beats[i_s + 4] - 4 * period)
        k = 2 * beats_ahead
    lo = 0.55 * len(x) / SR
    hi = ending_start(f) - (xl - a) - twin_s() - 1.0
    rows = []
    for j in range(i_s + 4, len(beats) - k - 1, 4):
        if not lo <= beats[j] + lead_off <= hi:
            continue
        sc = (0.4 * (ch[j:j + k] * ch[i_s:i_s + k]).sum(1).mean() + 0.3 * (tb[j:j + k] * tb[i_s:i_s + k]).sum(1).mean()
              + 0.3 * (rh[j:j + k] * rh[i_s:i_s + k]).sum(1).mean())
        if (j - i_s) % 16 == 0:
            sc += 0.02
        rows.append((float(sc), j))
    rows.sort(reverse=True)
    res = []
    for sc, j in rows[:top]:
        c = fine_align(f, f, s, a, xl, beats[j] + lead_off, span=0.02)
        m = seam_metrics(x, f, x, f, spec, c)
        res.append(dict({"C": round(float(c), 4), "beat_score": round(sc, 3), "bars_from_anchor": (j - i_s) / 4,
                         "loop_s": round(c - s, 2)}, **m))
    return res


def search_transition(name: str, top: int = 10) -> list:
    """Join candidates for a song change (TRANSITIONS[name]): places in the old
    song, before its own loop blend, whose next 6 s sound most like the new
    song's opening (chroma, timbre, onsets), aligned and measured as for a loop."""
    t = TRANSITIONS[name]
    so, si = TRACKS[t["from"]], TRACKS[t["to"]]
    xo, xi = decode(os.path.join(SRC, so["src"])), decode(os.path.join(SRC, si["src"]))
    fo, fi = Feats(xo), Feats(xi)
    s, a, xl = si["S"], si["a"], si["X"]
    fps = SR / HOP
    w = int(6 * fps)
    i_s = frame(s - a)
    content = 0.4 * _sliding_dot(fo.chroma, fi.chroma[i_s:i_s + w]) + 0.3 * _sliding_dot(fo.timbre, fi.timbre[i_s:i_s + w])
    rhythm = _sliding_ncc(fo.onset, fi.onset[i_s:i_s + w])
    n = min(len(content), len(rhythm))
    score = content[:n] + 0.3 * rhythm[:n]
    lo = frame(0.4 * len(xo) / SR)
    hi = frame(so["C"] - so["a"] - 0.5)
    order = np.argsort(-score[lo:hi]) + lo
    picks = []
    for i in order:
        if all(abs(i - j) > 0.4 * fps for j in picks):
            picks.append(i)
        if len(picks) >= top:
            break
    res = []
    pulse = si["bpm"] if si["bpm"] < 150 else si["bpm"] / 2
    for i in picks:
        c = fine_align(fo, fi, s, a, xl, i / fps + a, span=30.0 / pulse)
        m = seam_metrics(xo, fo, xi, fi, si, c)
        res.append(dict({"C": round(float(c), 4), "score": round(float(score[i]), 3)}, **m))
    return res


def _fine_peaks(f: Feats, t0: float, t1: float, thr: float) -> np.ndarray:
    fps = SR / FINE_HOP
    o = f.fine
    i0, i1 = max(1, int(t0 * fps)), min(len(o) - 1, int(t1 * fps))
    return np.array([i / fps for i in range(i0, i1) if o[i] > o[i - 1] and o[i] >= o[i + 1] and o[i] > thr])


def _fit_grid(p: np.ndarray, ref: float, step: float) -> tuple:
    """Least-squares eighth-note grid through onset peaks p (step: a first
    guess of the eighth): the eighth and the grid point nearest ref."""
    k = np.round((p - ref) / step)
    a = np.vstack([k, np.ones_like(k)]).T
    per, t0 = np.linalg.lstsq(a, p, rcond=None)[0]
    return float(per), float(t0)


def grid_join(name: str, c: float = 0.0) -> dict:
    """Beat check for a join at c (default: the pinned C), for songs whose
    opening is too unlike the song around the join for fine_align (the Act 3
    songs: a sparse intro against a busy late section). Two estimates of
    where the song's eighth-note grid and the opening's meet: the eighths of
    a DP beat track on the 2.5 ms onset envelope (the beat nearest the join
    and the one nearest S), and least-squares grids through the strong onset
    peaks of the 2.5 to 3.5 s before the blend and after S (windows placed
    from the tracked eighths, so they do not move with c). The two can differ
    by 10 to 50 ms in a busy passage; the pick goes between them, and for a
    hit blend a few ms earlier when the opening is the slower of the two, so
    the offset is smallest on the first beats, where the old song is still
    loud."""
    spec = TRACKS[name]
    c = c or spec["C"]
    s, a = spec["S"], spec["a"]
    f = Feats(decode(os.path.join(SRC, spec["src"])))
    beats = track_beats(f.fine, 2 * spec.get("pulse", spec["bpm"]), hop=FINE_HOP)
    bc = float(beats[np.argmin(np.abs(beats - c))])
    bs = float(beats[np.argmin(np.abs(beats - s))])
    e_song = float(np.mean(np.diff(beats[(beats > bc - 4.0) & (beats <= bc)])))
    e_open = float(np.mean(np.diff(beats[(beats >= bs) & (beats < bs + 4.0)])))
    song, opening = [], []
    for thr in (3.0, 4.0, 5.0):
        for win in (2.5, 3.5):
            p = _fine_peaks(f, bc - a - win, bc - a + 0.05, thr)
            q = _fine_peaks(f, bs + 0.25, bs + win, thr)
            if len(p) >= 4 and len(q) >= 4:
                song.append(_fit_grid(p, bc, e_song)[1])
                opening.append(_fit_grid(q, bs, e_open)[1])
    return {"name": name, "C": c, "tracked_eighth_at_join": round(bc, 4), "tracked_eighth_at_S": round(bs, 4),
            "meet_tracked": round(s + bc - bs, 4), "meet_fitted": round(s + float(np.median(song)) - float(np.median(opening)), 4),
            "song_bpm_at_join": round(30.0 / e_song, 1), "opening_bpm": round(30.0 / e_open, 1)}


def check(names: list) -> list:
    """Seam metrics of the pinned joins, plus the twin and wrap of each built file."""
    out = []
    d = twin_s()
    for name in names:
        spec = TRACKS[name]
        x = decode(os.path.join(SRC, spec["src"]))
        f = Feats(x)
        m = seam_metrics(x, f, x, f, spec, spec["C"])
        path = os.path.join(DST, name + ".ogg")
        if os.path.exists(path):
            y = decode(path)
            with open(path + ".import", encoding="utf-8") as fh:
                off = sec(float(re.search(r"loop_offset=([\d.]+)", fh.read()).group(1)))
            dn = sec(d)
            a_end, b_end = y[len(y) - dn:], y[off - dn:off]
            m["twin_match_db"] = round(float(20 * np.log10(np.sqrt(((a_end - b_end) ** 2).mean()) /
                                                           (np.sqrt((b_end ** 2).mean()) + 1e-12))), 1)
            m["wrap_step"] = round(float(np.abs(y[off] - y[-1]).max()), 4)
            m["typical_step"] = round(float(np.percentile(np.abs(np.diff(y[:, 0])), 99.9)), 4)
        out.append(dict({"name": name}, **m))
    return out


def main(argv: list) -> None:
    if argv[:1] == ["--search"]:
        for name in argv[1:]:
            print(name)
            for r in search(name):
                print("  " + json.dumps(r))
        return
    if argv[:1] == ["--search-transition"]:
        for name in argv[1:]:
            print(name)
            for r in search_transition(name):
                print("  " + json.dumps(r))
        return
    if argv[:1] == ["--grid"]:
        print(json.dumps(grid_join(argv[1], float(argv[2]) if len(argv) > 2 else 0.0)))
        return
    if argv[:1] == ["--check"]:
        print(json.dumps(check(argv[1:] or list(TRACKS)), indent=1))
        return
    names = argv or list(TRACKS)
    d = twin_s()
    built = {n: build_track(n, TRACKS[n], d) for n in TRACKS if n in names or any(
        n in (t["from"], t["to"]) for t in TRANSITIONS.values() if set(names) & {t["from"], t["to"]})}
    trans = {}
    for tname, t in TRANSITIONS.items():
        if t["from"] in built and t["to"] in built:
            trans[tname] = build_transition(tname, t, d, built)
    if trans:
        write_cue_data(built, trans)
    rows = [{k: v for k, v in r.items() if not k.startswith("_")} for r in built.values()]
    print(json.dumps({"tracks": rows, "transitions": list(trans.values())}, indent=1))


if __name__ == "__main__":
    main(sys.argv[1:])
