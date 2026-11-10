# Mapa do projeto e auditoria

## Pontos de entrada

| Tarefa | Onde editar |
| --- | --- |
| Navegação inicial | `menu/main_menu.gd` e `scenes/minigame_select.tscn` |
| Movimentos, durações e sequências | `scenes/ginastica/ginastica_minigame.gd`. O dicionário `movements` associa cada identificador ao nome, à imagem e à voz em português. As demais vozes seguem o mesmo identificador em `audio/professora/<idioma>/`. |
| Apresentação da ginástica e dicas | `scenes/ginastica/gym_presentation.gd` e `scenes/ginastica/gym_judges.gd` |
| Seleção de lutador e lista de adversários | `scenes/combat/fighter_select.gd` e `scenes/combat/enemy_roster.gd`. O identificador `id` é usado no progresso salvo. Preserve-o ao trocar apenas a arte ou o nome. |
| Regras de combate e animações | `scenes/combate_minigame.gd` resolve a rodada. `scenes/combat/combat_presentation.gd` anima o resultado. `scenes/combat/card_theme.gd` associa a arte marcial aos nomes das cartas. |
| Personalização | `character/kids_customization.gd` organiza as cinco abas sem rolagem. `character/player.gd` aplica peças e movimentos. `character/character_data.gd` compartilha a aparência durante a sessão. |
| Progresso, recordes e opções | `scripts/core/GameData.gd`, `scripts/core/arcade_history.gd` e `scripts/accessibility.gd`. Os dados locais ficam em `user://`. |
| Idiomas, créditos e desenhos | `translations/text_translation.csv`, `scenes/credits/credits_data.gd` e `assets/`. As variantes coloríveis das formas estão em `assets/formas/decoracao/`. |

## O que foi revisado

- As configurações usam a tela única do menu e as bandeiras. As quatro cenas antigas foram retiradas, e o teste de idiomas agora aciona as bandeiras que o jogador vê.
- A cena de criação abre somente o editor atual. A versão antiga criava uma segunda prévia, montava os botões e conectava sinais para depois esconder tudo.
- O combate passou a consultar o catálogo para obter os nomes dos inimigos. Foram retirados os botões antigos, a área oculta de confronto e os áudios de poderes de um fluxo que já havia sido substituído.
- As cartas de ginástica ligam a textura do SubViewport pelo script. A ligação duplicada no arquivo da cena produzia um erro de caminho na importação.
- Foram removidos um ícone antigo de saída, ícones Icons8 sem referência e três imagens de interface que não eram mais usadas.
- O executável de distribuição usa um destino dentro de `build/`. Testes, capturas locais e a planilha de edição ficam fora do pacote. A fonte dos textos é o CSV.

## Arquivos mantidos para revisão posterior

O cenário original em `assets/background/ana_laura_background.svg`, as faixas alternativas de música, as gravações OGG originais da ginástica, as fontes alternativas, os SVGs originais das formas e a planilha de tradução permanecem como materiais de autoria. A ausência de uma referência literal é insuficiente para apagar um recurso. Cabelos, roupas, adversários e vozes podem ser carregados por caminhos montados no código ou por UID.

As pendências de autoria e redistribuição estão no [inventário de licenças](LICENCAS.md).

## Verificar depois de modificar

Abra o projeto no Godot para reimportar os recursos. Passe pelo menu, pela criação e pelo modo alterado. Para mudanças nas cartas, teste também o teclado, uma janela menor e a opção de texto ampliado em F2. Os testes e os comandos estão em [`tests/README.md`](../tests/README.md).
