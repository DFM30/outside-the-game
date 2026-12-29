# Outside The Game / BETA 2.7.0 — Prévia 2
## Entrega de grandes lotes de arte

Base: prévia 2.7.0 da Fase I, derivada da BETA 2.6.2. Arte original em pixel art de fantasia sombria, seguindo a folha de estilo aprovada. Aplicação em todas as regiões, não somente no piloto. Não é a versão final da 2.7.0.

| Lote | Conteúdo desta ampliação | Integração |
|---|---|---|
| A / Heróis | 10 variantes, 12 quadros por variante: duas poses de movimento e duas de ataque por direção (baixo, cima, lado); variante masculina SHEEPs do piloto preservada com 108 quadros | Equipes SHEEPs, Bears, Eagles, Tigers (masculino e feminino), Eli (ambas variantes), Bruno; avatares, companheiro e equipe de resgate; Bruno em sua cena. O lado esquerdo usa espelhamento. Uma folha auxiliar de seis quadros de SHEEPs, derivada do piloto, atende às cenas e NPCs. |
| B / Chefes | 4 folhas de cinco poses (parado, movimento, preparação, ataque/recuperação, derrota), somadas ao lobo de 20 quadros do piloto | Urso polar, Harpia, Dente-de-Sabre e Dragão, com paleta do Dragão preta/prateada/esmeralda |
| C / Criaturas comuns | Variação reduzida dos cinco atlas dos chefes, não ilustrações independentes | Minions das famílias recebem o visual correspondente; silhuetas agressivas, antecipação existente mantida; derrota com fade curto para minions atingidos |
| D / Cenários | 6 pisos 1024x1024 e 16 decorações 128x128, mais floresta e peças do piloto | Prólogo, Medo, Insegurança, Tentação, Culpa e Dúvida. Pisos espelhados alternadamente para reduzir emendas, decoração fora da superfície de passagem, sombras e transparência de copa próxima. Caminhos, colisões e áreas dos enigmas conservados. |
| E / Itens | 20 sprites 128x128 (incluindo variantes do baú, vaso, vela e três páginas) | Itens no mapa, coleta, painéis e objetos de memória onde as texturas anteriores eram usadas. As pistas e suas respostas não foram alteradas. |
| F / Efeitos | 6 sequências de seis quadros 128x128 | Arco do golpe, impacto e pulso do piloto, poeira de esquiva, sopro esmeralda e oração. Respeita a opção de movimento reduzido para esses novos efeitos. |
| G / Interface | 12 ícones 128x128 | Seis tipos de ícones integrados aos controles de toque, com legendas; demais ícones disponíveis para a próxima revisão de interface. |

O manifesto `assets/v3/general_manifest.json` cobre 84 PNGs novos, com 224 células de 128×128 e seis pisos. A folha auxiliar masculina SHEEPs, gerada a partir do piloto, não é contabilizada nesse total. Atlas de heróis e efeitos: 768x128. Atlas dos quatro chefes novos: 640x128. Os recursos anteriores permanecem disponíveis, inclusive o personagem original SHEEPs com 108 quadros (24 folhas) e o lobo com 20 quadros (quatro folhas). Os recursos foram cortados, alinhados e conferidos quanto ao tamanho e presença de pixels visíveis; o manifesto não significa homologação de animação contínua.

### Uso
Abra `project.godot` e execute. O projeto declara Godot 4.3, mas esta prévia foi testada com Godot 4.8. Para testar rapidamente a arte nova, selecione a qualidade gráfica normal/alta e marque Avatar ilustrado. Alterar cabelo ou pele ativa o avatar clássico para preservar a personalização. É possível reativar o ilustrado nas configurações. As escolhas originais continuam salvas; a opção nova é uma preferência adicional. Na qualidade mínima, permanece a representação anterior.

### Estado técnico
- A reforma dos recursos é ampla; as animações individuais completas iguais às 108 do piloto ainda não foram feitas para todos.
- A extensão do sistema de combo com três golpes, janelas, buffer, pulso e a nova intensidade de chefe continua restrita à Fase I. Os efeitos genéricos aparecem também em outras fases; não foi alterada a lógica dos demais golpes e chefes, nem o balanceamento.
- Ainda faltam sprites individuais de minions, sequências completas de ataques exclusivos de chefes, a segunda fase de combate dos demais chefes e as peças adicionais de cenários.
- A arte não muda a estrutura dos enigmas, mapas JSON, respostas, frase final, fluxo da oração ou chaves antigas dos checkpoints. Não publica PIN ou gabarito.
- Reformas completas de UI, iluminação dinâmica, mixagem, ajustes de exploração livre, ritmo, bônus e demais funcionalidades planejadas ainda não são homologados nesta prévia.
- Testes automatizados de código e recursos e execução sem janela são distintos de avaliação visual/manual. A evidência da execução acompanha `docs/TESTES_LOTES_270.txt`. Windows e Android físicos, build AAB/EXE, FPS e uma partida manual integral ainda precisam de teste.
