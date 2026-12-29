"""Static verification of the water phase, not an execution of GDScript."""
from pathlib import Path
import json,re
root=Path(__file__).resolve().parents[1]
water=(root/'scripts/water.gd').read_text()
assert 'code[3-i]' not in water and 'replay' not in water and 'water_attempts' in water and 'Posição correta' in water and 'Posição errada' in water and 'Ausente' in water
assert 'g.puzzle_round==2: g.award_learning("E01")' in water
main=(root/'scripts/main.gd').read_text(); world=(root/'scripts/world.gd').read_text()
assert 'if stage==2 and puzzle_round==2:' in main
assert "if game.stage==2: return []" in world
assert 'if puzzle_round!=2 or id!=("E08" if mirror_done else "E02"): return' in main
assert 'if id=="E02": mirror_done=true\n\t\telse:\n\t\t\tpuzzle_round=3\n\t\t\tthird_solved=true\n\t\t\tgate_open=true' in main
assert 'region.rounds[game.puzzle_round]' in world
assert 'WATER3' not in main+world+(root/'scripts/learning_panel.gd').read_text()
assert 'if i==data.order[lit_runes.size()]:' in main and 'lit_runes.clear()' in main
print('PASS ponte e senha por dedução, E01, espelho novo, E08 e condições do portão (estático).')
