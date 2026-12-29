# Outside The Game / revisão da BETA 2.7.0 RC2

Base pública: `c67f1ef`. Branch: `revisao-perspectiva-270-rc3`. A versão interna do projeto permanece RC2 nesta branch de revisão, aguardando homologação. A branch principal não foi modificada.

**Parecer: NÃO PRONTO para homologação final.** A revisão automatizada passou, mas nenhuma partida humana completa gravada nem execução em Android real foi feita. O motor disponível é Godot 4.8 em modo headless, não o Godot 4.3 gráfico. As reproduções visuais anteriores às alterações foram de leitura do código e dos recursos; não são capturas do jogo em execução. A tentativa de iniciar um servidor gráfico Xorg falhou por indisponibilidade de sockets. As imagens abaixo são composições documentais de sprites reais nas dimensões de desenho, não screenshots.

## Acompanhamento dos itens

| Item | Causa reproduzida por inspeção / teste | Correção e verificação | Situação |
|---|---|---|---|
| A01 | Gate frontal incompatível com travessia no eixo X | Seis peças ilustradas para madeira/pedra, orientação lateral | Implementado; visual em jogo não testado |
| A02 | 128×128 forçado a 166×274 (65) e 124×188 | Escala uniforme e ancoragem em base; teste de proporção de todas as peças | Automático aprovado |
| A03 | Uma única textura ordenada no centro | Pilar traseiro, folha e pilar dianteiro; teste de 3 peças fechadas, 2 abertas e bases em lados opostos | Automático aprovado; ocultação visual pendente |
| A04 | Runas, estações, marcos e decoração desenhados antes dos personagens | Fila Y para volumes, objetos remotos E10/E15/E18, prólogo, casa e cercas. Estações compostas ainda são grupos, rótulos em sobreposição informativa | Parcial; inspeção gráfica pendente |
| A05 | Âncoras lógicas diferentes das bases | Chave de profundidade por tipo/retângulo e pés de personagens | Automático aprovado para ordem dos pilares; outros contatos precisam revisão visual |
| A06 | Vista lateral espelhada de inimigos e chefes | Dez sprites frente/costas, cinco espécies; lateral e queda existentes mantidas | Parcial: vistas longitudinais ainda usam poses estáticas com movimento leve, não atlas completos de ataque/queda |
| B07 | Tochas ±110 sobre região de portão | Posições compartilhadas com luzes; deslocamentos específicos nas fases IV/V; teste de interseções | Automático aprovado |
| B08 | Marco desenhado sobre rune/estação e placas coincidentes | Layout escolhe posição livre sem alterar índice de exploração ou coordenada da pista | Automático aprovado |
| B09 | Fundos geométricos antigos de E05/E15/E16/E18/E21 | Pedestais ilustrados ou remoção de fundo; textos preservados | Implementado; visual em jogo não testado |
| B10 | Prop deslocado da árvore sem restrição de área | Posicionamento determinístico com verificação de áreas protegidas, realizado uma vez por região | Automático aprovado |
| B11 | Sobreposições de portão/folhagem, pista/árvore, tocha/pilar e trava da ponte | Auditoria de retângulos conservadores nos seis mapas e quatro transições; remove folhagem que encobre pistas, elimina trava redundante e ajusta cabana e cerca | Automático aprovado para categorias proibidas; sobreposições intencionais de floresta, folha/pilar e bônus oculto mantidas. Não é auditoria pixel a pixel de todos os elementos dinâmicos |
| C12 | Quatro PNGs redundantes comprovadamente idênticos por SHA/bytes | Aliases no catálogo e preloads corrigidos; quatro arquivos excluídos | Automático aprovado |
| C13 | Pilares, placas, cerca, objetos de transição e balança feitos por formas primitivas | Texturas novas; glyphs e pistas funcionais mantidos. Ponte mantém arte existente de pavimento; alguns painéis ainda têm elementos geométricos funcionais | Parcial |
| C14 | Autorias e contagens diferentes; faltam poses traseiras | Oito atlas traseiros para heróis jogáveis, células 128×128, teste de ação/estado/traseira das oito variações. Original Sheeps de 108 quadros preservado | Parcial: ainda não há 108 quadros originais para cada herói; companheiros não jogáveis não receberam atlas traseiro de combate |
| C15 | Personalização apenas no atlas de locomoção | Aplicação dos cabelos nos atlas de combate e estados com âncoras específicas, cache e cópia de imagem. Teste verifica mudança da textura sem mutar o original | Automático aprovado quanto à persistência do recurso; composição visual de cada opção ainda não homologada |
| C16 | Pastas e arquivos antigos sem inventário consolidado | [MANIFEST.md](../../jogo/assets/MANIFEST.md), dimensões, hashes, aliases, inventário de 248 PNGs antes da deduplicação e novos atlas | Inventário aprovado; arte alternativa não idêntica mantida por segurança |
| D17 | Três validadores históricos falhavam | Validador de transições corrigido, justificativa em [HISTORICO.md](../../jogo/tests/HISTORICO.md); testes atuais adicionados e navegação real no motor | Automático aprovado |
| D18 | Controlador com 3.391 linhas | Funções de interface, movimento, geração de inimigos, puzzle de memória e gravação extraídas. Controlador ainda tem cerca de 3.240 linhas e mantém a coordenação | Parcial; refatoração integral não feita para evitar regressões |
| D19 | Renderização central misturada; recriação de decoração | Funções de chão, profundidade e efeitos; cache de cenário e listas reutilizadas | Implementado; medição de FPS e alocações não testada |
| D20 | Save parcial podia ser aceito e preceder recuperação | Validação de estágio, recuperação JSON/backup, party reset antes da gravação. Testes de saves antigos, mortes e checkpoint, transições e controles sintéticos executados conforme suite | Automático aprovado; partida normal e Android real não testados |

