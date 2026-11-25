# Projeto N · Jogo NDC

Recurso educacional aberto com atividades de ginástica e combate em cartas. O projeto é editável no Godot e pode ser usado para propor exercícios de sequência, memória e tomada de decisão.

## Abrir e jogar

1. Instale o **Godot 4.7.2** na edição padrão.
2. No gerenciador de projetos, escolha **Importar** e selecione `project.godot`.
3. Aguarde a importação dos recursos e pressione **F6** para testar a cena aberta ou **F5** para começar pela abertura do jogo.

O projeto usa o renderizador Compatibility. As falas dos movimentos e dos resultados já vêm com o jogo e funcionam offline. A leitura de tela por **F3** usa a voz instalada no sistema. **F2** abre as opções de acessibilidade, incluindo ritmo lento, contraste, legendas, texto ampliado e redução de movimento.

## Projeto compartilhado

Windows, Android e Web Mobile usam este mesmo `project.godot`. Edite as cenas, os scripts, os áudios e as artes uma vez e exporte os destinos desejados. O executável, o APK e o pacote Web são produtos de distribuição. Os controles por toque são ativados conforme a plataforma ou a tela disponível.

| Perfil no Godot | Saída |
|---|---|
| ProjetoN | `build/windows/projetoN.exe` |
| Android | `mobile/android/ProjetoN.apk` |
| Web Mobile | `mobile/web/jogo.html`, carregado por `mobile/web/index.html` |

Com o Godot 4.7.2 e os modelos do destino instalados, abra **Projeto → Exportar**. O perfil Android também precisa do SDK e da chave de assinatura da instalação que receberá a atualização. Veja as [instruções para celular](mobile/README.md) e o [guia dos minigames e da revisão](docs/GUIA_DO_JOGO.md).

## Usar em sala de aula

| Atividade | Proposta |
| --- | --- |
| Ginástica · Brincar Livre | Explore os movimentos um de cada vez. Peça que a turma descreva o que viu antes de escolher outra carta. |
| Ginástica · Normal | Observe a demonstração, repita quando precisar e monte a sequência. Em dupla, uma criança pode escolher a carta enquanto a outra explica a ordem. |
| Ginástica · Infinito | Após completar os 10 movimentos no modo normal, continue com novas sequências de 10 e três vidas. O alto-falante repete a demonstração. |
| Ginástica · Jogo da memória | Vire duas cartas de cada vez para encontrar os movimentos iguais. A primeira rodada tem 3 pares e a última tem 10. |
| Combate | Compare as cartas do adversário com as escolhas do jogador. Use o botão **?** para tocar numa carta e ver quais vencem contra ela. |

Na ginástica, as cartas aceitam clique ou arrastar. No combate, clique numa carta ou use as teclas numéricas indicadas nela. Os recordes da Ginástica Normal e do Combate ficam no próprio dispositivo. Em computadores compartilhados, combine siglas que não identifiquem os alunos.

O tempo do recorde inclui demonstrações e pausas. Para acompanhar a aprendizagem em sala, observe como a criança monta e explica a sequência, especialmente quando ela usa o ritmo lento.

## Modificar o projeto

- **Movimentos e imagens da ginástica** em [`movements.gd`](scenes/ginastica/movements.gd) e **ritmo das sequências** em [`ginastica_minigame.gd`](scenes/ginastica/ginastica_minigame.gd).
- **Adversários, regras e cartas do combate** em [`enemy_roster.gd`](scenes/combat/enemy_roster.gd), [`combate_minigame.gd`](scenes/combate_minigame.gd) e [`card_theme.gd`](scenes/combat/card_theme.gd).
- **Artes do personagem** em [`assets/characters/avatar/`](assets/characters/avatar/) e no [guia de vestuário](docs/VESTUARIO.md).
- **Textos dos quatro idiomas** em [`translations/text_translation.csv`](translations/text_translation.csv). O Godot atualiza os arquivos de tradução ao importar.

Consulte o [mapa do projeto e a auditoria](docs/ORGANIZACAO.md) e as [verificações](tests/README.md). Para exportar no Windows, instale os modelos de exportação da mesma versão do Godot e escolha a pasta de destino no editor. O preset aponta para `build/windows/projetoN.exe`.

## Licenças

O repositório já contém a [licença MIT](LICENSE) do código. Preserve o aviso original ao copiar ou distribuir o código. Imagens, fontes, músicas e gravações podem ter condições próprias. Veja o [inventário e as pendências de redistribuição](docs/LICENCAS.md) antes de disponibilizar uma cópia pública com os recursos.
