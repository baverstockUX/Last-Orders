"""Poses and timings for every Drowned Choirmaster v2 animation (round 6).

Round 6: the idles bob on twos (body and hem step on alternate frames, pipes
rock less) so the interior stops redrawing every step; the crescendo slam's
overshoot rebounds the torso while the cope swings on 2 to 4 px further.

Round 5: the plain idle's baton hand beats two beats to the bar (a 3 px
downbeat and rebound) a frame behind the breath, the baton tip a frame behind
the hand; tells move the cope (summon wisps draws it in tight, crescendo slam
sweeps it out to the strike side, final verse flares it wide); the crescendo
slam's cope swings through the blow between impact and overshoot; every
attack recovery frame holds 80 ms.

Round 4: Candle flash on f0 and f1 of every tell (counter-move on f1 under the
flash, tell totals unchanged); attack frames 60 to 80 ms with one 100 ms
recovery hold; the plain idle's cloth, sleeves, hair and off hand carry 8 to
12% shape change per step; pipe heights trimmed so idle_p1 and idle stand 176.

Round 3 (critic-r2-A.md, critic-r2-B.md):
- Attacks move the whole body: a rise or twist on the smear frame, a torso
  drop or lunge on impact with the hem flaring and the pipes jolting, an
  overshoot, and a recovery where the cope trails the torso by a frame. Each
  attack has its own smear shape (generic: diagonal wedge; Baton Wave: flat
  sweep; Crescendo Slam: overhead-to-floor vertical wedge).
- Move is a wading step: a constant 2 to 3 px forward pitch, two 2 px dips
  per cycle, the hem trailing 3 to 6 px a frame late with a bulge running
  front to back, the off-hand swinging against the baton hand, kelp and pipes
  a frame behind the head.
- Hurt knocks the whole figure back; the plain idle breathes within 2 to 3 px
  with the baton hand drifting a frame behind the breath; idle_p3 at 120 ms.
- Every sequence passes through seq(), which gives each bell cuff a lag of
  half the hand's movement since the previous frame.

frames() returns {anim: [RGBA images]}; TIMING gives frame_ms and loop.
Anim keys use underscores (the game resolves "<state>_<attack_id>", then
"<state>_p<phase>", then "<state>"); file names use hyphens (art bible 8.4).

Round 2 motion rules (critic-r1-A.md, critic-r1-B.md, lead decisions):
- Idles: the hem lags the body bob by 2 frames, a 3-step ripple travels along
  the hem, the pipes rock outer first, the kelp swings a frame behind, the
  baton beats time.
- Tells: Candle flash on f0 only; f1 is a 2 to 4 px counter-move with only
  the eyes and the baton tip in Candle; each special holds its own
  silhouette (sideways cock, overhead spike, low wedge, singing, arms wide).
- Attacks: one smear frame, a real impact, then a two-step recovery with an
  overshoot.
"""
from __future__ import annotations

import math

import cm
from cm import CX

PI = math.pi

TIMING = {
    "idle_p1": ([120] * 8, True),
    "idle": ([120] * 8, True),
    "idle_p3": ([120] * 8, True),
    "move": ([100] * 6, True),
    "windup": ([60, 120, 140, 300], False),
    "attack": ([70, 70, 80, 80], False),
    "windup_baton_wave": ([80, 120, 180, 320], False),
    "attack_baton_wave": ([60, 80, 80, 80], False),
    "windup_summon_wisps": ([80, 120, 160, 300], False),
    "windup_undertow": ([80, 140, 260, 520], False),
    "windup_crescendo_slam": ([80, 120, 200, 420], False),
    "attack_crescendo_slam": ([60, 80, 80, 80], False),
    "windup_final_verse": ([80, 120, 200, 240, 260, 320], False),
    "phase_shift": ([120, 160, 200, 220, 220, 220, 200, 160], False),
    "intro": ([200, 160, 140, 140, 140, 160, 200, 300], False),
    "hurt": ([80, 80], False),
    "death": ([100] * 9 + [400], False),
}
ORDER = list(TIMING)
# round 8 (critic A fix 4): the idles' hem fill ends on working row 254, so its
# Ink edge sits on the cell's last row and the figure stands 176 px (175 to 177)
HEM_FLOOR = 255.4
HEM_DRIFT = 1.0
# an even sideways sway of the skirt, so every step (held body steps included) changes the outline
DRIFT_TRI = [-1.0, -0.5, 0.0, 0.5, 1.0, 0.5, 0.0, -0.5]
# round 8 finish: the generic idle swings back faster off its peak, so the held
# body step after it (f2 to f3) still moves the outline 8% or more
DRIFT_IDLE = [-1.3, -0.6, 0.0, 0.5, 1.0, 0.25, -0.3, -0.8]
SPECIAL_TELLS = ["windup_baton_wave", "windup_crescendo_slam", "windup_undertow", "windup_summon_wisps",
                 "windup_final_verse"]
