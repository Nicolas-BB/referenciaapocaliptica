# 03 · Mecânicas

Como o jogo funciona nas mãos. Este arquivo cresce a cada rodada de decisões. **Os valores exatos** (velocidades, tempos, danos) são decididos na issue de cada mecânica e ajustados jogando.

## Movimento (M1)

| Ação | Como funciona | Decisão |
|---|---|---|
| Andar | Padrão | N1-B |
| Correr | Segurar Shift. Sem fôlego: dá para correr o tempo todo | N1-B |
| Pular | Padrão | N2-B |
| Agachar | Fica mais baixo e mais lento | N2-B |
| Slide | Agachar enquanto corre: desliza alguns metros, perdendo velocidade, e termina agachado | N2-B |
| Pulo com impulso | Pular durante o slide sai com a velocidade do deslize. Dá para encadear para fugir dos zumbis | N2-B |

## Câmera e arma (M2)

- Primeira pessoa. A arma é uma **imagem 2D na parte de baixo da tela**, com quadros de animação para atirar e recarregar (N3-B).
- **Mira com o botão direito:** a câmera dá um zoom leve, o tiro fica mais preciso e a imagem da arma troca para a versão "mirando". Cada arma tem uma imagem a mais para isso (N3-B).
- **Tiro instantâneo (hitscan):** no clique, o jogo traça uma linha reta invisível a partir da mira, e o primeiro alvo tocado leva o dano. Armas especiais, como um lança-granadas, podem usar projéteis que viajam pelo mapa (N4-A).

## Ondas (M3)

- **Infinitas:** cada onda tem mais zumbis, e eles têm mais vida. Entre uma onda e outra há uma pausa curta (N5-A).
- Quem não encontrar o puzzle secreto joga para ver até que onda chega. O puzzle leva ao Fabiano e à fuga (N5-A, M6).

## Cair e reanimar (M2)

- Com a vida zerada, o jogador **cai**: fica no chão e ainda pode atirar com uma pistola (N6-A).
- Um colega reanima segurando o botão de interação perto dele por alguns segundos (N6-A).
- Se ninguém reanimar a tempo, o jogador vira **espectador** até a próxima onda, quando volta ao jogo (N7).
- O jogo acaba quando **todos** caem. Jogando sozinho, cair é fim de jogo (N6-A).

## Cooperativo (M1)

- Até **4 jogadores** na rede local (E8-B).
- Três jeitos de começar (E7-A):
  - **Hospedar e jogar:** um jogador é o anfitrião e joga ao mesmo tempo.
  - **Entrar:** digita o IP do anfitrião.
  - **Servidor dedicado:** um PC (ex.: o notebook) só hospeda, sem tela, e todos os outros entram.
- Jogar sozinho é "hospedar sem ninguém conectado" (E6-A).

## A decidir nas próximas rodadas

Dinheiro e preços, armas, barricadas e portas (M3); caixa misteriosa e power-ups (M4); tipos de inimigos e gato guia (M5); puzzle secreto e Fabiano (M6).
