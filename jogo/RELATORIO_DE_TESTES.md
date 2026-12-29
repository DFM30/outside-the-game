# Outside The Game / O Enigma / BETA 2.7.0 — Prévia

Teste do piloto Fase I: docs/TESTES_PILOTO_270.txt. Consulte docs/PILOTO_270.md para as limitações.
Abra project.godot no Godot. O projeto declara 4.3. A execução automatizada foi feita no 4.8, sem janela. O pacote PCK avulso é para Godot 4.8.

O Guardião entrega o Livro no fim do tutorial. Use L ou Mochila / Livro. Os 12 papéis são registrados automaticamente, inclusive as duas ocorrências da mesma palavra. A aba de pistas e descobertas abre dentro do Livro.

Na fase II, aproxime-se das ruínas e use E ou Ação. Atravesse a ponte pelo reflexo, depois deduza os quatro algarismos distintos consultando o histórico de tentativas. Depois vêm o Espelho da Verdade e Luz e Sombra. Os dois primeiros desafios juntos rendem um papel. A fase I conserva as inscrições. O prólogo e as transições conservam a extensão original.

A trilha original tem sete temas em loop, com transições de 1,6 s, aceleração nos confrontos e alívio na oração final.

A senha varia por jornada. O jogo informa a posição de cada dígito. As respostas de texto aceitam acentos, algumas variantes e pequenos erros. Termos curtos seguem uma lista mais restrita para reduzir falsos positivos.

Os mapas I a V têm trechos de exploração encurtados horizontalmente em 15%, mantendo a largura das arenas finais. As trilhas passam de 136 para 256 unidades de largura e se abrem em novas clareiras. Um checkpoint anterior é reposicionado ao carregar. O desenho do percurso antigo é descartado para acompanhar a nova geometria.

Teste reproduzível em Linux com Godot, Python, Pillow, NumPy e SciPy via bash tools/check.sh. O teste de campanha usa posicionamento direto e combate acelerado. Sem validação visual no motor, teste físico ou compilação nativa de Windows e Android.

## Histórico de versões anteriores

# Supervisão • BETA 2.5.0

**NÃO PRONTO para distribuição final.** Foram executados sete testes GDScript e oito verificadores Python em Linux. A execução headless utilizou Godot 4.8. O projeto ainda requer homologação no 4.3, teste visual e teste de dispositivos.

| Requisito | Situação | Evidência e alcance |
|---|---|---|
| Fluxo do início aos créditos | APROVADO na simulação | smoke.gd percorre tutorial, fases, transições, 12 palavras, oração, cela, acampamento e créditos. Move o jogador diretamente, acelera os danos e usa o gabarito final. |
| Campanha sem atalhos | NÃO TESTADO | Falta uma partida humana completa com deslocamento, combate e controles reais. |
| Enigmas obrigatórios solucionáveis | APROVADO na simulação | O teste de campanha exercita respostas e etapas. O verificador de exploração lê os sinais da imagem e confere as rotas por aproximação geométrica. |
| Suficiência das pistas e desafios opcionais | NÃO TESTADO | Falta uma sessão sem gabarito. |
| Perguntas bíblicas identificadas | APROVADO na revisão textual | Ver docs/CONFERENCIA.md. |
| Itens e inventário | APROVADO no teste de ícones da mochila | Cinco tipos permanentes e um grupo de páginas em options.gd. Frasco e páginas são temporários. O manjar é escolha imediata. Falta validar legibilidade em campo e revisar marcos opcionais. |
| Coerência integral | NÃO TESTADO | Corrigidos a pista da água, o contador do tutorial e a fala do guardião. Faltam combinações de personagens, itens e diálogos opcionais. |
| Salvar, carregar, migrar | APROVADO nos casos testados | resume.gd testou livro, memória, bloco, transição, tutorial, legado e recuperação. Save gerado pelo código 2.1.4 preservou fase III, mochila e três palavras. O original manteve o SHA-256. |
| Configurações e toque | APROVADO em simulação | Dois contatos sintéticos, persistência, canais de áudio, dicas e ícones. |
| Exportação Windows e Android | REPROVADO neste ambiente | Faltam templates de exportação. Para Android faltam também SDK, Java configurado e chave de teste. |
| Windows e Android em uso | NÃO TESTADO | Sem execução nativa ou medição de FPS, toque físico, recortes, áudio e pausa no dispositivo. |
| Inicialização do PCK | APROVADO no 4.8 headless | O motor carregou o pacote. |

## Situação das propostas
P01–P04, P06–P11, P13, P16 e P25 possuem alterações ou verificações no repositório. P05, P12, P14, P15 e P17–P24 permanecem parciais. O mapa revela o trajeto visitado. A proporção lógica preserva 16:9, com ajustes no HUD móvel. Os sprites de equipes existentes foram mantidos. O espelho oculta a margem na primeira seleção. Foram revistos o movimento dos passos, a animação da ave, o amanhecer e as opções de áudio. O código do controlador ainda é extenso. P26 continua bloqueada para exportação nativa.

