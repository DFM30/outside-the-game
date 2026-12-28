# BETA 2.1.4 — Trilhas da Memória

- Ampliação das fases 1–5; distância 4× nas fases 1/2 e 4,58–5,48× entre estações consecutivas nas fases 3–5. Labirintos das duas primeiras fases conservados.
- E10: três fragmentos envelhecidos, não luminosos, distribuídos pela trilha.
- E18: referência A–Z antes do enigma, consulta dentro do painel, Morse legível em imagem e texto.
- E15: cinco objetos persistentes distribuídos pelo mapa, observação e revisão obrigatórias, marco de retorno e seleção final.
- HUD com fase, desafio e objetivo; proteção de minions nos locais de exploração; mapa e terreno atualizados; checkpoint separado.

# BETA 2.1.3 — Reflexos

- Fase 2: duas sequências na ordem original dos conjuntos, com ativação inversa das pedras dentro de cada sequência.
- Removido o farol repetido; o novo espelho de equipes E02 e Luz e Sombra E08 permanecem.
- As duas frases e suas sequências originais na Fase 1 foram preservadas.
- Mapas, terreno contínuo e balanceamento preservados; checkpoint separado.

# BETA 2.1.2 — Solo Contínuo

- União visual de trilhas e clareiras; bordas suaves apenas no perímetro.
- Textura de solo contínua em seis regiões, quatro transições e ilha.
- Variante para a passagem revelada da fase 4.
- Labirintos, posições, colisões, enigmas, combate e checkpoint da 2.1.1 preservados.
- Marcações de arena e jardim mais discretas, sem alterar sua função.

# BETA 2.1.1 — Correção de percurso

- Restaurados os labirintos e as posições das pedras das fases 1 e 2 da BETA 2.0.1, suavizando os caminhos e ajustando vegetação e rochas.
- Fase 2 mantém a ordem 3 → 2 → 1 e os novos enigmas E02/E08.
- Guardião na abertura: “A partir daqui, apenas dois podem prosseguir.”
- Fase 0, fases 3–5, transições, balanceamento, arte e encerramento da BETA 2.1.0 preservados.
- Checkpoint separado devido à geometria restaurada.

---

# BETA 2.1.0 — Além dos Caminhos

- Trilhas orgânicas e clareiras nas seis regiões, transições suavizadas; correção da acessibilidade estática da ilha e das pontes. Arte anterior preservada.
- Fase 2: farol reverso → segunda sequência reversa → primeira sequência reversa; depois E02 e E08.
- Novos sprites de águia com quatro quadros 128×128; novas instalações e ilustrações dos desafios.
- Coleta física de páginas e remédio, memória ambiental, bloco com obstáculos e reset; espelho por trocas, balança de cinco pedras, cinco símbolos de luz, monumentos ilustrados e inscrição bíblica manipulável.
- Minions: dano 50%, velocidade 85%, incidência aproximada 40% do anterior, com arredondamento e áreas de investigação seguras. Bosses preservados.
- Checkpoint separado, presets Windows/Android 2.1.0, Android version code 4.
- Testes estáticos atualizados; sem execução Godot ou exportações.

---

# BETA 2.0.1 — O início da jornada

- Removida a pergunta de acesso após a criação do personagem e sua configuração no modo organizador. Créditos e cena inicial com a equipe mantidos.
- Fase 0: uma trilha única entre árvores e pedras, com marcos dourados e exercícios guiados de movimentação, interação, coleta de pilhas, mochila, lanterna, esquiva e corrida, golpe contra alvo inofensivo, sequência de duas pedras e conversa com o guardião.
- Passagem bloqueada até o fim do tutorial. Sem inimigos reais, sem palavras adicionais; pilhas de treino podem ser levadas à primeira fase. Instruções específicas para teclado/mouse ou toque.
- Preservadas as regiões 1–5 e as regras da BETA 2.0.0, inclusive o enigma final. Checkpoint permanece compatível; a Fase 0 é reiniciada ao carregar.
- Presets e rótulos atualizados para 2.0.1, Android version code 3.
- Validações estáticas executadas; validação no Godot e exportações pendentes.

# BETA 2.0.0 — atualização de desenvolvimento
- Mantida a arquitetura do projeto-fonte Godot 4.3 e os arquivos da BETA anterior.
- Texturas procedurais originais 128×128 para solo, trilha, água, árvores, rochas e detalhes de vestimenta. Renderização canvas_items e melhorias de cor/detalhes, sem alteração da escala lógica dos mapas.
- E01: mesmas duas frases da primeira fase, com ordens invertidas. E02: quatro associações de equipes. E08: sequência de símbolos.
- E05, E10, E18; E11, E15, E16; E14, E19, E21: novos desafios em painéis associados a marcos das regiões existentes.
- Diário, fragmentos registrados por ID, checkpoint próprio e tratamento das duas palavras A.
- Dragão preservado; desafio final obrigatório após a oração e derrota, antes do acampamento/cutscene.
- Presets Windows e Android atualizados; controles de desktop separados dos controles de toque.
- Adicionados gabarito, validação estática e teste lógico Godot a executar.

Limitações: não foi possível executar o Godot nem exportar. Redesign gráfico parcial, não equivalente à arte-conceito; sprites-base, mapas, menus e cutscene em grande parte mantidos. E10, E15, E19 e demais novos desafios usam interfaces locais em vez de salas/objetos físicos completos; cela apresentada como painel temático, sem nova cena navegável. Não há validação de performance em dispositivos reais.
