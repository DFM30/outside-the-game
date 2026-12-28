# Revisão v0.6.0 — Predadores

- Jogar as quatro equipes e confirmar fala própria no prólogo, sem explicação de vulnerabilidade.
- Testar cada um dos 12 padrões: afastar-se de círculos, linhas e pontos marcados; atacar durante recuperação. O uivo do lobo convoca no máximo dois inimigos uma vez.
- Conferir dano direto base 18, reduzido para 14 contra o adversário correspondente (arredondamento). Dano de boss 20 hipotético torna-se 26. NPC e inimigos comuns não são modificados; dragão não depende da equipe. A matriz 4×5 está coberta pelo smoke test ainda não executado.
- Na fase IV, confirmar que o portão fica fechado após duas inscrições concluídas, que a aproximação da clareira inicia o boss e que a vitória libera o Guardião. Resposta esquerda/direita deve falhar; Cristo deve liberar saída. Não antecipar a fase V.
- Verificar derrota normal e repetição do início da fase contra os quatro bosses; só o dragão tem derrota inevitável. Repetir a sequência de resgate e oração.
- Testes estáticos geométricos executados em 16 e 32 px, incluindo nova arena IV. Smoke Godot atualizado, não executado. A arte, a execução, a dificuldade e os sons devem ser confirmados no playtest.

# Revisão v0.5.0 — Dragão

- No jardim, confirmar a revelação animada e o rugido, a paleta sem as cores das equipes e a leitura dos três avisos de ataque.
- Sopro: sair lateralmente do cone; cauda: sair do círculo de 116 px; mergulho: sair do círculo de 82 px antes do impacto. Conferir dano 26/22/32 quando o golpe acerta e zero fora da área ou durante invulnerabilidade.
- Confirmar derrota inevitável na primeira batalha, resgate com três equipes, reinício do padrão de ataques, oração sem ataques físicos, reunião do grupo, voo circular, enfraquecimento e cinzas antes do epílogo.
- Reexecutados os testes estáticos dos mapas em 16 e 32 px. Smoke Godot ampliado, mas não executado; revisão visual e balanceamento pendentes.

# Revisão v0.4.1

- Teste manual adicional: abrir o jogo e verificar sete cartelas individuais, 2,6 s por cartela, avanço manual e menu somente após a última; voltar ao menu e verificar que não há repetição.
- Verificar ataques contra jogador do outro lado de obstáculo, resgate contornando vegetação e oração somente quando todos estiverem reunidos.
- Teste estático revisado: `python tests/validate_maps.py --cell 16` e `python tests/validate_maps.py --cell 32`. O relatório inclui as duas resoluções. Não substitui teste de execução.
- `tests/smoke.gd` inclui agora verificações das sete cartelas e da reunião dos aliados; ainda não executado neste ambiente.

# Roteiro de validação v0.4

## Status
- A engine não estava disponível no ambiente de geração. Os testes headless não foram executados. Não há garantia de ausência de erros de compilação/runtime.
- Validação estática: integridade ZIP, caminhos de recursos, JSON, 30 falas por fase, correspondência entre posições e inscrições, solução de pesos/lanternas, presença de bloqueios e saídas.
- O teste `tests/smoke.gd` cobre abertura, os 15 enigmas, respostas erradas, Guardião, transições, resgate, oração, encerramento com Bruno e dano.

## Playtest manual
1. Iniciar nova jornada para ver abertura. Confirmar que Enter avança falas e o controle retorna.
2. Em cada fase, explorar ambos os lados das trilhas, contornar obstáculos e confirmar que o contador muda de 0/3 a 3/3. Tentar uma inscrição errada e repetir.
3. Resolver terceiro enigma (sem consultar DESIGN se quiser preservar surpresa). Confirmar que fechar a janela retorna à exploração sem liberar passagem.
4. Medo: observar emboscadas; Insegurança e Culpa: observar inimigos alertando aliados, flanqueando e alternando ataques; Tentação: observar ataque à distância e recuo. Esquivar dos círculos e linhas de aviso. Ajustar dificuldade se necessário.
5. Guardião: esquerda e direita não funcionam. Texto 'O caminho é Cristo' funciona.
6. Dúvida: concluir três enigmas antes de entrar no jardim; confirmar derrota mesmo jogando bem; selecionar Continuar; confirmar seis aliados (dois de cada equipe restante), combate, oração e cutscene de Bruno.
7. Repetir com cada equipe; conferir cores, checkpoint, som, F11, resolução e exportação Windows.

## Verificação dos mapas v0.4

Executado: `python tests/validate_maps.py`. Resultado: PASS nas seis regiões. O teste valida interseções de segmentos, separação dos pavimentos, acessibilidade de cada posição de inscrição e dos desafios, bloqueio do portão, ponte, Guardião e fachada da casa, posição do resgate e da oração. O flood fill usa uma malha de 16 px e replica a lógica de colisão; é uma verificação estática, não a execução da Godot.

O smoke test da Godot foi atualizado para coordenadas dos mapas e para verificar a navegação A* antes/depois dos portões, mas não foi executado.

Playtest adicional: F3 ativa diagnóstico de células (verdes livres, vermelhas bloqueadas), linhas das trilhas, áreas de patrulha e interação. Verifique que caminhar pelas curvas não trava o companheiro; que a ponte só permite a passagem após os enigmas; que as ramificações da bifurcação não liberam a próxima fase antes de Cristo; que a oração continua acessível. Teste desempenho e possíveis bordas visuais abruptas.
