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

A fonte simples é opcional no jogo e está sempre presente no menu de acessibilidade. O botão “Repetir sequência” reapresenta os movimentos sem sortear uma nova combinação. Os espaços vazios são numerados e as cartas aceitam seleção por teclado.

A leitura depende das vozes do idioma instaladas no sistema. O botão de teste informa quando não há voz disponível. Isso não substitui integração com leitores de tela nem validação com jogadores com deficiência. Texto ampliado e redução de movimento ainda precisam dessa avaliação em partidas reais, especialmente no combate.