IDLE_PARAMS = {}
ATTACK_PARAMS = {}


def D(base, **kw):
    d = dict(base)
    d.update(kw)
    return d


# hem ripple: f0 left third, f2 middle, f4 right, f6 flat (u = 1 is the left end of the hem)
RIP_C = [0.85, 0.68, 0.5, 0.32, 0.15, 0.05, 0.5, 0.95]
RIP_A = [3.0, 3.0, 3.0, 3.0, 3.0, 1.5, 0.0, 1.5]


def loop_motion(k, amp=1.0, breath=None):
    """Shared secondary motion for an 8-frame loop at frame k. breath scales
    the body bob alone (amp scales the cloth and pipes)."""
    b = amp if breath is None else breath
    t = k * PI / 4
    s = math.sin(t)
    lag = math.sin(t - PI / 2)            # 2 frames behind the body
    return dict(t=t, kt=t - PI / 4, dy=-1 - 1.5 * s * b, hdy=-1.6 * lag * b, flare=3 + 2.5 * lag * amp,
                hripple=(RIP_C[k], RIP_A[k] * amp), rock=2.6 * amp, rock_t=t)


def twos(ps, rock=0.4):
    """Round 6: the idles hold the body bob for two frames (on twos) and rock
    the pipes less, while the cloth's outline keeps moving every frame, so
    the interior stops redrawing on every step (no shimmer at 2x)."""
    out = []
    n = len(ps)
    for k, q in enumerate(ps):
        h = ps[k - (k % 2)]
        g = ps[(k - ((k + 1) % 2)) % n]        # the hover steps on the other frames
        out.append(dict(q, dy=h.get("dy", 0.0), hdy=g.get("hdy", 0.0), hover=g.get("hover", 0.0),
                        halo_phase=h.get("halo_phase", 0.0), rock=q.get("rock", 0.0) * rock,
                        hair_sway=1.6, rip_spread=0.3))
    return out


def _lag(prev, cur, key):
    a, b = prev.get(key), cur.get(key)
    if a is None or b is None:
        return (0.0, 0.0)
    return (max(-4.0, min(4.0, (a[0] - b[0]) * 0.4)), max(-4.0, min(4.0, (a[1] - b[1]) * 0.4)))


def seq(ps, loop=False):
    """Bell cuffs lag the hands by one frame: each cuff's hanging point is
    offset by half the hand's movement since the previous frame."""
    out = []
    for i, q in enumerate(ps):
        j = i - 1 if i > 0 else (len(ps) - 1 if loop else None)
        q = dict(q)
        if j is not None:
            q["lag_f"] = _lag(ps[j], q, "hf")
            q["lag_r"] = _lag(ps[j], q, "hr")
        out.append(q)
    return out


def draw_seq(ps, loop=False, flash_n=0):
    """flash_n: how many opening frames carry the full Candle flash."""
    ps = seq(ps, loop)
    return [cm.draw(q, flash=(i < flash_n)) for i, q in enumerate(ps)]


# --------------------------------------------------------------------------- effects
def fx_lights(n_per_hand, dist, r, above=0):
    def fn(back, front, ctx):
        hx, hy = ctx["head"]
        px, py = ctx["hf"]
        for i in range(n_per_hand):      # cold lights gathering above the raised palm
            cm.light(front, px - 4 + i * 9, py - dist - i * 7 - (i % 2) * 4, r - 0.3 * i)
        for i in range(above):
            cm.light(front, hx - 20 + i * 20, hy - 50 + (i % 2) * 8, r)
    return fn


def fx_geysers(h, phase=0.0):
    def fn(back, front, ctx):
        for x0 in (CX - 84, CX + 90):
            cm.hazard_geyser(front, x0, h, phase)
    return fn


def fx_roar(k):
    def fn(back, front, ctx):
        c = front.c
        mx, my = ctx["mouth"]
        for j in range(2):
            r = 9 + k * 7 + j * 9
            ang = cm.np.degrees(cm.np.arctan2(c.Y - my, c.X - mx))
            arc = cm.ring(c, mx, my, r, r * 1.1, 1.6) & (ang > -55) & (ang < 55)
            front.add(arc, "C6" if j == 0 else "T5")
    return fn


