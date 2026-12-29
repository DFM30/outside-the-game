"""Export approved art sheets to 128 px cells; do not modify puzzle graphics."""
from pathlib import Path
from PIL import Image
import numpy as np
from scipy import ndimage as nd
import sys,json
raw,dest=map(Path,sys.argv[1:3])
dest.mkdir(parents=True,exist_ok=True)
manifest={}
def cut(sheet,rows,cols,connected=True):
    source=Image.open(raw/f'{sheet}.png').convert('RGBA')
    a=np.asarray(source)
    if connected:
        lab,n=nd.label(a[:,:,3]>90,np.ones((3,3)))
        count=np.bincount(lab.ravel())
        pieces=[]
        for i,(y,x) in enumerate(nd.find_objects(lab),1):
            if count[i]<650:continue
            b=a[y,x].copy()
            b[lab[y,x]!=i]=0
            pieces.append(((y.start+y.stop)/2,(x.start+x.stop)/2,Image.fromarray(b)))
        if len(pieces)==rows*cols:
            pieces.sort(key=lambda i:i[0])
            return [[i[2] for i in sorted(pieces[r*cols:(r+1)*cols],key=lambda i:i[1])] for r in range(rows)]
        print('Grid fallback',sheet,len(pieces))
    result=[]
    for r in range(rows):
        items=[]
        for c in range(cols):
            box=(round(c*source.width/cols),round(r*source.height/rows),round((c+1)*source.width/cols),round((r+1)*source.height/rows))
            cell=source.crop(box)
            b=np.array(cell)
            b[b[:,:,3]<20]=0
            cell=Image.fromarray(b)
            bbox=cell.getchannel('A').point(lambda v:255 if v>90 else 0).getbbox()
            if bbox is None:raise ValueError((sheet,r,c))
            items.append(cell.crop(bbox))
        result.append(items)
    return result

def atlas(name,items,shared=True):
    out=Image.new('RGBA',(128*len(items),128))
    scale=min(112/max(im.height for im in items),120/max(im.width for im in items)) if shared else 1.0
    for i,im in enumerate(items):
        s=scale if shared else min(112/im.height,120/im.width)
        pic=im.resize((max(1,round(im.width*s)),max(1,round(im.height*s))),Image.Resampling.LANCZOS)
        out.alpha_composite(pic,(128*i+(128-pic.width)//2,120-pic.height))
    save(name,out)
def save(name,out):
    out.save(dest/f'{name}.png')
    manifest[name]={'width':out.width,'height':out.height}
male=['bears','eagles','tigers','eli','bruno']
female=['sheeps_f','bears_f','eagles_f','tigers_f','eli_f']
species=['wolf','polar','harpy','sabre','dragon']
for key,ids,rows,cols in [('hero_states_m',male,5,6),('hero_states_f',female,5,6),('minions',species,5,4),('rear',male+female,10,3),('boss_specials',species[1:],4,5)]:
    if not (raw/f'{key}.png').exists():continue
    prefix={'hero_states_m':'state_','hero_states_f':'state_','minions':'minion_','rear':'rear_','boss_specials':'special_'}[key]
    for id,imgs in zip(ids,cut(key,rows,cols)):
        atlas(prefix+id,imgs)
if (raw/'structures.png').exists():
    names=['wood_closed','wood_open','bridge','cottage','stone_closed','stone_open','sign','milestone','logs','mossrock','icerock','emberrock']
    for name,im in zip(names,sum(cut('structures',3,4,False),[])):
        atlas('structure_'+name,[im],False)
if (raw/'fx2_clean.png').exists():
    source=Image.open(raw/'fx2_clean.png').convert('RGBA')
    a=np.asarray(source)
    if np.mean(a[:,:,3]>100)>0.65: raise ValueError('FX sheet has opaque background')
    for r,name in enumerate(['heavy_slash','gust','projectile','heal','dissolve','ripple']):
        atlas_im=Image.new('RGBA',(768,128))
        for c in range(6):
            box=(round(c*source.width/6),round(r*source.height/6),round((c+1)*source.width/6),round((r+1)*source.height/6))
            atlas_im.alpha_composite(source.crop(box).resize((128,128),Image.Resampling.LANCZOS),(128*c,0))
        save('fx_'+name,atlas_im)
(dest/'integrated_manifest.json').write_text(json.dumps(manifest,indent=2))
print(len(manifest),'new files,',sum(v['width']//128 for v in manifest.values()),'cells')