## Histórico anterior
# Relatório — BETA 2.1.4

## Verificações realizadas (estáticas)
- `validate_exploration214.py` com o ZIP 2.1.3 como referência: PASS. Seis regiões e quatro transições, portões, estações, páginas, objetos da memória, placa Morse, terreno, distâncias e ganchos de progressão. Comparação: fases 1/2 4×; fase 3 4,74× e 5,48×; fase 4 4,79× e 4,99×; fase 5 4,58× e 5,17×. O teste também lê os grupos de sinais da imagem original e confere VERDADE.
- `validate_beta2.py`: PASS — palavras, recursos e presets.
- `validate_terrain.py`: PASS — continuidade das clareiras, dimensões e alfa das texturas.
- `validate_water213.py`: PASS — duas sequências invertidas, novo espelho e luz.
- `validate_tutorial.py`: PASS — estações e portão do tutorial, inalterados.
- `validate_resgate.py`: PASS — posições de resgate/oração/combate, formação e cutscene.
- `validate_hotfix.py`: após restaurar a margem de água próxima do início da fase 2, PASS — poça independente e regras anteriores.
- `exploration214_smoke.gd`: novo teste de integração preparado para execução no Godot; não executado.
- `validate_beta210.py` e outros validadores de coordenadas antigas são históricos e não devem ser usados como critérios de aceitação da expansão.

## Limitações e escolhas
- Godot e templates ausentes neste ambiente: sem execução GDScript, teste visual, FPS, toque ou exportação EXE/APK. A simulação em Python não substitui execução no motor.
- O tutorial e as transições mantêm a extensão anterior, assim como os espaços técnicos próximos às pontes, guardião e arena. A distância multiplicada refere-se às inscrições e estações principais das fases 1–5; não às dimensões de sprites ou clareiras.
- Alfabeto Morse provisório internacional A–Z, sem o futuro arquivo do autor. A imagem original codificava VERDADE corretamente, mas o relato de invisibilidade não foi reproduzido; ampliamos a placa e incluímos redundância textual.
- Texturas de solo maiores a 4 unidades por texel (tiles-base 128×128 preservados); navegação espacial indexada e decoração regenerada. Desempenho ainda não medido.
- E15 requer ida e volta e observação de 5 objetos por percurso; sem limite de tempo. O checkpoint separado evita coordenadas antigas; nova jornada recomendada.
- Nomes, posições exatas dos objetos e papéis, e título da atualização são decisões de implementação editáveis.

## Histórico

# Relatório — BETA 2.1.3

## Verificações executadas
- `validate_water213.py`: PASS — gabarito invertido dentro de cada conjunto, ordem dos conjuntos, ausência do farol repetido no fluxo e condições de progressão (estático).
- `validate_beta2.py`: PASS — catálogo de palavras, persistência, recursos, presets.
- `validate_tutorial.py`: PASS — tutorial.
- `validate_terrain.py`: PASS — continuidade do piso.
- `validate_beta210.py`: PASS — acessibilidade das seis regiões e quatro transições, portões, balanceamento, recursos.
- Comparação com 2.1.2: mapas e todos os assets mantidos byte a byte; sem alterações nos atributos dos inimigos.

## Decisões e limitações
- A inspeção do mapeamento dos índices confirmou que as duas frases originais já correspondem às sequências aceitas na Fase 1; ambas foram preservadas. A Fase 2 reutiliza exatamente essas frases e inverte as interações. E01 inclui os dois conjuntos; depois E02 e E08, antes do portão.
- Checkpoint separado devido à mudança de progressão; iniciar uma jornada nova. A política de checkpoint anterior é preservada.
- O Godot 4.3 não está instalado: não houve execução de GDScript, testes de jogabilidade ou exportação EXE/APK. Os smoke tests foram atualizados, mas não executados. Os testes antigos não listados são históricos.

## Histórico anterior

# Relatório — BETA 2.1.2

## Verificações executadas nesta atualização
- `python tests/validate_terrain.py`: PASS — seis regiões, quatro transições, variante revelada da fase 4, ilha, dimensões, transparência periférica e interior contínuo das clareiras.
- `python tests/validate_beta210.py`: PASS — seis regiões, quatro transições, labirintos 1/2, acessibilidade, portões e regras de balanceamento.
- `python tests/validate_beta2.py`: PASS — catálogo, mensagem, fragmentos, persistência, recursos e presets.
- `python tests/validate_tutorial.py`: PASS — estações e liberação do tutorial.
- Comparação de arquivos com BETA 2.1.1: mapas JSON, funções de colisão e navegação, enigmas, tutorial e combate preservados; controlador principal alterado somente no número exibido da versão. Checkpoint mantido.

