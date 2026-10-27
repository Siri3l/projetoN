# Edição das roupas

As peças de `character/wardrobe/` são desenhadas em tamanho nativo e exibidas com escala 1. Não use máscaras, recorte pelo corpo ou redimensionamento em execução para corrigir o encaixe.

| Peça | Página SVG e viewBox | Referência |
| --- | --- | --- |
| `top_XX.svg` | 250 × 280 | `character/body/BodySkin.svg` |
| `sleeve.svg`, `sleeve_long.svg` | 120 × 230 | `character/body/ArmSkin_L.svg` |
| `bottom_XX.svg` | 96 × 260 | `character/body/LegSkin_L.svg` |
| `shoe_XX.svg`, `foot.svg` | 96 × 260 | Mesma página da perna; desenhar na área do tornozelo |
| `waistband.svg` | 250 × 280 | Mesma página do tronco; desenhar na região inferior |
| `skirt.svg` | 360 × 150 | Cintura centralizada no topo; início no meio da barriga, 35 pixels abaixo do centro do tronco; barra aberta além das pernas |

Preserve a página inteira, inclusive as áreas transparentes. Shorts, mangas curtas e sapatos não devem ter a página ajustada ao desenho: compartilham a origem e o centro da parte do corpo. Desenhe o contorno dentro da silhueta correspondente, com branco nas áreas que recebem a cor escolhida no jogo.

Os modelos 09 e 10 usam corpete e saia separados. A saia continua abaixo do tronco e deve ser exportada inteira. Os modelos 04, 06 e 08 usam a manga longa própria, sem esticar a manga curta.

O cabelo mantém sua base alinhada à cabeça e pode ultrapassar seu contorno. A referência composta `character/character_template.svg` mostra o conjunto básico em camadas.
