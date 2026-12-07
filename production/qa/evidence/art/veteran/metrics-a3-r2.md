# Act 3 veteran normals, round 2: measured observations

Produced by assets/art/_wip/veteran/metrics_a3.py from the shipped strips. Isolated = opaque pixels with no same-colour 4-neighbour (Ink outline included). Under-rim V6 = a V6 pixel with figure above it and nothing (or Ink) below it.

## chip_golem

| anim | frame | height | isolated % | under-rim V6 | changed px vs previous |
|:-|-:|-:|-:|-:|-:|
| idle | 0 | 58 | 3.0 | 0 |  |
| idle | 1 | 57 | 3.1 | 0 | 225 |
| idle | 2 | 56 | 3.1 | 0 | 1150 |
| idle | 3 | 57 | 3.0 | 0 | 224 |
| move | 0 | 58 | 3.2 | 0 |  |
| move | 1 | 57 | 2.7 | 0 | 1867 |
| move | 2 | 59 | 2.1 | 0 | 2012 |
| move | 3 | 58 | 2.4 | 0 | 1521 |
| move | 4 | 57 | 2.4 | 0 | 1712 |
| move | 5 | 59 | 2.7 | 0 | 2073 |
| windup | 0 | 58 | 1.5 | 0 |  |
| windup | 1 | 60 | 1.5 | 0 | 958 |
| windup | 2 | 65 | 2.9 | 0 | 2162 |
| windup | 3 | 70 | 5.1 | 0 | 58 |

Windup glint centre: (64, 15); anchor + params.glint = (64, 15).

| attack | 0 | 56 | 2.7 | 0 |  |
| attack | 1 | 67 | 3.7 | 0 | 2542 |
| attack | 2 | 52 | 4.6 | 0 | 1018 |
| attack | 3 | 56 | 3.8 | 0 | 2256 |
| hurt | 0 | 61 | 2.9 | 0 |  |
| hurt | 1 | 60 | 2.4 | 0 | 1724 |
| death | 0 | 61 | 3.0 | 0 |  |
| death | 1 | 53 | 2.7 | 0 | 2766 |
| death | 2 | 55 | 5.2 | 0 | 2322 |
| death | 3 | 42 | 6.0 | 0 | 2333 |
| death | 4 | 39 | 3.7 | 0 | 2463 |
| death | 5 | 43 | 3.0 | 0 | 1698 |
| death | 6 | 31 | 2.7 | 0 | 351 |
Isolated pixels over the whole sheet: 3.1% of opaque pixels.

Colour totals (whole sheet, non-Ink share): V3 9055 (18.0%), N6 6741 (13.4%), N5 6116 (12.2%), V2 5964 (11.9%), N7 4255 (8.5%), N8 3690 (7.3%), N4 3447 (6.9%), V4 3194 (6.4%), V1 2759 (5.5%), V6 2567 (5.1%), N3 1164 (2.3%), V5 663 (1.3%), W4 193 (0.4%), W3 161 (0.3%), F5 129 (0.3%), F3 94 (0.2%), W5 16 (0.0%)

## loan_shark

| anim | frame | height | isolated % | under-rim V6 | changed px vs previous |
|:-|-:|-:|-:|-:|-:|
| idle | 0 | 57 | 3.0 | 0 |  |
| idle | 1 | 57 | 3.5 | 0 | 833 |
| idle | 2 | 56 | 3.6 | 0 | 223 |
| idle | 3 | 56 | 3.4 | 0 | 876 |
| move | 0 | 57 | 4.5 | 0 |  |
| move | 1 | 57 | 3.4 | 0 | 1251 |
| move | 2 | 58 | 4.1 | 0 | 1092 |
| move | 3 | 57 | 5.1 | 0 | 1164 |
| move | 4 | 57 | 3.4 | 0 | 1312 |
| move | 5 | 58 | 5.1 | 0 | 1000 |
| windup | 0 | 57 | 2.6 | 0 |  |
| windup | 1 | 67 | 1.0 | 0 | 785 |
| windup | 2 | 68 | 2.9 | 0 | 1507 |
| windup | 3 | 68 | 5.3 | 0 | 51 |

Windup glint centre: (80, 21); anchor + params.glint = (80, 21).

| attack | 0 | 70 | 3.2 | 0 |  |
| attack | 1 | 61 | 4.5 | 0 | 2300 |
| attack | 2 | 57 | 5.1 | 0 | 795 |
| attack | 3 | 57 | 2.9 | 0 | 1791 |
| hurt | 0 | 59 | 3.1 | 0 |  |
| hurt | 1 | 58 | 2.7 | 0 | 1163 |
| death | 0 | 60 | 4.5 | 0 |  |
| death | 1 | 54 | 3.7 | 0 | 1737 |
| death | 2 | 48 | 4.4 | 0 | 1922 |
| death | 3 | 26 | 3.2 | 0 | 2114 |
| death | 4 | 25 | 3.4 | 0 | 410 |
| death | 5 | 22 | 3.4 | 0 | 132 |
| death | 6 | 20 | 2.9 | 0 | 267 |
Isolated pixels over the whole sheet: 3.6% of opaque pixels.

Colour totals (whole sheet, non-Ink share): V2 8442 (24.9%), V3 5249 (15.5%), N8 3374 (9.9%), C3 2994 (8.8%), C4 2007 (5.9%), V6 1810 (5.3%), V4 1755 (5.2%), N5 1212 (3.6%), C2 1211 (3.6%), N6 1168 (3.4%), N4 1114 (3.3%), V5 821 (2.4%), N7 791 (2.3%), V1 757 (2.2%), C5 608 (1.8%), N2 201 (0.6%), F2 126 (0.4%), L2 84 (0.2%), C1 63 (0.2%), F3 54 (0.2%), L3 42 (0.1%), F1 42 (0.1%)

