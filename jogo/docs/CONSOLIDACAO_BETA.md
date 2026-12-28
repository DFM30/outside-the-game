# OUTSIDE THE GAME I — O ENIGMA
## BETA 1.0.0 — Consolidada (código-fonte)

Base: BETA 1.0.0 Windows HOTFIX RESGATE; recuperação seletiva a partir da ALPHA 0.8.0. Os ZIPs originais não foram modificados.

### Alterações implementadas
- Abertura: Lions no lugar de Linos; demais cartelas preservadas.
- Luzes de intercessão: layout determinístico, recuperação de 5 a 15 HP limitada à vida faltante, 30 mensagens distintas, áudio, partículas, halo luminoso e registro das luzes recolhidas. A interface usa a fila de recompensas da Beta (5 segundos), em vez de duplicar notificações.
- Fase III: mapa de 4520 × 1920 da Alpha, com ilha, duas pontes, contrapesos na ilha e segunda travessia bloqueada até a resolução. A Beta conserva a balança de 9,7 kg e seus seis pesos; a apresentação do chefe é adiada até a margem distante.
- Fase II: mapa e poça do hotfix preservados; três símbolos apenas na poça. A pista da segunda rodada foi adaptada para ser solucionável sem acrescentar símbolos ao rio. Pistas das demais fases voltam ao estilo da Alpha, inclusive fase IV sem ordem explícita.
- Farol de pedra: espelhos clicáveis diretamente, botões da Beta mantidos, iluminação do farol após o sucesso. O poste de luz também usa um halo local.
- Quatro transições e referências: restauradas rotas da Alpha, Mesa de Pedra, Saudação de três dedos e Esperança, totalizando nove referências. Os cinco enigmas associados a objetos da Alpha (incluindo o gesto interativo) coexistem com as quatro inscrições opcionais da Beta: nove desafios opcionais, além dos 15 obrigatórios. As pilhas adicionais da Beta foram preservadas com posições ajustadas às rotas restauradas. Mochila exibe cinco tipos de item, com pilhas agrupadas, sem descartar itens existentes.
- Checkpoint: grava a transição atual, posição, HP, semente e luzes recolhidas; objetos têm identificadores persistentes e preservam os índices legados da Beta. A vida é transportada na saída das transições. Dentro das fases principais continua valendo o checkpoint no início da região, não um save completo de cada inimigo ou enigma. Modo de testes continua isolado do salvamento normal.
- Encerramento: após a fala de Bruno, tela preta com CONTINUA... (3 segundos), oito blocos de créditos ascendentes, depois o resumo de jornada já existente na Beta. A velocidade escolhida foi 45 pixels/segundo. Mantidos o HOTFIX da corrida única e os seis reforços (oito integrantes ao todo).
- Preservados os visuais da Beta, seis músicas, emblemas, quatro ataques especiais, oportunidade extra da Bíblia, manjar de até 15 HP e dívida posterior, menu de organização e minions diversos da fase V. A dica de Sidney continua disponível e os nomes secretos de dica da Alpha também foram recuperados. O script de desenho dos quebra-cabeças da Alpha não foi copiado integralmente: os visuais da Beta o substituem, com interação direta adicionada para os espelhos.

### Créditos finais aprovados
Oferecimento: Pega aí; Distribuição: Tira uma foto e posta no status; Apoio: Minha mãe; Agradecimentos: A Deus; Equipes de desenvolvimento, áudio, mídia e arte: ChatGPT e Davi, nessa ordem.

### Validação e limitações
113 verificações estáticas passaram: leitura dos JSON, recursos existentes, funções duplicadas, geometria de pontos e travessia central, quantidade de referências, mensagens de oração, solvabilidade combinatória de balança/lanternas e comparação dos recursos preservados. Consulte VALIDACAO_CONSOLIDADA.txt. Isso não equivale a 113 testes de execução. O Godot não está instalado neste ambiente; não foi possível compilar GDScript, executar smoke.gd, verificar a renderização, jogar a campanha ou exportar o .exe Windows. Os relatórios anteriores no diretório docs são históricos e não certificam esta compilação. Não há garantia de ausência de regressões. Recomenda-se backup dos saves e testar em pasta separada.

### Como executar
1. Extraia o ZIP em uma nova pasta. Abra o Godot 4.3 ou versão 4.x compatível e importe project.godot. Aguarde a importação de recursos.
2. Pressione F5 para rodar o jogo. Se possuir o executável Godot no PATH, rode a verificação de execução `godot --headless --path . --editor --import --quit` e depois `godot --headless --path . --script res://tests/smoke.gd` na pasta do projeto. O smoke usa um checkpoint de teste; recomenda-se um perfil de teste separado, pois também usa o arquivo de conquistas.
3. Para exportar no Windows, instale os templates de exportação da versão do Godot e use Projeto > Exportar > Windows Desktop. O preset Windows incluído mantém a exportação para build/Outside_The_Game.exe; crie a pasta build se necessário.

### Prioridades de teste manual
- Abertura, acesso e criação; fases I e II (farol e poça); fase III (ilha antes de abrir a segunda ponte); fase IV (guardião); fase V (minions, derrota obrigatória, resgate, oração e Bruno).
- Luzes com HP parcial e cheio; nenhuma repetição de coleta após restaurar o checkpoint; restauração das transições e dos colecionáveis.
- Cada um dos nove desafios opcionais, as nove referências, gesto de três dedos, Bíblia e manjar.
- Teste de isolamento do save normal, créditos e retorno ao menu. Conferir legibilidade em tela cheia e janela.
