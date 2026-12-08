# Mapa do Projeto N

## Jogo

| Caminho | Responsabilidade |
| --- | --- |
| [`scenes/intro/`](../scenes/intro/) · [`scenes/menu/`](../scenes/menu/) | Abertura, menu, configurações e seleção de minigames. |
| [`scenes/ginastica/`](../scenes/ginastica/) | Sequências, demonstrações, memória, brincadeira livre e premiação da ginástica. |
| [`scenes/combat/`](../scenes/combat/) | Seleção de modalidade e lutador, campanha, cartas e telas de resultado. |
| [`scenes/character/`](../scenes/character/) · [`scenes/parquinho/`](../scenes/parquinho/) | Personalização, animações do personagem e exploração das plataformas. |
| [`scenes/arcade/`](../scenes/arcade/) · [`scenes/credits/`](../scenes/credits/) | Interface de recordes e créditos. |
| [`scripts/core/`](../scripts/core/) | Progresso da campanha e persistência dos recordes em `user://`. |
| [`scripts/audio/`](../scripts/audio/) · [`scripts/ui/`](../scripts/ui/) | Música, efeitos, acessibilidade e desenho da interface. |

## Recursos

As artes de personagens, combate, ginástica, cenários e interface ficam em [`assets/`](../assets/). As vozes, músicas e efeitos ficam em [`audio/`](../audio/), agrupados pelo uso. Movimentos, lutadores, roupas e vozes também podem ser carregados por caminhos montados em tempo de execução. Atualize o catálogo correspondente se mover esses arquivos.

Edite os textos em [`translations/text_translation.csv`](../translations/text_translation.csv). O Godot importa as traduções para os quatro idiomas. O [guia de vestuário](VESTUARIO.md) explica os encaixes das peças, e o [inventário de licenças](LICENCAS.md) documenta a procedência dos recursos.

## Distribuição

| Caminho | Conteúdo |
| --- | --- |
| [`distribution/`](../distribution/) | Compilação para Windows, guia para famílias e entrada da versão Web. |
| [`.github/workflows/`](../.github/workflows/) | Compilação e testes automatizados do Windows. |
| [`tests/`](../tests/) | Testes headless de navegação, interface e modos de jogo. |
| `build/` | Pacotes exportados e saídas da compilação. |
| `private/` | Planilhas, originais, exportações antigas e chaves de assinatura locais. |
| `.godot/` · `tmp/` | Cache do editor, registros temporários e saídas de testes. |

O Git ignora as quatro pastas locais `build/`, `private/`, `.godot/` e `tmp/`. Os modelos de exportação são instalados pelo gerenciador do Godot. As configurações do projeto e dos destinos ficam na raiz, em [`project.godot`](../project.godot) e [`export_presets.cfg`](../export_presets.cfg).

## Antes de enviar alterações

Reimporte os recursos no Godot, abra o menu e passe pelo modo alterado. Ao mover uma cena ou um script, preserve seu UID e atualize as referências `res://`, inclusive nos testes. Consulte os [comandos dos testes](../tests/README.md) e o [guia de distribuição](../distribution/README.md).
