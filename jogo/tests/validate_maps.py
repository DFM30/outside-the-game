"""Static validation of the actual region JSON; Python 3 standard library only."""
from pathlib import Path
from collections import deque
import json, math, argparse
maps=json.loads((Path(__file__).resolve().parents[1]/'maps/regions.json').read_text())
parser=argparse.ArgumentParser()
parser.add_argument("--cell",type=int,choices=[16,32],default=16)
CELL=parser.parse_args().cell

def segdist(p,a,b):
    dx,dy=b[0]-a[0],b[1]-a[1]
    t=max(0,min(1,((p[0]-a[0])*dx+(p[1]-a[1])*dy)/(dx*dx+dy*dy)))
    return math.hypot(p[0]-a[0]-t*dx,p[1]-a[1]-t*dy)

def segments(m,solved=False):
    paths=m['paths']+([m['hidden']] if solved and 'hidden' in m else [])
    return [(a,b) for path in paths for a,b in zip(path,path[1:])]

def rect(p,r,pad=0):
    return r[0]-pad<=p[0]<r[0]+r[2]+pad and r[1]-pad<=p[1]<r[1]+r[3]+pad

def walkable(m,i,p,gate=False,solved=False):
    x,y=p; w,h=m['size'];gx,gy=m['gate']
    if x<35 or x>w-35 or y<45 or y>h-40: return False
    if abs(x-gx)<30 and (not gate or abs(y-gy)>(52 if i==0 else 65)): return False
    if 'water' in m and rect(p,m['water']):
        if i!=3: return False
        if rect(p,m['island']): pass
        elif abs(y-m['bridge_y'])>42 or (x>=m['island'][0]+m['island'][2] and not gate): return False
    if i==4 and not solved and x>m['guardian'][0]+80: return False
    if 'house' in m and rect(p,m['house'],8): return False
    return any(math.dist(p,c)<=r for c,r in m['clearings']) or any(segdist(p,a,b)<=68 for a,b in segments(m,solved))

def reachable(m,i,gate=False,solved=False):
    w,h=m['size']; start=tuple(int(v)//CELL for v in m['start']); seen={start}; q=deque([start]); failed=set()
    while q:
        x,y=q.popleft()
        for a,b in [(x+1,y),(x-1,y),(x,y+1),(x,y-1)]:
            if (a,b) in seen or (a,b) in failed: continue
            p=(a*CELL+CELL/2,b*CELL+CELL/2)
            if walkable(m,i,p,gate,solved): seen.add((a,b)); q.append((a,b))
            else: failed.add((a,b))
    return seen

def found(seen,p): return tuple(int(v)//CELL for v in p) in seen

def cross(a,b,c): return (b[0]-a[0])*(c[1]-a[1])-(b[1]-a[1])*(c[0]-a[0])
def unexpected_intersection(a,b,c,d):
    if a==b or c==d: return True
    # shared endpoints are valid unless the collinear segments overlap beyond that point
    if cross(a,b,c)==0 and cross(a,b,d)==0:
        k=0 if abs(a[0]-b[0])>=abs(a[1]-b[1]) else 1
        return min(max(a[k],b[k]),max(c[k],d[k]))>max(min(a[k],b[k]),min(c[k],d[k]))
    if any(x==y for x in (a,b) for y in (c,d)): return False
    if cross(a,b,c)*cross(a,b,d)<0 and cross(c,d,a)*cross(c,d,b)<0: return True
    return any(cross(u,v,p)==0 and min(u[0],v[0])<=p[0]<=max(u[0],v[0]) and min(u[1],v[1])<=p[1]<=max(u[1],v[1]) for p,u,v in [(a,c,d),(b,c,d),(c,a,b),(d,a,b)])

for i,m in enumerate(maps):
    seg=segments(m,True)
    for j,(a,b) in enumerate(seg):
        for c,d in seg[j+1:]:
            assert not unexpected_intersection(a,b,c,d),(i,a,b,c,d)
            if not any(p==q for p in (a,b) for q in (c,d)):
                separation=min(segdist(a,c,d),segdist(b,c,d),segdist(c,a,b),segdist(d,a,b))
                assert separation>=136,(i,'pavimentos sobrepostos',a,b,c,d,separation)
    locked=reachable(m,i); opened=reachable(m,i,True); solved=reachable(m,i,True,True) if i==4 else opened
    points=[p for group in m['rounds'] for p in group]
    if i not in (0,4): points.append(m['third'])
    for p in points: assert walkable(m,i,p) and found(locked,p),(i,'puzzle',p)
    if i==0: assert found(locked,m['guardian'])
    if i==4:
        assert not found(locked,m['guardian']) and found(opened,m['guardian'])
        assert found(locked,m['boss']), 'Arena IV deve ser acessível antes do portão'
        assert not found(opened,m['exit'])
    assert not found(locked,m['exit']) and found(solved,m['exit']),(i,'exit')
    for p in m['enemies']: assert found(solved,p),(i,'enemy',p)
    if 'boss' in m: assert found(solved,m['boss'])
    if i==3:
        for y in range(48,m['size'][1]-40,CELL):
            p=(m['island'][0]+m['island'][2]+40,y)
            assert not walkable(m,i,p)
            assert not walkable(m,i,p,True) or abs(y-m['bridge_y'])<=42
    if i==5:
        center=m['prayer']; rescue=m['rescue']
        party=[(center[0],center[1]-65)]+[(center[0]+65*math.cos(i*math.tau/3),center[1]+65*math.sin(i*math.tau/3)) for i in range(3)]
        arrivals=[(rescue[0]-80+i*45,rescue[1]+80) for i in range(3)]
        for p in [center,rescue,[rescue[0]-40,rescue[1]+45]]+party+arrivals: assert found(solved,p),(i,'rescue',p)
        assert not walkable(m,i,[2300,400],True)
    print(f'Região {i}: {m["size"][0]} x {m["size"][1]} | {len(seg)} segmentos | {len(points)} pontos de puzzle antes do portão | OK')
print('PASS: interseções, separação dos pavimentos, acessibilidade, bloqueios e progressão espacial.')
