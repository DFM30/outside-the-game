"""Static geometry and puzzle checks. Raster reachability, not Godot execution.
Requires Pillow, NumPy, SciPy (only for this development test)."""
from pathlib import Path
import json, math, re, sys, zipfile, collections
from PIL import Image, ImageDraw
import numpy as np
from scipy.ndimage import label
ROOT=Path(__file__).resolve().parents[1]
regions=json.loads((ROOT/'maps/regions.json').read_text())
BASE=8

def connected(m,i,gate=False,guardian=False,transition=False,block=False):
    W,H=m['size']; s=BASE
    im=Image.new('L',((W+s-1)//s,(H+s-1)//s)); draw=ImageDraw.Draw(im)
    def disk(p,r):
        x,y=p; draw.ellipse(((x-r)/s,(y-r)/s,(x+r)/s,(y+r)/s),fill=1)
    for path in m['paths']+([m['hidden']] if guardian and 'hidden' in m else []):
        draw.line([(x/s,y/s) for x,y in path],fill=1,width=round((136 if transition or i==0 else 256)/s))
        for p in path:disk(p,68 if transition or i==0 else 128)
    for p,r in m['clearings']:disk(p,r)
    a=np.array(im,dtype=bool); y,x=np.ogrid[:a.shape[0],:a.shape[1]];x=x*s;y=y*s
    a&=(x>=35)&(x<=W-35)&(y>=45)&(y<=H-40)
    gx,gy=m['gate'];a&=~((abs(x-gx)<30)&((not gate)|(abs(y-gy)>(52 if i==0 else 65))))
    def rect(r,pad=0):
        X,Y,w,h=r;return (x>=X-pad)&(x<X+w+pad)&(y>=Y-pad)&(y<Y+h+pad)
    if 'water' in m:a&=~rect(m['water'])
    if 'island' in m:
        ix,iy,iw,ih=m['island'];by=m['bridge_y'];a&=~(rect(m['island'])&((((x-(ix+iw/2))/160)**2+((y-by)/225)**2)>1)&(abs(y-by)>42))
    for j,r in enumerate(m.get('waters',[])):a&=~(rect(r)&((abs(y-m['bridge_y'])>42)|(j==1 and not gate)))
    if i==4 and not transition and not guardian:a&=(x<=m['guardian'][0]+80)
    if 'house' in m:a&=~rect(m['house'],8)
    if block:
        bx,by=m['learning_sites'][1];a&=(x<=bx+155)
        for cx,cy in [(1,0),(2,1),(0,0)]:a&=~rect([bx-90+48*cx-19,by-45+48*cy-19,38,38])
    lab,_=label(a)
    sx,sy=m['start'];sid=lab[round(sy/s),round(sx/s)];assert sid!=0,(i,'start')
    def found(p,near=0):
        X,Y=p; cx,cy=round(X/s),round(Y/s)
        if near==0:return 0<=cx<lab.shape[1] and 0<=cy<lab.shape[0] and lab[cy,cx]==sid
        for j in range(max(0,cy-math.ceil(near/s)),min(lab.shape[0],cy+math.ceil(near/s)+1)):
            for k in range(max(0,cx-math.ceil(near/s)),min(lab.shape[1],cx+math.ceil(near/s)+1)):
                if lab[j,k]==sid and math.hypot(k*s-X,j*s-Y)<=near:return True
        return False
    return found

for i,m in enumerate(regions):
    locked=connected(m,i);opened=connected(m,i,True,True)
    assert not locked(m['exit']) and opened(m['exit']),(i,'exit')
    pts=[]
    if i==0:pts=[m['guardian']]
    if i in (1,2):pts=sum(m['rounds'],[])+[m['third']]+m.get('learning_sites',[])
    if i>=3:pts=m['learning_sites']
    pts=pts+m.get('page_sites',[])+m.get('memory_sites',[])
    for k in ('morse_reference','memory_start'):
        if k in m:pts.append(m[k])
    for p in pts:assert locked(p,45),(i,p,'unreachable')
    if 'boss' in m:assert opened(m['boss'],30),(i,'boss')
    if i==4:assert connected(m,i,True)(m['guardian'],45) and not connected(m,i,True)(m['exit'])
    if i==5:
        f=connected(m,i,block=True);bx,by=m['learning_sites'][1]
        assert f([bx-90,by-93],25) and f([bx-155,by+125],25)
        for k in ('prayer','rescue'):assert opened(m[k],20)
    # Check texture dimensions / bounds and all station center pixels.
    scale=4 if max(m['size'])>8000 else 2
    im=Image.open(ROOT/'assets/terrain'/f'region_{i}.png')
    assert im.size==tuple((v+scale-1)//scale for v in m['size'])
    for p in pts:assert im.getpixel((int(p[0]/scale),int(p[1]/scale)))[3]>=240,(i,p,'terrain')
    print('PASS fase',i,': saída,',len(pts),'estações, terreno; dimensões',m['size'])
for i,m in enumerate(json.loads((ROOT/'maps/transitions.json').read_text()),2):
    f=connected(m,i-1,transition=True)
    for p in [m['exit']]+[it['pos'] for it in m.get('items',[])]:assert f(p,35),(i,p)
    print('PASS transição',i)
# Baseline is optional for shipping a standalone test.
if len(sys.argv)>1:
    with zipfile.ZipFile(sys.argv[1]) as z:old=json.loads(z.read(next(n for n in z.namelist() if n.endswith('/maps/regions.json'))))
    for i in (1,2):
        assert len(regions[i]['paths'])==len(old[i]['paths'])
        a=sum(old[i]['rounds'],[])+old[i].get('learning_sites',[]);b=sum(regions[i]['rounds'],[])+regions[i].get('learning_sites',[])
        assert all(abs(math.dist(b[j],b[k])/math.dist(a[j],a[k])-4)<.0001 for j in range(len(a)) for k in range(j+1,len(a)) if a[j]!=a[k])
        print('PASS distância entre inscrições/estações fase',i,'4x')
    for i in (3,4,5):
        a=old[i]['learning_sites'];b=regions[i]['learning_sites']
        ratios=[math.dist(b[j],b[j+1])/math.dist(a[j],a[j+1]) for j in (0,1)]
        assert min(ratios)>=4
        print('PASS distância fase',i,':',*[round(r,2) for r in ratios])
assert len(regions[3]['page_sites'])==3 and len(regions[4]['memory_sites'])==5
assert min(math.dist(a,b) for a,b in zip(regions[3]['page_sites'],regions[3]['page_sites'][1:]))>500
assert min(math.dist(a,b) for a,b in zip(regions[4]['memory_sites'],regions[4]['memory_sites'][1:]))>500
assert regions[3]['morse_reference'][0]<regions[3]['learning_sites'][2][0]
assert regions[4]['memory_start'][0]<regions[4]['memory_sites'][0][0]<regions[4]['memory_sites'][-1][0]<regions[4]['learning_sites'][1][0]
main=(ROOT/'scripts/main.gd').read_text();ui=(ROOT/'scripts/learning_panel.gd').read_text();field=(ROOT/'scripts/field_art.gd').read_text()
alphabet=json.loads(re.search(r'const MORSE_ALPHABET = (\[[^\n]+\])',ui)[1]);codes='...- . .-. -.. .- -.. .'.split(); assert ''.join(chr(65+alphabet.index(c)) for c in codes)=='VERDADE'
assert 'g.field_memory_seen.size()==5' in (ROOT/'scripts/memory_puzzle.gd').read_text() and 'g.field_memory_reviewed.size()==5' in (ROOT/'scripts/memory_puzzle.gd').read_text() and 'interact_field_memory()' in main
assert 'g.memory_object_position(i)' in field and 'g.field_page_position(i)' in field
assert 'MORSE_GUIDE' in main and 'var groups' not in ui[ui.index('func morse()'):ui.index('func show_morse_reference')]
for i in range(3): assert Image.open(ROOT/'assets/beta21'/f'page_worn_{i}.png').size==(128,128)
# Read the actual image groups by extracting horizontal runs of light ink at the center line.
im=np.asarray(Image.open(ROOT/'assets/beta2/morse.png').convert('RGB')); y=im.shape[0]//2; row=im[y,:,0]>220
for i,code in enumerate(codes):
    ink=row[i*200+20:(i+1)*200-20];changes=np.diff(np.r_[False,ink,False].astype(int));starts=np.where(changes==1)[0];ends=np.where(changes==-1)[0];read=''.join('-' if b-a>32 else '.' for a,b in zip(starts,ends));assert read==code,(i,read,code)
print('PASS E10/E15/E18: locais, fluxo de ida/volta, alfabeto e imagem Morse, papéis 128x128')
