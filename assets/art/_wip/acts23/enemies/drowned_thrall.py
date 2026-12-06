"""Drowned Thrall (Act 2 normal, 46 px; art bible 3: long dragging arms).

A drowned deckhand still wearing a broken manacle: bloated cold skin
(Frost-blue C ramp), a rotted sailcloth wrap (Drowned Teal), weed in the
hair and over the shoulder (Moss), an iron cuff (neutrals). Hunched, head
jutting forward below the hump, arms long enough to drag the knuckles.
Tell: both arms swing up and back over the hump (0.55 s), claws glint.
"""
import pix
from enemies.rig import ik, glint, smear

SPEC = {"cell": (96, 80), "anchor": [48, 79], "tier": "normal", "ramp": "T", "prefix": "enemy_drowned-thrall"}

SKIN = pix.Mat(["N4", "N5", "N6", "N7"], line="N3", light=0.3, shadow=0.3)
RAG = pix.Mat(["T1", "T2", "T3", "T4"], line="T1", light=0.2, shadow=0.3)
WEED = pix.Mat(["L1", "L1", "L2", "L2"], line="L1", light=0.3, shadow=0.0, hl=False, side=False)
HAIR = pix.Mat(["T1", "T1", "T2", "T3"], line="T1", light=0.25, shadow=0.0, hl=False, side=False)
IRON = pix.Mat(["W1", "W2", "W3", "W4"], line="W1", light=0.34, shadow=0.3)
RIM = "T6"


def draw(p, flash=False, glint_on=False, smear_on=False):
    f = pix.Frame(96, 80)
    c = f.c
    bx, by = p.get("bx", 0), p.get("by", 0)
    lean = p.get("lean", 0)
    hip = (46 + bx, 61 + by)

    def body(pt):
        return pix.rot((pt[0] + bx, pt[1] + by), hip, lean)

    # back arm (behind everything)
    sb = body((44, 42))
    hb = p.get("hand_b", (57, 76))
    eb = ik(sb, hb, 16, 18, bend=p.get("bend_b", -1))
    m = c.capsule(sb, eb, 3.6, 3.0) | c.capsule(eb, hb, 3.0, 2.6)
    f.add(m, SKIN)
    claw(f, c, eb, hb, 4.0)
    # back leg
    kb = p.get("knee_b", (43, 69))
    fb = p.get("foot_b", (41, 77))
    f.add(c.capsule(add_(hip, (-3, 0)), (kb[0] + bx * 0.5, kb[1] + by * 0.5), 4, 3.2) | c.capsule((kb[0] + bx * 0.5, kb[1] + by * 0.5), fb, 3.2, 2.8), SKIN)
    f.add(c.ellipse(fb[0] + 1.5, fb[1] + 0.2, 3.6, 1.8), SKIN)
    # torso: hunched oval leaning forward
    tc = body((46, 47))
    torso = c.ellipse(tc[0], tc[1], 12.5, 14.5, rot=28 + lean)
    belly = c.ellipse(*body((49, 55)), 9, 7)
    f.add(torso | belly, SKIN)
    # rag wrap round the hips, ragged hem
    top_y = 52 + by
    pts = [body((33, 51)), body((50, 56)), body((58, 54)), body((58, 59)), body((56, 66)), body((53, 63)), body((50, 68)),
           body((47, 64)), body((43, 69)), body((40, 64)), body((36, 66)), body((34, 60))]
    f.add(c.poly(pts), RAG)
    # front leg
    kf = p.get("knee_f", (51, 69))
    ff = p.get("foot_f", (53, 77))
    f.add(c.capsule(add_(hip, (3, 1)), (kf[0] + bx * 0.5, kf[1] + by * 0.5), 4, 3.2) | c.capsule((kf[0] + bx * 0.5, kf[1] + by * 0.5), ff, 3.2, 2.8), SKIN)
    f.add(c.ellipse(ff[0] + 1.5, ff[1] + 0.2, 3.8, 1.8), SKIN)
    # moss weed clinging to the hump, barnacles on the shoulder
    f.add(c.ellipse(*body((38, 40)), 4.5, 2.2, rot=-40) | c.chain([body((36, 42)), body((35, 47)), body((36, 52))], [1.8, 1.4, 0.8]), WEED, shadow=0, rim=False)
    for (ax, ay) in [(44, 36), (47, 37), (45, 39)]:
        bx_, by_ = body((ax, ay))
        f.over(c.ellipse(bx_, by_, 1.3, 1.1), "N7")
        f.px(int(bx_), int(by_) + 1, "N5")
    # front arm
    sf = body((50, 44))
    hf = p.get("hand_f", (66, 76))
    ef = ik(sf, hf, 16, 18, bend=p.get("bend_f", -1))
    f.add(c.capsule(sf, ef, 3.8, 3.2) | c.capsule(ef, hf, 3.2, 2.8), SKIN)
    claw(f, c, ef, hf, 4.6)
    # manacle on the front wrist
    wx, wy = pix.lerp(ef, hf, 0.72)
    f.add(c.ellipse(wx, wy, 3.6, 3.6) & ~c.ellipse(wx, wy, 1.5, 1.5) | c.ellipse(wx, wy, 3.6, 3.6), IRON, shadow=0)
    # head jutting forward, jaw hanging
    hc = body(p.get("head", (61, 45)))
    jaw = p.get("jaw", 1.0)
    head = c.ellipse(hc[0], hc[1], 7.0, 6.4, rot=10)
    brow = c.ellipse(hc[0] + 2, hc[1] - 2.5, 5.6, 3.2)
    f.add(head | brow, SKIN)
    jw = c.poly([(hc[0] - 2, hc[1] + 2), (hc[0] + 6, hc[1] + 2 + jaw), (hc[0] + 5.5, hc[1] + 4.5 + jaw * 1.5), (hc[0] - 1, hc[1] + 5)])
    f.add(jw, SKIN, shadow=0)
    # open maw (dark), eyes
    mouth = c.poly([(hc[0] + 2, hc[1] + 2.5), (hc[0] + 6.2, hc[1] + 2.2 + jaw * 0.6), (hc[0] + 5.5, hc[1] + 3.5 + jaw * 1.1)])
    f.over(mouth & head, "T1")
    ex, ey = int(hc[0] + 3), int(hc[1] - 1)
    f.px(ex, ey, "F3")
    f.px(ex + 1, ey, "F3")
    # wet hair plastered over the skull, strands hanging past the jaw
    hx0, hy0 = p["head"]
    cap = c.ellipse(*body((hx0 - 3.5, hy0 - 3.5)), 4.2, 3.4, rot=-20)
    st1 = c.chain([body((hx0 - 5, hy0 - 3)), body((hx0 - 6.5, hy0 + 2)), body((hx0 - 6, hy0 + 8 + p.get("sway", 0)))], [2.0, 1.6, 0.9])
    st2 = c.chain([body((hx0 - 3, hy0 - 4)), body((hx0 - 4, hy0 + 1)), body((hx0 - 3.5, hy0 + 6 + p.get("sway", 0)))], [1.6, 1.3, 0.8])
    f.add(cap | st1 | st2, HAIR, shadow=0, rim=True)
    for (dx_, dy_) in p.get("drips", []):
        f.px(int(hc[0] + dx_), int(hc[1] + dy_), "T5", post=True)
        f.px(int(hc[0] + dx_), int(hc[1] + dy_ + 1), "T5", post=True)
    if glint_on:
        glint(f, int(hf[0] + 5), int(hf[1] - 2))
        glint(f, int(hb[0] + 4), int(hb[1] - 2))
    if smear_on:
        sm = smear(c, smear_on[0], smear_on[1], smear_on[2], smear_on[3], smear_on[4])
        f.post(sm & ~c.ellipse(*smear_on[0], smear_on[2] + 2, smear_on[2] + 2), "N7")
        f.post(sm & ~c.ellipse(*smear_on[0], smear_on[1] - 2, smear_on[1] - 2) & c.ellipse(*smear_on[0], smear_on[1], smear_on[1]), "N8")
    return f.render(rim_key=RIM, flash=flash)


