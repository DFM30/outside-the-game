"""Checks of fixed geometry and source wiring; actual execution requires Godot."""
from pathlib import Path
import math,json,itertools
root=Path(__file__).resolve().parents[1]
m=json.loads((root/'maps/regions.json').read_text())[5]
# All positions stay inside the two garden clearings, away from house and gate.
def free(p):
    x,y=p
    hx,hy,hw,hh=m['house']
    return (35<=x<=m['size'][0]-35 and 45<=y<=m['size'][1]-40 and not (hx-8<=x<hx+hw+8 and hy-8<=y<hy+hh+8) and abs(x-m['gate'][0])>=30 and any(math.dist(p,c)<=r for c,r in m['clearings']))
def add(a,b):return tuple(x+y for x,y in zip(a,b))
def polar(a,r):return math.cos(a)*r,math.sin(a)*r
spawn=[add(m['rescue'],(-55+(i%3)*60,88+(i//3)*52)) for i in range(6)]
prayer=[add(m['prayer'],polar(-math.pi/2+i*math.tau/7,82)) for i in range(7)]
combat=[add(m['boss'],polar(.12+(math.pi-.24)*i/5,108)) for i in range(6)]
for name,points in [('rescue',spawn+[m['rescue'],add(m['rescue'],(-40,45))]),('prayer',prayer+[m['prayer']]),('combat',combat)]:
    assert all(map(free,points)), (name,points)
    assert min(math.dist(a,b) for a,b in itertools.combinations(points,2))>=40, name
    print('PASS:',name,'— posições distintas e caminháveis no jardim')
for t in range(4):
    party=[t,t]+[i for i in range(4) if i!=t for _ in range(2)]
    assert all(party.count(i)==2 for i in range(4))
main=(root/'scripts/main.gd').read_text(); cinema=(root/'scripts/cinema.gd').read_text(); world=(root/'scripts/world.gd').read_text()
assert 'for member in range(2)' in main and 'rescue=make_rescue_party(player_pos,team)' in main
assert 'rescue.size()!=6' in main and 'prayer_ally_target(i)' in main and 'damage_enemy(dragon,2)' in main
assert 'for i in range(2+game.rescue.size())' in cinema and 'os oito amigos' in main
assert 'bruno_clock=minf(BRUNO_DURATION,bruno_clock+delta)' in cinema and 'fposmod(clock*0.55' not in cinema
assert 'cinema.reset_scene(mode)' in main and 'not cinema.bruno_arrived()' in main
assert 'ally.attack_fx' in world
print('PASS: formação 2 por equipe, seis reforços, oração, cutscene e corrida única — inspeção estática.')
