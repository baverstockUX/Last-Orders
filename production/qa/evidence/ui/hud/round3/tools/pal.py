# Master palette (art bible 4.1) plus Hearthlight (4.2).
P = {
 'N1':'0E0A12','N2':'1C1622','N3':'2E2536','N4':'463B4F','N5':'6A5E6E','N6':'988C94','N7':'CBBFB8','N8':'F4EDE1',
 'W1':'3A1F1A','W2':'5C3324','W3':'85502F','W4':'B07444','W5':'D9A066','W6':'F2CF8C',
 'F1':'4A1420','F2':'7A1F2B','F3':'B3322F','F4':'E0602F','F5':'F7A13B','F6':'FFE27A',
 'C1':'142033','C2':'1F3550','C3':'2F5470','C4':'4C7F94','C5':'7FB3B8','C6':'C2E3DC',
 'L1':'25381F','L2':'4F6B2E','L3':'94B04A','A1':'3D2459','A2':'6B3F8C','A3':'A574C9',
 'H1':'2A140F','H2':'5E2A12','H3':'A84A18','H4':'E07B23','H5':'FFB54D','H6':'FFE8B0',
}
def rgba(pid):
    h = P[pid]; return (int(h[0:2],16), int(h[2:4],16), int(h[4:6],16), 255)
ALL = {tuple(rgba(k)[:3]) for k in P}
def check(im):
    bad = 0
    for p in im.getdata():
        if p[3] not in (0,255): bad += 1
        elif p[3]==255 and tuple(p[:3]) not in ALL: bad += 1
    return bad
