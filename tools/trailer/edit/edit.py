#!/usr/bin/env python3
"""Trailer conform: renders each EDL shot from the captured Godot movies,
joins them, lays the music bed and game sound, and overlays the title cards.

usage: python3 edit.py [--shots-only] [--from i] [--preview]
Times are in seconds. A shot: src, at (source in point), dur (on the
timeline), z0/z1 zoom (1 = whole frame), c0/c1 focus centre in source px
(1920x1080), speed, sfx (game sound gain in dB, None = mute).
"""
import json, subprocess, sys, os

CAP = os.environ.get("TRAILER_CAP", "/tmp/cap")  # Movie Maker captures (.avi) and track CSVs
MUSIC = os.path.join(os.path.dirname(os.path.abspath(__file__)), "../../../assets/audio/music/source")
OUT = os.environ.get("TRAILER_OUT", "/tmp/trailer-build")
FPS = 30
os.makedirs(OUT, exist_ok=True)

from edl import SHOTS, MUSIC_BED, TOTAL  # noqa: E402


def sh(cmd):
    r = subprocess.run(cmd, shell=True, capture_output=True, text=True)
    if r.returncode != 0:
        print(r.stderr[-3000:])
        raise SystemExit(cmd)
    return r.stdout


def load_track(src):
    import numpy as np
    rows = [l.split(",") for l in open(f"{CAP}/{src}.csv").read().split("\n")[1:] if l.strip()]
    return np.array([[float(v) for v in r[1:]] for r in rows])


def smooth(a, k):
    """Zero-lag exponential smoothing (forward then backward)."""
    import numpy as np
    out = a.copy()
    for rng in (range(1, len(a)), range(len(a) - 2, -1, -1)):
        for j in rng:
            prev = j - 1 if rng.step == 1 else j + 1
            out[j] = out[prev] + k * (out[j] - out[prev])
    return out


def tracked_frames(s):
    """Per-frame (zoom, cx, cy) for a shot that follows the player."""
    import numpy as np
    n = round(s["dur"] * FPS)
    f0 = round(s["at"] * FPS)
    tr = load_track(s["src"])
    seg = tr[max(0, f0 - 15): f0 + n + 15]
    px, py, ex, ey = seg[:, 0].copy(), seg[:, 1].copy(), seg[:, 2], seg[:, 3]
    valid = px >= 0
    if not valid.any():
        raise SystemExit(f"no track for {s}")
    idx = np.arange(len(px))
    px = np.interp(idx, idx[valid], px[valid]); py = np.interp(idx, idx[valid], py[valid])
    lean = s.get("lean", 0.3)
    near = (ex >= 0) & (np.abs(ex - px) < s.get("lean_px", 700))
    tx = np.where(near, px + lean * (ex - px), px)
    tx = smooth(tx, s.get("k", 0.08)); ty = smooth(py, s.get("k", 0.08) * 0.6)
    off = f0 - max(0, f0 - 15)
    tx, ty = tx[off:off + n], ty[off:off + n]
    z0, z1 = s.get("z0", 2.0), s.get("z1", s.get("z0", 2.0))
    p = np.linspace(0, 1, n); p = p * p * (3 - 2 * p)
    z = z0 + (z1 - z0) * p
    feet = s.get("feet", 0.8)
    cx = tx + s.get("dx", 0)
    cy = ty + (0.5 - feet) * 1080 / z
    return z, cx, cy


def render_tracked(i, s):
    import numpy as np
    out = f"{OUT}/shot_{i:02d}.mp4"
    n = round(s["dur"] * FPS)
    z, cx, cy = tracked_frames(s)
    grade = grade_of(s)
    shake = s.get("shake", 0)
    dec = subprocess.Popen(f"ffmpeg -v error -ss {s['at']} -i {CAP}/{s['src']}.avi -frames:v {n} -f rawvideo -pix_fmt rgb24 -",
                           shell=True, stdout=subprocess.PIPE)
    sfx = s.get("sfx")
    a_src = (f"-ss {s['at']} -t {s['dur'] + 0.1} -i {CAP}/{s['src']}.avi" if sfx is not None
             else f"-f lavfi -t {s['dur']} -i anullsrc=r=48000:cl=stereo")
    af = f"-af \"volume={sfx}dB,apad\"" if sfx is not None else ""
    enc = subprocess.Popen(f"ffmpeg -v error -y -f rawvideo -pix_fmt rgb24 -s 1920x1080 -r {FPS} -i - {a_src} "
                           f"-vf \"{grade},format=yuv420p\" {af} -map 0:v -map 1:a -t {s['dur']} "
                           f"-c:v libx264 -preset veryfast -crf 14 -c:a pcm_s16le -ar 48000 -ac 2 {out}",
                           shell=True, stdin=subprocess.PIPE)
    W, H = 1920, 1080
    for j in range(n):
        buf = dec.stdout.read(W * H * 3)
        if len(buf) < W * H * 3:
            buf = last
        last = buf
        fr = np.frombuffer(buf, np.uint8).reshape(H, W, 3)
        zz = z[j]; w, h = W / zz, H / zz
        top = s.get("top", 95)   # keep the HUD's wave counter out of frame
        sx = shake * np.sin(j / FPS * 61) / zz; sy = shake * np.cos(j / FPS * 53) / zz
        x0 = min(max(cx[j] - w / 2 + sx, 0), W - w); y0 = min(max(cy[j] - h / 2 + sy, top), H - h)
        xs = np.clip((x0 + (np.arange(W) + 0.5) / zz).astype(int), 0, W - 1)
        ys = np.clip((y0 + (np.arange(H) + 0.5) / zz).astype(int), 0, H - 1)
        enc.stdin.write(fr[ys][:, xs].tobytes())
    enc.stdin.close(); enc.wait(); dec.kill()
    return out


