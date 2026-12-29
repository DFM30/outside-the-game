# Outside The Game • Guia de arte da trilha
A silhueta é a primeira pista. O personagem ocupa cerca de 46 px de altura na câmera de 960 × 540. Um objeto de mão ocupa 32 a 48 px e um marco chega a 96 px. Os ícones são PNG RGBA de 128 × 128 com módulo de 4 px. Usar filtro nearest, escala uniforme e pivô central.
## Paleta
- Contorno de um módulo em #211B31. Usar #463E57 nas sombras e #AE9BA2 no metal.
- Luz do alto à esquerda em #FFF2BB, com realce #FFD572. Cobre em #BE7040.
- Remédio e pilhas em #69D6AE e #215064. A forma diferencia os dois. Couro e cera em #AA4156.
- Papel manchado em #C59864 e #976449. Rasgos assimétricos e duas ou três linhas de tinta. Sem farol nas margens.
- Manter as quatro cores das equipes com seus emblemas. Nunca depender apenas da cor.
## Movimento e escala
Sombra elíptica no solo, pequeno reflexo periódico. Na coleta o objeto sobe e encolhe em 0,42 s, com seis quadros de partículas. A opção de movimento reduzido desliga essas animações. A mochila usa ícones estáticos. Evitar brilho nos papéis até a interação.
## Arquivos
Todos em assets/trail, 128 × 128 px cada.
- lantern.png • Lanterna
- bible.png • Bíblia
- battery.png • Pilhas
- beard.png • Barba de bode
- bird.png • Tordo dourado
- medicine.png • Remédio
- delight.png • Manjar Turco
- page0.png, page1.png, page2.png • Páginas gastas
- note.png • Inscrição e palavra recebida
- spark0.png a spark5.png • Sequência de coleta
## Cenário e leitura
Manter o chão contínuo nas clareiras, a água fria da fase II e a luz quente da saída. Iluminar o contorno dos objetos pequenos sem cobrir a pista. Manter o contato dos pés com o solo, variar altura do tronco ao caminhar e conservar a telemetria de ataques no chão. Na cena final, clarear aos poucos.

## Água e Livro / 2.6.0
Cenários originais de 960 × 540 em assets/moon. bridge.png representa a travessia inicial, lock.png acrescenta o arco das luzes e book.png traz a encadernação aberta. Os recursos stone.png e paper.png são RGBA 128 × 128. A arte é gerada por tools/moon.mjs com Node e ImageMagick. Os textos e comandos são desenhados pelo jogo.
