# Combate

A escolha entre Jiu-jitsu e Capoeira mantém os cinco identificadores internos e a tabela de resultados. As cartas desenham o personagem salvo (pele, cabelo, rosto, acessórios e roupas) em poses da modalidade. Escolher uma arte marcial altera os nomes e a representação dos golpes; a roupa escolhida permanece igual na arena, nas cartas e na derrota. O jogador usa pedra, papel e tesoura no chefe. O rugido puxa as cartas anteriores para um vórtice e devolve a mão clássica.

A campanha tem oito adversários por modalidade. Água-viva usa soco, Cobra usa agarrar, Dinossauro e Gato Morcego usam chute, Rato usa agarrar e Gosma usa esquiva. Na sétima luta, a Galinha usa soco no Jiu-jitsu e o Capoeirista usa chute na Capoeira. O Grande Rei Leão sorteia dois dos três golpes clássicos por luta.

O elenco e os golpes fixos ficam em `scenes/combat/enemy_roster.gd`. Ao editar o desenho de um inimigo com partes móveis, atualize o retrato em `assets/combat/enemies/` e as camadas correspondentes em `assets/combat/enemies/animacao/`. Use as mesmas dimensões e o mesmo `viewBox` em todas as camadas. Os pontos de rotação são medidos a partir do canto superior esquerdo do SVG e ficam em `scenes/combat/enemy_motion.gd`.

À direita, abaixo do inimigo, aparece sua única cartinha de golpe. As duas cartas vermelhas do chefe indicam o par disponível durante a luta. O Morcego mantém o embaralhamento e a inversão dos resultados.

Após duas derrotas contra o mesmo adversário, as cartas vencedoras recebem uma indicação visual, respeitando inclusive a inversão do Morcego. A ajuda continua nas tentativas daquele adversário e termina ao vencê-lo; a contagem recomeça no próximo.

Vencer uma fase sem perder vida concede uma carta bônus consumível abaixo do personagem. Selecioná-la prepara o próximo golpe, sem dano automático. A carta é consumida ao escolher um golpe: uma vitória na rodada causa 2 de dano no total, enquanto derrota e empate não causam dano ao inimigo e mantêm seus resultados normais. É possível cancelar a seleção antes de escolher um golpe. Um golpe reforçado que acerta pode encerrar a fase. Cartas não gastas continuam disponíveis ao tentar novamente. Fases já registradas não concedem prêmios duplicados. Uma campanha nova limpa cartas, derrotas e progressão.

Os corações de vida usam o desenho rosa no mesmo estilo do coração partido. Ao perder vida, o contador mostra a versão partida, pulsa, balança e desaparece. O feedback central continua mostrando apenas o resultado e sua expressão, com fala local nos quatro idiomas.

Cada vitória concede um nível (0–8). O Jiu-jitsu percorre branca, azul, roxa, marrom e preta; os níveis intermediários mostram graus na faixa. A campanha condensa a progressão para o jogo e não representa os tempos de graduação reais. Referência: [sistema da IBJJF](https://ibjjf.com/graduation-system).

Na Capoeira, a corda acompanha a sequência inicial da ABADÁ: crua, crua/amarela, amarela, amarela/laranja, laranja, laranja/azul, azul, azul/verde e verde. As transições têm duas cores. O painel mostra apenas o nível e o desenho da faixa/corda, sem nome da graduação. Capoeira possui classificações diferentes conforme o grupo; a referência adotada é o [sistema da ABADÁ](https://abadaoc.com/about/cord-system/).

A derrota mostra somente a pergunta de nova tentativa, a contagem real de adversários vencidos / 8, o personagem, um grande reiniciar e voltar ao menu. Reiniciar preserva as conquistas da campanha atual.

`combat_awards.gd` apresenta a medalha após o chefe, com os SVGs normais dos derrotados ao fundo. A última fala termina antes da troca de cena, sem anúncio duplicado.

Na primeira abertura, inclusive na exportação, o idioma acompanha o sistema entre português, inglês, espanhol e francês; sistemas em outros idiomas usam inglês. A escolha manual posterior continua salva. O controle de tela cheia possui área de toque ampliada e ícones próprios.
