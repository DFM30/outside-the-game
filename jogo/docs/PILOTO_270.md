# BETA 2.7.0 / Prévia de desenvolvimento — Fase I

Base: 2.6.2. Branch local beta-2.7-piloto.

## Como experimentar
Abra project.godot. Inicie com a equipe SHEEPs e avatar masculino. A prévia usa o avatar ilustrado fixo (apenas nessa equipe, Fase I e qualidade gráfica normal/alta). As escolhas de aparência efetivamente gravadas são mantidas e usadas fora dessa área. O companheiro, outros heróis, inimigos das outras famílias e animações de chefes restantes conservam a arte anterior.

J ou clique esquerdo: ataque. Encadeie os três golpes durante a janela de 0,35 s. ESPAÇO: esquiva. Esquivar no momento de um ataque carrega o pulso e fortalece o próximo golpe. R (ou PULSO no toque): usar pulso quando carregado. Q preserva a função anterior. A fase I apresenta a explicação ao entrar. Os enunciados e soluções são preservados.

## Escopo do piloto
- 108 quadros do herói em três direções, atlas e sprites de lobo com 20 quadros em perfil espelhável, árvores, rochas, piso original.
- Combo 14/16/26, janela e buffer, avanço no terceiro golpe, recuo de minions, pausa de impacto, câmera leve, números, rastro de esquiva, pulso de luz, sons existentes com variações de altura.
- Lobo com segunda intensidade abaixo da metade da vida. Minions usam atlas de lobo reduzido.
- Copas parcialmente transparentes quando encobrem o herói. Trilhas, colisões e mapas da 2.6.2 preservados. Destaque das palavras-chave nas inscrições da Fase I.
- O saldo de carga tem campo opcional no checkpoint. Saves existentes continuam reconhecidos.

## Limites
Não é a BETA 2.7.0 integral. Os demais lotes, exploração livre, bônus escondidos, minimapa, engrenagens, arte dos demais personagens, animação elaborada de derrota do chefe, mixagem de efeitos e luzes reais com Light2D ficam para próxima etapa. Não afirmar que a renderização final, animações, combate manual, exportação nativa ou desempenho em aparelhos foram homologados. Os testes são em Linux/headless.

As imagens de origem do lobo e decoração foram recortadas em atlas com tools/slice_pilot_sheets.py. As folhas do herói estão no pacote SHEEPs_A01.zip. Não publicar gabarito/PIN ou ZIP fonte privado no GitHub público.