def fx_wave(x, h, w):
    def fn(back, front, ctx):
        cm.hazard_wave(front, x, 254, h, w)
    return fn


def fx_slam(x, half, height, phase=0.0):
    def fn(back, front, ctx):
        cm.hazard_splash(front, x, 254, half, height, phase)
    return fn


def fx_plain_splash(x, size, phase=0.0):
    def fn(back, front, ctx):
        cm.plain_splash(front, x, 253, size, phase)
    return fn


def tell(f0, f1, f2, f3, extra=()):
    """Round 4 (art bible 4.3): the full Candle flash covers f0 and f1; the
    2 to 4 px anticipation counter-move happens on f1 under the flash, then
    f2 rises into the pose and f3 holds it with the Ember glint."""
    return draw_seq([f0, f1, f2, f3], flash_n=2)


# --------------------------------------------------------------------------- poses
def frames():
    out = {}

    # P1: conducting a 4/4 bar from the pulpit, hem and pipes following
    beats = [((226, 140), -62), ((230, 166), -22), ((212, 160), -40), ((208, 150), -58),
             ((240, 158), -26), ((242, 146), -44), ((230, 126), -74), ((234, 134), -66)]
    rear = [(128, 153), (132, 152), (130, 157), (132, 153), (136, 148), (139, 142), (138, 139), (136, 143)]
    mouth = [1.0, 1.7, 1.2, 0.6, 1.4, 2.1, 1.0, 0.6]
    ps = []
    for k in range(8):
        m = loop_motion(k, amp=1.25)
        ps.append(D(m, hf=beats[k][0], baton=beats[k][1], hr=rear[k], spread_r=1.0, curl_r=0.1, mouth=mouth[k],
                    dy=[-1, 0, -2, 0, -1, 0, 0, 0][k], pipe_dy=2, hem_floor=HEM_FLOOR))
    ps = seq(twos(ps), True)
    IDLE_PARAMS["idle_p1"] = ps
    out["idle_p1"] = [cm.draw(q) for q in ps]

    # P2: descended, hunched, baton levelled low and beating time
    P2 = dict(hunch=0.55, lean=5, dx=2, mouth=0.8, curl_r=0.8, spread_r=0.7, drift=1.3)
    # round 4: the breath stays small, the cloth does the work: hem flare and
    # ripple, both bell sleeves and the weed hair swing a frame behind it, and
    # the off hand drifts on its own phase (8 to 12% shape change a step)
    # round 5: the baton hand beats time, a sharp 3 px downbeat and a rebound,
    # one frame behind the breath; the baton tip follows a frame behind the hand
    # two beats to the bar (the downbeats land where the cloth turns, so
    # something always moves)
    BEAT_Y = [-1.0, 0.0, -2.5, 3.0, -0.5, 0.0, -2.0, 3.0]
    BEAT_X = [0.0, 1.0, 1.5, -1.0, -2.5, 0.0, 1.0, -1.5]
    BEAT_A = [-5.0, -9.0, 10.0, 3.0, -1.0, -8.0, 9.0, 6.0]
    ps = []
    for k in range(8):
        m = loop_motion(k, amp=2.8, breath=0.6)
        s = math.sin(m["t"])
        kh, kb = (k - 1) % 8, (k - 2) % 8          # hand a frame behind the breath, tip a frame behind the hand
        ps.append(D(P2, **m, drift=2.2, pipe_dy=-1, hem_floor=HEM_FLOOR,
                    hf=(229 + BEAT_X[kh], 182 + BEAT_Y[kh]), baton=10 + BEAT_A[kb],
                    hr=(163 - 3.0 * s, 182 + 3.0 * math.sin(m["t"] + 0.3)), mouth=0.8 + 0.4 * math.sin(m["t"] * 2)))
        ps[-1]["flare"] += 3
        # round 8 (critic B fix 5): the hem drifts on its own, a frame behind
        # the breath (a sideways sway of the skirt and a fuller hem wave), so the
        # outline changes 8 to 12% a step while the body still bobs on twos
        ps[-1]["drag"] = 2.0 * HEM_DRIFT * DRIFT_IDLE[(k + 2) % 8]
        ps[-1]["hem_wave"] = 2.0
    ps = seq(twos(ps), True)
    IDLE_PARAMS["idle"] = ps
    out["idle"] = [cm.draw(q) for q in ps]

    # P3: unbound; hair and cope billow upward, eyes blaze, a rune halo turns
    P3 = dict(lift=1.0, clift=0.8, eyes=2, halo=True, drift=1.5, tilt=-4, mouth=1.3, fan=0.6)
    ps = []
    for k in range(8):
        m = loop_motion(k, amp=1.3, breath=0.7)
        t = m["t"]
        ps.append(D(P3, **m, hover=3 + 1.2 * math.sin(t), halo_phase=k * 7.5,
                    hf=(232 + 3 * math.cos(t), 146 + 3 * math.sin(t)), baton=-35 + 9 * math.sin(t + 0.5),
                    hr=(126 - 3 * math.cos(t), 140 + 3 * math.sin(t + 1)), mouth=1.3 + 0.6 * math.sin(t * 2),
                    spread_r=1.1))
        ps[-1]["flare"] += 2
        ps[-1]["drag"] = 1.5 * HEM_DRIFT * DRIFT_TRI[(k + 2) % 8]      # round 8: hem drift (critic B fix 5)
        ps[-1]["hem_wave"] = 2.0
    ps = seq(twos(ps), True)
    IDLE_PARAMS["idle_p3"] = ps
    out["idle_p3"] = [cm.draw(q) for q in ps]

    # move: a wading step, two dips per cycle, pitched into travel (right)
    mv = []
    dip = [1, -1, -1, 1, -1, -1]                     # low on f0 and f3
    push = [0.0, 1.0, 0.5, 0.0, 1.0, 0.5]           # how hard the step drives
    rc = [0.08, 0.5, 0.92, 0.08, 0.5, 0.92]         # hem bulge runs front to back each step
    for k in range(6):
        t = k * 2 * PI / 6
        sw_ = math.sin(t)
        pv = push[(k - 1) % 6]                       # the hem answers a frame late
        mv.append(dict(t=-t, kt=-t + PI / 3, lean=2.4 + 0.8 * push[k], hunch=0.3, drift=1.4, dy=dip[k],
                       hdy=dip[(k - 1) % 6], hdx=-(3 + 3 * pv), flare_l=4 + 10 * pv, flare_r=-4 + 5 * push[k],
                       hripple=(rc[k], 5.0), rock=2.5, rock_t=-t + PI / 3, rip=k / 6, wake=k / 6,
                       hf=(222 + 11 * sw_, 182 - 4 * math.cos(t) + dip[k]), baton=96 + 20 * sw_,
                       hr=(140 - 12 * sw_, 182 + 4 * math.cos(t) + dip[k]), curl_r=0.5, mouth=0.8,
                       pipe_dx=-1.5 * push[(k - 1) % 6]))
    IDLE_PARAMS["move"] = seq(mv, True)
    out["move"] = [cm.draw(q) for q in IDLE_PARAMS["move"]]

    # generic windup / attack: one-handed raise to the side, cut down
    g = [dict(hf=(216, 140), baton=-80, lean=-2, hr=(140, 166), mouth=1.2, t=0.0),
         dict(hf=(214, 150), baton=-60, lean=2, dy=3, hdy=1, hr=(146, 172), mouth=0.8, t=0.3),
         dict(hf=(222, 96), baton=-130, lean=-8, dy=-2, hr=(128, 146), mouth=2.4, t=0.6, spread_r=1.2, hover=3, flare=4),
         dict(hf=(224, 88), baton=-140, lean=-12, dy=-4, hr=(120, 136), mouth=2.6, t=0.9, spread_r=1.3, fan=1.0,
              hover=7, flare=9, clift=0.4, glint=True, glint_arm=7)]
    out["windup"] = tell(*g)
    at = [dict(hf=(246, 150), baton=20, lean=6, dx=3, dy=-2, hdx=-3, hr=(132, 150), mouth=2.6, t=1.2, flare=4,
               flare_r=4, pipe_dy=-2, wedge=([(208, 92), (238, 126), (260, 170)], 1.0, 9.0)),
          dict(hf=(254, 196), baton=62, lean=13, dx=6, dy=5, hunch=0.5, kneel=4, hdx=-6, hr=(150, 186), tilt=6,
               mouth=2.0, t=1.5, flare=4, flare_r=8, flare_l=-6, pipe_dy=3),
          dict(hf=(264, 206), baton=88, lean=17, dx=8, dy=4, hunch=0.7, kneel=2, hdx=9, hr=(168, 192), tilt=10,
               mouth=1.5, t=1.8, flare=4, flare_r=17, flare_l=-10, pipe_dy=-1),
          dict(hf=(232, 176), baton=24, lean=4, dx=2, dy=1, hdx=-2, hr=(140, 172), mouth=1.0, t=2.1, flare=3, flare_r=2)]
    ATTACK_PARAMS["attack"] = seq(at)
    out["attack"] = [cm.draw(q) for q in ATTACK_PARAMS["attack"]]

    # Baton Wave (P1): sideways cock, baton arm drawn back across the body to the far shoulder
    bw = [dict(hf=(222, 150), baton=-40, hr=(140, 160), mouth=1.4, t=0.0),
          dict(hf=(232, 150), baton=-20, lean=3, dx=2, dy=3, hdy=1, hr=(146, 168), mouth=1.0, t=0.3),
          dict(hf=(176, 138), baton=-178, lean=-6, dx=-3, hr=(214, 170), mouth=2.0, t=0.7, hdx=-6, flare_l=8,
               flare_r=-4, hripple=(0.8, 3)),
          dict(hf=(160, 136), baton=-186, lean=-11, dx=-6, hr=(238, 168), spread_r=1.3, curl_r=0.0, mouth=2.6,
               t=1.0, hdx=-10, flare_l=16, flare_r=-6, hripple=(0.85, 4), glint=True, glint_arm=7, tilt=6)]
    out["windup_baton_wave"] = tell(*bw)
    wv = [dict(hf=(250, 140), baton=-6, lean=6, dx=5, hdx=-8, tilt=-4, hr=(120, 142), mouth=2.8, t=1.3,
               flare_l=6, pipe_dx=3, flat_smear=(124, 262, 142, 14)),
          dict(hf=(262, 166), baton=18, lean=10, dx=8, hdx=-6, hunch=0.2, tilt=-2, hr=(110, 150), mouth=2.6, t=1.6,
               flare_r=6, flare_l=-2, pipe_dx=1, fx=[fx_wave(282, 46, 50)]),
          dict(hf=(254, 178), baton=32, lean=8, dx=6, hdx=8, hunch=0.3, hr=(124, 162), mouth=2.0, t=1.9,
               flare_r=14, flare_l=-6, pipe_dx=-1, fx=[fx_wave(298, 54, 52)]),
          dict(hf=(236, 168), baton=6, lean=3, dx=2, hdx=-3, hr=(138, 162), mouth=1.2, t=2.2, flare_r=2, flare_l=3,
               fx=[fx_wave(306, 30, 40)])]
    ATTACK_PARAMS["attack_baton_wave"] = seq(wv)
    out["attack_baton_wave"] = [cm.draw(q) for q in ATTACK_PARAMS["attack_baton_wave"]]

    # Crescendo Slam (P2): two-handed overhead spike, then down into the water
    cs = [dict(P2, hf=(222, 150), baton=-80, lean=2, hr=(150, 172), t=0.0),
          dict(P2, hf=(214, 168), baton=-60, lean=5, hunch=0.75, dy=4, hdy=2, hr=(156, 182), mouth=0.6, t=0.3,
               flare=4),
          dict(P2, hf=(208, 90), baton=-90, baton_len=22, lean=-2, hunch=0.1, hr=(200, 98), dy=-4, mouth=2.2, spread_r=0.4,
               curl_r=0.9, bend_r=1.0, t=0.7, fan=-0.2, hover=5, flare=6),
          dict(P2, hf=(208, 80), baton=-88, baton_len=20, lean=-3, hunch=0.0, hr=(200, 88), dy=-6, mouth=2.9, spread_r=0.4,
               curl_r=0.9, bend_r=1.0, t=1.0, fan=-0.35, tilt=-4, hover=11, flare=6, flare_r=7, glint=True,
               glint_arm=7)]
    out["windup_crescendo_slam"] = tell(*cs)
    sl = [D(P2, hf=(232, 104), baton=-20, baton_len=30, lean=3, dx=2, hunch=0.0, dy=-8, hdy=-3, hover=4,
            pipe_dy=-3, hr=(214, 108), bend_r=1.0, mouth=3.0, t=1.3, flare=-6,
            wedge=([(212, 52), (246, 112), (242, 190), (232, 250)], 1.0, 11.0)),
          D(P2, hf=(240, 212), baton=70, lean=10, dx=4, hunch=1.0, kneel=8, dy=8, tilt=12, hr=(220, 214), flare=7,
            flare_r=2, flare_l=-3, hdx=-4, pipe_dy=3, mouth=2.8, t=1.6, fx=[fx_slam(214, 32, 44, 0.0)]),
          # round 6: on the overshoot the torso rebounds 3 px while the cope
          # keeps swinging 2 to 4 px further to the strike side
          D(P2, hf=(238, 194), baton=44, lean=7, dx=4, hunch=0.75, kneel=3, dy=3, tilt=8, hr=(212, 200), flare=15,
            flare_r=12, flare_l=0, hdx=9, pipe_dy=0, mouth=2.0, t=1.9, fx=[fx_slam(214, 36, 28, 1.0)]),
          # round 7 (critic B fix 3): f3 settles with the cope still 3 px out to
          # the strike side (hem and flare follow through), so f2 to f3 is no hard stop
          # round 8 (critic A and B): more follow-through on f3: the torso
          # settles while the cope swings back past centre (hem 5 px to the
          # far side, the far flare opening), the baton keeps falling to 56
          # degrees and the off hand trails low
          # (round 8 finish: the cope swings 2 px further back, the head
          # trails 2 px more and the baton keeps falling to 66 degrees)
          D(P2, hf=(234, 194), baton=66, lean=5, dx=2, hunch=0.6, kneel=3, dy=3, hdy=2, hdx=-7, tilt=3,
            hr=(146, 196), flare=6, flare_r=-4, flare_l=10, pipe_dy=-3, mouth=1.2, t=2.2, drag=2.0,
            fx=[fx_plain_splash(214, 8, 2.0)])]
    ATTACK_PARAMS["attack_crescendo_slam"] = seq(sl)
    out["attack_crescendo_slam"] = [cm.draw(q) for q in ATTACK_PARAMS["attack_crescendo_slam"]]

    # Undertow (P1): crouched low, arms spread low with palms to the water, hem wide and flat
    ut = [dict(hr=(140, 176), hf=(222, 176), baton=60, mouth=1.0, curl_r=0.4, t=0.0),
          dict(hr=(160, 160), hf=(206, 160), baton=-60, dy=-3, hdy=-1, mouth=0.6, curl_r=0.8, t=0.4),
          dict(hr=(118, 214), hf=(240, 214), baton=40, kneel=4, hunch=0.5, dy=3, flare=12, mouth=2.0, curl_r=0.0,
               spread_r=1.3, t=0.9, fx=[fx_geysers(30, 0.5)]),
          dict(hr=(104, 226), hf=(254, 224), baton=20, kneel=8, hunch=0.8, dy=5, flare=24, hdy=1, mouth=2.6,
               curl_r=0.0, spread_r=1.4, t=1.3, fx=[fx_geysers(66, 1.4)], glint=True, glint_arm=7, rock=3, fan=0.5)]
    out["windup_undertow"] = tell(*ut)

    # Summon Wisps (P1): singing; head tipped back, chest leading, one hand palm up, one cupped at the mouth
    sw = [dict(hr=(140, 172), hf=(218, 172), baton=60, curl_r=0.5, spread_r=1.0, mouth=1.0, t=0.0),
          dict(hr=(150, 178), hf=(212, 180), baton=80, curl_r=0.9, mouth=0.2, t=0.3, tilt=8, dy=2, hunch=0.8),
          dict(hr=(184, 152), hf=(236, 126), baton=-70, curl_r=0.9, bend_r=1.0, spread_f=1.2, curl_f=0.0, mouth=2.4,
               t=0.7, tilt=-12, lean=-4, hunch=-0.3, dy=-2, hover=4, flare=-6, fx=[fx_lights(2, 12, 2.8)]),
          dict(hr=(190, 148), hf=(240, 116), baton=-66, curl_r=1.0, bend_r=1.0, spread_f=1.3, curl_f=0.0, mouth=3.2,
               t=1.0, tilt=-18, lean=-8, hunch=-0.5, dy=-4, lift=0.6, fan=0.4, hover=10, flare=-13, flare_l=-3,
               fx=[fx_lights(3, 14, 3.2, above=3)], glint=True, glint_arm=7)]
    out["windup_summon_wisps"] = tell(*sw)

    # Final Verse (P3): arms wide, song, a rune circle builds
    P3v = dict(P3, halo=False)
    fv = [dict(P3v, hr=(150, 150), hf=(214, 150), tilt=-2, mouth=0.8, baton=-40, lift=0.6, clift=0.2, t=0.0),
          dict(P3v, hr=(162, 166), hf=(200, 166), tilt=8, mouth=0.3, baton=70, lift=0.5, clift=0.1, dy=3, hunch=0.6,
               t=0.3),
          dict(P3v, hr=(118, 118), hf=(246, 114), tilt=-6, mouth=2.2, baton=-55, lift=0.7, clift=0.4,
               dy=-2, fan=0.6, verse=0.3, t=0.8, spread_r=1.3),
          dict(P3v, hr=(104, 104), hf=(256, 100), tilt=-8, mouth=2.6, baton=-62, lift=0.8, clift=0.5,
               dy=-4, fan=0.8, verse=0.6, verse_phase=4, t=1.2, spread_r=1.4),
          dict(P3v, hr=(98, 96), hf=(262, 92), tilt=-10, mouth=3.0, baton=-68, lift=1.0, clift=0.6,
               dy=-7, fan=1.1, hover=6, flare=18, verse=0.85, verse_phase=8, t=1.6, spread_r=1.5),
          dict(P3v, hr=(96, 92), hf=(264, 88), tilt=-11, mouth=3.3, baton=-72, lift=1.0, clift=0.8,
               dy=-9, fan=1.4, hover=10, flare=30, flare_l=4, verse=1.0, verse_phase=12, t=2.0, spread_r=1.5, glint=True,
               glint_arm=8)]
    out["windup_final_verse"] = tell(*fv[:4])[:2] + [cm.draw(x) for x in fv[2:]]

    # Phase shift: a roar of rage; recoils, rises, spreads, settles
    out["phase_shift"] = [
        cm.draw(dict(lean=-10, dx=-4, hdx=3, hr=(170, 150), hf=(206, 148), baton=-100, mouth=1.2, t=0.0, curl_r=0.8)),
        cm.draw(dict(lean=-14, dx=-6, hdx=4, hr=(176, 126), hf=(204, 124), baton=-120, mouth=0.6, tilt=8, t=0.4,
                     curl_r=1.0, rock=3, rock_t=1.0)),
        cm.draw(dict(lean=-4, dy=-6, hr=(128, 182), hf=(232, 182), baton=60, mouth=2.2, eyes=2, t=0.8, curl_r=1.0,
                     spread_r=1.2, lift=0.3, flare=4)),
        cm.draw(dict(dy=-8, hr=(110, 112), hf=(248, 108), baton=-60, mouth=3.2, eyes=2, t=1.2, lift=0.6, clift=0.4,
                     tilt=-12, fan=0.8, spread_r=1.5, flare=8, fx=[fx_roar(0)])),
        cm.draw(dict(dy=-10, hr=(104, 100), hf=(254, 96), baton=-70, mouth=3.5, eyes=2, t=1.6, lift=1.0, clift=0.6,
                     tilt=-14, fan=1.2, spread_r=1.6, flare=12, fx=[fx_roar(1)])),
        cm.draw(dict(dy=-9, hr=(110, 106), hf=(250, 102), baton=-64, mouth=3.0, eyes=2, t=2.0, lift=0.9, clift=0.5,
                     tilt=-10, fan=1.0, spread_r=1.5, flare=10, fx=[fx_roar(2)])),
        cm.draw(dict(dy=-4, hunch=0.2, lean=2, hr=(132, 146), hf=(228, 142), baton=-20, mouth=1.8, eyes=2, t=2.4,
                     lift=0.5, clift=0.2, tilt=-4, curl_r=0.6, flare=5)),
        cm.draw(D(P2, dy=-1, hunch=0.45, lean=4, hr=(146, 176), hf=(226, 174), baton=10, mouth=1.0, t=2.8, flare=3))]

    # Intro: rises out of the water, straightens, lifts the baton
    out["intro"] = [
        cm.draw(dict(sink=150, water=cm.WATER, wspan=22, hunch=0.4, hr=(150, 200), hf=(214, 200), baton=90, mouth=0.2,
                     t=0.0, rip=0.0, lift=0.8)),
        cm.draw(dict(sink=118, water=cm.WATER, wspan=30, hunch=0.4, hr=(150, 200), hf=(214, 200), baton=90, mouth=0.2,
                     t=0.5, rip=0.2, lift=0.7)),
        cm.draw(dict(sink=86, water=cm.WATER, wspan=38, hunch=0.4, hr=(146, 190), hf=(218, 190), baton=80, mouth=0.4,
                     t=1.0, rip=0.4, lift=0.5, tilt=8)),
        cm.draw(dict(sink=54, water=cm.WATER, wspan=46, hunch=0.35, hr=(140, 172), hf=(222, 172), baton=60, mouth=0.6,
                     t=1.5, rip=0.6, lift=0.3, tilt=4)),
        cm.draw(dict(sink=24, water=cm.WATER, wspan=52, hunch=0.3, hr=(138, 172), hf=(226, 170), baton=40, mouth=0.8,
                     t=2.0, rip=0.8, lift=0.1)),
        cm.draw(dict(sink=0, water=cm.WATER, wspan=56, hunch=0.15, hr=(136, 160), hf=(228, 158), baton=0, mouth=1.0,
                     t=2.5, rip=0.0, hdy=2, flare=4)),
        cm.draw(dict(hr=(134, 150), hf=(230, 138), baton=-40, mouth=1.4, t=3.0, dy=-1, hdy=1, flare=2, rock=2.5,
                     rock_t=1.0)),
        cm.draw(dict(hr=(130, 140), hf=(232, 110), baton=-82, mouth=2.2, t=3.5, dy=-2, hdy=-1, spread_r=1.2, flare=4))]

    # Hurt: knocked back 5 px, head and pipes rock away, baton arm flies up, hem lags
    out["hurt"] = draw_seq([
        dict(lean=-10, dx=-7, hdx=3, tilt=-10, hr=(122, 144), hf=(224, 100), baton=-128, mouth=2.6, eyes=2, t=0.0,
             curl_r=1.0, rock=3, rock_t=PI / 2, flare_r=8, clift=0.25, pipe_dx=-2),
        dict(lean=-4, dx=-4, hdx=-1, tilt=-4, hr=(130, 158), hf=(222, 138), baton=-80, mouth=1.4, t=0.5,
             flare_l=4, hripple=(0.3, 2.5))])

    # Death: recoil, buckle at the waist, pipes tip out one by one, baton drops
    # and splashes, the cope floats flat as the body goes under, pipes left standing
    W_ = cm.WATER
    d = [cm.draw(dict(lean=-9, dx=-4, hdx=4, tilt=-6, hr=(118, 118), hf=(234, 110), baton=None,
                      baton_free=(244, 92, -70), mouth=3.0, eyes=2, t=0.0, lift=0.3, rock=3, rock_t=PI / 2)),
         cm.draw(dict(kneel=10, hunch=0.8, lean=6, dx=-2, hdx=2, hr=(132, 176), hf=(230, 176), baton=None,
                      baton_free=(258, 150, 20), mouth=2.2, t=0.4, pipe_tip={0: 30}, flare=4)),
         cm.draw(dict(kneel=20, hunch=1.05, lean=12, hr=(142, 206), hf=(226, 210), baton=None,
                      baton_free=(270, 206, 100), mouth=1.6, t=0.8, pipes_off=(0,), pipe_tip={6: 32, 1: 14},
                      flare=8)),
         cm.draw(dict(kneel=28, hunch=1.15, lean=16, hr=(146, 216), hf=(228, 220), baton=None, mouth=1.0, t=1.2,
                      flare=10, pipes_off=(0, 6), pipe_tip={1: 30, 5: 14}, sink=8, water=W_, wspan=58, rip=0.1,
                      fx=[fx_plain_splash(276, 10, 0.0)])),
         cm.draw(dict(kneel=30, hunch=1.15, lean=18, hr=(148, 218), hf=(228, 222), baton=None, mouth=0.6, t=1.6,
                      flare=10, pipes_off=(0, 1, 6), pipe_tip={5: 30}, sink=32, water=W_, wspan=60, rip=0.3,
                      float_cope=70, fx=[fx_plain_splash(276, 6, 1.0)])),
         cm.draw(dict(kneel=30, hunch=1.15, lean=18, hr=(148, 218), hf=(228, 222), baton=None, mouth=0.4, t=2.0,
                      flare=10, pipes_off=(0, 1, 5, 6), sink=58, water=W_, wspan=60, rip=0.5, float_cope=84, lift=0.3)),
         cm.draw(dict(kneel=30, hunch=1.15, lean=14, hr=(148, 218), hf=(228, 222), baton=None, mouth=0.2, t=2.4,
                      flare=10, pipes_off=(0, 1, 5, 6), sink=84, water=W_, wspan=58, rip=0.7, float_cope=94,
                      lift=0.6)),
         cm.draw(dict(kneel=30, hunch=1.15, lean=8, hr=(148, 218), hf=(228, 222), baton=None, mouth=0.0, t=2.8,
                      flare=10, pipes_off=(0, 1, 5, 6), sink=98, water=W_, wspan=56, rip=0.9, float_cope=100,
                      lift=0.9)),
         cm.remains(0), cm.remains(1)]
    out["death"] = d
    return out
