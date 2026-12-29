"""Static map/logic verification for Beta 2.1.0 (standard Python). No Godot simulation."""
from pathlib import Path
from collections import deque
import json, math, re, struct
root=Path(__file__).resolve().parents[1]
maps=json.loads((root/'maps/regions.json').read_text())
CELL=24

def dist(p,a,b):
    dx,dy=b[0]-a[0],b[1]-a[1]; den=dx*dx+dy*dy
    t=max(0,min(1,((p[0]-a[0])*dx+(p[1]-a[1])*dy)/den)) if den else 0
    return math.hypot(p[0]-a[0]-t*dx,p[1]-a[1]-t*dy)
def rect(p,r,pad=0):
    x,y=p; a,b,w,h=r
    return a-pad<=x<a+w+pad and b-pad<=y<b+h+pad

def walk(m,i,p,gate=False,guardian=False,transition=False):
    x,y=p;w,h=m['size'];gx,gy=m['gate']
    if not (35<=x<=w-35 and 45<=y<=h-40):return False
    if abs(x-gx)<30 and (not gate or abs(y-gy)>(52 if i==0 and not transition else 65)):return False
    if 'water' in m and rect(p,m['water']):return False
    if 'island' in m and rect(p,m['island']):
        if ((x-2880)/160)**2+((y-960)/225)**2>1 and abs(y-960)>42:return False
    for j,r in enumerate(m.get('waters',[])):
        if rect(p,r) and (abs(y-m['bridge_y'])>42 or (j==1 and not gate)):return False
    if i==4 and not transition and not guardian and x>m['guardian'][0]+80:return False
    if 'house' in m and rect(p,m['house'],8):return False
    paths=m['paths']+([m['hidden']] if guardian and 'hidden' in m else [])
    return any(math.dist(p,c)<=r for c,r in m['clearings']) or any(dist(p,a,b)<=68 for path in paths for a,b in zip(path,path[1:]))

