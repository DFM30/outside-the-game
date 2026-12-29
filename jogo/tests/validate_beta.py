"""Verificação estática — não substitui o smoke test em Godot."""
import json,re,math,wave,itertools,collections
from pathlib import Path
root=Path(__file__).resolve().parents[1]
main=(root/'scripts/main.gd').read_text(); world=(root/'scripts/world.gd').read_text(); puzzles=(root/'scripts/puzzles.gd').read_text()
for file in root.rglob('*'):
    if file.suffix not in {'.gd','.tscn','.godot'}: continue
    data=file.read_text()
    for ref in re.findall(r'res://([^"\n]+)"',data):
        if '%' in ref or ref.endswith('/') or not Path(ref).suffix: continue
        assert (root/ref).exists(),(file,ref)
    names=re.findall(r'^(?:static )?func (\w+)\(',data,re.M)
    assert len(names)==len(set(names)),file
print('PASS: referências literais e nomes de funções.')
weights=json.loads(re.search(r'"weights":(\[[^\]]+\])',puzzles).group(1)); masks=json.loads(re.search(r'"masks":(\[[^\]]+\])',puzzles).group(1))
sols=[subset for n in range(1,len(weights)+1) for subset in itertools.combinations(weights,n) if sum(subset)==97];assert len(sols)==1
from functools import reduce
from operator import xor
sols2=[subset for n in range(1,len(masks)+1) for subset in itertools.combinations(masks,n) if reduce(xor,subset,5)==15];assert sols2 and min(map(len,sols2))>=3
print('PASS: contrapesos têm solução única:',sols,'; lanternas têm solução:',sols2)
for t in json.loads((root/'maps/transitions.json').read_text()):
    segments=[(a,b) for path in t['paths'] for a,b in zip(path,path[1:])]
    def dist(p,a,b):
        dx=b[0]-a[0];dy=b[1]-a[1];f=max(0,min(1,((p[0]-a[0])*dx+(p[1]-a[1])*dy)/(dx*dx+dy*dy)));return math.hypot(p[0]-a[0]-f*dx,p[1]-a[1]-f*dy)
    for cell in (16,32):
        def walk(p):return 35<=p[0]<=t['size'][0]-35 and 45<=p[1]<=t['size'][1]-40 and (any(dist(p,a,b)<=68 for a,b in segments) or any(math.dist(p,c)<=r for c,r in t['clearings']))
        def idx(p):return tuple(int(v)//cell for v in p)
        start=idx(t['start']); seen={start}; q=collections.deque([start])
        while q:
            x,y=q.popleft()
            for a,b in [(x-1,y),(x+1,y),(x,y-1),(x,y+1)]:
                if (a,b) not in seen and walk((a*cell+cell/2,b*cell+cell/2)):seen.add((a,b));q.append((a,b))
        for p in [t['exit'],*t['items'],[870,t['start'][1]+35]]:assert idx(p) in seen,(cell,p)
print('PASS: 4 transições, itens, inscrições opcionais e saídas alcançáveis a 16/32 px.')
bank=json.loads((root/'dialogues/provocacoes.json').read_text());assert all(len(bank[str(i)])==30 for i in range(1,6))
for f in (root/'assets/audio').glob('*.wav'):
    with wave.open(str(f)) as a: assert a.getnframes()>0
assert len(list((root/'assets/audio').glob('score_*.ogg')))==7
assert 'attack_cd = 0.8' in main and 'attack_pending=0.15' in main
assert all(name in main for name in ['rafinha','mafe','arthur','tiaguinho','sidney','bruno'])
assert 'manjar_debt=healed*2' in main and 'MAX_HP-hp' in main and 'maxi(0,hp-1)' in main
assert 'elif inventory.has("Bíblia") and not bible_used' in main
assert 'Minha mãe' in (root/'scripts/startup_credits.gd').read_text()
assert len(json.loads((root/'dialogues/riddles.json').read_text()))==4
print('PASS: 150 falas, 6 músicas, recursos e invariantes de código. Execução Godot não realizada.')
