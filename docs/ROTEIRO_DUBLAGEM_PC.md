# Roteiro de dublagem · Projeto N

Português do Brasil. Grave uma tomada por arquivo.

## Ginástica e combate

| Arquivo | Fala |
|---|---|
| `cambalhota.wav` | Cambalhota para frente. |
| `estrela.wav` | Estrela. |
| `equilibrio.wav` | Equilíbrio em um pé. |
| `giro.wav` | Giro. |
| `salto_dois_pes.wav` | Salto com os dois pés. |
| `salto_um_pe.wav` | Salto com um pé. |
| `ponte.wav` | Ponte. |
| `parada_tres_apoios.wav` | Parada de três apoios. |
| `rolamento_lateral.wav` | Rolamento lateral. |
| `corrida_salto.wav` | Corrida com salto. |
| `win.wav` | Venceu! |
| `lose.wav` | Perdeu. |
| `draw.wav` | Empatou! |

As dez falas da ginástica ficam em `audio/professora/pt_BR/`. As falas do combate ficam em `audio/combat/pt_BR/`.

### Dublagens de eventos já incluídas

| Arquivo | Fala | Momento |
|---|---|---|
| `inicio_combate.wav` | Hora do combate! | Entrada do primeiro adversário |
| `troca_de_cartas.wav` | Troca de cartas! | Embaralhamento do Gato Morcego |
| `pedra_papel_tesoura.wav` | Agora são três! Pedra, papel e tesoura! | Quando aparecem as três cartas do chefe final |
| `vitoria_campanha.wav` | Parabéns, você venceu! | Entrada na tela de vitória da campanha |

### Continuação da ginástica

Depois do pódio, a pergunta “Quer continuar jogando?” usa o áudio `audio/ui/prompts/pt_BR/gym_continue.wav`. Grave uma tomada para substituir essa fala.

## Anúncios da narração de acessibilidade

Estas mensagens usam a voz do sistema. Para passar a usar dublagem, será preciso associar as gravações aos eventos no jogo.

| Situação | Texto |
|---|---|
| Ginástica | Organize as cartas |
| Ginástica | Tente outro espaço |
| Ginástica | Muito bem! Você conseguiu! |
| Personalização | Ginástica |
| Personalização | Kimono |
| Personalização | Balé |
| Personalização | Esporte |
| Personalização | Dia a dia |
| Personalização | Não foi possível salvar seu personagem |
| Teste de voz | A leitura em voz alta está pronta. |
| Combate | Escolha uma ação! Observe o adversário |
| Vitória sobre um adversário | Venceu! + nome do adversário |

## Anexo · vocabulário da interface

A narração opcional lê os controles em foco. A tecla F3 também lê os textos visíveis da tela. A tabela reúne o catálogo de tradução para consulta, incluindo textos antigos e rótulos que podem aparecer apenas em algumas telas. Para textos variáveis, como nomes digitados, pontuações, números de cores e páginas, a leitura depende da partida. Os marcadores de formatação representam valores que o jogo preenche.

