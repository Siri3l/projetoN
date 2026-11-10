# Verificação de interfaces e jogabilidade

## Campanha, faixas e premiação do combate

```powershell
godot --headless --path . --script res://tests/combat_campaign_regression.gd
```

Percorre os oito adversários, confirma uma promoção por vitória e faixa preta no final, encerramento único sem falas concorrentes e medalha anexada ao vencedor. Verifica os oito personagens derrotados na premiação e o reinício pela faixa branca. Com renderizador gráfico e `-- --capture`, salva os adversários e a premiação em `tmp/review/campaign_*.png`.

## Revisão dos menus, ginástica e combate

```powershell
godot --headless --path . --script res://tests/gameplay_refresh_regression.gd
```

Confere idiomas no menu, configurações simplificadas, fonte com sobreamostragem, escolha de Jiu-jitsu/Capoeira com regras idênticas, os três novos adversários, o Rei Leão e os doze áudios de resultado. Exercita dezesseis retornos rápidos de cartas à mão para detectar animações antigas e sobreposições, além da dica visual interativa dos juízes. Com renderizador gráfico e `-- --capture`, salva as telas `tmp/review/refresh_*.png`.

## Menu principal e configurações simples

```powershell
godot --headless --path . --script res://tests/main_menu_regression.gd
```

Confere o botão circular Jogar, personagem à esquerda, convite para personalizar, balanço do título, idiomas circulares no menu, configurações de áudio e tela cheia e navegação para jogos, personagem e créditos em cartões. Verifica o encaixe das configurações nos quatro idiomas, três tamanhos de janela e texto ampliado. Com renderizador gráfico e `-- --capture`, salva as três telas em `tmp/review/menu_redesign_*.png`.

## Ginástica: arrastar, infinito e brincar livre

```powershell
godot --headless --path . --script res://tests/gym_modes_regression.gd
```

Verifica arrastar com eventos reais de mouse para os espaços e de volta à mão, dica dos juízes somente após erro, progressão 7 → 8 → 9 → 10, repetição de rodadas com dez cartas e encaixe em três tamanhos de janela. Confere os nomes curtos nas cartas em quatro idiomas com texto normal/ampliado e a repetição das animações no modo livre, sem consumir cartas. Com renderizador gráfico e `-- --capture`, grava as telas em `tmp/review/`.

## Customização ampliada

O encaixe das roupas tem uma verificação específica:

```powershell
godot --headless --path . --script res://tests/clothing_fit_regression.gd
```

Confere os SVGs das dez roupas em tamanho nativo, sem máscaras ou redimensionamento em execução: telas iguais às partes do corpo, pixels dentro do contorno, cós atrás da camisa e braços, sapatos no mesmo alinhamento das pernas e conexão contínua entre corpete e saia. Com renderizador gráfico e `-- --capture`, salva os dez conjuntos parados e com braços e pernas em movimento em `tmp/review/clothing_fit_rest.png` e `tmp/review/clothing_fit_pose.png`.

```powershell
godot --headless --path . --script res://tests/customization_regression.gd
```

Verifica doze cabelos, óculos e enfeites, conjuntos de ginástica/kimono/balé/esporte/dia a dia e preservação do cabelo e das cores ao trocar de roupa, dezoito cores de roupa, transferência de todos os detalhes salvos e largura dos controles em quatro idiomas, três tamanhos de janela e com texto ampliado. Adicione `-- --capture` com renderizador gráfico para registrar as páginas e os conjuntos.

## Cartas e música do menu

```powershell
godot --headless --path . --script res://tests/card_music_regression.gd
```

Verifica imagem e texto na mesma superfície de perspectiva, ajuste de tamanho ao colocar/retirar a carta e reinício, repetição e retomada da música. Com renderizador gráfico e `-- --capture`, grava a carta composta e uma prévia inclinada em `tmp/review/`.

## Acessibilidade

```powershell
godot --headless --path . --script res://tests/accessibility_regression.gd
```

Verifica pausa/retomada, foco restrito ao menu, encaixe em três tamanhos de janela, quatro paletas, legendas, persistência das preferências e seleção de carta pelo teclado. Adicione `-- --capture` usando renderizador gráfico para as prévias. A voz precisa de verificação manual com vozes instaladas no sistema.

Execute na raiz do projeto com Godot 4.7.2:

```powershell
godot --headless --path . --script res://tests/interface_regression.gd
```

O comando encerra com código 0 quando todas as verificações passam.

Cobertura:

- Carregamento de 14 telas em português, inglês, espanhol e francês, nas janelas 1024 × 576, 1280 × 720 e 1920 × 1080: 168 combinações.
- Botões e sliders visíveis dentro da área útil, com escala proporcional e proporção preservada.
- Consistência dos resultados dos cinco golpes e exibição dos três corações do chefe.
- Apresentação da ginástica sem os arquivos de voz, retirada imediata de uma carta durante sua animação e retorno à mão.
- Verificação automática ao preencher os slots, bordas verdes/vermelhas e possibilidade de corrigir a resposta.
- Ausência do botão de verificar e bloqueio de confirmações repetidas.
- Sequência correta → interface oculta → apresentação no solo → interface restaurada → próximo nível. Os juízes aparecem como dicas após erros.
- Reprodução na ordem das cartas e restauração dos ossos após as dez animações de movimentos.
- Progressão das rodadas restantes até seis cartas e transição para a tela de vitória.
- Quatro páginas de personalização, variação de peças SVG, cores e transferência do personagem salvo para outra instância.
- Fonte padrão do projeto em todas as telas e alternativa simples de acessibilidade, mangas alcançando os ombros e cabelos sobrepostos à cabeça.
- Opção descalço, cor dos pés acompanhando a pele e preservação da escolha no personagem salvo.

Para gerar imagens de revisão usando um renderizador gráfico:

```powershell
godot --path . --rendering-method gl_compatibility --script res://tests/interface_regression.gd -- --capture
```

As imagens são gravadas em `tmp/review/`. A inspeção visual complementa os testes; eles não substituem uma partida completa nem testes de compreensão com crianças.

## Combate

```powershell
godot --headless --path . --script res://tests/combat_regression.gd
```

Verifica a decisão do resultado antes da animação, bloqueio de cliques repetidos, embate no centro, dano aplicado uma vez, retorno dos personagens e liberação das cartas. Também cobre o agarrar fixo da Cobra, o chute fixo do Dinossauro, embaralhamento do morcego sem trocar a identidade das cartas, destruição de duas cartas pelo Rei Leão, vitória final, derrota, revanche e saída durante o embate.

Inclui dicas visuais curtas de poderes, ausência de prévia da jogada e de cartas recomendadas, som exclusivo de empate, falas locais de resultado nos quatro idiomas e animação de coração perdido no contador de vida. O chefe é vencido com a vida normal do jogador usando as regras originais, sem aumentar a vida nem mostrar a resposta na interface.

Adicione `-- --capture` com um renderizador gráfico para gerar as prévias dos resultados, inimigos e telas finais.


## Idioma, fonte e escolha visual dos modos

```powershell
godot --headless --path . --script res://tests/localization_regression.gd
```

Confere 256 chaves completas e sem duplicação nos quatro idiomas, troca de idioma ao vivo, explicações dos modos, fonte padrão/alternativa e salvamento da preferência de idioma pelos botões reais. Com renderizador gráfico e `-- --capture`, registra os cartões e a acessibilidade em francês.

## Entrada da ginástica, premiação e créditos

```powershell
godot --headless --path . --script res://tests/gym_navigation_regression.gd
```

Confere entrada Normal/Brincar livre, conclusão do normal com personagem salvo e confetes no pódio, continuação para Infinito/Menu e botão Créditos. Verifica os nomes confirmados, cartões de leitura com rolagem, ausência de perspectiva espacial e retorno ao menu. Com renderizador gráfico e `-- --capture`, salva as prévias em `tmp/review/`.


## Bônus, ajuda e apresentação do combate

```powershell
godot --headless --path . --script res://tests/combat_updates_regression.gd
```

Confere duas derrotas reais e a ativação da ajuda na revanche, recomendações compatíveis com a inversão do Morcego, encerramento da ajuda na fase seguinte, prêmio por vitória sem dano, ausência de prêmio após dano, consumo único da carta bônus, seleção cancelável sem dano automático, dano de 2 apenas no acerto e ausência de dano no empate/derrota e avanço ao finalizar com bônus. Também cobre golpe único de cada adversário comum e duas opções do chefe e as três cartas clássicas do jogador, com as cartas abaixo à direita, roupa salva preservada nas duas modalidades, alinhamento do símbolo/texto de reiniciar, coração partido ao perder vida, cores de graduação, idioma inicial e área ampliada de tela cheia. Com renderizador gráfico e `-- --capture`, salva as novas telas em `tmp/review/update_*.png`.