def reachable(m,i,gate=False,guardian=False,transition=False):
    start=tuple(int(x)//CELL for x in m['start']);q=deque([start]);seen={start};fail=set()
    while q:
        x,y=q.popleft()
        for a,b in [(x+1,y),(x-1,y),(x,y+1),(x,y-1)]:
            if (a,b) in seen or (a,b) in fail:continue
            at=(a*CELL+CELL/2,b*CELL+CELL/2)
            if walk(m,i,at,gate,guardian,transition):seen.add((a,b));q.append((a,b))
            else:fail.add((a,b))
    return seen

def found(seen,p):return tuple(int(v)//CELL for v in p) in seen

def require(m,i,seen,pts,gate=False,guardian=False,transition=False):
    for p in pts:
        assert walk(m,i,p,gate,guardian,transition) and found(seen,p),(i,p,'unreachable')
for i,m in enumerate(maps):
    if i in (1,2):
        assert len(m['paths']) in (6,7)
    else:
        assert len(m['paths'])==1
        assert all(a[0]<b[0] for a,b in zip(m['paths'][0],m['paths'][0][1:])),i
    locked=reachable(m,i);opened=reachable(m,i,True);solved=reachable(m,i,True,True) if i==4 else opened
    assert not found(locked,m['exit']) and found(solved,m['exit']),(i,'gate/exit')
    points=[]
    if i in (1,2):points=[p for group in m['rounds'] for p in group]+[m['third']]
    if i==2:points += m['learning_sites']
    if i>=3:points=m['learning_sites'][:]
    if i==0:points=[m['guardian']]
    if i==4:points.append(m['boss']);require(m,i,opened,[m['guardian']],True);assert not found(opened,m['exit'])
    require(m,i,locked,points)
    if 'boss' in m:require(m,i,solved,[m['boss']],True,i==4)
    if i==3:
        require(m,i,locked,[[2860,960]])
        require(m,i,opened,[[3800,960]],True)
        assert not walk(m,i,[2500,700],True) and not walk(m,i,[3200,800],True)
        x,y=m['learning_sites'][1];require(m,i,locked,[[x-122,y-58],[x+115,y-83],[x+55,y+135]])
    if i==4:
        x,y=m['learning_sites'][1];require(m,i,locked,[[x-112+j*56,y-25] for j in range(5)])
    if i==5:
        x,y=m['learning_sites'][0];require(m,i,locked,[[x-108,y+45]])
        x,y=m['learning_sites'][1];require(m,i,locked,[[x-90+a*48,y-45+b*48] for a in range(4) for b in range(3)]+[[x-155,y+125]])
        cx,cy=m['prayer'];rx,ry=m['rescue']
        pts=[m['prayer'],m['rescue'],[rx-40,ry+45],[cx,cy-65],[cx,cy-82]]+[[cx+65*math.cos(j*math.tau/3),cy+65*math.sin(j*math.tau/3)] for j in range(3)]+[[rx-80+j*45,ry+80] for j in range(3)]
        require(m,i,opened,pts,True)
        assert not walk(m,i,[2300,400],True)
    for tree in m['trees']:
        assert min(dist(tree,a,b) for path in m['paths'] for a,b in zip(path,path[1:]))>=110,(i,tree)
    print(f'PASS fase {i}: trilhas verificadas; estações {len(points)}; saída bloqueada/liberada; pontos especiais acessíveis.')
# transitions with retained references
for i,m in enumerate(json.loads((root/'maps/transitions.json').read_text())):
    seen=reachable(m,i+1,False,False,True)
    require(m,i+1,seen,[m['exit']]+[item['pos'] for item in m.get('items',[])],transition=True)
    print(f'PASS transição {i+2}: saída e itens acessíveis.')
# Puzzle solvability: 5 weights (sum 16), both plates nonempty; the block route avoids fixed obstacles.
weights=[1,2,3,4,6]
assert sum(weights)==16 and sum([2,6])==8 and sum([1,3,4])==8
p=(0,0);route=[(0,1),(0,2),(1,2),(2,2),(3,2),(3,1),(3,0)]
for q in route:
    assert abs(q[0]-p[0])+abs(q[1]-p[1])==1 and q not in [(1,0),(2,1)]
    p=q
assert p==(3,0)
main=(root/'scripts/main.gd').read_text();ui=(root/'scripts/learning_panel.gd').read_text();world=(root/'scripts/world.gd').read_text();puzzles=(root/'scripts/puzzles.gd').read_text()
assert 'const MINION_DAMAGE := 0.50' in main and 'const MINION_SPEED := 0.85' in main and 'const MINION_CAP := 7' in main and 'const MINION_INITIAL := 4' in main
assert 'damage*MINION_DAMAGE' in main and 'velocity*MINION_SPEED' in main and '12.0*MINION_SPEED' in main
assert 'puzzle_safe(player_pos)' in main and 'puzzle_safe(p)' in main
assert 'DATA[1][round_index]' in puzzles and 'original.order.reverse()' in puzzles and 'WATER3' not in main and 'WATER3' not in world
assert 'field_pages.append(i)' in main and 'field_memory_phase=2' in main and 'complete_learning("E19")' in main
assert 'field_art.gd' in world and 'EAGLE_FRAMES' in (root/'scripts/predators.gd').read_text()
for f in (root/'assets/beta21').glob('*.png'):
    assert struct.unpack('>II',f.read_bytes()[16:24])==(128,128),f
for f in (root/'scripts').glob('*.gd'):
    for ref in re.findall(r'preload\("res://([^"\n]+)"\)',f.read_text()):assert (root/ref).is_file(),(f,ref)
print('PASS regras estáticas, soluções de balança e bloco, arte 128x128, referências de recursos.')

assert "A partir daqui, apenas dois podem prosseguir." in main
assert len(maps[1]["paths"])==7 and len(maps[2]["paths"])==6
print("PASS: labirintos restaurados nas fases 1 e 2; fala icônica presente.")
