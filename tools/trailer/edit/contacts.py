import os, sys
CAP = os.environ.get('TRAILER_CAP', '/tmp/cap')
for src in sys.argv[1:]:
    rows=[l.split(',') for l in open(f'{CAP}/{src}.csv').read().split('\n')[1:] if l.strip()]
    segs=[]; cur=None
    for r in rows:
        f,px,py,ex,ey=[float(v) for v in r]
        c = px>=0 and ex>=0 and abs(ex-px)<170 and abs(ey-py)<200
        if c and cur is None: cur=f
        if not c and cur is not None:
            if f-cur>=8: segs.append((cur/30,(f-cur)/30))
            cur=None
    print(src, ' '.join('%.1f(%.1f)'%s for s in segs))
