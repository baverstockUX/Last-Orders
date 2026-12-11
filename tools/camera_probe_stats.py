import csv,sys,math
for p in sys.argv[1:]:
    r=[(float(a['t']),float(a['x']),float(a['y']),float(a['zoom'])) for a in csv.DictReader(open(p))]
    r=[x for x in r if x[0]>=2.0]
    zc=sum(1 for a,b in zip(r,r[1:]) if abs(a[3]-b[3])>1e-4)
    steps=[]; prev=None
    for a,b in zip(r,r[1:]):
        if abs(a[3]-b[3])>1e-4:
            if prev is None or b[0]-prev>0.3: steps.append(b[0])
            prev=b[0]
    sp=[math.hypot(b[1]-a[1],b[2]-a[2])/max(b[0]-a[0],1e-4) for a,b in zip(r,r[1:])]
    rev=0;lastsign=0
    for a,b in zip(r,r[1:]):
        dx=b[1]-a[1]
        if abs(dx)>0.5:
            s=1 if dx>0 else -1
            if lastsign and s!=lastsign: rev+=1
            lastsign=s
    dur=r[-1][0]-r[0][0]
    moving=sum(1 for s in sp if s>5)/len(sp)
    print(p.split('/')[-2], f"dur={dur:.0f}s zoom_moves={len(steps)} ({len(steps)/dur*60:.1f}/min) zoom range={min(x[3] for x in r):.2f}-{max(x[3] for x in r):.2f} mean_pan={sum(sp)/len(sp):.0f}px/s p95={sorted(sp)[int(len(sp)*.95)]:.0f} dir_reversals={rev/dur*60:.0f}/min moving={moving:.0%}")
