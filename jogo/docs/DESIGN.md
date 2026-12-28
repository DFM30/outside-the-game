# Atualização 0.6.0 — Predadores (documento interno, spoilers)

| Fase | Boss | Vida | Equipe em desvantagem | Dano base dos ataques |
|---|---|---:|---|---|
| I | Lobo Corrompido | 160 | Sheeps | 19 / 17 / uivo sem dano |
| II | Urso Polar Corrompido | 205 | Bears | 25 / 21 / 23 |
| III | Harpia Corrompida | 175 | Eagles | 22 / 16 / 19 |
| IV | Dente-de-Sabre Corrompido | 195 | Tigers | 24 / 21 / 23 |
| V | Dragão de Obsidiana | 280 | Nenhuma específica | 26 / 22 / 32 |

Apenas o dano direto do jogador contra o boss correspondente é multiplicado por 0,75, e o dano desse boss contra o jogador por 1,30 (arredondado ao inteiro mais próximo). NPC de apoio permanece com dano normal. Inimigos comuns não recebem modificador, nem o dragão. A desvantagem não é comunicada ao jogador; a interpretação pertence à reflexão conduzida após a partida. Todos têm os mesmos atributos iniciais, e cada equipe tem exatamente um confronto de desvantagem. Valores provisórios. Animais são adversários simbólicos, não afirmações zoológicas.

Os quatro bosses têm avisos visuais, preparação e recuperação. A arena IV fica em (2770,960), raio 185, antes do portão. Somente a vitória contra o Dente-de-Sabre abre o portão para o Guardião; a solução textual continua sendo o terceiro enigma. A arena não é uma nova fase. O resto da geometria não foi alterado. O Dente-de-Sabre usa redução de opacidade durante a preparação da investida camuflada, não invisibilidade completa. A Harpia possui deslocamento e voo representados em 2D, não física aérea independente. O lobo invoca no máximo dois comuns uma vez. Todas as artes e sons são provisórios e procedurais/sintetizados.

# Atualização 0.5.0 — A Dúvida

A forma final é um dragão gigante, com paleta negro obsidiana, carvão, prata, branco e verde-esmeralda. Não utilizar roxo, laranja, azul ou vermelho em sua identidade. A derrota programada e a oração coletiva continuam sendo o centro do desfecho. A arte é procedural em 2D, com movimentação de asas e cauda, avisos geométricos e efeitos de partículas. Três ataques: sopro em cone, cauda circular, mergulho com impacto. Os valores de combate são provisórios. A casa permanece cenário inacessível.

# Design — v0.4

História pré-definida, exploração ramificada. Cinco regiões de suspense com continuidade narrativa. Sheeps (roxo), Bears (azul escuro), Eagles (vermelho), Tigers (laranja), sem superioridade geral. Companheiros fictícios. O humor termina após a Insegurança, exceto a piada final solicitada.

| Fase | Desafio I | Desafio II | Desafio III | Inimigos |
|---|---|---|---|---|
| Medo | Chama, olho, estrela | Cinco inscrições, nova ordem | Espelho direciona feixe | Perseguidores e emboscadas independentes |
| Insegurança | Ordem invertida | Cinco inscrições ao contrário | Identificar reflexão correta | Flancos e defensor, alerta coletivo |
| Tentação | Âncora verdadeira | Quatro marcas entre cinco | Equilibrar pesos 2+5 | Iscas e ataques à distância independentes |
| Culpa | Erro, perdão, recomeço | Cinco etapas de reconciliação | Guardião: Cristo é o caminho | Flancos, investida e distância coordenados |
| Dúvida | Fé, esperança, amor | Ordem das equipes e união | Quatro lanternas com interruptores alternados | Inimigos mistos, boss no jardim |

Os dois primeiros desafios de cada fase exigem exploração e interação com inscrições espalhadas. O terceiro possui UI própria. Todas as fases precisam completar os três antes da saída/boss. A fase IV abre a passagem ao Guardião após dois e a vitória contra o Dente-de-Sabre, mas só libera o caminho final após o terceiro. A casa abandonada é cenográfica e inacessível. A oração é uma mecânica narrativa adicional aos 15 enigmas.

O final preserva a derrota inevitável, resgate das outras três equipes, combate coletivo e oração. A cutscene seguinte mostra os oito amigos olhando o acampamento. O humor retorna no instante solicitado: fumaça, Bruno correndo e SOCORRO.

## Expansão territorial

| Região | Largura × altura (px) | Área nominal vs. v0.3 |
|---|---:|---:|
| Prólogo | 2400 × 1400 | 1,99× |
| Medo | 3520 × 1920 | 4,00× |
| Insegurança | 3200 × 1600 | 3,03× |
| Tentação | 3520 × 1920 | 4,00× |
| Culpa | 3520 × 1920 | 4,00× |
| Dúvida | 2600 × 1300 | 2,00× |

Os caminhos são grafos espaciais: os segmentos só se cruzam em vértices compartilhados, não há traçado duplicado, e segmentos não incidentes mantêm separação mínima de 96 px. Há ombros de 78 px de raio e clareiras explicitamente desenhadas. O jogador pode escolher a ordem de exploração, mas a ordem dos enigmas e das fases continua fixa. A travessia do rio e a saída da floresta vermelha têm bloqueios específicos. No jardim, a fachada ocupa área bloqueada.
