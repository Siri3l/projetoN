# Projeto N | Guia do jogo e revisão

O Projeto N é um jogo educativo para a Educação Infantil. A criança participa por meio de um personagem que pode personalizar. Em cada atividade, as cartas e as animações permitem mostrar uma escolha, observar o que aconteceu e tentar outra ação. O jogo oferece situações para trabalhar memória, raciocínio lógico e tomada de decisão. A compreensão dessas regras deve ser observada durante a brincadeira.

## Como se joga

Após a abertura, o menu mostra o personagem. A criança pode tocar nele para mudar aparência e roupa, ou escolher **Jogar** para abrir Ginástica ou Combate. As escolhas de aparência são salvas no aparelho. O Parquinho é uma atividade escondida no título do menu principal.

| Atividade | O que a criança faz | Progressão e retorno do jogo |
|---|---|---|
| Ginástica · Sequência normal | Observa os movimentos da professora e monta a mesma ordem clicando, tocando ou arrastando as cartas. Pode pedir para rever a demonstração. | Começa com dois movimentos e chega a dez. O jogo indica quando é preciso tentar outra posição. Ao acertar, o personagem executa a sequência. A última etapa leva ao pódio. |
| Ginástica · Brincar livre | Escolhe qualquer uma das dez cartas. Ouve o nome e vê o personagem executar o movimento, com a imagem de referência ao lado. | Pode repetir e comparar movimentos na ordem que quiser. É um espaço de exploração sem pontuação. |
| Ginástica · Infinito | Depois da sequência normal, pode continuar montando novas sequências de dez movimentos. | Começa com três vidas. Uma sequência incorreta custa uma vida. Ao esgotá-las, o jogo oferece o registro do resultado. |
| Ginástica · Memória | Vira duas cartas e observa se mostram o mesmo movimento. | Os pares certos permanecem abertos. Os diferentes voltam a ficar escondidos. A atividade cresce de três a dez pares e termina com uma medalha e a opção de recomeçar. |
| Combate · Jiu-jitsu e Capoeira | Escolhe a modalidade e o lutador, observa a carta do adversário e decide qual carta jogar. O botão **?** permite explorar quais cartas vencem uma escolha. | A campanha tem oito adversários. O empate preserva os corações, e quem perde a rodada perde um coração. Cada adversário derrotado faz avançar a faixa ou corda. O Gato Morcego embaralha a mão e inverte vitórias e derrotas. O sétimo adversário varia por modalidade. No chefe final, a mão passa a pedra, papel e tesoura. O X do pódio abre o registro de pontuação. |
| Parquinho | Toca ou clica três vezes no título do menu, anda e pula pelas plataformas. No celular, pode segurar uma seta e tocar em pular com outro dedo. | Ao pegar a estrela, o personagem cresce e pula mais alto. A criança alcança o escorregador, desliza e volta ao menu. |

Os recordes são locais, separados por ginástica normal, infinito, jiu-jitsu e capoeira. O jogador pode gravar três iniciais ou pular o registro. O jogo oferece português, inglês, espanhol e francês. No computador, F2 abre a acessibilidade e F3 lê a tela pela voz do sistema.

## Como o projeto está organizado

| Parte | Responsabilidade |
|---|---|
| `project.godot` e `export_presets.cfg` | Iniciam o mesmo jogo e definem os destinos Windows, Android e Web. Uma alteração chega ao dispositivo na próxima exportação e instalação ou publicação. |
| `scenes/ginastica/` | Catálogo dos dez movimentos, demonstração, organização das cartas, jogo da memória e premiação. Os modos compartilham os identificadores e imagens de cada movimento. |
| `scenes/combate_minigame.gd` e `scenes/combat/` | Regras das rodadas, adversários e progressão. A apresentação cuida das animações, cartas, dublagens e medalha. |
| `scenes/character/` e `scenes/parquinho/` | Aparência, animação do personagem e exploração das plataformas. |
| `scripts/core/`, `scripts/accessibility.gd`, `assets/`, `audio/` e `translations/` | Progresso da campanha, recordes, opções de acessibilidade e recursos comuns às plataformas. |
| `mobile/` | Instalador Android, versão Web e página para entrar no jogo pelo navegador. O código editável fica na raiz. |

## Resultado do checkup

As 16 suítes automatizadas passaram no Godot 4.7.2. Elas cobrem navegação, idiomas, acessibilidade, roupas e salvamento, música e cartas, ginástica, combate e Parquinho. O teste de interface percorreu 156 combinações de cena, idioma e tamanho. O teste da memória passou a aguardar as viradas antes de jogar a segunda carta. A execução anterior podia clicar durante uma animação quando o computador estava ocupado.

As exportações Windows, Android e Web foram geradas da mesma fonte. No pacote Web, um teste de entrada simulou andar e pular com dois dedos e confirmou a liberação da direção ao soltar. A assinatura e a integridade do APK de teste foram verificadas. A tentativa de abrir a versão Web no navegador automatizado terminou durante a inicialização do Edge. A apresentação visual e o desempenho em um telefone físico seguem pendentes.

## O que falta além das sete artes

| Frente | Situação e próximo passo |
|---|---|
| Dublagem em português | Quatro eventos de combate já usam gravações. Para concluir a substituição da voz sintética nas partidas, faltam os dez nomes de movimentos, os três resultados de rodada e a pergunta de continuação da ginástica. A instrução das três letras está apenas escrita na entrada de recordes. A leitura opcional por F3 é separada. |
| Acessibilidade no celular | Contraste, texto ampliado, redução de movimento e outras preferências existem. O painel é aberto por F2 e a leitura por F3. Falta oferecer um acesso por toque para quem joga sem teclado. |
| Validação em aparelho real | Conferir instalação sobre a versão anterior, preservação do personagem e recordes, legibilidade em tela pequena, arraste de cartas, áudio e desempenho. Para a Web, conferir também carregamento e retomada no navegador do celular. |
| Validação com crianças | Observar se a criança consegue prever o resultado de uma carta, explicar por gesto ou exemplo uma escolha e usar a regra com outro adversário. Registrar quando ela precisa de mediação, sobretudo no Gato Morcego e no chefe final. |
| Distribuição pública | O inventário do projeto aponta lacunas de autoria ou permissão para a fonte, parte das artes, efeitos e personagens reconhecíveis. Rever esses itens antes de publicar. O APK entregue usa a chave de testes. |

Consulte também o [roteiro de dublagem](ROTEIRO_DUBLAGEM_PC.md), o [inventário de recursos](LICENCAS.md) e os [testes do projeto](../tests/README.md).
