# Modalidades e novos adversários

A entrada do combate abre `scenes/combat/style_select.tscn`. A escolha é salva em `GameData.combat_style`: `jiujitsu` ou `capoeira`. `card_theme.gd` define as ilustrações e os nomes; os cinco identificadores de ações e a tabela de resultados continuam iguais. O chefe mantém pedra, papel e tesoura nas duas modalidades.

`scenes/combat/enemy_roster.gd` contém oito adversários ativos. Homem-Aranha, My Little Pony e o lutador de capoeira ocupam os índices 4, 5 e 6, com desenhos SVG próprios; o Grande Rei Leão encerra a campanha no índice 7. Os três novos adversários variam entre as cinco ações existentes, preservando a tabela de resultados.

A cobra sorteia a imitação independentemente a cada rodada (40%). Quando não imita, usa somente agarrar. A interface não mostra a jogada preparada nem recomenda uma carta vencedora.

Cada vitória contra um adversário concede um nível e uma faixa: branca no início; amarela, laranja, verde, azul, roxa, marrom, vermelha e preta ao concluir os oito níveis. O painel superior acompanha a promoção. Repetir a partida reinicia a faixa; tentar novamente após uma derrota preserva as conquistas da campanha atual.

`combat_awards.gd` apresenta a medalha depois do chefe final, com os SVGs normais dos adversários efetivamente derrotados ao fundo. A fala da última rodada é encerrada antes da troca de cena; não há anúncio de próximo desafiante nem segunda mensagem de vitória sobreposta.
