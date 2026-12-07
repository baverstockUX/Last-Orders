"""Evidence plots for the music loops (needs matplotlib; the build does not).

For each track it draws the loop seam as the player hears it:

  before  the old file (if a copy is given with --old DIR) as the web build
          played it: the file's end, the restart gap, then the file's start
          again (Godot 4.7's web samples ignore loop_offset).
  after   the new file around its musical join (the baked blend) and around
          its wrap (the last D seconds into loop_offset), with the level
          (50 ms RMS), the waveform, and the onset envelopes of the two
          blended passages so the beats can be checked by eye.

Usage (from the repo root):
  python3 -I tools/audio/music_loop_plots.py OUT_DIR [--old DIR] [names...]
  python3 -I tools/audio/music_loop_plots.py OUT_DIR --join NAME C   (one candidate)

NAME may be a track or a song change (music_loops.TRANSITIONS).
"""
import os
import re
import sys

import numpy as np

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import music_loops as ml  # noqa: E402

import matplotlib  # noqa: E402

matplotlib.use("Agg")
import matplotlib.pyplot as plt  # noqa: E402

SR = ml.SR


def rms_db(x: np.ndarray, win: float = 0.05) -> tuple:
    m = x.mean(1) if x.ndim == 2 else x
    w = int(win * SR)
    n = len(m) // w
    r = 20 * np.log10(np.sqrt((m[:n * w].reshape(n, w) ** 2).mean(1)) + 1e-9)
    return (np.arange(n) + 0.5) * win, r


def import_offset(path: str) -> float:
    with open(path + ".import", encoding="utf-8") as f:
        return float(re.search(r"loop_offset=([\d.]+)", f.read()).group(1))


def web_restart(y: np.ndarray, gap_s: float, span: float) -> np.ndarray:
    """The old web behaviour: the end of the file, a gap, the start again."""
    n = int(span * SR)
    return np.concatenate([y[-n:], np.zeros((int(gap_s * SR), 2), np.float32), y[:n]])


def plot_join(ax_w, ax_r, ax_o, spec: dict, c: float, xo: np.ndarray, fo: "ml.Feats", xi: np.ndarray,
              fi: "ml.Feats", title: str) -> None:
    """The join at c in the song being left (xo, fo) into the opening of spec's
    song (xi, fi): the same song for a loop, the next song for a change."""
    s, a, xl = spec["S"], spec["a"], spec["X"]
    pre, post = 6.0, 6.0
    out = xo[ml.sec(c - a - pre):ml.sec(c - a)]
    mix = ml.blend(xo[ml.sec(c - a):ml.sec(c - a + xl)], xi[ml.sec(s - a):ml.sec(s - a + xl)], spec.get("shape", "power"))
    after = xi[ml.sec(s - a + xl):ml.sec(s - a + xl + post)]
    y = np.concatenate([out, mix, after])
    t = np.arange(len(y)) / SR - pre
    ax_w.plot(t[::8], y.mean(1)[::8], lw=0.3, color="#555")
    ax_w.axvspan(0, xl, color="#e8b04a", alpha=0.25)
    ax_w.set_title(title, fontsize=9)
    ax_w.set_ylabel("wave")
    tr, rr = rms_db(y)
    ax_r.plot(tr - pre, rr, lw=0.8, color="#222", label="loop as heard")
    # the two passages unblended, for reference
    ta, ra = rms_db(xo[ml.sec(c - a - pre):ml.sec(c - a + xl + post)])
    tb, rb = rms_db(xi[max(0, ml.sec(s - a - pre)):ml.sec(s - a + xl + post)])
    off_b = (s - a) - max(0.0, s - a - pre)
    ax_r.plot(ta - pre, ra, lw=0.5, color="#3b6fb6", alpha=0.6, label="song past the join")
    ax_r.plot(tb - off_b, rb, lw=0.5, color="#c8642a", alpha=0.6, label="opening")
    ax_r.axvspan(0, xl, color="#e8b04a", alpha=0.25)
    ax_r.set_ylim(-50, -5)
    ax_r.set_ylabel("dB (50 ms)")
    ax_r.legend(fontsize=6, loc="lower left")
    fps = SR / ml.FINE_HOP
    i0 = int((c - a - 3) * fps)
    i1 = int((c - a + xl + 3) * fps)
    j0 = int((s - a - 3) * fps)
    to = np.arange(i0, i1) / fps - (c - a)
    ax_o.plot(to, fo.fine[i0:i1], lw=0.5, color="#3b6fb6", label="song past the join")
    tj = np.arange(max(0, j0), max(0, j0) + (i1 - i0)) / fps - (s - a)
    ax_o.plot(tj, -fi.fine[max(0, j0):max(0, j0) + (i1 - i0)], lw=0.5, color="#c8642a", label="opening (flipped)")
    ax_o.axvspan(0, xl, color="#e8b04a", alpha=0.25)
    ax_o.set_xlim(-3, xl + 3)
    ax_o.set_ylabel("onsets")
    ax_o.set_xlabel("seconds from the start of the blend")
    ax_o.legend(fontsize=6, loc="lower left")