## Limitações
- Os testes são estáticos, não execução no Godot. O motor e templates não estão disponíveis neste ambiente; não foram gerados EXE/APK, nem medidos FPS ou confirmada a renderização em execução.
- A camada visual é pré-renderizada a 1 texel por 2 unidades do mundo e usa a textura-base de 128×128. As bordas são suavizadas somente no exterior da união. Não há alterações nas áreas de colisão. Regenerar a camada com `tools/build_terrain.py` se modificar a geometria dos mapas. As pontes e as marcações funcionais permanecem; as marcações circulares do boss e jardim ficam translúcidas.
- Preservamos o checkpoint da 2.1.1 porque mapas e progressão são idênticos. O nome Solo Contínuo é editorial.

## Relatórios anteriores (histórico)

# Relatório — BETA 2.1.1

## Testes executados nesta revisão
- validate_beta210.py: PASS — seis regiões e quatro transições, sete caminhos na fase 1 e seis na fase 2, pontos de enigmas acessíveis, portões, inversão e balanceamento.
- validate_beta2.py: PASS — 12 palavras, frase final, recursos, persistência e presets.
- validate_tutorial.py: PASS — tutorial, acesso e saída.
- Comparação com 2.1.0: mapas das fases 0 e 3–5 e transições preservados.

Os testes são estáticos e não substituem execução no Godot, indisponível neste ambiente. EXE/APK não gerados. Inicie nova jornada; checkpoint separado. As duas novas estações da fase 2 foram posicionadas junto à trilha superior e ao farol antigo; a estação inicial do farol reverso fica na bifurcação.

## Relatório histórico da 2.1.0

# Relatório — BETA 2.1.0

## Executados neste ambiente (estáticos)
- `python tests/validate_beta210.py`: PASS — seis regiões, uma trilha principal, estações e saídas alcançáveis, bloqueio do portão, travessia de duas pontes, guardião e resgate, quatro transições/itens, regras de balanceamento, inversão, gabaritos do bloco e da balança, PNGs 128×128 e referências de preload.
- `python tests/validate_tutorial.py`: PASS — nove estações e runas do tutorial, acesso direto, bloqueio e liberação do portão.
- `python tests/validate_beta2.py`: PASS — catálogo, 12 palavras, duas ocorrências de A, VERDADE, frase, recursos, persistência e presets.
- `python tests/validate_resgate.py`: PASS — posições de resgate e oração, formação e ganchos de cutscene.
- `python tests/validate_hotfix.py`: PASS — poça, avisos, Manjar e ganchos preexistentes.
- Teste de integridade ZIP: realizado após empacotamento.

Os testes acima são inspeção estática e simulação geométrica em Python. Não são execução de GDScript. Os testes históricos `validate_maps.py`, `validate_beta.py`, `validate_mobile.py` têm pressupostos da geometria/estrutura anterior, não são critérios de aceitação desta versão; não foram reexecutados. O teste atual `validate_beta210.py` reproduz as regras de água, ilha e pontes usadas pelo código atual e corrige a premissa antiga que verificava `water` em vez de `waters` na região 3.

## Não realizados / limitações
- Godot não está instalado neste ambiente. Não foi possível executar o editor, importar recursos, compilar GDScript, testar a jogabilidade, executar os smoke tests, testar o toque, medir FPS ou exportar EXE/APK/Legacy. Testes reais são obrigatórios antes de distribuir.
- A geometria usa curvas amostradas, clareiras e regras de colisão já existentes; a avaliação visual e de navegação em tempo real precisa ser feita no motor. O mapa estático comprova alcançabilidade aproximada, não a ausência de bugs de movimento.
- E10, E14, E15 e E19 agora têm interação ambiental; demais desafios combinam instalações no cenário e painéis gráficos. Não são todos salas totalmente físicas. A cela final continua uma interface.
- O redesenho de criatura concentra-se na águia; demais criaturas e cutscene conservam a arte anterior. O acampamento tem a geometria inicial reformulada, mas a cutscene final original e sua composição são preservadas. Os novos sprites são ilustrações procedurais em 128×128, não uma reconstrução artística integral.
- A redução de incidência é 60% como meta: ondas passam de 2–3 (média 2,5) para 1; início 7→3 e teto 12→5, arredondamentos inevitáveis. A proteção dos enigmas pode reduzir a quantidade real ainda mais. Dano inteiro arredondado; velocidade x0,85. Bosses preservados.
- Decisões de design: Fase 2 começa pelo farol com feixe reverso, seguido das duas inscrições em ordem inversa, antes de E02/E08. Ilha e duas pontes mantidas na Fase 3, conforme o mapa-fonte. As sequências e frase seguem o catálogo anterior; novos pesos, símbolos, clareiras e obstáculos são decisões técnicas editáveis.
- Checkpoint separado: iniciar uma nova jornada. Ao carregar, a fase atual recomeça conforme a política anterior, mas as palavras já conquistadas permanecem.

## Teste recomendado no Godot
Importar, rodar os três scripts smoke indicados no README, percorrer do tutorial à cutscene, verificar as novas interações no teclado e no toque, testar retornos e mortes, verificar colisões no bloco/ponte e as áreas seguras, depois exportar e testar nos dispositivos de destino.