## Evidência visual de recursos

- [Portões RC2/revisão](A01-A03_portoes.png)
- [Criaturas / lateral anterior, frente e costas](A06_criaturas.png)
- [Cenário / peças novas](B09-C13_estruturas.png)
- [Heróis / poses traseiras](C14_atlas_traseiros.png)

## Testes

Comando executado na pasta `jogo/`: `bash tools/check.sh`. O processo terminou com código **0**, no Godot 4.8 headless, em ambiente Linux e Python. Inclui 15 suites GDScript e 9 validadores Python. Nenhum SCRIPT ERROR ou ERROR de execução no log final. O conjunto automático não substitui jogar uma campanha sem atalhos.

- `runtime_maps.gd`: 6 regiões, 4 transições, 32 pontos de fase (incluindo pontos repetidos por agrupamento), portões fechados/abertos; zero falhas.
- `visual_layout.gd`: 10 mapas; zero falhas nas regras de não interseção de props escolhidos, portão/tochas e estruturas. O relatório abaixo conserva também os cruzamentos permitidos.
- `rear_art.gd`: oito heróis, 24 atlas de ação/estado/traseira e imagem personalizada não destrutiva; zero falhas.
- `checkpoint_recovery.gd`: JSON recuperável, backup recuperável e rejeição de save parcial; zero falhas.
- `rc2.gd`: aparência, seguimento, quatro direções, guardião, seis regiões e quatro transições; zero falhas.
- Demais suites existentes: tutorial, progresso, opções, controles sintéticos, enigmas, art assets, terreno, fluxo final e regressões.

### Resultado final do detector de interseções

A medição usa retângulos de ocupação visual e inclui objetos de diferentes desafios possíveis na mesma região. Folhagem com folhagem, folha e pilares do mesmo portão e o bônus deliberadamente oculto são interseções legítimas. Não se declara ausência absoluta de interseções de pixels.

| Mapa | Áreas | Interseções de cenário/folhagem | Partes do portão | Ocultação de bônus | Falhas |
|---|---:|---:|---:|---:|---:|
| 0 | 220 | 430 | 1 | 0 | 0 |
| I | 1347 | 2129 | 1 | 4 | 0 |
| II | 952 | 1457 | 1 | 3 | 0 |
| III | 561 | 927 | 1 | 3 | 0 |
| IV | 691 | 1138 | 1 | 2 | 0 |
| V | 478 | 708 | 2 (inclui puzzle de pressão) | 4 | 0 |
| Transição 2 | 51 | 68 | 0 | 0 | 0 |
| Transição 3 | 58 | 84 | 0 | 0 | 0 |
| Transição 4 | 62 | 83 | 0 | 0 | 0 |
| Transição 5 | 64 | 77 | 0 | 0 | 0 |

## Pendências para homologação

1. Abrir o projeto no Godot 4.3, inspecionar todas as sobreposições e capturar antes/depois no motor gráfico.
2. Jogar integralmente sem atalho com gravação de vídeo e som.
3. Testar APK em Android físico e build de Windows; conferir toque, escalas e desempenho.
4. Completar atlas de ataque e queda direcionais de criaturas, ampliar animações dos outros heróis para equivalência de qualidade com o Sheeps original e revisar manualmente todas as composições de cabelo em ação.
5. Finalizar a separação de responsabilidades do controlador e dos elementos compostos de puzzles.
6. Aprovar visualmente a branch antes de integrar à principal.

O projeto continua offline e o formato de save não foi alterado. Nenhum PIN ou resposta foi adicionado ao relatório ou aos recursos de revisão. Como o repositório contém o código-fonte offline, respostas implementadas no próprio motor podem ser inspecionadas por quem lê esse código; não há promessa de sigilo absoluto do código público.
