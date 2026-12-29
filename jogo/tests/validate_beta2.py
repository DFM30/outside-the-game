"""Validação estática da BETA 2; não substitui execução Godot."""
from pathlib import Path
import json,re,struct,collections
root=Path(__file__).resolve().parents[1]
main=(root/'scripts/main.gd').read_text();world=(root/'scripts/world.gd').read_text();data=(root/'scripts/learning_data.gd').read_text();ui=(root/'scripts/learning_panel.gd').read_text();puzzles=(root/'scripts/puzzles.gd').read_text()
words=dict(re.findall(r'"(E\d+)":"([A-ZÉ]+)"',data))
order=re.search(r'const ORDER = \[(.*?)\]',data).group(1)
ids=re.findall(r'"(E\d+)"',order)
assert len(words)==len(ids)==12 and len(set(ids))==12
assert ' '.join(words[x] for x in ids)=='APRENDEMOS QUE JESUS CRISTO É O CAMINHO A VERDADE E A VIDA'
assert collections.Counter(words.values())['A']==2
assert words['E18']=='VERDADE'
assert set(ids)-{'E01'}<=set(re.findall(r'"(E\d+)": [a-z_]+\(\)',ui))
assert 'original.order.reverse()' in puzzles and 'DATA[1][round_index].duplicate(true)' in puzzles
assert '],open_final_cell)' in main and 'start_epilogue()' in main[main.index('func release_final_cell'):]
assert 'Data.correct(selection,game.learning_words)' in ui
assert 'learning_words=cfg.get_value' in main and 'cfg.set_value("journey","learning_words",g.learning_words)' in (root/'scripts/checkpoints.gd').read_text()
assert 'final_cell_pending and saved_stage==5' in main
assert 'game.stage>=3' in world
assert 'append_learning(sprites,game.learning_position()' in world
for p in (root/'assets/beta2').glob('*.png'):
    with p.open('rb') as f:
        header=f.read(24)
    assert header[:8]==b'\x89PNG\r\n\x1a\n'
    if p.stem not in ('morse','cell'): assert struct.unpack('>II',header[16:24])==(128,128),p
for p in (root/'scripts').glob('*.gd'):
    for ref in re.findall(r'preload\("res://([^"\n]+)"\)',p.read_text()):
        assert (root/ref).is_file(),(p,ref)
for f in (root/'maps').glob('*.json'): json.loads(f.read_text())
assert 'config/version="2.7.0-RC.2"' in (root/'project.godot').read_text()
assert all(x in (root/'export_presets.cfg').read_text() for x in ['platform="Android"','platform="Windows Desktop"','version/name="2.7.0-RC.2"'])
print('PASS: catálogo, frase, palavras distintas, ganchos de progressão e persistência, recursos, PNG 128x128, JSON, presets (estático).')
assets=list((root/'assets/trail').glob("*.png"))
assert len(assets)==17
for art in assets:
    header=art.read_bytes()[:26]
    assert struct.unpack('>II',header[16:24])==(128,128) and header[25]==6, art
print("PASS: 17 sprites RGBA de 128 × 128 px")