| Chave do projeto | Texto em português |
|---|---|
| `KEY_PORTUGUESE` | Português |
| `KEY_ENGLISH` | Inglês |
| `KEY_ESPANOL` | Espanhol |
| `KEY_FRANCE` | Francês |
| `KEY_HELLO` | Olá! |
| `KEY_PUSH_ME` | Me Empurre! |
| `KEY_PERSONALIZE` | PERSONALIZAR |
| `KEY_RANDOM` | Aleatório |
| `KEY_SAVE` | Salvar |
| `KEY_TEXT` | Isto é um texto |
| `KEY_START` | INICIAR |
| `KEY_SETTINGS` | CONFIGURAÇÕES |
| `KEY_QUIT` | SAIR |
| `KEY_VIDEO` | Vídeo |
| `KEY_AUDIO` | Áudio |
| `KEY_CONTROLS` | Controles |
| `KEY_LANGUAGE` | Idioma |
| `KEY_BACK` | Voltar |
| `KEY_RESOLUTION` | Resolução |
| `KEY_FULLSCREEN` | Tela cheia |
| `KEY_BORDERLESS` | Sem bordas |
| `KEY_VSYNC` | VSync |
| `KEY_MASTER` | Principal |
| `KEY_MUSIC` | Música |
| `KEY_SFX` | Efeitos sonoros |
| `KEY_SKIN` | Pele |
| `KEY_HAIR` | Cabelo |
| `KEY_EYES` | Olhos |
| `KEY_NOSE` | Nariz |
| `KEY_MOUTH` | Boca |
| `KEY_GYMNASTICS` | Ginástica |
| `KEY_COMBAT` | Combate |
| `KEY_BACK_TO_MENU` | Voltar ao menu |
| `KEY_VICTORY_TEXT` | Parabéns! Você venceu! |
| `KEY_CONTINUE` | Você completou todos os desafios! |
| `KEY_CHECK` | Verificar |
| `KEY_CHOOSE` | Escolha seu jogo |
| `MOVEMENT_CAMBALHOTA` | Cambalhota para frente |
| `MOVEMENT_ESTRELA` | Estrela |
| `MOVEMENT_EQUILIBRIO` | Equilíbrio em um pé |
| `MOVEMENT_GIRO` | Giro |
| `MOVEMENT_SALTO_DOIS_PES` | Salto com os dois pés |
| `MOVEMENT_SALTO_UM_PE` | Salto com um pé |
| `MOVEMENT_PONTE` | Ponte |
| `MOVEMENT_PARADA_TRES_APOIOS` | Parada de três apoios |
| `MOVEMENT_ROLAMENTO_LATERAL` | Rolamento lateral |
| `MOVEMENT_CORRIDA_SALTO` | Corrida com salto |
| `GYM_INTRO_COMBINATION` | Vamos fazer essa combinação! |
| `GYM_SUCCESS_TITLE` | Muito bem! Você conseguiu! |
| `GYM_SEQUENCE_CORRECT` | Muito bem! Você conseguiu! |
| `KEY_VICTORY_SCREEN` | Parabéns! |
| `KEY_ENDLESS` | MODO INFINITO |
| `KEY_MODE_COMBAT` | MODO COMBATE |
| `COMBAT_ENEMY_NAME` | ÁGUA-VIVA |
| `COMBAT_ENEMY_ACTION` | Ação do adversário: ? |
| `COMBAT_RESULT` | Escolha uma ação! |
| `COMBAT_SOCO` | Soco |
| `COMBAT_CHUTE` | Chute |
| `COMBAT_DEFESA` | Defesa |
| `COMBAT_ESQUIVA` | Esquiva |
| `COMBAT_AGARRE` | Agarre |
| `COMBAT_PLAYER_HEALTH` | Sua vida: %d/%d |
| `COMBAT_ENEMY_HEALTH` | Vida do adversário: %d/%d |
| `KEY_COMBAT_QUIT` | Sair do combate |
| `COMBAT_WIN` | Você venceu! |
| `COMBAT_LOSE` | Você perdeu! |
| `COMBAT_DRAW` | Empate! |
| `COMBAT_BUTTON_ROCK` | Pedra |
| `COMBAT_BUTTON_PAPER` | Papel |
| `COMBAT_BUTTON_SCISSORS` | Tesoura |
| `COMBAT_ROUND_DRAW` | Empate! Ninguém perdeu vida. |
| `COMBAT_ROUND_LOSE` | Você perdeu a rodada! |
| `COMBAT_ROUND_WIN` | Você venceu a rodada! |
| `COMBAT_ALL_ENEMIES_DEFEATED` | Parabéns! Você derrotou todos os adversários! |
| `COMBAT_ENEMY_DEFEATED` | %s foi derrotado! |
| `COMBAT_PLAYER_DEFEATED` | Você foi derrotado! |
| `COMBAT_OPPONENT_ACTION` | Adversário:  |
| `COMBAT_ENEMY_JELLYFISH` | Água-viva |
| `COMBAT_ENEMY_SNAKE` | Cobra |
| `COMBAT_ENEMY_DINOSAUR` | Dinossauro |
| `COMBAT_ENEMY_BAT` | Gato Morcego |
| `COMBAT_ENEMY_MUFASA` | Mufasa |
| `COMBAT_DEFEAT_RETRY` | Tentar novamente |
| `KEY_JOGADOR` | Jogador |
| `KEY_CHOOSE_YOUR_MOVEMENT` | Escolha seu movimento |
| `GYM_SEQUENCE_INCOMPLETE` | Preencha todos os espaços |
| `GYM_SEQUENCE_RETRY` | Tente de novo! Clique na carta para trocar |
| `CUSTOM_TITLE` | Monte seu atleta |
| `CUSTOM_BODY` | Corpo |
| `CUSTOM_FACE` | Rosto |
| `CUSTOM_OUTFIT` | Roupa |
| `CUSTOM_SKIN_HINT` | Escolha a cor da pele |
| `CUSTOM_COLOR` | Cor |
| `CUSTOM_TOP` | Camisa |
| `CUSTOM_BOTTOM` | Calça |
| `CUSTOM_SHOES` | Tênis |
| `CUSTOM_SURPRISE` | Surpresa! |
| `CUSTOM_DONE` | Pronto! |
| `CUSTOM_SAVE_ERROR` | Não foi possível salvar seu personagem |
| `GYM_PERFORMANCE_TITLE` | Sua apresentação no solo |
| `GYM_JUDGE_BRAVO` | Muito bem! |
| `GYM_JUDGE_GREAT` | Que movimentos! |
| `GYM_JUDGE_STAR` | Você brilhou! |
| `CUSTOM_BAREFOOT` | Descalço |
| `COMBAT_READY_CUE` | Prepare-se! |
| `COMBAT_CLASH_CUE` | Embate! |
| `COMBAT_WATCH_OPPONENT` | Observe o adversário |
| `COMBAT_YOU` | Você |
| `COMBAT_OPPONENT` | Adversário |
| `COMBAT_HINT_JELLY` | A água-viva sempre usa Soco |
| `COMBAT_HINT_SNAKE` | A cobra copia três movimentos e depois usa Agarre |
| `COMBAT_HINT_DINO` | O dinossauro usa Soco ou Chute |
| `COMBAT_HINT_BAT` | O morcego mistura as cartas e inverte os resultados |
| `COMBAT_HINT_MUFASA` | Pedra · papel · tesoura |
| `COMBAT_BAT_SHUFFLE` | Troca de cartas! |
| `COMBAT_BAT_REMEMBER` | Observe os símbolos nas cartas |
| `COMBAT_MUFASA_ROAR` | O GRANDE REI LEÃO |
| `COMBAT_MUFASA_BREAK` | Ele vai mudar o combate! |
| `COMBAT_THREE_CARDS` | Agora são três! |
| `COMBAT_TRY_NEXT` | Na próxima! |
| `COMBAT_PAIR_FEEDBACK` | %s contra %s |
| `COMBAT_DRAW_SAFE` | Ninguém perdeu vida |
| `COMBAT_BAT_INVERTED` | O morcego inverteu os golpes! |
| `COMBAT_DEFEAT_ENCOURAGE` | Observe o adversário e tente outra ação |
| `COMBAT_NEXT_CHALLENGER` | Prepare-se para o próximo adversário |
| `COMBAT_END_VICTORY` | Você venceu o combate! |
| `COMBAT_END_DEFEAT` | Vamos tentar de novo? |
| `COMBAT_END_CELEBRATE` | Você superou os cinco adversários! |
| `COMBAT_PROGRESS_FEEDBACK` | Adversários vencidos: %d / %d |
| `COMBAT_PLAY_AGAIN` | Jogar de novo |
| `CUSTOM_PICK_HAIR` | Escolha seu cabelo |
| `CUSTOM_HAIR_ACCESSORY` | Acessórios de cabeça |
| `CUSTOM_ACCESSORY_COLOR` | Cor do enfeite |
| `CUSTOM_GLASSES` | Óculos |
| `CUSTOM_READY_OUTFITS` | Conjuntos prontos! |
| `CUSTOM_GYM_SUIT` | Ginástica |
| `CUSTOM_KIMONO` | Kimono |
| `CUSTOM_BALLET` | Balé |
| `CUSTOM_TAP_HINT` | Toque para escolher! |
| `CUSTOM_NONE` | Sem enfeite |
| `CUSTOM_PREVIOUS` | Opção anterior |
| `CUSTOM_NEXT` | Próxima opção |
| `CUSTOM_HAIR_01` | Espetado |
| `CUSTOM_HAIR_02` | Franja |
| `CUSTOM_HAIR_03` | Cacheado |
| `CUSTOM_HAIR_04` | Pufes |
| `CUSTOM_HAIR_05` | Coque |
| `CUSTOM_HAIR_06` | Trança |
| `CUSTOM_HAIR_07` | Longo |
| `CUSTOM_HAIR_08` | Dois coques |
| `CUSTOM_HAIR_09` | Rabo de cavalo |
| `CUSTOM_HAIR_10` | Ondulado |
| `CUSTOM_HAIR_ACCESSORY_01` | Laço |
| `CUSTOM_HAIR_ACCESSORY_02` | Flor |
| `CUSTOM_HAIR_ACCESSORY_03` | Tiara |
| `CUSTOM_FACE_ACCESSORY_01` | Redondos |
| `CUSTOM_FACE_ACCESSORY_02` | Gatinho |
| `CUSTOM_FACE_ACCESSORY_03` | Esportivos |
| `CUSTOM_FACE_ACCESSORY_04` | Corações |
| `CUSTOM_SPORTS` | Esporte |
| `CUSTOM_CASUAL` | Dia a dia |
| `CUSTOM_HAIR_11` | Bem curto |
| `CUSTOM_HAIR_12` | Cacheado curto |
| `COMBAT_STAR_HINT` | Escolha uma carta. A estrela ajuda! |
| `COMBAT_NEXT_MOVE` | Próxima jogada |
| `COMBAT_COPY_SAFE` | Cópia = empate seguro |
| `COMBAT_HEAR_POWER` | Ouvir o poder novamente |
| `COMBAT_POWER_JELLY` | Só usa este golpe |
| `COMBAT_POWER_SNAKE` | Às vezes imita você |
| `COMBAT_POWER_DINO` | Varia entre dois golpes |
| `COMBAT_POWER_BAT` | Troca e inverte · um golpe |
| `COMBAT_POWER_BOSS` | Usa dois golpes |
| `COMBAT_SPOKEN_WIN` | Venceu! |
| `COMBAT_SPOKEN_DRAW` | Empatou! |
| `COMBAT_SPOKEN_LOSE` | Perdeu! |
| `COMBAT_TEACH_JELLY` | A água-viva sempre usa soco. A estrela mostra uma boa escolha. |
| `COMBAT_TEACH_SNAKE` | A cobra copia 3 movimentos. Empate não tira coração. Depois usa agarrar. |
| `COMBAT_TEACH_DINO` | O dinossauro usa soco ou chute. Veja a próxima jogada e siga a estrela. |
| `COMBAT_TEACH_BAT` | O morcego troca as cartas e inverte os golpes. Siga o desenho com estrela. |
| `COMBAT_TEACH_BOSS` | O chefe final tem 3 corações. Veja a próxima jogada e siga a estrela. |
| `GYM_HEADER` | GINÁSTICA · OBSERVE E BRINQUE |
| `GYM_ROUND_SIZE` | Sequência com %d cartas |
| `GYM_INFINITE` | Modo infinito |
| `GYM_CLICK_DRAG` | Organize as cartas |
| `GYM_CARD_RETURN` | Tente outro espaço |
| `GYM_HAND` | Sua mão · solte aqui para retirar uma carta |
| `GYM_REPEAT` | Repetir |
| `GYM_HINT_TITLE` | Uma dica |
| `GYM_SUBTLE_HINT` | Olhe de novo o espaço %d. Toque na carta errada para retirar. |
| `GYM_OPTIONS_TITLE` | Como vamos brincar agora? |
| `GYM_OPTIONS_INFO` | O infinito continua com %d cartas até %d movimentos. Depois, novas sequências continuam com esse tamanho! |
| `GYM_CONTINUE_INFINITE` | Continuar no infinito · %d cartas |
| `GYM_SANDBOX_BUTTON` | Brincar livre · escolher os movimentos |
| `GYM_SANDBOX_TITLE` | GINÁSTICA · BRINCAR LIVRE |
| `GYM_SANDBOX_HINT` | Toque em uma carta para ver o movimento! |
| `GYM_BACK_OPTIONS` | Voltar às opções |
| `GYM_CARD_CAMBALHOTA` | Cambalhota |
| `GYM_CARD_ESTRELA` | Estrela |
| `GYM_CARD_EQUILIBRIO` | Equilíbrio |
| `GYM_CARD_GIRO` | Giro |
| `GYM_CARD_SALTO_DOIS_PES` | Salto · 2 pés |
| `GYM_CARD_SALTO_UM_PE` | Salto · 1 pé |
| `GYM_CARD_PONTE` | Ponte |
| `GYM_CARD_PARADA_TRES_APOIOS` | 3 apoios |
| `GYM_CARD_ROLAMENTO_LATERAL` | Rolamento |
| `GYM_CARD_CORRIDA_SALTO` | Corrida + salto |
| `KEY_GAME_TITLE` | JOGO NDC |
| `KEY_PRESENTED_BY` | REALIZAÇÃO |
| `GYM_MODE_PICK` | Vamos brincar? |
| `GYM_MODE_INFINITE` | Infinito |
| `GYM_MODE_FREE` | Brincar livre |
| `GYM_MODE_TAP` | Toque e veja |
| `GYM_MODE_MENU` | Menu |
| `GYM_MODE_INFINITE_HELP` | Jogue sequências de 10 movimentos com 3 vidas. |
| `GYM_CONTINUE_QUESTION` | Quer continuar jogando? |
| `GYM_MEMORY` | Jogo da memória |
| `GYM_MEMORY_TURN` | Virar a carta |
| `GYM_MEMORY_AGAIN` | Jogar de novo |
| `COMBAT_HELP_PICK` | Qual carta o adversário vai jogar? |
| `COMBAT_HELP_WINNERS` | Estas cartas vencem |
| `GYM_MODE_FREE_HELP` | Escolha uma carta para ver o movimento. Repita quantas vezes quiser. |
| `A11Y_OPEN` | Acessibilidade · F2 |
| `A11Y_TITLE` | Acessibilidade |
| `A11Y_PALETTE_DEFAULT` | Cores padrão |
| `A11Y_PALETTE_PROTAN` | Protanopia · azul / amarelo |
| `A11Y_PALETTE_DEUTER` | Deuteranopia · azul / laranja |
| `A11Y_PALETTE_TRITAN` | Tritanopia · roxo / verde |
| `A11Y_CONTRAST` | Alto contraste |
| `A11Y_NARRATION` | Ler em voz alta ao navegar |
| `A11Y_COMBAT_VOICE` | Falas e dicas do combate |
| `A11Y_CAPTIONS` | Legendas dos sons e movimentos |
| `A11Y_REDUCED_MOTION` | Reduzir movimento na ginástica |
| `A11Y_LARGE_TEXT` | Texto ampliado |
| `A11Y_SIMPLE_FONT` | Fonte simples e legível |
| `A11Y_SLOW_TEACHING` | Mais tempo para aprender a sequência |
| `A11Y_NAV_HELP` | Tab: navegar · Enter/Espaço: escolher · F2/Esc: fechar · F3: ler a tela. A leitura usa vozes do sistema. |
| `A11Y_TEST_VOICE` | Ouvir teste de voz |
| `A11Y_TEST_PHRASE` | A leitura em voz alta está pronta. |
| `A11Y_CLOSE` | Salvar e voltar ao jogo |
| `A11Y_NO_VOICE` | Nenhuma voz disponível neste idioma. Instale uma voz nas configurações do sistema. |
| `GYM_MODE_NORMAL` | Normal |
| `GYM_MODE_NORMAL_HELP` | Aprenda sequências de 2 a 10 cartas e comemore no pódio. |
| `GYM_AWARD_TITLE` | Parabéns, atleta! |
| `GYM_AWARD_FINISHED` | Você completou a ginástica! |
| `KEY_CREDITS` | Créditos |
| `CREDITS_TITLE` | CRÉDITOS |
| `CREDITS_CREATION` | Criação e desenvolvimento |
| `CREDITS_COAUTHORSHIP` | Coautoria |
| `CREDITS_CHILDREN` | As crianças participantes |
| `CREDITS_GUIDANCE` | Orientação e apoio |
| `CREDITS_PROJECT` | Projeto |
| `CREDITS_PROJECT_TITLE` | TECNOLOGIAS DIGITAIS NA EDUCAÇÃO INFANTIL: LUDICIDADE E APRENDIZAGEM |
| `CREDITS_THANKS` | Agradecimentos |
| `CREDITS_THANKS_TEXT` | Obrigado pelo apoio à brincadeira, à aprendizagem e à imaginação. |
| `CREDITS_ENGINE` | Motor do jogo |
| `CREDITS_END` | Obrigado por jogar! |
| `CREDITS_PAUSE` | Pausar |
| `CREDITS_RESUME` | Continuar |
| `CREDITS_RESTART` | Recomeçar |
| `CREDITS_STATIC` | Ler sem movimento |
| `CREDITS_CRAWL` | Créditos animados |
| `CREDITS_CONTROLS` | Espaço: pausar · Esc: voltar |
| `GYM_AWARD_CONTINUE` | Continuar |
| `MENU_PLAY` | JOGAR |
| `MENU_CLICK_ME` | CLICA EM MIM |
| `MENU_INVITE` | Escolha seu estilo e venha brincar! |
| `MENU_VOLUME` | Volume |
| `MENU_MOTION` | Menos animação |
| `COMBAT_PICK_STYLE` | Escolha sua luta |
| `COMBAT_STYLE_JIUJITSU` | Jiu-jitsu |
| `COMBAT_STYLE_CAPOEIRA` | Capoeira |
| `COMBAT_CHOOSE_CARD` | Escolha uma carta |
| `COMBAT_ENEMY_LION_KING` | O GRANDE REI LEÃO |
| `COMBAT_ENEMY_MOUSE` | Rato Mordedor |
| `COMBAT_ENEMY_SLIME` | A Gosma Pegadora |
| `COMBAT_ENEMY_CHICKEN` | Galinha Poderosa |
| `COMBAT_CARD_RULES` | Qual carta ganha? |
| `COMBAT_CARD_BEATS` | vence |
| `COMBAT_CLOSE_RULES` | Fechar ajuda |
| `COMBAT_ENEMY_CAPOEIRA` | Lutador de capoeira |
| `GYM_HINT_TAP` | Mostrar o espaço |
| `COMBAT_JIUJITSU_SOCO` | Entrada |
| `COMBAT_JIUJITSU_CHUTE` | Queda |
| `COMBAT_JIUJITSU_DEFESA` | Guarda |
| `COMBAT_JIUJITSU_ESQUIVA` | Saída |
| `COMBAT_JIUJITSU_AGARRE` | Pegada |
| `COMBAT_CAPOEIRA_SOCO` | Ginga |
| `COMBAT_CAPOEIRA_CHUTE` | Meia-lua |
| `COMBAT_CAPOEIRA_DEFESA` | Cocorinha |
| `COMBAT_CAPOEIRA_ESQUIVA` | Esquiva |
| `COMBAT_CAPOEIRA_AGARRE` | Rasteira |
| `COMBAT_BELT_LEVEL` | Nível %d |
| `COMBAT_AWARD_TITLE` | Sua medalha de campeão! |
| `COMBAT_POWER_VARIETY` | Movimentos variados |
| `COMBAT_POWER_ONE_MOVE` | Só usa este golpe |
| `COMBAT_RANK_JIUJITSU_0` | Branca |
| `COMBAT_RANK_JIUJITSU_1` | Azul |
| `COMBAT_RANK_JIUJITSU_2` | Roxa |
| `COMBAT_RANK_JIUJITSU_3` | Marrom |
| `COMBAT_RANK_JIUJITSU_4` | Preta |
| `COMBAT_RANK_CAPOEIRA_0` | Crua |
| `COMBAT_RANK_CAPOEIRA_1` | Crua / amarela |
| `COMBAT_RANK_CAPOEIRA_2` | Amarela |
| `COMBAT_RANK_CAPOEIRA_3` | Amarela / laranja |
| `COMBAT_RANK_CAPOEIRA_4` | Laranja |
| `COMBAT_RANK_CAPOEIRA_5` | Laranja / azul |
| `COMBAT_RANK_CAPOEIRA_6` | Azul |
| `COMBAT_RANK_CAPOEIRA_7` | Azul / verde |
| `COMBAT_RANK_CAPOEIRA_8` | Verde |
| `COMBAT_PICK_FIGHTER` | Escolha seu lutador |
| `COMBAT_CUSTOM_FIGHTER` | Seu personagem |
| `COMBAT_FIGHT` | Lutar! |
| `ARCADE_TITLE` | Recordes |
| `ARCADE_INITIALS` | Sigla |
| `ARCADE_POINTS` | Pontos |
| `ARCADE_TIME` | Tempo |
| `ARCADE_CONTINUE` | Continuar |
| `ARCADE_RESULT` | %d pontos  ·  %s |
| `ARCADE_ENTER_INITIALS` | Toque em três letras |
| `ARCADE_ERASE` | Apagar a última letra |
| `ARCADE_SKIP` | Continuar sem salvar |
| `ARCADE_SAVE` | Salvar pontuação |
| `ARCADE_SAVE_ERROR` | Não foi possível salvar a pontuação |
| `ARCADE_SAVED` | Pontuação salva! |
| `ARCADE_EMPTY` | Nenhuma pontuação ainda |
| `COMBAT_LOCKED_FIGHTER` | Vença este lutador para liberar |
| `COMBAT_LOCKED_BOSS` | Zere a campanha para liberar |
| `COMBAT_CHEAT_ACTIVE` | Todos os lutadores liberados |
| `PLAYGROUND_TITLE` | Parquinho secreto |
| `PLAYGROUND_CONTROLS` | Andar: ← → ou A D   •   Pular: Espaço ou ↑ |
| `PLAYGROUND_FIND_STAR` | Pegue a estrela para crescer e pular mais alto. |
| `PLAYGROUND_REACH_SLIDE` | Agora pule até o escorregador! |
| `PLAYGROUND_SLIDING` | Uhuu! |