def grade_of(s):
    grade = s.get("grade", "eq=gamma=1.10:saturation=1.12:contrast=1.04")
    if grade == "cellar":
        grade = ("curves=all='0/0.035 0.18/0.25 0.5/0.58 1/1',"
                 "colorbalance=rs=0.05:gs=0.01:bs=-0.04:rm=0.03:bm=-0.02,eq=saturation=1.15")
    return grade


def render_shot(i, s):
    if s.get("track"):
        return render_tracked(i, s)
    out = f"{OUT}/shot_{i:02d}.mp4"
    speed = s.get("speed", 1.0)
    src_dur = s["dur"] * speed
    z0, z1 = s.get("z0", 1.0), s.get("z1", s.get("z0", 1.0))
    c0 = s.get("c0", [960, 540]); c1 = s.get("c1", c0)
    d = s["dur"]
    # progress p in [0,1] over the shot (smoothstep), zoom and centre interpolated.
    p = f"(min(t/{d},1))"
    ps = f"({p}*{p}*(3-2*{p}))" if s.get("ease", True) else p
    z = f"({z0}+({z1}-{z0})*{ps})"
    cx = f"({c0[0]}+({c1[0]}-{c0[0]})*{ps})"
    cy = f"({c0[1]}+({c1[1]}-{c0[1]})*{ps})"
    grade = grade_of(s)
    shake = s.get("shake", 0)
    vf = [
        f"setpts=(PTS-STARTPTS)/{speed}",
        f"fps={FPS}",
        f"scale=w='trunc(1920*{z}/2)*2':h='trunc(1080*{z}/2)*2':eval=frame:flags=neighbor",
        f"crop=1920:1080:x='clip({cx}*{z}-960+{shake}*sin(t*61),0,iw-1920)':y='clip({cy}*{z}-540+{shake}*cos(t*53),0,ih-1080)'",
        grade,
        "format=yuv420p",
    ]
    if s.get("fadein"):
        vf.append(f"fade=t=in:st=0:d={s['fadein']}")
    sfx = s.get("sfx")
    af = f"atrim=0:{src_dur},asetpts=PTS-STARTPTS,atempo={speed},volume={sfx}dB" if sfx is not None else None
    a_in = "" if sfx is not None else f"-f lavfi -t {d} -i anullsrc=r=48000:cl=stereo"
    amap = "-map 0:a" if sfx is not None else "-map 1:a"
    cmd = (f"ffmpeg -v error -y -ss {s['at']} -t {src_dur + 0.1} -i {CAP}/{s['src']}.avi {a_in} "
           f"-vf \"{','.join(vf)}\" " + (f"-af \"{af},apad\" " if af else "") +
           f"-map 0:v {amap} -t {d} -c:v libx264 -preset veryfast -crf 14 -c:a pcm_s16le -ar 48000 -ac 2 {out}")
    sh(cmd)
    return out


def main():
    args = sys.argv[1:]
    start = int(args[args.index("--from") + 1]) if "--from" in args else 0
    t = 0.0
    for i, s in enumerate(SHOTS):
        if i >= start:
            render_shot(i, s)
        t += s["dur"]
    print(f"shots total {t:.2f}s (target {TOTAL:.2f})")
    with open(f"{OUT}/list.txt", "w") as f:
        for i in range(len(SHOTS)):
            f.write(f"file 'shot_{i:02d}.mp4'\n")
    sh(f"ffmpeg -v error -y -f concat -safe 0 -i {OUT}/list.txt -c:v copy -c:a pcm_s16le {OUT}/cut.mkv")
    if "--shots-only" in args:
        return
    # Music bed: segments joined with tiny fades on every seam.
    parts, filt = [], []
    for k, (name, a, b, gain) in enumerate(MUSIC_BED):
        parts.append(f"-i {MUSIC}/{name}.mp3")
        filt.append(f"[{k}:a]atrim={a}:{b},asetpts=PTS-STARTPTS,aresample=48000,volume={gain}dB,"
                    f"afade=t=in:d=0.02,afade=t=out:st={b - a - 0.03}:d=0.03[m{k}]")
    filt.append("".join(f"[m{k}]" for k in range(len(MUSIC_BED))) + f"concat=n={len(MUSIC_BED)}:v=0:a=1,afade=t=out:st={TOTAL - 2.2}:d=2.2[bed]")
    sh(f"ffmpeg -v error -y {' '.join(parts)} -filter_complex \"{';'.join(filt)}\" -map [bed] -ac 2 {OUT}/bed.wav")
    # Overlay frames (rendered by render_overlay.mjs into build/ov).
    sh(f"ffmpeg -v error -y -i {OUT}/cut.mkv -framerate {FPS} -i {OUT}/ov/ov_%05d.png -i {OUT}/bed.wav "
       f"-filter_complex \"[0:v][1:v]overlay=shortest=0:eof_action=pass,format=yuv420p[v];"
       f"[0:a]volume=-3dB[g];[2:a][g]amix=inputs=2:duration=first:normalize=0,"
       f"loudnorm=I=-14:TP=-1.5:LRA=11[a]\" -map [v] -map [a] -t {TOTAL} "
       f"-c:v libx264 -preset slow -crf 16 -profile:v high -pix_fmt yuv420p -movflags +faststart "
       f"-c:a aac -b:a 256k -ar 48000 {OUT}/last-orders-trailer.mp4")
    print("wrote", f"{OUT}/last-orders-trailer.mp4")


if __name__ == "__main__":
    main()
