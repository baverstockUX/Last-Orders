import numpy as np
from PIL import Image
MASTER = """0E0A12 1C1622 2E2536 463B4F 6A5E6E 988C94 CBBFB8 F4EDE1
3A1F1A 5C3324 85502F B07444 D9A066 F2CF8C
4A1420 7A1F2B B3322F E0602F F7A13B FFE27A
142033 1F3550 2F5470 4C7F94 7FB3B8 C2E3DC
25381F 4F6B2E 94B04A 3D2459 6B3F8C A574C9""".split()
RAMPS = {
    "H": "2A140F 5E2A12 A84A18 E07B23 FFB54D FFE8B0".split(),
    "M": "1B1A10 36341C 5C5A2A 8A8638 B8B254 DCD98E".split(),
    "T": "08181C 0F3036 175058 23787A 4FA9A0 A6E0CC".split(),
    "V": "1A0B1E 3A1238 631C55 8E2C6E C04F8A F08CB4".split(),
}
NAMES = dict(zip(MASTER, "N1 N2 N3 N4 N5 N6 N7 N8 W1 W2 W3 W4 W5 W6 F1 F2 F3 F4 F5 F6 C1 C2 C3 C4 C5 C6 L1 L2 L3 A1 A2 A3".split()))
for k, v in RAMPS.items():
    for i, h in enumerate(v):
        NAMES[h] = "%s%d" % (k, i + 1)
HEX = {v: k for k, v in NAMES.items()}

def rgb(h):
    return tuple(int(h[i:i + 2], 16) for i in (0, 2, 4))

def pal(ramp=None):
    return [rgb(h) for h in MASTER + (RAMPS[ramp] if ramp else [])]

def srgb_to_lab(a):
    a = a.astype(float) / 255.0
    a = np.where(a > 0.04045, ((a + 0.055) / 1.055) ** 2.4, a / 12.92)
    m = np.array([[0.4124, 0.3576, 0.1805], [0.2126, 0.7152, 0.0722], [0.0193, 0.1192, 0.9505]])
    xyz = a @ m.T / np.array([0.95047, 1.0, 1.08883])
    f = np.where(xyz > 0.008856, np.cbrt(xyz), 7.787 * xyz + 16 / 116)
    L = 116 * f[..., 1] - 16
    A = 500 * (f[..., 0] - f[..., 1]); B = 200 * (f[..., 1] - f[..., 2])
    return np.stack([L, A, B], -1)

def quant(arr, ramp=None, allowed=None):
    """arr HxWx3 uint8 -> HxWx3 nearest palette colour (CIELAB)."""
    p = np.array(pal(ramp) if allowed is None else [rgb(HEX[n]) for n in allowed], np.uint8)
    lp = srgb_to_lab(p[None])[0]
    la = srgb_to_lab(arr)
    d = ((la[..., None, :] - lp[None, None]) ** 2).sum(-1)
    return p[np.argmin(d, -1)]

INK = rgb("0E0A12")
