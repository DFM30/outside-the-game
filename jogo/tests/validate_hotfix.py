"""Static HOTFIX assertions; engine behavior requires smoke.gd."""
from pathlib import Path
import json,math
r=Path(__file__).resolve().parents[1]
m=json.loads((r/'maps/regions.json').read_text())[2]
x,y=m['start']; wx,wy,w,h=m['water']; pond=m['reflection_pond']
cx,cy=pond['center']; rx,ry=pond['radii']; marks=pond['symbols']
assert 40<=y-(wy+h)<=130
assert cy-ry*1.06>wy+h and cy+ry*1.06<y
assert len(marks)==3 and all(((a-cx)/rx)**2+((b-cy)/ry)**2<1 for a,b in marks)
assert all(math.dist((x,y),p)<100 for p in marks)
assert all(p[0]<q[0] for p,q in zip(marks,marks[1:]))
assert 'shore_reflections' not in m
main=(r/'scripts/main.gd').read_text(); world=(r/'scripts/world.gd').read_text()
assert 'func _input(event: InputEvent)' in main and '[KEY_Z,KEY_O]' in main
assert 'organizer_mode=true\n\t\tbegin_stage(next_stage)' in main
assert 'if organizer_mode: return' in main
assert 'mini(40,MAX_HP-hp)' in main and 'healing_reward(healed)' in main
assert all(t in main for t in ['Pilhas • recarga','Bíblia • mais uma oportunidade','COLECIONÁVEL ENCONTRADO','INSCRIÇÃO DECIFRADA'])
assert 'reflection_pond' in world and 'match 2-i' in world
river=world.split('func draw_river(',1)[1].split('func draw_reflection_pond(',1)[0]
assert 'puzzle_positions' not in river and 'reflection' not in river
assert 'for at in pond.symbols:' in world
assert 'manjar_debt=healed*2' in main
print('PASS: poça independente e três desenhos exclusivos próximos ao início, atalho e isolamento do save, avisos e regra do Manjar (estático).')
