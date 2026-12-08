# Mapa do projeto e auditoria

## Pontos de entrada

| Tarefa | Onde editar |
| --- | --- |
| Navegação inicial | `scenes/menu/main_menu.gd` e `scenes/minigame_select.tscn` |
| Movimentos, durações e sequências | `scenes/ginastica/ginastica_minigame.gd`. O dicionário `movements` associa cada identificador ao nome, à imagem e à voz em português. As demais vozes seguem o mesmo identificador em `audio/professora/<idioma>/`. |
| Apresentação da ginástica e dicas | `scenes/ginastica/gym_presentation.gd` e `scenes/ginastica/gym_judges.gd` |
| Seleção de lutador e lista de adversários | `scenes/combat/fighter_select.gd` e `scenes/combat/enemy_roster.gd`. O identificador `id` é usado no progresso salvo. Preserve-o ao trocar apenas a arte ou o nome. |
| Regras de combate e animações | `scenes/combate_minigame.gd` resolve a rodada. `scenes/combat/combat_presentation.gd` anima o resultado. `scenes/combat/card_theme.gd` associa a arte marcial aos nomes das cartas. |
| Personalização | `scenes/character/kids_customization.gd` organiza as quatro abas. `scenes/character/player.gd` aplica as peças de `assets/characters/avatar/` e executa os movimentos. `scenes/character/character_data.gd` salva a aparência entre sessões. |
| Progresso, recordes e opções | `scripts/core/GameData.gd`, `scripts/core/arcade_history.gd` e `scripts/accessibility.gd`. Os dados locais ficam em `user://`. |
| Idiomas, créditos e desenhos | `translations/text_translation.csv`, `scenes/credits/credits_data.gd` e `assets/`. As variantes coloríveis das formas estão em `assets/ui/shapes/`. |

## O que foi revisado

- As configurações usam a tela única do menu e as bandeiras. As quatro cenas antigas foram retiradas, e o teste de idiomas agora aciona as bandeiras que o jogador vê.
- A cena de criação abre somente o editor atual. A versão antiga criava uma segunda prévia, montava os botões e conectava sinais para depois esconder tudo.
- O combate passou a consultar o catálogo para obter os nomes dos inimigos. Foram retirados os botões antigos, a área oculta de confronto e os áudios de poderes de um fluxo que já havia sido substituído.
- As cartas de ginástica ligam a textura do SubViewport pelo script. A ligação duplicada no arquivo da cena produzia um erro de caminho na importação.
- Foram removidos um ícone antigo de saída, ícones Icons8 sem referência e três imagens de interface que não eram mais usadas.
- O executável de distribuição usa um destino dentro de `build/`. Testes, capturas locais e a planilha de edição ficam fora do pacote. A fonte dos textos é o CSV.

## Artes e arquivos de edição

Os SVGs dos cenários ficam em `assets/environments/` e as molduras da interface em `assets/ui/theme/`. As imagens dos movimentos ficam em `assets/gymnastics/movements/`. Recursos como roupas, faixas de graduação, adversários e vozes são carregados por caminhos montados no código. Planilhas, artes e gravações fora do jogo e exportações antigas ficam no arquivo local `private/archive/`. O [guia de distribuição](../distribution/README.md) descreve como gerar o pacote público.

As próximas artes SVG dos movimentos de ginástica usam a imagem de ponte como referência de tamanho e enquadramento. A página padrão mede 920 × 709, com `viewBox="0 0 920 709"`. As imagens são exibidas proporcionalmente e centralizadas nas áreas da apresentação e das cartas. As demais artes serão substituídas futuramente.

As pendências de autoria e redistribuição estão no [inventário de licenças](LICENCAS.md).

## Verificar depois de modificar

Abra o projeto no Godot para reimportar os recursos. Passe pelo menu, pela criação e pelo modo alterado. Para mudanças nas cartas, teste também o teclado, uma janela menor e a opção de texto ampliado em F2. Os testes e os comandos estão em [`tests/README.md`](../tests/README.md).
