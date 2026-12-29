# Outside The Game / O Enigma — RC2
Base local e642869 / BETA 2.7.0 RC1. Revisão para teste no editor. NÃO PRONTA para publicação.

## Diagnóstico e alterações
- O prólogo usava posições fixas. O deslocamento de Eli era inferido pela distância e os reforços recebiam movimento falso. party_follow.gd mantém o histórico de posições e procura espaço livre, usa a navegação do mundo e atualiza direção pela diferença de posição. Os cinco colegas acompanham até o portão do prólogo, depois só Eli segue. Os seis reforços mantêm o combate e a formação especial durante a oração. A recuperação de distância reposiciona perto do líder e pode ser visível.
- A opção Ondulado existia, mas mudar qualquer opção desativava as ilustrações. Agora hero_look.gd compõe o rosto sobre os uniformes originais em um atlas com células de 128 × 128. Avatar original preservado. O botão Girar percorre as direções. O botão Original recupera a arte padrão. A opção fica na jornada. A prévia usa o mesmo atlas de locomoção. As poses especiais de ataque, dano e esquiva ainda usam o cabelo de origem. A pigmentação da pele é aplicada ao rosto, sem alterar os braços.
- Arte duplicada em world.gd. Removidos os blocos antigos sob portões, desenhos antigos de ponte, casa, rochas, árvores e avatares geométricos. Abertura e porta de pressão usam os sprites existentes. O Guardião faz parte da história e agora tem uma ilustração própria. Texto da placa do prólogo deslocado e desenhado após os objetos. Portões, referências de transições, placas, árvores e rochas entram na ordenação vertical. Mantidos os limites de colisão, os sinais de puzzle e os gatilhos. Os itens das estações ainda usam camadas próprias.
- Créditos finais e README atualizados. Direção de Arte: Claude Code, equipe de arte, Davi Machado e ChatGPT.
- ConfigFile permanece o formato nativo. Cópia .cfg.json com resumo e estado tipado serializado, usada se faltar o principal ou se estiver inválido, antes do .bak. Importação antiga preservada. Não foi testado um formato JSON externo diferente.
- Ajustada a versão esperada no teste de metadados de RC1 para RC2.

## Heróis e opções
Cada linha cobre os estilos curto, lateral, ondulado, cacheado, longo, preso e liso. Cores preto, castanho, loiro, ruivo e grisalho. Seis tons de pele. Mesmo conjunto para os dois modelos de cada equipe. O perfil esquerdo usa o direito espelhado.

| Equipe e modelo | Penteados | Cores / pele | Base com cabeças novas | Parado / andar |
|---|---|---|---|---|
| Sheeps M | 7 | 5 / 6 | hero_sheeps | 4 direções |
| Sheeps F | 7 | 5 / 6 | hero_sheeps_f | 4 direções |
| Bears M | 7 | 5 / 6 | hero_bears | 4 direções |
| Bears F | 7 | 5 / 6 | hero_bears_f | 4 direções |
| Eagles M | 7 | 5 / 6 | hero_eagles | 4 direções |
| Eagles F | 7 | 5 / 6 | hero_eagles_f | 4 direções |
| Tigers M | 7 | 5 / 6 | hero_tigers | 4 direções |
| Tigers F | 7 | 5 / 6 | hero_tigers_f | 4 direções |

## Evidências e pendências
- APROVADO no escopo automatizado em Godot 4.8 Linux sem vídeo. 19 suítes (11 Godot e 8 Python), 0 falhas. Foram comparados sete atlas de aparência em cada modelo, seis células por atlas, com uma combinação de cor e pele. A recuperação JSON foi verificada com cabelo liso grisalho, pele 06 e modelo Tigers feminino. Ausência de teste visual das 1.680 combinações.
- APROVADO nos casos exercitados. Movimento e repouso de Eli nas seis regiões, quatro direções na primeira fase, quatro transições, formação inicial em piso caminhável, recuperação de distância. Não houve teste de todas as paredes, cruzamentos de personagens, retomadas de diálogos ou casos em que a recuperação deve acontecer fora da câmera.
- APROVADO para o centro de cada um dos seis portões, com colisão fechado e passagem aberto. A suíte de campanha usa reposicionamento e dano acelerado. Não comprova todas as rotas nem ausência de falhas visuais.
- APROVADO no escopo de análise. Importação, verificação individual dos scripts, caminhos literais e inicialização do PCK por 120 quadros. Nenhum erro ou aviso no log final dos testes. Uma cena principal. Sem caminhos literais quebrados na varredura. Sem TODO/FIXME nos scripts. Não foi possível provar todas as conexões e chamadas dinâmicas.
- PENDENTE de revisão antes de excluir. A busca textual encontrou uma ocorrência por identificador em toggle_fullscreen, obstacles, collect_piece, Emblems, ORDERS, PUZZLE_NAMES e PUZZLE_FEEDBACK. F11 possui lógica própria. Arquivos antigos das pastas beta2, beta21 e trail têm usos parciais ou de reserva. Nenhum desses arquivos foi excluído. Permanecem elementos procedurais como objetos de transição e pistas de enigmas.
- NÃO TESTADO em Godot 4.3, Windows, Android, teclado/toque reais, partida manual completa, leitura de todas as placas e ausência global de sobreposição. O servidor de vídeo não abriu neste ambiente. Portao_RC1_RC2.png é a comparação isolada das rotinas de desenho com fundo neutro. Heroi_RC2.png contém o atlas extraído pelo teste. Não são capturas da janela do jogo.
- Edição pública: PIN lido da variável OUTSIDE_ORGANIZER_PIN e gabarito reservado omitido.

## Arquivos alterados em relação à RC1
- README.md
- assets/v3/guardian.png
- assets/v3/heads.png
- export_presets.cfg
- project.godot
- scripts/avatar_preview.gd
- scripts/checkpoints.gd
- scripts/cinema.gd
- scripts/field_art.gd
- scripts/hero_look.gd
- scripts/main.gd
- scripts/party_follow.gd
- scripts/teams.gd
- scripts/visual_v3.gd
- scripts/world.gd
- tests/rc2.gd
- tests/validate_beta2.py
- tools/check.sh
- docs/Revisao_RC2.md
- docs/TESTES_RC2.txt
