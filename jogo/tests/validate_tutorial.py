"""Static geometry and integration checks of Fase 0. Does not execute GDScript."""
from pathlib import Path
from collections import deque
import json, re, math
root=Path(__file__).resolve().parents[1]
m=json.loads((root/'maps/regions.json').read_text())[0]
main=(root/'scripts/main.gd').read_text()
tutorial=(root/'scripts/tutorial.gd').read_text()
world=(root/'scripts/world.gd').read_text()
assert len(m['paths'])==1 and len(m['enemies'])==0
path=m['paths'][0]
assert all(b[0]>a[0] for a,b in zip(path,path[1:]))
assert path[0]==m['start'] and path[-1]==m['exit']
assert 'show_access' not in main and 'check_access' not in main and 'access_override' not in main
assert '\tlaunch_journey()' in main[main.index('func start_new'):main.index('func launch_journey')]
assert 'show_cinema("intro")' in main and 'Equipe "+Teams.DATA[team].name' in main
assert 'stage == 0 and tutorial_step==Tutorial.DONE and gate_open' in main
assert 'start_dialogue([["Guardião","A partir daqui, apenas dois podem prosseguir.' in main and '],finish_tutorial)' in main
assert 'func finish_tutorial()' in main and 'gate_open=true' in main.split('func finish_tutorial()')[1].split('func interact()')[0]
assert 'award_learning' not in main[main.index('func tutorial_near'):main.index('func interact()')]
assert 'draw_tutorial()' in world and 'Tutorial.RUNES' in world
assert 'stage==0 and tutorial_step==3' in main and 'stage==0 and tutorial_step==4' in main and 'stage==0 and tutorial_step==5' in main and 'stage==0 and tutorial_step==6' in main

def coords(name):
 line=re.search(r'const '+name+r' = \[(.*?)\]',tutorial).group(1)
 return [tuple(map(int,x)) for x in re.findall(r'Vector2\((\d+),(\d+)\)',line)]
pts=coords('TARGETS');runes=coords('RUNES')
assert len(pts)==9 and len(runes)==2
assert pts[-1]==tuple(m['guardian'])

def dist(p,a,b):
 dx,dy=b[0]-a[0],b[1]-a[1]; t=max(0,min(1,((p[0]-a[0])*dx+(p[1]-a[1])*dy)/(dx*dx+dy*dy)))
 return math.hypot(p[0]-a[0]-t*dx,p[1]-a[1]-t*dy)
def walk(p,gate):
 x,y=p;gx,gy=m['gate']
 if x<35 or x>m['size'][0]-35 or y<45 or y>m['size'][1]-40:return False
 if abs(x-gx)<30 and (not gate or abs(y-gy)>52):return False
 return any(math.dist(p,c)<=r for c,r in m['clearings']) or any(dist(p,a,b)<=68 for a,b in zip(path,path[1:]))
cell=8

def flood(gate):
 start=tuple(v//cell for v in m['start']); q=deque([start]); seen={start}; rejected=set()
 while q:
  x,y=q.popleft()
  for nxt in ((x+1,y),(x-1,y),(x,y+1),(x,y-1)):
   if nxt in seen or nxt in rejected:continue
   at=tuple(v*cell+cell/2 for v in nxt)
   if walk(at,gate):seen.add(nxt);q.append(nxt)
   else:rejected.add(nxt)
 return seen
closed=flood(False);opened=flood(True)
for at in pts+runes:
 assert walk(at,False) and tuple(v//cell for v in at) in closed,at
exit_cell=tuple(v//cell for v in m['exit'])
assert exit_cell not in closed and exit_cell in opened
for tree in m['trees']:
 assert min(dist(tree,a,b) for a,b in zip(path,path[1:]))>=108
for x,y,w,h in m['rocks']:
 assert min(dist((x+w/2,y+h/2),a,b) for a,b in zip(path,path[1:]))>=88
print('PASS: acesso direto, 1 trilha, 9 estações acessíveis, portão bloqueante, saída acessível depois, floresta/pedras fora da trilha, ganchos do tutorial e nenhuma palavra extra (estático).')
