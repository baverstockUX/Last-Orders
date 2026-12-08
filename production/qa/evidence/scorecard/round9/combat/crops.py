import sys
from PIL import Image
D=sys.argv[1]
C={ # name: (src, box, scale)
 'act1_fight_pool_close':('act1_fight',(180,430,380,640),3),
 'act1_elite_close':('act1_elite',(350,450,530,660),3),
 'archer_tell_close':('archer_tell',(940,170,1070,340),4),
 'far_archer_close':('far_archer',(700,380,1060,660),3),
 'far_archer_hero_close':('far_archer',(60,500,300,670),4),
 'fight_mixed_charge_close':('fight_mixed_charge',(590,500,920,660),3),
 'fight_mixed_edge_plate_close':('fight_mixed_charge',(1150,280,1280,460),4),
 'fight_mixed_moth_ring_close':('fight_mixed',(50,380,330,640),3),
 'grunt_tell_close':('grunt_tell',(380,400,560,640),3),
 'moth_tell_close':('moth_tell',(80,440,320,640),3),
 'moth_tell_moth_close':('moth_tell',(1040,430,1180,630),4),
 'offscreen_tell_close':('offscreen_tell',(1150,110,1280,230),4),
 'act1_boss_rim_close':('act1_boss',(900,360,1180,660),3),
 'act3_boss_rim_close':('act3_boss_after_intro',(960,360,1200,660),3),
 'act2_edge_close':('act2_fight',(0,600,320,660),4),
 'act3_edge_close':('act3_fight',(0,600,320,660),4),
 'act2_lip_close':('act2_fight',(180,325,500,375),4),
 'act3_lip_close':('act3_fight',(180,325,540,375),4),
 # Art round 5 additions
 'act1_lip_close':('act1_fight',(280,325,640,365),4),
 'act1_edge_close':('act1_fight',(0,610,320,650),4),
 'act3_boss_left_close':('act3_boss',(0,300,420,670),2),
 'act3_boss_rake_close':('act3_boss_after_intro',(1100,460,1220,560),4),
 'glance_word_close':('tray_natural_one',(8,140,292,272),3),  # round 8: re-boxed on the whole tray
 # Art round 6 additions
 'grunt_release_close':('grunt_release',(300,380,700,640),3),
 'hint_strip_close':('act1_fight',(0,670,640,720),3),
 'act1_floor_pool_close':('act1_fight',(150,560,450,670),3),
 'act3_boss_sweep_close':('act3_boss_after_intro',(560,470,1240,600),2),  # round 8: re-boxed on the sweep bar and the rake
 # Art round 8 additions (re-boxed bench crops and the new hostile marks)
 'tray_hud150_crowded_close':('tray_hud150_crowded',(14,206,432,344),3),
 'tray_colourblind_text150_pad_close':('tray_colourblind_text150_pad',(8,168,386,312),3),
 'fight_mixed_arrow_close':('fight_mixed',(470,455,590,515),4),
 'fight_mixed_charge_fire_close':('fight_mixed_charge',(30,600,210,660),4),
 'fight_mixed_charge_aim_close':('fight_mixed_charge',(1100,330,1280,470),3),
 'tray_orb_close':('tray_spent_one_in_play',(600,460,700,520),4),
 'act3_bottle_close':('act3_fight',(990,420,1090,500),4),
 'water_glint_close':('tray_spent_one_in_play',(1080,630,1280,680),4),
 'act1_elite_bars_close':('act1_elite',(300,380,760,560),2),
 'offscreen_tell_brackets_close':('offscreen_tell',(0,470,200,720),3),
}
boxes={k:tuple(map(int,v.split(','))) for k,v in (a.split('=') for a in sys.argv[2:])}
for n,(src,box,s) in C.items():
    box=boxes.get(n,box)
    if box is None: continue
    import os
    if not os.path.exists(f'{D}/{src}.png'): continue
    im=Image.open(f'{D}/{src}.png').convert('RGB').crop(box)
    im.resize((im.width*s,im.height*s),Image.NEAREST).save(f'{D}/{n}.png')
    print(n,im.size,'x',s)
