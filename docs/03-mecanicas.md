# 03 · Mecânicas

Como o jogo funciona nas mãos. Este arquivo cresce a cada rodada de decisões. **Os valores exatos** (velocidades, tempos, danos) são decididos na rodada de cada fase, começam como "proposto" e são ajustados jogando.

## Controles (M1)

| Ação | Tecla | Decisão |
|---|---|---|
| Andar | W A S D | K1-Ok |
| Olhar | Mouse (preso na janela durante a partida) | K1-Ok |
| Correr | Segurar **Shift** | K1-Ok |
| Pular | **Espaço** | K1-Ok |
| Agachar / slide | Segurar **Ctrl**, com **C** como alternativa | K1-Ok, K2-A |
| Menu (e soltar o mouse) | **Esc** | K1-Ok |
| Tela cheia ↔ janela | **Alt+Enter** | U3-A |

Por enquanto as teclas e a sensibilidade do mouse são fixas. A tela de opções fica para o M5 (K3-A, RF-44).

## Movimento (M1)

| Ação | Como funciona | Decisão |
|---|---|---|
| Andar | Padrão | N1-B |
| Correr | Segurar Shift. Sem fôlego: dá para correr o tempo todo | N1-B |
| Pular | Padrão | N2-B |
| Agachar | Fica mais baixo e mais lento enquanto a tecla estiver apertada | N2-B, K2-A |
| Slide | Agachar enquanto corre: desliza alguns metros, perdendo velocidade, e termina agachado | N2-B |
| Pulo com impulso | Pular durante o slide sai com a velocidade do deslize. Dá para encadear para fugir dos zumbis | N2-B |

### Valores iniciais (proposto, a ajustar jogando; M1-Ok)

| O quê | Valor | Para comparar |
|---|---|---|
| Andar | 5 m/s | Uma pessoa caminhando rápido |
| Correr | 8 m/s | Uma corrida forte |
| Agachado | 2,5 m/s | — |
| Slide | Começa a **11 m/s** e perde velocidade por **0,8 s** | Só funciona correndo e no chão, com intervalo de 0,5 s entre slides |
| Pulo | Até ~1,1 m de altura | Sobe numa mesa |
| Pulo do slide | Mantém a velocidade do slide no ar | — |
| Controle no ar | 30% | Dá para corrigir a direção no ar, mas não fazer curvas inteiras |
| Gravidade | 20 m/s² | O dobro da real. Pulo mais "seco", comum em FPS |
| Altura da câmera | 1,6 m em pé, 1,0 m agachada | — |
| Campo de visão (FOV) | 75° na vertical | ≈ 106° na horizontal numa tela 16:9 |

Quando um valor mudar depois de testar, a tabela é atualizada e a mudança fica registrada no [06-decisoes.md](06-decisoes.md).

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
  - **Entrar:** digita o IP do anfitrião, que aparece na tela de quem hospeda (L3-A).
  - **Servidor dedicado:** um PC (ex.: o notebook) só hospeda e todos os outros entram. A janela vira um painel com o IP, a porta e quem está conectado, sem desenhar o mapa. Também dá para rodar sem janela nenhuma (U2-C).
- Jogar sozinho é "hospedar sem ninguém conectado" (E6-A).
- Cada jogador escolhe um **nome** no menu. O jogo lembra o nome da última vez, e ele aparece flutuando sobre a cabeça de cada um (U1-Ok).
- No M1, todos os jogadores são **cápsulas coloridas** com o nome em cima. Se os quatro são a Bia ou personagens diferentes fica para a rodada de arte do M4.
- Só entra quem tem a **mesma versão** do servidor. Com versão diferente, a conexão é recusada com uma mensagem como "Versão diferente: o servidor está na 0.1.0 e você na 0.2.0" (L4-Ok).
- **Desconexões** (L5-Ok): se um jogador sai, ele some para os outros. Se o servidor fecha, todos voltam ao menu com o aviso "A conexão com o servidor caiu".

## Tela e menus (M1)

- O jogo abre em **tela cheia sem bordas**; Alt+Enter alterna para janela (U3-A).
- **Esc durante a partida** abre um menu com **Voltar** e **Sair para o menu**. O jogo **não pausa**, porque os outros continuam jogando (U4-Ok).

## Mapa cinza (M1)

Um galpão de **~40 × 40 m**, em blocos sem textura, para testar o movimento e a rede: caixas para pular, um corredor estreito, uma rampa, uma ladeira para testar o slide e 4 pontos de nascimento espalhados (W1-Ok). O mapa de verdade, a Referência Digital, chega no M4, a partir de fotos do escritório.

## A decidir nas próximas rodadas

Dinheiro e preços, armas, barricadas e portas (M3); caixa misteriosa e power-ups (M4); tipos de inimigos e gato guia (M5); puzzle secreto e Fabiano (M6).
