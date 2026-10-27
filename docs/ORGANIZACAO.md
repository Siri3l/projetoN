# Organização e revisão de arquivos

- `scenes/ginastica/`: minigame de ginástica, cartas, solo, juízes e cenário. Substitui o nome de protótipo `balatro`; referências e testes foram atualizados.
- `scenes/combat/`: apresentação e componentes do combate.
- `scenes/intro/`: abertura do jogo e seu script, antes soltos na raiz.
- `scripts/core/`: estado compartilhado (`GameData`).
- `scripts/`: serviços globais de som, música e acessibilidade.
- `audio/ui/`: efeitos de interface; `audio/professora/`: nomes falados dos movimentos; `audio/music/`: músicas.
- `assets/`, `character/`, `menu/`, `translations/`: mantêm os recursos e telas existentes.
- `tests/`: verificações de interface, combate e acessibilidade.
- `tmp/`: resultados locais de testes, ignorados pelo Git.

## Limpeza realizada

Removidos a carta vazia da raiz (`card.gd`/`card.tscn`), as duas cenas de teste antigas e seu script vazio, o script de teste de redimensionamento (`scripts/balatro.gd`) e a implementação não referenciada de mão (`hand.gd`). As verificações incluíram caminhos e UIDs.

Removidos da cena de ginástica os controles ocultos de compra/destruição de cartas e a animação antiga de vitória. Seus scripts exclusivos (`drawn_cards.gd`, `destroy_area.gd`) também foram removidos. A vitória ativa continua passando pela apresentação e pelos juízes.

Removidas duas cópias de efeitos da raiz de `audio/`: os arquivos tinham hashes SHA-256 idênticos aos de `audio/ui/` e nenhuma referência ativa. Removidos métodos de vitória, áudio, posicionamento e retorno de cartas que não eram chamados e duplicavam o fluxo atual.

Os shaders e recursos gráficos remanescentes, músicas alternativas e a planilha de tradução foram preservados como materiais de autoria; ausência de referência direta não comprova que sejam descartáveis. As pastas do editor não foram apagadas.

## Acessibilidade

Botão global ou F2 abre um menu com pausa e foco restrito. Tab navega e Enter/Espaço seleciona botões, inclusive cartas. F3 lê os textos visíveis da tela. As preferências são salvas em `user://accessibility.cfg`.

Há três paletas de feedback para daltonismo, com símbolos de acerto/erro, alto contraste, ampliação de texto, legendas, leitura em voz alta, redução de movimento na ginástica e tempo adicional de ensino. O combate também anuncia instruções/resultados e usa a paleta selecionada nos resultados. As opções de áudio existentes continuam controlando os efeitos.

A fonte definida em `tema_principal.tres` é o padrão de todas as telas. A fonte simples permanece como alternativa de acessibilidade. O botão “Repetir sequência” reapresenta os movimentos sem sortear uma nova combinação. Os espaços vazios são numerados e as cartas aceitam seleção por teclado.

## Customização para crianças

A customização usa a fonte do projeto com textos de 24–36 pixels, prévia do corpo inteiro e quatro abas com escolhas grandes. As listas de cabelo, rosto e roupa têm rolagem e acompanham o foco do teclado. A seleção recebe borda e marca de confirmação; os conjuntos de ginástica, kimono e balé são aplicados em um toque.

Há doze cabelos (incluindo coque, trança, longo, dois coques, rabo de cavalo e ondulado), quatro modelos de óculos, laço/flor/tiara, vinte cores de cabelo e dezoito de roupa/enfeites. Todas as peças ficam juntas, sem divisão por gênero. Há também conjuntos de camiseta com shorts e camiseta com calça. Escolher um conjunto preserva o cabelo, o rosto, os acessórios e as cores selecionadas. As peças continuam seguindo os ossos nas animações, e os acessórios são salvos e aplicados nos demais personagens de prévia e nos minigames.

Os enfeites ficam em `character/accessories/`, as roupas em `character/wardrobe/` e os cabelos em `character/hair/`. São desenhos SVG editáveis, sem dependência de imagens externas. Textos pequenos do jogo têm mínimo de 22 pixels; a opção de texto ampliado continua disponível.

## Combate explicado por imagens e áudio

