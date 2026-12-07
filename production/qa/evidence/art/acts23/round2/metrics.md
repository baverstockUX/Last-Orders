# Acts 2 and 3, round 2 metrics (observations, not verdicts)

## Body against background (idle frame 0, feet on the floor line, three stage positions)

| enemy | body median L | background median L | ratio |
|:-|-:|-:|-:|
| barrel_brute | 0.098 | 0.007 | 2.58:1 |
| cellar_grunt | 0.109 | 0.005 | 2.88:1 |
| cellar_warden | 0.048 | 0.007 | 1.71:1 |
| drowned_thrall | 0.066 | 0.004 | 2.17:1 |
| eel_lurker | 0.081 | 0.012 | 2.16:1 |
| choir_wisp | 0.326 | 0.004 | 7.02:1 |
| siren_matron | 0.152 | 0.014 | 3.23:1 |
| hollow_cantor | 0.066 | 0.005 | 2.12:1 |
| drowned_choirmaster | 0.066 | 0.005 | 2.10:1 |
| debt_collector | 0.087 | 0.006 | 2.46:1 |
| croupiers_champion | 0.087 | 0.006 | 2.46:1 |

## Bounding heights per frame (px, b = lowest row)

```
drowned_thrall
  idle    48(b79) 47(b79) 47(b79) 48(b79)
  move    48(b79) 47(b79) 49(b79) 48(b79) 47(b79) 49(b79)
  windup  46(b79) 51(b79) 65(b79) 65(b79)
  attack  48(b79) 49(b79) 47(b79) 48(b79)
  hurt    48(b79) 47(b79)
  death   48(b79) 44(b79) 39(b79) 33(b79) 19(b79) 18(b79) 18(b79)
eel_lurker
  idle    63(b175) 63(b175) 63(b175) 63(b175)
  move    23(b175) 24(b175) 23(b175) 23(b175) 21(b175) 20(b175)
  windup  47(b175) 43(b175) 41(b175) 47(b175)
  attack  167(b175) 173(b175) 113(b175) 73(b175)
  hurt    59(b175) 61(b175)
  death   61(b175) 55(b175) 47(b175) 39(b175) 31(b175) 15(b175) 15(b175)
choir_wisp
  idle    21(b41) 23(b42) 21(b40) 20(b40)
  move    22(b42) 22(b41) 22(b41) 21(b41) 20(b41) 20(b41)
  windup  22(b42) 22(b41) 23(b42) 24(b41)
  attack  25(b46) 23(b44) 20(b40) 20(b40)
  hurt    19(b42) 21(b42)
  death   22(b42) 20(b43) 24(b43) 27(b43) 25(b39) 20(b32) 2(b31)
siren_matron
  idle    80(b111) 79(b110) 79(b109) 79(b110)
  move    78(b111) 80(b111) 80(b110) 80(b110) 80(b111) 78(b111)
  windup  80(b111) 79(b110) 83(b109) 88(b109)
  attack  78(b110) 87(b111) 77(b111) 79(b111)
  hurt    81(b111) 79(b111)
  death   80(b110) 74(b108) 69(b111) 58(b111) 44(b111) 36(b111) 35(b111)
hollow_cantor
  idle    79(b111) 80(b111) 80(b110) 80(b111)
  move    80(b111) 79(b111) 81(b111) 80(b111) 79(b111) 81(b111)
  windup  79(b111) 94(b111) 100(b111) 101(b111)
  attack  86(b111) 93(b111) 79(b111) 80(b111)
  hurt    77(b111) 79(b111)
  death   77(b111) 67(b111) 57(b111) 41(b111) 34(b111) 31(b111) 30(b111)
drowned_choirmaster
  idle    176(b223) 177(b223) 178(b223) 178(b223) 177(b223) 176(b223) 176(b223) 176(b223)
  move    176(b223) 177(b223) 178(b223) 177(b223) 176(b223) 177(b223)
  windup  176(b223) 199(b223) 207(b223) 209(b223)
  attack  180(b223) 183(b223) 175(b223) 176(b223)
  hurt    175(b223) 176(b223)
  death   175(b223) 162(b223) 149(b222) 138(b223) 125(b223) 111(b223) 87(b223) 76(b223)
debt_collector
  idle    77(b111) 78(b111) 79(b111) 77(b111)
  move    77(b111) 76(b111) 78(b111) 77(b111) 76(b111) 78(b111)
  windup  77(b111) 84(b111) 90(b111) 92(b111)
  attack  77(b111) 76(b111) 76(b111) 77(b111)
  hurt    76(b111) 77(b111)
  death   76(b110) 85(b110) 68(b111) 43(b111) 24(b111) 24(b111) 24(b111)
croupiers_champion
  idle    163(b223) 163(b223) 160(b223) 158(b223) 157(b223) 158(b223) 160(b223) 162(b223)
  move    161(b223) 159(b223) 166(b223) 162(b223) 158(b223) 163(b223)
  windup  154(b223) 148(b223) 143(b223) 143(b223)
  attack  147(b223) 155(b223) 143(b223) 150(b223)
  hurt    176(b223) 171(b223)
  death   179(b223) 149(b223) 128(b223) 122(b223) 104(b223) 84(b223) 68(b223) 63(b223)
```

## Pixels changed between consecutive frames (%; loops include last to first)

