# Outside The Game / O Enigma / BETA 2.7.0 — RC2

Na edição pública, configure OUTSIDE_ORGANIZER_PIN localmente para habilitar o modo organizador. Sem a variável, o acesso fica desabilitado.

Direção de Arte: Claude Code, equipe de arte, Davi Machado e ChatGPT.

Versão integrada para teste de campanha, com arte, combate, exploração, iluminação e interface. Veja [docs/Revisao_RC2.md](docs/Revisao_RC2.md) para o escopo, limitações e roteiro de teste, e [docs/TESTES_RC2.txt](docs/TESTES_RC2.txt) para evidências.

Abra project.godot no Godot e pressione F5. O projeto declara 4.3; testes e exportação de PCK foram executados no Godot 4.8 para Linux sem janela. O PCK requer Godot 4.8. Não é APK nem EXE. A homologação prática está pendente.

Controle: WASD / setas, Shift corre, Espaço esquiva, J / mouse ataca, E interage, F lanterna, Q ação anterior, R pulso, Tab mochila, L Livro, M mapa, H dica. O Guardião entrega o Livro no fim do tutorial; os doze papéis têm seu registro automático. Os cinco confrontos podem ser testados isoladamente pelo modo organizador existente, sem modificar a jornada normal.

O projeto preserva a sequência principal, o equilíbrio de equipes, enigmas, mensagem final e fluxo de oração/cela/epílogo. A trilha original de sete temas permanece. Os novos bolsões de exploração não alteram a sequência de desafios.

## Histórico de versões anteriores

# Outside The Game — O Enigma • BETA 2.5.0
Aventura cristã de investigação para uma pessoa, offline. Versão de desenvolvimento aguardando homologação. A primeira fase preserva as inscrições e os labirintos. Na água, leia a frase normalmente e interprete o reflexo. Doze descobertas ligam os desafios à cela do dragão.

Abra project.godot no Godot. O projeto declara 4.3 e foi testado no Godot 4.8 em Linux sem vídeo. O pacote PCK separado requer Godot 4.8. Não há executável Windows ou Android nesta entrega.

## Comandos e progresso
- WASD ou setas para andar. Shift corre, Espaço esquiva, J ataca, E interage, F liga a luz.
- Tab abre a mochila, L abre o diário, M mostra o percurso, H pede uma dica e U desfaz um movimento do bloco. No celular, use a mochila para abrir mapa e diário, a interrogação para pedir dicas e o diário para desfazer.
- O menu oferece três jornadas locais. Use a jornada 1 para importar a 2.1.4. O arquivo antigo é somente lido. O novo formato usa ConfigFile e uma cópia .bak. Os mapas e diálogos continuam em JSON.
- O checkpoint registra a exploração e as palavras. Um painel aberto pode precisar ser resolvido de novo. A versão antiga não registrava todos os detalhes intermediários.
- Para reproduzir os testes em Linux, instale Godot no PATH e Python com Pillow, NumPy e SciPy. Execute bash tools/check.sh. Os testes de campanha usam um perfil isolado e entradas simuladas.
- Consulte docs/ARTE.md, docs/CONFERENCIA.md e RELATORIO_DE_TESTES.md. Os textos abaixo desta linha descrevem versões anteriores.

---

# Outside The Game — O Enigma | BETA 2.1.4 — Trilhas da Memória

Projeto-fonte incremental derivado da BETA 2.1.3, destinado ao Godot 4.3 (GL Compatibility), Windows e Android. **Implementação ainda não executada no motor neste ambiente.**

## Abrir e jogar
1. Extraia o ZIP em uma pasta nova, preservando a versão anterior.
2. Importe `project.godot` no Godot 4.3 e aguarde a importação dos recursos.
3. Pressione F5. Inicie nova jornada: checkpoint separado `user://outside_beta214_checkpoint.cfg` devido à expansão dos mapas e mudança do E15.
4. Para verificar fases isoladas, use o modo organizador existente.

Windows: WASD/setas, E interagir, J/mouse esquerdo atacar, espaço esquivar, Shift correr, F lanterna, Tab mochila, L diário, F11 tela cheia. Q ativa recurso especial quando disponível. Android: direcional e botões de toque; diário na mochila.

## O que muda na 2.1.4
- Fases 1 e 2: labirintos preservados; coordenadas das inscrições e estações quadruplicadas. Fases 3 a 5: percursos principais ampliados; distâncias retas entre desafios consecutivos aumentadas em 4,58–5,48 vezes. Tutorial, transições e trechos técnicos finais (pontes, guardião, jardim) conservam o desenho local.
- E10: três fragmentos de papel antigos, rasgados/sujos, sem marcador luminoso, espalhados em pontos distintos das margens; recolher os três e retornar ao livro.
- E18: placa de alfabeto Morse antes da mensagem, tabela A–Z provisória consultável, imagem maior e sequência textual redundante no painel para garantir legibilidade. A resposta VERDADE é mantida. O arquivo de referência que o autor enviará posteriormente ainda não foi incorporado.
- E15: cinco objetos do cenário separados ao longo da trilha; ler a placa, examinar os cinco, ativar o marco de retorno, examinar novamente, indicar os três que mudaram na placa inicial. Baú, vaso e vela mudam; livro e estátua permanecem. Os objetos não desaparecem após a conclusão.
- HUD: nome original da fase, nome do desafio, progresso e objetivo em linhas distintas. Proteção de minions estendida às estações novas; balanceamento anterior mantido.
- Texturas contínuas regeneradas, vegetação de borda reposta, navegação indexada por setores. Para limitar memória e dimensões da textura, mapas grandes usam máscara de solo a 1 texel por 4 unidades; os tiles-base continuam 128×128.

