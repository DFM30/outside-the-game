# BETA 1.0.0 — adaptação Android (primeira etapa)

Base: ZIP BETA 1.0.0 Consolidada Windows Fonte, preservado. Não há alteração de mapas, dados, inimigos, enigmas, créditos finais, salvamento estrutural, áudio ou assets. Esta edição possui apenas o preset Android; o ZIP Windows anterior não foi alterado.

## Controles
- Joystick esquerdo: mover e orientar o personagem; soltar para parar.
- CORRER: manter pressionado junto ao joystick; usa o multiplicador de velocidade do Shift.
- GOLPE: ataque na direção atual; mantém o cooldown original.
- ESQUIVA: mesma ação da barra de espaço.
- AÇÃO: falar, examinar, coletar, abrir enigmas.
- LUZ: alternar a lanterna; MOCHILA: abrir inventário.
- ESPECIAL: aparece somente para personagens com ataque secreto habilitado, fora do prólogo e transições. Dispara na direção do personagem, não na posição do mouse.
- II: pausa; menus e diálogos utilizam os botões existentes e emulação de mouse por toque. Campos de texto usam o teclado virtual nativo.
- Ao perder foco durante a jogatina móvel, limpa contatos, tenta salvar e pausa.

## Exportação Android
1. Abra project.godot na Godot 4.3 ou compatível e instale os modelos de exportação da mesma versão (Editor > Manage Export Templates).
2. Configure Android SDK e Java SDK nas configurações do editor > Export > Android. Para Godot 4.3, use JDK 17 e os componentes Android SDK exigidos pela documentação da versão instalada.
3. Project > Export > Android > Export Project. Para o primeiro teste, use Export With Debug e salve o APK em build/ (crie a pasta se necessário).
4. Instale o APK no aparelho de teste, autorizando a instalação de fontes externas se necessário. Para distribuição release configure uma chave própria de assinatura.

Modo paisagem, viewport lógico 960x540 com preservação da proporção (faixas possíveis em telas ultrawide). O identificador do pacote escolhido é com.davizeira.outsidethegame; pode ser alterado antes da publicação. ARM64 e ARMv7 habilitados. Não foi gerado APK neste ambiente.

## Teste no PC
F5 > iniciar jornada. Os controles de toque ficam ativos desde a primeira exploração, inclusive no editor em PC. O mouse simula um dedo, não valida multitouch. Não existe opção de desativar os controles nesta edição.

## Validação e limites
- validate_mobile.py: verifica posições e ausência de interseção das zonas, ações e presets; não executa GDScript.
- validate_resgate.py e validate_hotfix.py: passaram.
- validate_maps.py falha na linha 81; o teste antigo usa a chave water, enquanto a fase III atual utiliza waters. A mesma falha ocorre no ZIP original.
- validate_beta.py falha na linha 33 porque passa dicionários de itens a idx(), que espera coordenadas. A mesma falha ocorre no ZIP original. Não foi mascarada nem corrigida nesta entrega.
- Godot e APK não executados aqui. Testar em aparelho real: joystick + golpe simultâneos, corrida, esquiva, teclado virtual, farol, pausa/retorno, inventário, final, proporções e recortes de tela. A interface ainda não foi validada quanto à ergonomia em aparelhos pequenos ou com notch.