def claw(f, c, e, h, r):
    """A big hand at h, fingers continuing the forearm direction e->h."""
    import math
    dx, dy = h[0] - e[0], h[1] - e[1]
    L = math.hypot(dx, dy) or 1
    ux, uy = dx / L, dy / L
    if h[1] > 73 and uy > 0.3:  # on the ground: fingers splay forward along the floor
        ux, uy = 1.0, 0.15
    palm = c.ellipse(h[0], h[1] - 0.5, r, r * 0.75)
    fing = c.empty()
    for k, sp in enumerate((-0.5, 0.0, 0.5)):
        vx = ux * math.cos(sp) - uy * math.sin(sp)
        vy = ux * math.sin(sp) + uy * math.cos(sp)
        tip = (h[0] + vx * (r + 3.2), h[1] + vy * (r + 3.2))
        fing |= c.capsule((h[0] + vx * r * 0.5, h[1] + vy * r * 0.5), tip, 1.6, 1.0)
    f.add(palm | fing, SKIN, shadow=0)


def add_(a, b):
    return (a[0] + b[0], a[1] + b[1])


BASE = {"head": (61, 45)}


def P(**kw):
    d = dict(BASE)
    d.update(kw)
    return d


def frames():
    out = {}
    # idle: slow breathing, jaw and arms sway 1 px
    out["idle"] = [draw(P(by=0, jaw=1.0, drips=[(4, 9)])), draw(P(by=1, jaw=1.4, head=(61, 45.6), sway=1, drips=[(4, 13)])),
                   draw(P(by=1, jaw=1.8, head=(61, 46), sway=1, drips=[(4, 18)])), draw(P(by=0, jaw=1.4, head=(61, 45.4), drips=[(4, 24)]))]
    # move: lurching shamble, knuckles drag
    mv = []
    cyc = [
        dict(by=0, foot_b=(38, 77), knee_b=(41, 69), foot_f=(56, 77), knee_f=(54, 69), hand_f=(68, 76), hand_b=(55, 77), lean=2),
        dict(by=1, foot_b=(41, 77), knee_b=(43, 70), foot_f=(54, 77), knee_f=(52, 70), hand_f=(66, 77), hand_b=(57, 77), lean=3),
        dict(by=-1, foot_b=(44, 75), knee_b=(46, 68), foot_f=(50, 77), knee_f=(50, 69), hand_f=(64, 77), hand_b=(59, 76), lean=1),
        dict(by=0, foot_b=(46, 77), knee_b=(47, 69), foot_f=(47, 77), knee_f=(47, 69), hand_f=(63, 77), hand_b=(61, 77), lean=2),
        dict(by=1, foot_b=(48, 77), knee_b=(49, 70), foot_f=(44, 76), knee_f=(46, 69), hand_f=(65, 77), hand_b=(59, 77), lean=3),
        dict(by=-1, foot_b=(50, 77), knee_b=(50, 69), foot_f=(41, 75), knee_f=(44, 68), hand_f=(67, 76), hand_b=(57, 76), lean=1),
    ]
    for q in cyc:
        mv.append(draw(P(**q)))
    out["move"] = mv
    # windup: crouch, arms swing up and back over the hump
    w0 = P(by=2, lean=-4, hand_f=(60, 70), hand_b=(52, 72), jaw=1.5)
    w1 = P(by=1, lean=-10, hand_f=(50, 40), hand_b=(44, 42), bend_f=1, bend_b=1, jaw=2.0)
    w2 = P(by=0, lean=-14, hand_f=(38, 24), hand_b=(32, 28), bend_f=1, bend_b=1, jaw=2.5)
    out["windup"] = [draw(w0, flash=True), draw(w1, flash=True), draw(w2), draw(w2, glint_on=True)]
    # attack: swipe down and forward with a smear, follow-through, recover
    a0 = P(by=-1, lean=14, hand_f=(84, 52), hand_b=(78, 58), jaw=2.5, head=(62, 45))
    a1 = P(by=1, lean=18, hand_f=(86, 72), hand_b=(80, 75), jaw=2.0)
    a2 = P(by=1, lean=10, hand_f=(76, 76), hand_b=(70, 77), jaw=1.5)
    a3 = P(by=0, lean=4, hand_f=(70, 76), hand_b=(62, 77), jaw=1.2)
    out["attack"] = [draw(a0, smear_on=((56, 46), 34, 26, 290, 50)), draw(a1, smear_on=((58, 48), 34, 26, 330, 90)), draw(a2), draw(a3)]
    # hurt: recoil back, stagger
    out["hurt"] = [draw(P(bx=-3, by=0, lean=-12, hand_f=(60, 74), hand_b=(52, 75), jaw=2.6)),
                   draw(P(bx=-2, by=1, lean=-6, hand_f=(62, 76), hand_b=(54, 77), jaw=2.0))]
    # death: buckle, kneel, topple forward, lie face down
    d = []
    d.append(draw(P(bx=-2, lean=-10, hand_f=(58, 72), hand_b=(50, 74), jaw=2.6)))
    d.append(draw(P(by=4, lean=4, knee_f=(53, 73), foot_f=(50, 77), knee_b=(44, 73), foot_b=(38, 77), hand_f=(64, 77), hand_b=(58, 77), jaw=2.2)))
    d.append(draw(P(by=8, lean=16, knee_f=(54, 75), foot_f=(46, 77), knee_b=(45, 75), foot_b=(36, 77), hand_f=(70, 77), hand_b=(62, 77), jaw=2.0)))
    d.append(draw(P(by=12, lean=34, knee_f=(52, 76), foot_f=(42, 77), knee_b=(44, 76), foot_b=(34, 77), hand_f=(76, 77), hand_b=(68, 77), jaw=1.5)))
    for k in range(3):
        d.append(lying(k))
    out["death"] = d
    return out


def lying(k):
    """Face-down heap; the last frames settle (no motion on the hold frame)."""
    f = pix.Frame(96, 80)
    c = f.c
    sink = min(k, 1)
    body_m = c.ellipse(52, 72 + sink, 17, 6.5) | c.ellipse(40, 74 + sink, 8, 4)
    f.add(body_m, SKIN)
    f.add(c.poly([(34, 70 + sink), (52, 69 + sink), (56, 72 + sink), (52, 77), (46, 75), (40, 77), (35, 75)]), RAG)
    f.add(c.capsule((60, 74), (78, 77), 3, 2.6), SKIN)
    f.add(c.ellipse(70, 72 + sink, 5.5, 4.5), SKIN)
    f.add(c.chain([(66, 69 + sink), (62, 71 + sink), (58, 72 + sink)], [1.8, 1.5, 1.0]), WEED, shadow=0, rim=False)
    f.add(c.capsule((30, 75), (20, 77), 3, 2.4), SKIN)
    return f.render(rim_key=RIM)