## Alterações anteriores (histórico)
- Fase 2: primeira sequência e depois segunda, com a ordem de ativação das pedras invertida em cada uma. Sem farol repetido. E02 (novo espelho de equipes) e E08 permanecem obrigatórios.
- As duas frases da Fase 1 permanecem intactas e são reutilizadas na Fase 2.

## Solo contínuo (preservado da 2.1.2)
- Solo contínuo: uma textura composta pela união de trilhas e clareiras, sem bordas internas, com transição irregular e suave somente no perímetro. A mesma textura cobre a ilha, e as marcações de arenas permanecem discretas. As seis regiões, quatro transições e a variante da trilha revelada estão incluídas.
- Os mapas JSON, posições, navegação e colisões da 2.1.1 foram preservados. As texturas 128×128 originais continuam como base; a camada composta usa 1 texel por 2 unidades do mundo.
- `tools/build_terrain.py` permite regenerar a camada visual após editar mapas (Python, NumPy, SciPy, Pillow; não necessários para jogar).

## Recursos preservados
- Fases 1 e 2 recuperam os labirintos da BETA 2.0.1 com trilhas suavizadas e posições originais das pedras; fases 0 e 3–5 mantêm o percurso principal da BETA 2.1.0; as quatro transições foram suavizadas, com itens e referências preservados. A geometria de travessia usa o mesmo raio do piso desenhado. Os caminhos não têm mais a faixa central quadriculada da versão anterior.
- A Fase 0 mantém o tutorial e a introdução junto à equipe, sem pergunta de acesso.
- A Fase 1 mantém suas duas sequências e seu farol originais, nas posições originais. A Fase 2 mantém a ordem dos dois conjuntos de inscrições (I, depois II), mas inverte a ativação das pedras em cada conjunto. E01 é concedido após as duas sequências; E02 e E08 são resolvidos em estações distintas.
- E02 usa animais ilustrados e trocas em vez de simples ciclos. E08 usa cinco símbolos e seis alternativas. E11 usa cinco pedras, pratos animados e equilíbrio. E05, E16 e E21 têm controles/monumentos ilustrados. E10 exige recolher três páginas fisicamente; E14 exige buscar remédio; E15 altera objetos depois de o jogador sair da clareira; E19 exige empurrar um bloco no cenário, com colisões e alavanca de reset. E18 preserva a imagem Morse. Algumas estações ainda abrem painéis gráficos para sua manipulação/validação.
- Águia com quatro quadros de animação novos, cabeça clara, bico, asas e cauda. Outras criaturas preservam os desenhos e padrões originais para manter a identidade. Novas ilustrações de enigmas em PNG 128×128.
- Minions: dano x0,50 (HP inteiro arredondado), velocidade x0,85, incidência planejada x0,40. O início passa de 7 tentativas de criação para até 3, o limite de 12 para 5 (arredondamentos), e cada onda de 2–3 para 1. Invocações do lobo têm chance de 40% por tentativa e respeitam o limite. A incidência real pode ser menor devido a áreas seguras e posições disponíveis. Não atacam em áreas de enigmas; bosses e dragão mantêm atributos e padrões.
- Diário, fragmentos, mensagem de 12 palavras, batalha/resgate/oração, cela e cutscene final preservados. A cela permanece uma interface bloqueante, não uma sala física nova.

## Exportação
Instale os templates de exportação correspondentes ao Godot 4.3. No editor, Projeto > Exportar, escolha Windows Desktop ou Android. Android: configure OpenJDK 17, SDK e chave de assinatura própria se for release. Nenhuma chave privada é incluída. Crie a pasta `build` antes de exportar.

PowerShell (com `godot` no PATH):
```powershell
New-Item -ItemType Directory -Force build | Out-Null
godot --headless --path . --editor --import
godot --headless --path . --script res://tests/learning_smoke.gd
godot --headless --path . --script res://tests/tutorial_smoke.gd
godot --headless --path . --script res://tests/beta210_smoke.gd
godot --headless --path . --script res://tests/exploration214_smoke.gd
godot --headless --path . --export-release "Windows Desktop" build/Outside_The_Game_BETA_2.1.4.exe
godot --headless --path . --export-debug Android build/Outside_The_Game_BETA_2.1.4_ANDROID.apk
```
Caso Godot não esteja no PATH, substitua pelo caminho completo do executável. Windows usa x86_64; compatibilidade Legacy depende dos templates apropriados, não gerados aqui.

## Arquivos principais
- `maps/regions.json` e `maps/transitions.json`: geometria e setores.
- `scripts/main.gd`: controlador, progressão, interações de campo, balanceamento.
- `scripts/field_art.gd`: instalações ambientais; `scripts/puzzle_canvas.gd`: diagramas gráficos; `scripts/learning_panel.gd`: interação e diário.
- `scripts/learning_data.gd`: palavras, gabarito final e IDs preservados.
- `assets/beta21/`: ilustrações de 128×128 e águia animada; `assets/beta2/`: texturas anteriores e imagem Morse.
- `tests/validate_exploration214.py`: validação estática da geometria ampliada e dos enigmas E10/E15/E18; `tests/validate_beta210.py` é histórico; `tests/validate_tutorial.py` e `tests/validate_beta2.py`: verificações complementares.

Leia `RELATORIO_DE_TESTES.md` antes de distribuir o jogo.
