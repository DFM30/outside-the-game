"""Static checks only; multitouch execution requires Godot/device."""
from pathlib import Path
import re, math
r=Path(__file__).resolve().parents[1]
s=(r/'scripts/touch.gd').read_text(); m=(r/'scripts/main.gd').read_text()
buttons={k:(int(x),int(y)) for k,x,y in re.findall(r'"(\w+)":Vector2\((\d+),(\d+)\)',s)}
radii={k:float(v) for k,v in re.findall(r'"(\w+)":(\d+\.\d+)',s)}
assert set(buttons)==set(radii)=={'attack','interact','dash','run','lantern','inventory','special','radiance'}
for k,(x,y) in buttons.items():
    rad=radii[k]; assert rad<=x<=960-rad and rad<=y<=540-rad
    assert math.dist((x,y),(110,435))>=78+rad
    for j,p in buttons.items():
        if j!=k: assert math.dist((x,y),p)>=rad+radii[j],(k,j)
    if k!='run': assert f'"{k}":' in m
assert 'or touch.running else SPEED' in m
assert 'kick_ball(true)' in m and 'not use_facing' in m
assert 'event.index == stick_id' in s and 'event.index == run_id' in s
assert 'held.erase(event.index)' in s and 'held.clear()' in s
assert 'not special_available' in s and 'touch.set_context(has_special' in m
assert 'pointing/emulate_mouse_from_touch=true' in (r/'project.godot').read_text()
assert 'platform="Android"' in (r/'export_presets.cfg').read_text()
assert 'platform="Windows Desktop"' in (r/'export_presets.cfg').read_text()
assert 'var mobile := true' in m and 'mobile = OS.has_feature("mobile")' in m
assert 'func toggle_touch()' not in m and 'touch.enable(mobile)' in m
print('PASS: oito controles, áreas distintas e dentro da tela, ações compartilhadas, contatos independentes, visibilidade contextual e presets Android e Windows (estático).')