```
drowned_thrall
  idle    [np.float64(45.3), np.float64(31.6), np.float64(55.1), np.float64(26.4)]
  move    [np.float64(62.5), np.float64(68.8), np.float64(58.2), np.float64(48.7), np.float64(75.6), np.float64(62.5)]
  windup  [np.float64(32.6), np.float64(94.7), np.float64(2.3)]
  attack  [np.float64(73.6), np.float64(67.5), np.float64(64.8)]
  hurt    [np.float64(64.4)]
  death   [np.float64(88.7), np.float64(82.7), np.float64(83.9), np.float64(91.2), np.float64(45.7), np.float64(12.3)]
eel_lurker
  idle    [np.float64(30.6), np.float64(29.2), np.float64(30.1), np.float64(28.9)]
  move    [np.float64(58.1), np.float64(46.8), np.float64(62.8), np.float64(53.8), np.float64(61.0), np.float64(67.2)]
  windup  [np.float64(40.2), np.float64(94.4), np.float64(16.1)]
  attack  [np.float64(58.8), np.float64(92.2), np.float64(91.4)]
  hurt    [np.float64(70.0)]
  death   [np.float64(76.7), np.float64(82.7), np.float64(83.0), np.float64(84.0), np.float64(95.1), np.float64(1.5)]
choir_wisp
  idle    [np.float64(52.8), np.float64(31.5), np.float64(53.5), np.float64(27.8)]
  move    [np.float64(55.4), np.float64(24.9), np.float64(50.7), np.float64(58.1), np.float64(26.9), np.float64(53.2)]
  windup  [np.float64(30.5), np.float64(81.1), np.float64(24.3)]
  attack  [np.float64(31.1), np.float64(62.1), np.float64(14.0)]
  hurt    [np.float64(54.8)]
  death   [np.float64(51.2), np.float64(52.1), np.float64(59.0), np.float64(99.6), np.float64(100.0), np.float64(100.0)]
siren_matron
  idle    [np.float64(53.8), np.float64(46.8), np.float64(54.4), np.float64(45.5)]
  move    [np.float64(60.8), np.float64(49.5), np.float64(40.3), np.float64(58.8), np.float64(48.0), np.float64(39.9)]
  windup  [np.float64(44.6), np.float64(97.6), np.float64(0.9)]
  attack  [np.float64(90.1), np.float64(58.2), np.float64(83.9)]
  hurt    [np.float64(85.2)]
  death   [np.float64(92.2), np.float64(85.5), np.float64(89.6), np.float64(90.8), np.float64(93.1), np.float64(31.8)]
hollow_cantor
  idle    [np.float64(35.1), np.float64(31.2), np.float64(36.4), np.float64(33.5)]
  move    [np.float64(33.9), np.float64(48.0), np.float64(34.7), np.float64(33.3), np.float64(47.1), np.float64(34.8)]
  windup  [np.float64(26.5), np.float64(97.0), np.float64(0.9)]
  attack  [np.float64(71.8), np.float64(47.8), np.float64(58.5)]
  hurt    [np.float64(65.5)]
  death   [np.float64(70.1), np.float64(72.5), np.float64(79.6), np.float64(57.1), np.float64(51.6), np.float64(40.2)]
drowned_choirmaster
  idle    [np.float64(22.5), np.float64(19.3), np.float64(13.2), np.float64(22.9), np.float64(20.6), np.float64(14.0), np.float64(12.9), np.float64(13.7)]
  move    [np.float64(33.4), np.float64(31.8), np.float64(41.4), np.float64(28.9), np.float64(32.0), np.float64(41.0)]
  windup  [np.float64(19.7), np.float64(99.4), np.float64(0.2)]
  attack  [np.float64(73.5), np.float64(30.1), np.float64(59.2)]
  hurt    [np.float64(61.3)]
  death   [np.float64(63.3), np.float64(63.7), np.float64(64.6), np.float64(67.0), np.float64(67.2), np.float64(75.2), np.float64(59.0)]
debt_collector
  idle    [np.float64(46.1), np.float64(18.2), np.float64(53.1), np.float64(21.1)]
  move    [np.float64(54.3), np.float64(66.0), np.float64(45.1), np.float64(54.6), np.float64(62.5), np.float64(52.0)]
  windup  [np.float64(41.8), np.float64(92.5), np.float64(1.3)]
  attack  [np.float64(83.4), np.float64(57.1), np.float64(60.6)]
  hurt    [np.float64(79.9)]
  death   [np.float64(86.8), np.float64(92.5), np.float64(96.7), np.float64(87.6), np.float64(56.8), np.float64(39.0)]
croupiers_champion
  idle    [np.float64(26.7), np.float64(36.6), np.float64(34.2), np.float64(22.7), np.float64(26.0), np.float64(36.6), np.float64(33.6), np.float64(25.1)]
  move    [np.float64(57.9), np.float64(69.8), np.float64(62.1), np.float64(59.6), np.float64(69.5), np.float64(63.4)]
  windup  [np.float64(41.1), np.float64(96.4), np.float64(0.5)]
  attack  [np.float64(95.2), np.float64(64.8), np.float64(92.9)]
  hurt    [np.float64(88.9)]
  death   [np.float64(86.8), np.float64(97.7), np.float64(76.5), np.float64(92.0), np.float64(84.2), np.float64(80.6), np.float64(58.6)]
```

## Background layers

```
act2/far: colours 8, accent ramps ['T'], above N4: {'C6': 5, 'T4': 10, 'T5': 28, 'T6': 15}, isolated 5 (0.02 per 1000)
act2/mid: colours 9, accent ramps ['T'], above N4: {}, isolated 0 (0.00 per 1000)
act3/far: colours 12, accent ramps ['V'], above N4: {'F4': 10, 'F5': 20, 'F6': 10}, isolated 40 (0.17 per 1000)
act3/mid: colours 6, accent ramps ['V'], above N4: {}, isolated 0 (0.00 per 1000)
```
