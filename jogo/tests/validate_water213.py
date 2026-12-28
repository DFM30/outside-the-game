"""Static verification of the water phase, not an execution of GDScript."""
from pathlib import Path
import json,re
root=Path(__file__).resolve().parents[1]
p=(root/'scripts/puzzles.gd').read_text()
data=p.split('const DATA = {',1)[1].split(' 3: [',1)[0]
rounds=[json.loads(s) for s in re.findall(r'\{"names":.*?\}',data)]
assert len(rounds)==2
expected=[['Estrela','Olho','Chama'],['Chama','Estrela','Lua','Olho','Sino']]
for i,r in enumerate(rounds):
    water=[r['names'][j] for j in reversed(r['order'])]
    assert water==expected[i]
    assert water!=[r['names'][j] for j in r['order']]
    print('PASS conjunto',i+1,'→'.join(water))
assert 'DATA[1][round_index].duplicate(true)' in p and 'original.order.reverse()' in p
main=(root/'scripts/main.gd').read_text(); world=(root/'scripts/world.gd').read_text()
assert 'if stage==2 and puzzle_round==2:' in main
assert 'if stage==2: award_learning("E01")' in main
assert 'if puzzle_round!=2 or id!=("E08" if mirror_done else "E02"): return' in main
assert 'if id=="E02": mirror_done=true\n\t\telse:\n\t\t\tpuzzle_round=3\n\t\t\tthird_solved=true\n\t\t\tgate_open=true' in main
assert 'region.rounds[game.puzzle_round]' in world
assert 'WATER3' not in main+world+(root/'scripts/learning_panel.gd').read_text()
assert 'if i==data.order[lit_runes.size()]:' in main and 'lit_runes.clear()' in main
print('PASS seleção do conjunto, ordem inversa, E01, espelho novo, E08 e condições do portão (estático).')
