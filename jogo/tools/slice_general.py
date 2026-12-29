"""Recorta os atlas aprovados para recursos 128x128 e pisos repetíveis.
Uma linha deve conter exatamente o número previsto de corpos principais.
Não altera imagens de código Morse/reflexos ou a geometria dos mapas.
"""
from pathlib import Path
from PIL import Image
from scipy import ndimage as nd
import numpy as np
import sys, json
raw=Path(sys.argv[1]).resolve()
dest=Path(sys.argv[2]).resolve()
dest.mkdir(parents=True,exist_ok=True)
manifest={}
def components(name):
    a=np.asarray(Image.open(raw/f'{name}.png').convert('RGBA'))
    lab,_=nd.label(a[:,:,3]>90,np.ones((3,3)))
    counts=np.bincount(lab.ravel())
    parts=[]
    for i,(y,x) in enumerate(nd.find_objects(lab),1):
        if counts[i]<500: continue
        rgba=a[y,x].copy()
        rgba[lab[y,x]!=i]=0
        parts.append(((y.start+y.stop)/2,(x.start+x.stop)/2,Image.fromarray(rgba)))
    return sorted(parts,key=lambda x:x[0])
def rows(name,r,c):
    parts=components(name)
    if len(parts)!=r*c:
        raise ValueError(f'{name}: esperados {r*c}, detectados {len(parts)}: {[(round(y),round(x),im.size) for y,x,im in parts]}')
    return [[x[2] for x in sorted(parts[j*c:(j+1)*c],key=lambda x:x[1])] for j in range(r)]
def tile(im,scale=None):
    factor=min(120/im.width,112/im.height) if scale is None else min(scale,120/im.width,112/im.height)
    pic=im.resize((max(1,round(im.width*factor)),max(1,round(im.height*factor))),Image.Resampling.LANCZOS)
    out=Image.new('RGBA',(128,128))
    out.alpha_composite(pic,((128-pic.width)//2,120-pic.height))
    return out
def save(im,name):
    im.save(dest/f'{name}.png')
    manifest[name]={"width":im.width,"height":im.height}
def register_sheet(name,imgs):
    atlas=Image.new('RGBA',(128*len(imgs),128))
    scale=112/max(im.height for im in imgs)
    for i,im in enumerate(imgs):
        atlas.alpha_composite(tile(im,scale),(128*i,0))
    save(atlas,name)
def generate(key):
    if key=='herois':
        for name,images in zip(['bears','eagles','tigers','eli','bruno'],rows(key,5,6)):
            register_sheet('hero_'+name,images)
    elif key=='acoes':
        for name,images in zip(['bears','eagles','tigers','eli','bruno'],rows(key,5,6)):
            register_sheet('action_'+name,images)
    elif key=='femininas':
        for name,images in zip(['sheeps','bears','eagles','tigers','eli'],rows(key,5,6)):
            register_sheet('hero_'+name+'_f',images)
    elif key=='acoes_f':
        for name,images in zip(['sheeps','bears','eagles','tigers','eli'],rows(key,5,6)):
            register_sheet('action_'+name+'_f',images)
    elif key=='tigresa':
        register_sheet('hero_tigers_f',rows(key,1,6)[0])
    elif key=='criaturas':
        for name,images in zip(['polar','harpy','sabre','dragon'],rows(key,4,5)):
            register_sheet('boss_'+name,images)
    elif key=='ambientes':
        a=Image.open(raw/f'{key}.png').convert('RGB')
        for i,name in enumerate(['camp','forest_general','water_shore','ruins_general','ember_general','garden_general']):
            x=i%3; y=i//3
            im=a.crop((round(x*a.width/3),round(y*a.height/2),round((x+1)*a.width/3),round((y+1)*a.height/2)))
            save(im.resize((1024,1024),Image.Resampling.LANCZOS),'ground_'+name)
    elif key=='decor':
        names=['tent','torch','chest_prop','logs','pine_general','oak_general','rocks_general','fern_general','copper_tree','pillar','ruin_arch','wall','burnt_tree','garden_tree','garden_arch','flowers']
        for name,im in zip(names,[i for row in rows(key,4,4) for i in row]): save(tile(im),'prop_'+name)
    elif key=='efeitos':
        im=Image.open(raw/f'{key}.png').convert('RGBA')
        for row,name in enumerate(['slash','impact','dust','shockwave','emerald','prayer']):
            atlas=Image.new('RGBA',(768,128))
            for col in range(6):
                box=(round(col*im.width/6),round(row*im.height/6),round((col+1)*im.width/6),round((row+1)*im.height/6))
                frame=im.crop(box).resize((128,128),Image.Resampling.LANCZOS)
                atlas.alpha_composite(frame,(col*128,0))
            save(atlas,'fx_'+name)
    elif key=='interface':
        names=['book','map','backpack','lantern','attack','dash','interact','radiance','health','compass','pause','settings']
        im=Image.open(raw/f'{key}.png').convert('RGBA')
        for i,name in enumerate(names):
            row,col=divmod(i,4)
            cell=im.crop((round(col*im.width/4),round(row*im.height/3),round((col+1)*im.width/4),round((row+1)*im.height/3)))
            a=np.array(cell)
            a[a[:,:,3]<16]=0
            cell=Image.fromarray(a)
            bbox=cell.getchannel('A').point(lambda v:255 if v>90 else 0).getbbox()
            save(tile(cell.crop(bbox)),'ui_'+name)
    elif key=='itens':
        names=['lantern','bible','battery','medicine','beard','bird','delight','page0','page1','page2','chest_closed','chest_open','vase_tall','vase_short','candle_on','candle_off','book','statue','note','crown']
        images=[i for row in rows(key,4,5) for i in row]
        # Compare pairs at identical scale so height/shape remain clues.
        for group in [(10,11),(12,13),(14,15)]:
            scale=min(min(120/images[i].width,112/images[i].height) for i in group)
            for i in group: save(tile(images[i],scale),'item_'+names[i])
        for i,(name,im) in enumerate(zip(names,images)):
            if i not in range(10,16): save(tile(im),'item_'+name)
for key in sys.argv[3:] or ['herois','criaturas','ambientes','decor','itens','acoes','femininas','acoes_f','tigresa','efeitos','interface']:
    generate(key)
(dest/'general_manifest.json').write_text(json.dumps(manifest,indent=2))
print('OK',len(manifest),'PNG',','.join(manifest))