`scenes/combat/combat_guidance.gd` apresenta o poder do adversário, a próxima jogada e as estrelas nas boas escolhas. A jogada é definida antes da escolha do jogador e a resolução usa exatamente essa mesma ação. A cobra continua copiando três jogadas; o morcego continua embaralhando e invertendo os resultados, inclusive no cálculo das dicas.

O chefe final tem três corações e mostra sua sequência de pedra/papel/tesoura antes da escolha. A estrela indica uma carta vencedora; erros e empates continuam possíveis. Os resultados permanecem visíveis por pelo menos dois segundos e pelo tempo da fala, com desenho grande, som próprio e sinal de coração perdido no lado correspondente. Empate usa corações com igualdade, som neutro e não mostra perda de vida. As instruções de escolher uma carta aparecem apenas quando a escolha está liberada.

`audio/combat/pt_BR/` e `audio/combat/en/` contêm vozes sintetizadas previamente com as vozes do sistema, para resultados e explicações de poderes; não precisam de internet nem de uma voz instalada para tocar. Nos demais idiomas, a fala usa uma voz do sistema quando disponível. O botão de alto-falante repete a explicação do poder. A opção “Falas e dicas do combate” permite silenciar as falas; os volumes de efeitos e geral também são respeitados. Os desenhos permanecem disponíveis com áudio ou legendas desligados.

A leitura depende das vozes do idioma instaladas no sistema. O botão de teste informa quando não há voz disponível. Isso não substitui integração com leitores de tela nem validação com jogadores com deficiência. Texto ampliado e redução de movimento ainda precisam dessa avaliação em partidas reais, especialmente no combate.

## Ginástica: interação, dicas e continuação

As cartas aceitam clique/teclado e arrastar. Soltar uma carta na mão a retira da sequência; soltar sobre uma posição ocupada troca as cartas ou devolve a anterior à mão. Um erro mostra bordas, marca de retorno e um juiz com uma dica de posição. Na segunda tentativa incorreta, a dica pode mostrar a imagem de um único movimento. As dicas não bloqueiam a edição e não aparecem depois de uma sequência correta.

Ao selecionar ginástica, `scenes/ginastica/mode_select.tscn` oferece Normal (2 → 6) e Brincar livre. Completar o normal abre `awards.tscn`: pódio, personagem salvo com medalha, som e confetes. Após seis segundos ou pelo botão Continuar, aparecem apenas Infinito e Menu. O infinito começa em sete, avança até os dez movimentos disponíveis e continua com novas sequências de dez. Há dez espaços dinâmicos, dispostos em duas linhas quando necessário, e cartas horizontais com nomes curtos para preservar a leitura.

A opção “Brincar livre” oferece as dez cartas reutilizáveis: tocar em uma executa a animação do personagem salvo, sem pontuação, sequência obrigatória ou juízes. A próxima escolha é liberada ao terminar a animação; a preferência de redução de movimento é respeitada. Voltar do modo livre ou normal abre a escolha inicial; voltar do infinito abre as opções de continuação.


## Fonte e idioma

A família padrão vem de `tema_principal.tres` (`Font/NDCFont.otf`) em menus, combate, ginástica, customização e acessibilidade. A alternativa de fonte simples continua disponível, sem alterar a fonte original. Os textos mantêm seus tamanhos e a ampliação opcional.

A escolha de modos usa cartões grandes com pictogramas. As explicações completas ficam nas dicas de foco/mouse e acompanham a troca de idioma.

O catálogo CSV possui 256 chaves completas em português, inglês, espanhol e francês, sem duplicatas. Os textos da acessibilidade, da abertura e das configurações também usam chaves. O idioma selecionado é salvo em `user://language.cfg` e restaurado ao iniciar o jogo.

## Créditos

O botão Créditos do menu abre `scenes/credits/credits.tscn`, com texto subindo em perspectiva sobre estrelas. Espaço pausa, Esc volta e o botão de leitura sem movimento oferece uma lista rolável. Redução de movimento abre automaticamente essa lista e também desativa confetes e celebração no pódio. Os nomes ficam em `credits_data.gd`: Gabriel Silva na criação e desenvolvimento, crianças participantes na coautoria e Maria Auricélia da Silva na orientação e apoio, acompanhados do título completo do projeto.
