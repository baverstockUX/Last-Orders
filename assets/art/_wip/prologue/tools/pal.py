"""Palette names for the prologue scripts (art bible 4.1 master 32, 4.2 H ramp)
and small drawing helpers shared by the hand-drawn layers."""
import numpy as np

HEXES = {
    "N1": "0E0A12", "N2": "1C1622", "N3": "2E2536", "N4": "463B4F", "N5": "6A5E6E",
    "N6": "988C94", "N7": "CBBFB8", "N8": "F4EDE1",
    "W1": "3A1F1A", "W2": "5C3324", "W3": "85502F", "W4": "B07444", "W5": "D9A066", "W6": "F2CF8C",
    "F1": "4A1420", "F2": "7A1F2B", "F3": "B3322F", "F4": "E0602F", "F5": "F7A13B", "F6": "FFE27A",
    "C1": "142033", "C2": "1F3550", "C3": "2F5470", "C4": "4C7F94", "C5": "7FB3B8", "C6": "C2E3DC",
    "L1": "25381F", "L2": "4F6B2E", "L3": "94B04A", "A1": "3D2459", "A2": "6B3F8C", "A3": "A574C9",
    "H1": "2A140F", "H2": "5E2A12", "H3": "A84A18", "H4": "E07B23", "H5": "FFB54D", "H6": "FFE8B0",
}
RGB = {k: tuple(int(v[i:i + 2], 16) for i in (0, 2, 4)) for k, v in HEXES.items()}
NAME = {v: k for k, v in RGB.items()}
MASTER = [k for k in HEXES if k[0] != "H"]


def rgba(name):
    return RGB[name] + (255,)


def canvas(w, h):
    return np.zeros((h, w, 4), np.uint8)


def put(a, x, y, name):
    h, w = a.shape[:2]
    if 0 <= x < w and 0 <= y < h:
        a[y, x] = rgba(name)


def rect(a, x0, y0, x1, y1, name):
    """Fill [x0, x1) x [y0, y1), clipped."""
    h, w = a.shape[:2]
    x0, x1 = max(0, x0), min(w, x1)
    y0, y1 = max(0, y0), min(h, y1)
    if x0 < x1 and y0 < y1:
        a[y0:y1, x0:x1] = rgba(name)


def rows(a, x0, y0, art, key):
    """Stamp ASCII art: each char maps through key to a palette name; '.' or
    ' ' is skipped."""
    for dy, line in enumerate(art):
        for dx, ch in enumerate(line):
            if ch in key:
                put(a, x0 + dx, y0 + dy, key[ch])


def outline(a, name="N1", open_bottom=False):
    """1 px outline drawn on the transparent pixels round the shape
    (outside), 4-connected."""
    op = a[..., 3] > 0
    pad = np.pad(op, 1)
    nb = pad[:-2, 1:-1] | pad[2:, 1:-1] | pad[1:-1, :-2] | pad[1:-1, 2:]
    ring = nb & ~op
    if open_bottom:
        ring[-1, :] = False
    a[ring] = rgba(name)
    return a


def inner_outline(a, name="N1", open_bottom=True):
    """Recolour opaque pixels that touch transparency (inside edge)."""
    op = a[..., 3] > 0
    pad = np.pad(op, 1, constant_values=False)
    if open_bottom:
        pad[-1, :] = True
    edge = op & ~(pad[:-2, 1:-1] & pad[2:, 1:-1] & pad[1:-1, :-2] & pad[1:-1, 2:])
    a[edge] = rgba(name)
    return a


def isolated(a):
    """Mask of opaque pixels with no 4-neighbour of the same colour."""
    op = a[..., 3] == 255
    v = (a[..., 0].astype(np.int64) << 16) | (a[..., 1].astype(np.int64) << 8) | a[..., 2]
    v = np.where(op, v, -1)
    pad = np.pad(v, 1, constant_values=-2)
    same = (pad[:-2, 1:-1] == v) | (pad[2:, 1:-1] == v) | (pad[1:-1, :-2] == v) | (pad[1:-1, 2:] == v)
    return op & ~same


def sweep(a, passes=3, keep=None, wrap=False):
    """Orphan sweep: each isolated pixel takes the commonest colour among its
    opaque 4-neighbours (8-neighbours on a tie). keep: mask never changed.
    wrap: treat the left and right edges as joined (tileable strips)."""
    for _ in range(passes):
        iso = isolated(a) if not wrap else isolated_wrap(a)
        if keep is not None:
            iso &= ~keep
        ys, xs = np.nonzero(iso)
        if not len(ys):
            break
        h, w = a.shape[:2]
        src = a.copy()
        for y, x in zip(ys, xs):
            cnt = {}
            for dy, dx, wt in ((1, 0, 2), (-1, 0, 2), (0, 1, 2), (0, -1, 2), (1, 1, 1), (1, -1, 1), (-1, 1, 1), (-1, -1, 1)):
                ny, nx = y + dy, x + dx
                if wrap:
                    nx %= w
                if 0 <= ny < h and 0 <= nx < w and src[ny, nx, 3] == 255:
                    k = tuple(src[ny, nx])
                    cnt[k] = cnt.get(k, 0) + wt
            if cnt:
                a[y, x] = max(cnt.items(), key=lambda kv: kv[1])[0]
            else:
                a[y, x] = 0
    return a


def isolated_wrap(a):
    b = np.concatenate([a[:, -1:], a, a[:, :1]], 1)
    return isolated(b)[:, 1:-1]


def census(a, ramp_ok=("H",)):
    """Colour names used (opaque only) and the count of off-palette pixels."""
    op = a[..., 3] == 255
    cols, counts = np.unique(a[..., :3][op].reshape(-1, 3), axis=0, return_counts=True)
    out, off = {}, 0
    for c, n in zip(map(tuple, cols), counts):
        nm = NAME.get(c)
        if nm is None or (nm[0] == "H" and "H" not in ramp_ok):
            off += int(n)
        else:
            out[nm] = int(n)
    return out, off