def plot_wrap(ax, path: str, d: float) -> None:
    y = ml.decode(path)
    off = int(round(import_offset(path) * SR))
    span = 2.0
    seq = np.concatenate([y[-int(span * SR):], y[off:off + int(span * SR)]])
    t = np.arange(len(seq)) / SR - span
    ax.plot(t[::4], seq.mean(1)[::4], lw=0.3, color="#555")
    tr, rr = rms_db(seq, 0.02)
    ax2 = ax.twinx()
    ax2.plot(tr - span, rr, lw=0.8, color="#b03030")
    ax2.set_ylim(-50, -5)
    ax.axvline(0, color="#b03030", lw=0.6, ls="--")
    ax.set_title("wrap: last %.0f s of the file into loop_offset (identical twin audio); 20 ms RMS in red" % span,
                 fontsize=8)


def plot_before(ax, path: str) -> None:
    y = ml.decode(path)
    seq = web_restart(y, 0.011, 4.0)
    t = np.arange(len(seq)) / SR - 4.0
    tr, rr = rms_db(seq, 0.01)
    ax.plot(t[::8], seq.mean(1)[::8], lw=0.3, color="#555")
    ax2 = ax.twinx()
    ax2.plot(tr - 4.0, rr, lw=0.8, color="#b03030")
    ax2.set_ylim(-90, -5)
    ax.set_title("before (web): old file end, 11 ms gap, then the file start again; 10 ms RMS in red", fontsize=8)


def track_figure(name: str, out_dir: str, old_dir: str = "", c_override: float = 0.0) -> str:
    spec = dict(ml.TRACKS[name])
    if c_override:
        spec["C"] = c_override
    x = ml.decode(os.path.join(ml.SRC, spec["src"]))
    f = ml.Feats(x)
    rows = 3 + (1 if old_dir else 0) + (0 if c_override else 1)
    fig, axes = plt.subplots(rows, 1, figsize=(12, 2.0 * rows + 0.6))
    k = 0
    if old_dir and os.path.exists(os.path.join(old_dir, name + ".ogg")):
        plot_before(axes[k], os.path.join(old_dir, name + ".ogg"))
        k += 1
    plot_join(axes[k], axes[k + 1], axes[k + 2], spec, spec["C"], x, f, x, f,
              "%s after: join C=%.3f s into the opening S=%.3f s (pre-roll %.2f s), %.2f s %s blend shaded"
              % (name, spec["C"], spec["S"], spec["a"], spec["X"], spec.get("shape", "power")))
    k += 3
    if not c_override:
        plot_wrap(axes[k], os.path.join(ml.DST, name + ".ogg"), ml.twin_s())
    fig.tight_layout()
    path = os.path.join(out_dir, "%s%s.png" % (name, "_C%.3f" % c_override if c_override else ""))
    fig.savefig(path, dpi=80)
    plt.close(fig)
    return path


def transition_figure(name: str, out_dir: str, c_override: float = 0.0) -> str:
    """A song change: the old song up to the exit join, the blend into the new
    song's opening, and on (the transition file's audio, before gain)."""
    t = ml.TRANSITIONS[name]
    so, si = ml.TRACKS[t["from"]], ml.TRACKS[t["to"]]
    c = c_override or t["C"]
    xo, xi = ml.decode(os.path.join(ml.SRC, so["src"])), ml.decode(os.path.join(ml.SRC, si["src"]))
    fo, fi = ml.Feats(xo), ml.Feats(xi)
    fig, axes = plt.subplots(3, 1, figsize=(12, 6.6))
    plot_join(axes[0], axes[1], axes[2], si, c, xo, fo, xi, fi,
              "%s: %s at %.3f s into %s's opening S=%.3f s, %.2f s %s blend shaded"
              % (name, t["from"], c, t["to"], si["S"], si["X"], si.get("shape", "power")))
    fig.tight_layout()
    path = os.path.join(out_dir, "%s%s.png" % (name, "_C%.3f" % c_override if c_override else ""))
    fig.savefig(path, dpi=80)
    plt.close(fig)
    return path


def main(argv: list) -> None:
    out_dir = argv[0]
    os.makedirs(out_dir, exist_ok=True)
    if len(argv) > 1 and argv[1] == "--join":
        if argv[2] in ml.TRANSITIONS:
            print(transition_figure(argv[2], out_dir, float(argv[3])))
        else:
            print(track_figure(argv[2], out_dir, "", float(argv[3])))
        return
    old = ""
    rest = argv[1:]
    if rest[:1] == ["--old"]:
        old, rest = rest[1], rest[2:]
    for name in rest or list(ml.TRACKS) + list(ml.TRANSITIONS):
        if name in ml.TRANSITIONS:
            print(transition_figure(name, out_dir))
        else:
            print(track_figure(name, out_dir, old))


if __name__ == "__main__":
    main(sys.argv[1:])
