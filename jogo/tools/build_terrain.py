"""Bake a single textured surface for the union of paths and clearings.
Requires numpy, scipy, Pillow; only needed when regenerating art, not to play.
Geometry from JSON. Scale: 2 world units per texel for small maps, 4 for expanded maps.
"""
from pathlib import Path
import json
import numpy as np
from PIL import Image, ImageDraw
from scipy.ndimage import distance_transform_edt

ROOT=Path(__file__).resolve().parents[1]
OUT=ROOT/'assets/terrain'
OUT.mkdir(exist_ok=True)
SCALE=2
RADIUS=68
source=np.asarray(Image.open(ROOT/'assets/beta2/path.png').convert('L'),dtype=np.float32)
# Neutral luminance, retaining the original stone/earth texture without imposing its hue.
source=np.clip(235+(source-source.mean())*.60,205,255)

def surface(mask, origin=(0,0)):
    inside=np.asarray(mask)>0
    h,w=inside.shape
    # Distance to the EXTERIOR of the union, never to an individual primitive.
    signed=(distance_transform_edt(inside)-distance_transform_edt(~inside))*SCALE
    y,x=np.ogrid[:h,:w]
    wx=x*SCALE+origin[0]+SCALE/2
    wy=y*SCALE+origin[1]+SCALE/2
    wav=2.0*np.sin(wx*.085+wy*.037)+1.5*np.cos(wx*.042-wy*.09)+1.2*np.sin(wx*.21+wy*.17)
    # Subtle irregular edge; the solid interior is one uninterrupted surface.
    t=np.clip((signed+wav+9)/18,0,1)
    alpha=t*t*(3-2*t)
    grain=source[(wy.astype(int)%128),(wx.astype(int)%128)]
    broad=3.0*np.sin(wx*.019+wy*.022)+2.0*np.cos(wx*.032-wy*.025)
    rgb=np.clip(grain+broad,0,255).astype(np.uint8)
    rgba=np.empty((h,w,4),dtype=np.uint8)
    rgba[:,:,:3]=rgb[:,:,None]
    rgba[:,:,3]=np.rint(alpha*255).astype(np.uint8)
    # Zero fully transparent pixels for compact export.
    rgba[rgba[:,:,3]==0,:3]=0
    return Image.fromarray(rgba,'RGBA')

def render(region, name, hidden=False):
    global SCALE
    RADIUS=128 if name.startswith('region_') and name!='region_0' else 68
    w,h=region['size']; SCALE=4 if max(w,h)>8000 else 2
    mask=Image.new('L',((w+SCALE-1)//SCALE,(h+SCALE-1)//SCALE));d=ImageDraw.Draw(mask)
    def circle(p,r):
        x,y=p;d.ellipse(((x-r)/SCALE,(y-r)/SCALE,(x+r)/SCALE,(y+r)/SCALE),fill=255)
    paths=region['paths']+([region['hidden']] if hidden else [])
    for path in paths:
        d.line([(x/SCALE,y/SCALE) for x,y in path],fill=255,width=2*RADIUS//SCALE)
        for p in path: circle(p,RADIUS)
    for p,r in region['clearings']:circle(p,r)
    surface(mask).save(OUT/f'{name}.png',optimize=True)

if __name__=='__main__':
    regions=json.loads((ROOT/'maps/regions.json').read_text())
    for i,region in enumerate(regions): render(region,f'region_{i}')
    render(regions[4],'region_4_revealed',True)
    for i,region in enumerate(json.loads((ROOT/'maps/transitions.json').read_text()),2):render(region,f'transition_{i}')
    # The island is drawn AFTER the river. Use the same world-space texture and
    # blend its navigable ellipse and narrow bridge approaches into one surface.
    SCALE=2
    island=Image.new('L',(160,225));d=ImageDraw.Draw(island)
    d.ellipse((0,0,159,224),fill=255)
    d.rectangle((0,91,159,133),fill=255)
    surface(island,(2720,735)).save(OUT/'island.png',optimize=True)
