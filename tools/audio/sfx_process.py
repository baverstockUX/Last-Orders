# Trims, fades and levels raw ElevenLabs SFX takes into assets/audio/sfx/oneshots.
# Usage: python3 tools/audio/sfx_process.py <out dir> [<work dir> <pick json>]
#   Pass 1 (no extra args): reads /tmp/sfxgen/analysis.json and raw/*.mp3, uses PICK below,
#   then builds the two mixes (crit_ring, fumble_clunk).
#   Later passes: <work dir> holds analysis.json ({label: [{gid}, ...]}) and raw/<gid>.mp3;
#   <pick json> is {label: [[take indices], target RMS dBFS]}. No mixes; the manifest goes to <work dir>.
#   Pass 3 on: the pick json may also carry "_sequences": {name: {"files": [processed .ogg names],
#   "offsets_s": [...], "gains_db": [...], "max_s": optional cut with a 60 ms fade}}, which lays processed takes one after another into <name>.ogg
#   (transition_stairs: three quick footsteps from two single-step takes).
# PICK: cue -> (take indices, target RMS dBFS of the audible part).
import json, subprocess, numpy as np, sys, os
WORK=sys.argv[2] if len(sys.argv)>3 else '/tmp/sfxgen'
a=json.load(open(f'{WORK}/analysis.json'))
OUT=sys.argv[1]; os.makedirs(OUT,exist_ok=True)
# label: ([take indices], target active RMS dBFS)
PICK={
'footstep':([0,1,2,3],-21),'sword_swing':([0,1,2,3],-16),'hit_flesh':([0,1,2,3],-15),'enemy_hurt':([0,1,2,3],-17),
'enemy_death':([0,1,2,3],-18),'player_hurt':([1,2],-17),'ui_move':([2],-25),'coins':([0,2],-20),'dice_land':([0,1,2],-20),
'jump':([0,1,2],-21),'land':([0,1,2],-21),'dash':([0,1],-19),'sword_heavy':([0,2],-15),'hit_crit':([2],-14),
'crit_sting':([2],-17),'fumble_sting':([0],-17),'boss_intro':([0],-15),'boss_death':([1],-15),'player_death':([2],-16),
'spell_fire':([1],-16),'spell_frost':([0],-18),'spell_arcane':([1],-18),'spell_fizzle':([0],-19),'potion':([0],-20),
'dice_tumble':([0],-21),'dice_rattle':([1],-21),'dice_knock':([0],-20),'pickup':([1],-21),'chest_open':([1],-18),
'level_up':([1],-18),'shop_bell':([1],-20),'forge_buy':([1],-19),'anvil_strike':([1],-17),'ui_confirm':([1],-23),
'ui_back':([0],-24),'ui_open':([0],-24),'ui_denied':([1],-23),'ui_success':([0],-21),'ui_failure':([1],-21),
'map_move':([0],-22),'event_open':([0],-22),'door_slam':([0],-16),'door_open':([0],-19),'door_rattle':([0],-20),
'cellar_door':([0],-18),'tavern_bell':([0],-19),'thunder':([0],-21),'wave_start':([0],-17),'trap':([0],-17),
'hazard_spike_rattle':([0],-20),'hazard_spike_extend':([0],-17),'hazard_barrel_creak':([0],-21),'hazard_barrel_burst':([0],-16),
'fire_crackle':([0],-21)}
PASS1=len(sys.argv)<=3
if not PASS1:
    PICKJSON=json.load(open(sys.argv[3]))
    PICK={k:(v[0],v[1]) for k,v in PICKJSON.items() if not k.startswith('_')}
SR=44100
def load(gid):
    raw=subprocess.run(['ffmpeg','-v','error','-i',f'{WORK}/raw/{gid}.mp3','-f','f32le','-ac','2','-ar',str(SR),'-'],capture_output=True).stdout
    return np.frombuffer(raw,dtype=np.float32).reshape(-1,2).copy()
