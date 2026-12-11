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

Até o menu do Esc chegar (RF-42), o Esc só solta o mouse, e um clique na janela prende de novo (J2-Ok).

## Movimento (M1)

| Ação | Como funciona | Decisão |
|---|---|---|
| Andar | Padrão | N1-B |
| Correr | Segurar Shift. Sem fôlego: dá para correr o tempo todo | N1-B |
| Pular | Padrão | N2-B |
| Agachar | Fica mais baixo e mais lento enquanto a tecla estiver apertada | N2-B, K2-A |
| Slide | Agachar enquanto corre: desliza alguns metros, perdendo velocidade, e termina agachado | N2-B |
| Pulo com impulso | Pular durante o slide sai com a velocidade do deslize. Dá para encadear para fugir dos zumbis | N2-B |

### Valores iniciais (proposto, a ajustar jogando; M1-Ok, P1-Ok)

| O quê | Valor | Para comparar |
|---|---|---|
| Andar | 5 m/s | Uma pessoa caminhando rápido |
| Correr | 8 m/s | Uma corrida forte |
| Agachado | 2,5 m/s | — |
| Slide | Começa a **11 m/s** e perde velocidade por **0,8 s** | Só funciona correndo e no chão, com intervalo de 0,5 s entre slides |
| Pulo | Até ~1,1 m de altura | Sobe numa mesa |
| Pulo do slide | Mantém a velocidade do slide no ar | — |
| Arrancar e parar | Chega à velocidade máxima em ~0,1 s e para em ~0,1 s, no chão | Resposta rápida, sem "patinar" |
| Controle no ar | No ar, a força para mudar de direção é 30% da do chão. Sem apertar nada, mantém o embalo | Dá para corrigir a direção no ar, mas não fazer curvas inteiras |
| Gravidade | 20 m/s² | O dobro da real. Pulo mais "seco", comum em FPS |
| Corpo da Bia | Cápsula de 1,8 m de altura e 0,35 m de raio | Uma pessoa |
| Altura da câmera | 1,6 m em pé, 1,0 m agachada | — |
| Campo de visão (FOV) | 75° na vertical | ≈ 106° na horizontal numa tela 16:9 |
| Sensibilidade do mouse | 0,1° por pixel | Arrastar o mouse 900 pixels gira 90° |
| Olhar para cima e para baixo | Até 89° | Não deixa "dar cambalhota" com a câmera |
| Inclinação máxima para subir andando | 45° | Padrão do Godot |

As contas ficam em `game/core/movement.gd`, com testes no GUT (P2-A).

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
- Cada jogador escolhe um **nome** no menu. O jogo lembra o nome da última vez, e ele aparece flutuando sobre a cabeça de cada um (U1-Ok), **inclusive através das paredes**, para achar o grupo (O3-A).
- **Regras do nome** (O1-Ok): de 1 a 16 caracteres, sem espaços nas pontas e sem caracteres invisíveis; vazio vira "Jogador"; nomes repetidos são permitidos. O servidor também confere o nome que chega.
- No M1, todos os jogadores são **cápsulas coloridas** com o nome em cima. Se os quatro são a Bia ou personagens diferentes fica para a rodada de arte do M4.
- **Vagas** (O2-Ok): cada vaga tem um ponto de nascimento e uma cor: **N1 vermelho, N2 azul, N3 verde, N4 amarelo**. O servidor dá a menor vaga livre: quem hospeda fica com a 1, e a vaga de quem sai é reaproveitada.
- Só entra quem tem a **mesma versão** do servidor. Com versão diferente, a conexão é recusada com uma mensagem como "Versão diferente: o servidor está na 0.1.0 e você na 0.2.0" (L4-Ok).
- **Desconexões** (L5-Ok): se um jogador sai, ele some para os outros. Se o servidor fecha, todos voltam ao menu com o aviso "A conexão com o servidor caiu".

## Tela e menus (M1)

- **Menu principal** (H1-A), no visual padrão do Godot até a arte do M4/M5:

  ```
          REFERÊNCIA APOCALÍPTICA

     Seu nome  [ Bia______________ ]

          [   Hospedar e jogar   ]

     IP do anfitrião [ 192.168.0.12 ]
          [        Entrar        ]

          [         Sair         ]

     (linha de mensagens: erros e "Conectando...")
  ```

  O botão **Servidor dedicado** aparece quando o servidor dedicado existir (RF-39).
- **Mensagens do menu** (H2-Ok):

  | Quando | Mensagem |
  |---|---|
  | Durante a conexão | "Conectando a 192.168.0.12..." |
  | Não conectou em 5 s | "Não foi possível conectar a 192.168.0.12. Confira o IP e se a partida está aberta." |
  | A porta já está em uso ao hospedar | "Não foi possível hospedar: a porta 7777 já está em uso." |
  | IP vazio | "Digite o IP do anfitrião." |

  Partida cheia (o 5º jogador) cai na mensagem de "não foi possível conectar".
- O jogo **lembra o nome e o último IP** entre sessões (H3-A), no arquivo `settings.cfg` da pasta de dados do Godot (`%APPDATA%\Godot\app_userdata\Referência Apocalíptica`).
- **IP na tela** (O4-Ok): durante a partida, quem hospeda vê "Seu IP: ... · porta 7777" no canto superior esquerdo. Aparecem só os endereços de rede local; se o PC tiver mais de um (ex.: Wi-Fi e cabo), aparecem todos.
- O jogo abre em **tela cheia sem bordas**; Alt+Enter alterna para janela (U3-A). Rodando pelo editor do Godot, abre em janela, para dar para abrir vários jogos no mesmo PC (J1-B).
- **Esc durante a partida** abre um menu com **Voltar** e **Sair para o menu**. O jogo **não pausa**, porque os outros continuam jogando (U4-Ok).

## Mapa cinza (M1)

Um galpão de **~40 × 40 m**, em blocos sem textura, para testar o movimento e a rede: caixas para pular, um corredor estreito, uma rampa, uma ladeira para testar o slide e 4 pontos de nascimento espalhados (W1-Ok). O mapa de verdade, a Referência Digital, chega no M4, a partir de fotos do escritório.

```
┌──────────────────────────────────────┐
│ N1                               N2  │
│      ▪ ▪ ▪  caixas de 0,5 / 1 / 1,5 m│
│                                      │
│  ══════ corredor ══════   rampa ↗ ▓▓ │  plataforma de 2 m
│  (2 m de largura, 12 m)       (20°)  │
│                                      │
│    ladeira longa ↘ (15 m, ~8°)       │
│ N3                               N4  │
└──────────────────────────────────────┘
```

- Sem teto, com paredes de 6 m. A caixa de 1,5 m não dá para subir pulando, de propósito: testa o limite do pulo (X3-Ok).
- Cada jogador nasce no ponto da sua vaga (N1 a N4), olhando para o centro.
- Montado com **CSG**, as formas simples do Godot com colisão embutida (X1-A), em `game/world/test_map.tscn`.
- Um "sol" sem sombras, luz ambiente suave e 3 tons de cinza: chão, paredes e obstáculos (X2-A).

## A decidir nas próximas rodadas

Dinheiro e preços, armas, barricadas e portas (M3); caixa misteriosa e power-ups (M4); tipos de inimigos e gato guia (M5); puzzle secreto e Fabiano (M6).
