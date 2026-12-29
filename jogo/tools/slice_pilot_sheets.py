"""Slice original pilot assets (wolf and decor). Each output keeps alpha."""
from pathlib import Path
import sys
from PIL import Image
import numpy as np
from scipy import ndimage as nd
src=Path(sys.argv[1])
out=Path(__file__).resolve().parents[1]/'assets/v3'
def components(name,n):
    a=np.asarray(Image.open(src/f'{name}.png').convert('RGBA'))
    lab,_=nd.label(a[:,:,3]>80,np.ones((3,3)))
    counts=np.bincount(lab.ravel())
    parts=[]
    for i,(y,x) in enumerate(nd.find_objects(lab),1):
        if counts[i]<500:continue
        rgba=a[y,x].copy()
        rgba[lab[y,x]!=i]=0
        parts.append(((y.start+y.stop)/2,(x.start+x.stop)/2,Image.fromarray(rgba)))
    assert len(parts)==n,(name,len(parts))
    return sorted(parts,key=lambda x:x[0])
def pad(im,scale):
    factor=min(scale,120/im.width,116/im.height)
    p=im.resize((round(im.width*factor),round(im.height*factor)),Image.Resampling.LANCZOS)
    canvas=Image.new('RGBA',(128,128))
    canvas.alpha_composite(p,(64-p.width//2,120-p.height))
    return canvas
wolf=components('wolf',20)
for j,key in enumerate(['idle','run','attack','defeat']):
    strip=Image.new('RGBA',(640,128))
    for i,(_,_,im) in enumerate(sorted(wolf[j*5:j*5+5],key=lambda t:t[1])):
        strip.alpha_composite(pad(im,0.48),(i*128,0))
    strip.save(out/f'wolf_{key}.png')
if (src/'trees.png').exists():
    decor=components('trees',4)
    for (_,_,im),name in zip(sorted(decor[:2],key=lambda x:x[1])+sorted(decor[2:],key=lambda x:x[1]),['pine','oak','rock','fern']):
        pad(im,120/max(im.size)).save(out/f'{name}.png')