def proc(x,target):
    m=np.abs(x).max(axis=1); peak=m.max()
    idx=np.where(m>peak*10**(-36/20))[0]
    s=max(0,idx[0]-int(0.004*SR)); e=min(len(x),idx[-1]+int(0.05*SR))
    # tail: cut where it falls below -50 dB rel peak
    idx2=np.where(m>peak*10**(-50/20))[0]; e=min(len(x),max(e,idx2[-1]+int(0.02*SR)))
    y=x[s:e].copy()
    fi=int(0.003*SR); y[:fi]*=np.linspace(0,1,fi)[:,None]
    fo=min(len(y)//4,int(0.06*SR)); y[-fo:]*=np.linspace(1,0,fo)[:,None]
    act=y[np.abs(y).max(axis=1)>peak*10**(-36/20)]
    rms=20*np.log10(np.sqrt(np.mean(act**2))+1e-9)
    pk0=20*np.log10(np.abs(y).max()+1e-9)
    g=min(target-rms,(-1-pk0)+4)
    y*=10**(g/20)
    # soft limit at -1 dBFS
    lim=10**(-1/20); pk=np.abs(y).max()
    if pk>lim:
        y=np.tanh(y/lim*0.9)/np.tanh(0.9*pk/lim)*lim if False else y
        k=lim; over=np.abs(y)>k*0.7
        y=np.where(over,np.sign(y)*(k*0.7+(k*0.3)*np.tanh((np.abs(y)-k*0.7)/(k*0.3))),y)
    return y.astype(np.float32)
manifest={}
for lab,(idxs,tgt) in PICK.items():
    files=[]
    for n,i in enumerate(idxs):
        t=a[lab][i]; y=proc(load(t['gid']),tgt)
        name=f'{lab}.ogg' if n==0 else f'{lab}_{n+1}.ogg'
        p=subprocess.run(['ffmpeg','-v','error','-y','-f','f32le','-ac','2','-ar',str(SR),'-i','-','-c:a','libvorbis','-q:a','5',f'{OUT}/{name}'],input=y.tobytes())
        files.append(dict(file=name,gid=t['gid'],dur=round(len(y)/SR,2),peak_db=round(float(20*np.log10(np.abs(y).max())),1)))
    manifest[lab]=files
import shutil
def mix(a,b,off,gb):
    A=load2(a);B=load2(b)*10**(gb/20);n=max(len(A),int(off*SR)+len(B));o=np.zeros((n,2),np.float32);o[:len(A)]+=A;o[int(off*SR):int(off*SR)+len(B)]+=B
    pk=np.abs(o).max(); o*=10**(-1/20)/pk if pk>10**(-1/20) else 1
    return o
def load2(f):
    raw=subprocess.run(['ffmpeg','-v','error','-i',f'{OUT}/{f}','-f','f32le','-ac','2','-ar',str(SR),'-'],capture_output=True).stdout
    return np.frombuffer(raw,dtype=np.float32).reshape(-1,2).copy()
for name,a_,b_,off,gb in ([] if not PASS1 else [('crit_ring.ogg','hit_crit.ogg','crit_sting.ogg',0.08,-3),('fumble_clunk.ogg','land_3.ogg','fumble_sting.ogg',0.05,-1)]):
    o=mix(a_,b_,off,gb)
    subprocess.run(['ffmpeg','-v','error','-y','-f','f32le','-ac','2','-ar',str(SR),'-i','-','-c:a','libvorbis','-q:a','5',f'{OUT}/{name}'],input=o.tobytes())
    manifest[name[:-4]]=[dict(file=name,gid='mix:'+a_+'+'+b_,dur=round(len(o)/SR,2))]
for name,q in ({} if PASS1 else PICKJSON.get('_sequences',{})).items():
    parts=[load2(f)*10**(g/20) for f,g in zip(q['files'],q['gains_db'])]
    n=max(int(o*SR)+len(x) for o,x in zip(q['offsets_s'],parts)); o=np.zeros((n,2),np.float32)
    for off,x in zip(q['offsets_s'],parts): o[int(off*SR):int(off*SR)+len(x)]+=x
    if 'max_s' in q and len(o)>int(q['max_s']*SR):
        o=o[:int(q['max_s']*SR)].copy(); fo=int(0.06*SR); o[-fo:]*=np.linspace(1,0,fo)[:,None]
    pk=np.abs(o).max(); o*=10**(-1/20)/pk if pk>10**(-1/20) else 1
    subprocess.run(['ffmpeg','-v','error','-y','-f','f32le','-ac','2','-ar',str(SR),'-i','-','-c:a','libvorbis','-q:a','5',f'{OUT}/{name}.ogg'],input=o.tobytes())
    manifest[name]=[dict(file=name+'.ogg',gid='sequence:'+'+'.join(q['files']),dur=round(len(o)/SR,2),peak_db=round(float(20*np.log10(np.abs(o).max())),1))]
json.dump(manifest,open(f'{OUT}/../manifest.json' if PASS1 else f'{WORK}/manifest.json','w'),indent=1)
for k,v in manifest.items(): print(k,[(f['file'],f['dur'],f['peak_db']) for f in v])
