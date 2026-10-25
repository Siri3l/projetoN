# Verificação de interfaces e jogabilidade

Execute na raiz do projeto com Godot 4.7.2:

```powershell
godot --headless --path . --script res://tests/interface_regression.gd
```

O comando encerra com código 0 quando todas as verificações passam.

Cobertura:

- Carregamento de 11 telas em português, inglês, espanhol e francês, nas janelas 1024 × 576, 1280 × 720 e 1920 × 1080: 132 combinações.
- Botões e sliders visíveis dentro da área útil, com escala proporcional e proporção preservada.
- Consistência dos resultados dos cinco golpes e exibição dos cinco corações do chefe.
- Apresentação da ginástica sem os arquivos de voz, retirada imediata de uma carta durante sua animação e retorno à mão.
- Verificação automática ao preencher os slots, bordas verdes/vermelhas e possibilidade de corrigir a resposta.
- Ausência do botão de verificar e bloqueio de confirmações repetidas.
- Sequência correta → interface oculta → apresentação no solo → interface restaurada → juízes → próximo nível.
- Reprodução na ordem das cartas e restauração dos ossos após as dez animações de movimentos.
- Progressão das rodadas restantes até seis cartas e transição para a tela de vitória.
- Quatro páginas de personalização, variação de peças SVG, cores e transferência do personagem salvo para outra instância.
- Fonte NDC em todos os textos, seis modelos de cada peça, mangas alcançando os ombros e cabelos sobrepostos à cabeça.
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

Verifica a decisão do resultado antes da animação, bloqueio de cliques repetidos, embate no centro, dano aplicado uma vez, retorno dos personagens e liberação das cartas. Também cobre as três cópias da cobra, as ações do dinossauro, embaralhamento do morcego sem trocar a identidade das cartas, destruição das duas cartas no Mufasa, vitória final, derrota, revanche e saída durante o embate.

Adicione `-- --capture` com um renderizador gráfico para gerar as prévias dos resultados, inimigos e telas finais.
