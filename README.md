# NDeCê · Projeto N

![Logotipo do NDeCê](assets/branding/game_logo.svg)

Jogo educativo de código aberto para a Educação Infantil. A criança personaliza o personagem, pratica memória e sequências na ginástica e experimenta estratégias no combate em cartas.

## Jogar

A [versão de teste para Windows](https://github.com/Siri3l/projetoN/releases) está no GitHub. Baixe o ZIP para receber o jogo, o guia para famílias e os avisos de licença. A página da versão informa o estado da assinatura do executável.

Para abrir o projeto no editor:

1. Instale o **Godot 4.7.2**, edição padrão.
2. No gerenciador de projetos, escolha **Importar** e selecione [`project.godot`](project.godot).
3. Aguarde a importação e pressione **F5** para jogar.

## Atividades

| Atividade | Como jogar |
| --- | --- |
| Ginástica · Normal | Observe a demonstração e monte a sequência usando as cartas. |
| Ginástica · Brincar livre | Escolha um dos dez movimentos para ver o personagem executá-lo. |
| Ginástica · Infinito | Monte novas sequências e tente avançar com três vidas. |
| Ginástica · Memória | Memorize as cartas abertas no início da rodada e encontre os pares. Ao terminar a quinta rodada, receba a medalha e escolha se quer continuar. |
| Combate · Jiu-jitsu e Capoeira | Compare as cartas e vença adversários para desbloquear novos lutadores. Use **?** para consultar as jogadas. |

O jogo está em português, inglês, espanhol e francês. **F2** abre as opções de acessibilidade, e **F3** lê a tela com a voz instalada no aparelho. Os recordes ficam no próprio dispositivo. Saiba mais no [guia do jogo](docs/GUIA_DO_JOGO.md).

## Organização do projeto

| Pasta | Conteúdo |
| --- | --- |
| [`scenes/`](scenes/) | Telas e modos de jogo, reunidos por área. |
| [`scripts/`](scripts/) | Serviços compartilhados de áudio, interface e progresso. |
| [`assets/`](assets/) · [`audio/`](audio/) · [`translations/`](translations/) | Artes, sons e textos usados no jogo. |
| [`tests/`](tests/) | Testes automatizados e instruções para executá-los. |
| [`docs/`](docs/) · [`distribution/`](distribution/) | Guias de edição, licenças, compilação e distribuição. |

As exportações ficam em `build/`. Materiais locais e chaves ficam em `private/`, fora do Git. Consulte o [mapa completo das pastas](docs/ORGANIZACAO.md) e o [guia de distribuição](distribution/README.md).

## Licenças

O código e os materiais originais autorizados do NDeCê usam a [licença MIT](LICENSE). Preserve os avisos originais ao distribuir esses arquivos. As condições dos recursos de terceiros estão no [inventário de licenças](docs/LICENCAS.md).

## Code signing policy

O executável de teste do Windows é gerado no [GitHub Actions](https://github.com/Siri3l/projetoN/actions/workflows/windows-build.yml) a partir do código deste repositório. As [versões de teste](https://github.com/Siri3l/projetoN/releases) informam o estado da assinatura. A manutenção do repositório, identificada por [Siri3l](https://github.com/Siri3l), revisa as alterações e aprova as versões e os pedidos de assinatura.

O jogo mantém os recordes e as preferências no dispositivo. O executável de teste não envia esses dados ao projeto.
