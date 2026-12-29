"""Static verification of baked ground. Requires Pillow and NumPy."""
from pathlib import Path
import json, math
from PIL import Image
import numpy as np
root=Path(__file__).resolve().parents[1]
regions=json.loads((root/'maps/regions.json').read_text())
transitions=json.loads((root/'maps/transitions.json').read_text())
world=(root/'scripts/world.gd').read_text()
assert 'draw_texture_rect(terrain_texture,Rect2(Vector2.ZERO,size),false,trail.lerp(' in world
assert 'organic_clearing' not in world and 'trail.darkened(0.23)' not in world and 'hd_path_cells' not in world
assert 'key += "_revealed"' in world and 'draw_texture_rect(ISLAND_TERRAIN' in world
assert 'outside_beta214_checkpoint.cfg' in (root/'scripts/main.gd').read_text()
for name,m in [(f'region_{i}',m) for i,m in enumerate(regions)]+[(f'transition_{i}',m) for i,m in enumerate(transitions,2)]+[('region_4_revealed',regions[4])]:
    im=Image.open(root/'assets/terrain'/f'{name}.png'); a=np.asarray(im)
    scale=4 if max(m['size'])>8000 else 2
    assert im.mode=='RGBA' and im.size==tuple((v+scale-1)//scale for v in m['size'])
    assert (a[:,:,3]==0).any() and (a[:,:,3]==255).any() and ((a[:,:,3]>0)&(a[:,:,3]<255)).any()
    # The centre and inner portion of all clearings must be solid, including the former trail edges.
    for (x,y),r in m['clearings']:
        for radius in (0,min(68,r-20),max(0,r-20)):
            for angle in np.arange(0,math.tau,math.tau/16):
                px=int((x+radius*math.cos(angle))/scale);py=int((y+radius*math.sin(angle))/scale)
                if 0<=px<im.width and 0<=py<im.height: assert a[py,px,3]==255,(name,x,y,r,px,py)
    print('PASS',name,'dimensões, transparência periférica e interior contínuo')
island=np.asarray(Image.open(root/'assets/terrain/island.png'))
assert island.shape==(225,160,4) and (island[112,10:150,3]==255).all()
print('PASS ilha e integração estática da camada visual')
