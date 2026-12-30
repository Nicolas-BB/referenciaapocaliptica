# 03 · Mecânicas

Como o jogo funciona nas mãos. Este arquivo cresce a cada rodada de decisões. **Os valores exatos** (velocidades, tempos, danos) são decididos na rodada de cada fase, começam como "proposto" e são ajustados jogando.

**Nomes que mudaram** (X256-B, X257): na v0.5.18, os nomes de programação saíram da tela, para o jogo servir a qualquer pessoa. Este arquivo mostra os nomes novos nos títulos, nas tabelas e nos textos da tela; as explicações mais antigas e o código continuam com o primeiro nome.

| Antes | Agora | O que é |
|---|---|---|
| Daily | **Escopeta** | A arma da parede que atira 8 bolinhas |
| Sprint | **Metralhadora** | A arma automática da parede |
| Deadline | **Leitor a Laser** | O leitor de código de barras |
| Deploy | **Megafone** | O megafone que grita |
| Arma 2.0 | Arma **Turbo** | A arma melhorada |
| Refatorar | **Oficina** | A impressora que melhora as armas |
| Formatar | **Limpa Tudo** | Power-up que mata todos os zumbis |
| Hotfix | **Reparo Geral** | Power-up que conserta as barricadas |
| Backup | **Munição Cheia** | Power-up que enche a munição |
| Overclock | **Fúria** | Power-up em que qualquer acerto mata |
| 404 | **Vulto** | O zumbi da névoa |
| Posto Cache | **Posto Estrela** | O posto de gasolina |

Ficam como estavam: Grampeador, PLR em Dobro, Fotografia, Café, Segurança, Estufado, Estagiário e as classes.

## Controles (M1 a M3)

| Ação | Tecla | Decisão |
|---|---|---|
| Andar | W A S D | K1-Ok |
| Olhar | Mouse (preso na janela durante a partida) | K1-Ok |
| Correr | Segurar **Shift** | K1-Ok |
| Pular | **Espaço** | K1-Ok |
| Agachar / slide | Segurar **Ctrl**, com **C** como alternativa | K1-Ok, K2-A |
| Atirar (M2) | **Botão esquerdo** do mouse | K4-Ok |
| Mirar (M2) | Segurar o **botão direito** do mouse | K4-Ok |
| Recarregar (M2) | **R** | K4-Ok |
| Interagir: reanimar (M2) | Segurar **E** | K4-Ok |
| Trocar de arma (M3) | **1** e **2**, ou a **roda do mouse** ~~(para os dois lados, alterna)~~ (desde a PES-40) para os dois lados, na ordem vaga 1 → vaga 2 → faca | G9-A, N30-A, N50-A |
| Faca na mão (M4) | **3**; com ela na mão, o **botão esquerdo** golpeia | K15-A |
| Golpe rápido com a faca (M4) | **V**, com qualquer arma na mão | K14-A |
| Comprar arma, munição ou porta (M3) | Um toque no **E**, perto dela | K5-A, K6-A, K7-A |
| Caixa misteriosa (M4) | Um toque no **E** para sortear; outro para pegar a arma | K9-B |
| Pegar arma do chão (M4) | Um toque no **E**, perto dela | K13-Ok |
| Reconstruir barricada (M3) | Segurar **E** | K5-A |
| Ligar e desligar a lanterna (M5) | Um toque no **F** | N92-A |
| Usar o kit médico (M6) | Um toque no **H** | N266-A |
| Habilidade da classe (M6) | Um toque no **Q** liga; outro desliga. Na barreira e na torreta, o Q mostra a prévia e o clique coloca | K25-A a K28-A |
| Menu (e soltar o mouse) | **Esc** | K1-Ok |
| Tela cheia ↔ janela | **Alt+Enter** | U3-A |
| Mostrar ou esconder os FPS (M5) | **F3** | F27-A |

A tabela mostra as teclas do padrão. Cada jogador pode trocar as dele em Opções → Teclas (K21-A, RF-44), menos o Esc, o Alt+Enter, o F3 e a roda do mouse. A sensibilidade do mouse também muda nas opções (K20-A).

O Esc abre o menu do Esc (veja "Tela e menus"). Desde a PES-13, o clique na janela não prende mais o mouse: quem prende é o botão Voltar (U6-Ok, no lugar do J2-Ok).

## Movimento (M1)

| Ação | Como funciona | Decisão |
|---|---|---|
| Andar | Padrão | N1-B |
| Correr | Segurar Shift indo para a frente (as diagonais da frente valem). Sem fôlego: dá para correr o tempo todo. Para trás e para os lados, a Bia só anda | N1-B, Q1-B |
| Pular | Padrão. Agachada, a Bia levanta e pula | N2-B, Q3-A |
| Agachar | Fica mais baixa e mais lenta enquanto a tecla estiver apertada. Não levanta se tiver algo em cima da cabeça | N2-B, K2-A, Q2-Ok |
| Slide | Apertar Ctrl (ou C) correndo, no chão: desliza em linha reta, perdendo velocidade, e termina agachada. Soltar a tecla ou sair do chão acaba o slide. Na descida, a gravidade empurra (dura mais e pode ganhar velocidade); na subida, para antes | N2-B, Q4-Ok, Q5-B, Q10-A |
| Pulo com impulso | Pular durante o slide levanta a Bia e sai com a velocidade do deslize. No ar, as teclas só mudam a direção, sem frear. Ao cair, solta e aperta Ctrl de novo para encadear outro slide | N2-B, Q6-Ok |
| Balanço da câmera | A câmera balança de leve no ritmo dos passos: mais baixa a cada passo, mais alta entre dois, e um pouco para o lado de cada pé. Parada, no ar, deslizando, caída ou mirando, não balança. A arma vai junto, e a mira não sai do lugar. Cada um vê só o seu, e dá para desligar nas opções (RF-59) | N113-A, N114-A, N135-A, H42-A |
| Inclinação no slide | A câmera inclina para a esquerda durante o slide e volta quando ele acaba, também ao sair dele pulando. Sai junto com o balanço, nas opções | N114-A, N115-A, N137-A |
| O que os outros veem | A Bia agachada fica mais baixa, e o nome desce junto | Q7-Ok |

### Valores iniciais (proposto, a ajustar jogando; M1-Ok, P1-Ok, rodada 11)

| O quê | Valor | Para comparar |
|---|---|---|
| Andar | 6 m/s (era 5; N229-A) | Uma corrida leve |
| Correr | 9 m/s (era 8; N229-A) | Uma corrida muito forte |
| Agachado | 2,5 m/s | — |
| Slide | Começa a **11 m/s** e cai em linha reta até **2,5 m/s** em **0,8 s**, no plano | Precisa estar no chão, segurando Shift e acima de 5 m/s, com intervalo de 0,5 s entre slides |
| Slide em ladeira | Além do freio fixo, soma a gravidade inteira (20 m/s²) na descida e subtrai na subida. Termina a 2,5 m/s, e o máximo é **16 m/s** | Na ladeira de ~8° do mapa cinza, dura ~1,1 s descendo e ~0,6 s subindo; na rampa de 20°, ~2,2 s descendo |
| Pulo | Até ~1,1 m de altura | Sobe numa mesa |
| Pulo do slide | Mantém a velocidade do slide no ar. Ao cair, volta à velocidade normal em ~0,1 s | — |
| Arrancar e parar | Chega à velocidade máxima em ~0,1 s e para em ~0,1 s, no chão | Resposta rápida, sem "patinar" |
| Controle no ar | No ar, a força para mudar de direção é 30% da do chão. Sem apertar nada, mantém o embalo | Dá para corrigir a direção no ar, mas não fazer curvas inteiras |
| Gravidade | 20 m/s² | O dobro da real. Pulo mais "seco", comum em FPS |
| Corpo da Bia | Cápsula de 1,8 m de altura (1,2 m agachada) e 0,35 m de raio | Uma pessoa |
| Altura da câmera | 1,6 m em pé, 1,0 m agachada. Desce e sobe em ~0,1 s | — |
| Balanço da câmera | De ponta a ponta: **2 cm** de altura e **1 cm** de lado andando, 3 cm e 1,5 cm correndo, 1 cm e 0,5 cm agachada (N113-A, N133-A, N134-A). Cresce e some em 0,2 s (N136-A) | Um passo a cada 2 m, junto com o som |
| Inclinação no slide | **6°** para a esquerda em 0,15 s, e o mesmo tempo para voltar (N115-A, N137-A) | — |
| Campo de visão (FOV) | 75° na vertical; cada jogador escolhe de 60° a 90° nas opções (K20-A). Abre **5°** a mais (80°, no padrão) correndo para a frente no chão ou no slide; no ar, fica como estava. A mudança leva ~0,2 s | ≈ 106° na horizontal numa tela 16:9; a abertura dá a sensação de velocidade |
| Sensibilidade do mouse | 0,1° por pixel | Arrastar o mouse 900 pixels gira 90° |
| Olhar para cima e para baixo | Até 89° | Não deixa "dar cambalhota" com a câmera |
| Inclinação máxima para subir andando | 45° | Padrão do Godot |

As contas ficam em `game/core/movement.gd`, com testes no GUT (P2-A).

Quando um valor mudar depois de testar, a tabela é atualizada e a mudança fica registrada no [06-decisoes.md](06-decisoes.md).

## Câmera e arma (M2)

- Primeira pessoa. ~~A arma é uma **imagem 2D na parte de baixo da tela**, com quadros de animação para atirar e recarregar (N3-B).~~ (revisto em 2026-12-11, ver X9-A) A arma é um **modelo 3D preso à câmera**, no canto inferior direito da tela (X9-A, X10-A).
- **Mira com o botão direito:** a câmera dá um zoom leve, o tiro fica mais preciso e a arma desliza para o centro de baixo da tela (N3-B, X10-A).
- **Mirando, a Bia não corre:** o Shift é ignorado e ela anda a 6 m/s. Sem correr, também não começa um slide. O mouse fica mais lento, na mesma proporção do zoom (G8-A).
- **Tiro instantâneo (hitscan):** no clique, o jogo traça uma linha reta invisível a partir da mira, e o primeiro alvo tocado leva o dano. Armas especiais, como um lança-granadas, podem usar projéteis que viajam pelo mapa (N4-A).
- **Quem decide o acerto é o servidor** (L10-A): o PC de quem atirou avisa "atirei daqui, nesta direção", e o servidor traça a linha nos zumbis dele. O efeito do tiro (clarão e marca de acerto) aparece na hora em quem atirou; só o dano espera a resposta.
- **Sem fogo amigo** (N8-A): o tiro atravessa os colegas, sem dano, e acerta o que estiver atrás.
- **Tiro na cabeça** (G4-A): ~~o tiro que pega acima de 1,5 m da cápsula do zumbi (os 30 cm do topo) dá dano em dobro.~~ (revisto na rodada 38, X52-A) o tiro que pega na **cabeça do zumbi** dá dano em dobro. A cabeça é uma esfera invisível de 15 cm de raio que acompanha a animação: curvado, golpeando ou andando, ela fica onde a cabeça aparece (X52-A, X53-A). O corpo vai do chão até 1,45 m (X56-A).
- **Um tiro por clique** (G5-A): segurar o botão não dispara de novo. A Sprint, do M3, é a exceção: atira enquanto o botão estiver apertado (G13-A).
- **Recarga** (G6-A): o R recarrega o pente que não está cheio; clicar com o pente vazio também recarrega. Durante a recarga, não dá para atirar. No M2, a munição de reserva é infinita (comprar munição chega no M3). A da pistola continua infinita no M3 (N28-A); a das armas da parede acaba (veja "Armas na parede").
- **Visual provisório até a arte do M4** (X10-A, no lugar da pistola 2D do X4-Ok): a pistola é um **modelo 3D de caixas cinza** (cano, corpo e cabo); desde a PES-36, é um grampeador vermelho (X93-A). Atirando, ela dá um recuo (inclina para cima e volta) e mostra um clarão amarelo na ponta; recarregando, desce para fora da tela e volta. Na tela, em 2D: uma **cruz pequena** no centro (a mira, também mirando), um **"x"** rápido quando o tiro acerta, feito de duas linhas finas de 2 px cruzando no centro da mira, com 16 px de lado (branco no corpo, vermelho na cabeça, H31-A, H32-A), e o **número de balas** no canto inferior direito, que vira "Recarregando" durante a recarga. Num abate, junto com o som de abate, uma **caveira dourada** de 32 px cobre a cruz por 0,6 s: nasce com o dobro do tamanho e transparente, encolhe até o tamanho normal em 0,1 s enquanto aparece, sempre no centro, e some aos poucos nos últimos 0,2 s. O "x" dos acertos seguintes aparece por baixo dela (H33-A, H35-B, H37-B, H38-B, H40-B, H41-A; no lugar do "x" dourado do H29-A).
- **Os colegas não veem a sua pistola no M2** (X8-A): as cápsulas ficam sem arma até os modelos do M4. O mesmo vale para as armas da parede, no M3 (X13-A). **Desde o M4** (X21-A), os colegas passam a ver a arma na mão de cada personagem, com os modelos da PES-36.

### Valores iniciais da pistola (proposto, a ajustar jogando; rodada 16)

| O quê | Valor | Decisão |
|---|---|---|
| Vida do zumbi na onda 1 | 70 (era 100) | ~~G3-B~~ N228-A |
| Dano por tiro | 25 no corpo (3 tiros), 50 na cabeça (2 tiros) | G3-B, G4-A |
| Intervalo mínimo entre tiros | 0,15 s (até ~6 por segundo) | G5-A |
| Pente | 12 balas; reserva infinita no M2 | G6-A |
| Recarga | 1,5 s | G6-A |
| Precisão | Sem mirar, um cone de 1,5° (até ~26 cm do centro a 10 m); mirando, exato no centro. Andar e pular não mudam | G7-A |
| Zoom ao mirar | Campo de visão de 75° para 60° (1,25×), em 0,15 s. Com outro campo de visão nas opções, a proporção é a mesma (80% dele) | G8-A |
| Mouse ao mirar | ×0,8 | G8-A |
| Alcance | 100 m (mais que o mapa cinza inteiro) | — |

As contas ficam em `game/core/weapon_rules.gd`, com testes no GUT (Z3-Ok).

## Lanterna (M5)

Cada jogador tem uma lanterna (RF-54). Desde a noite (PES-53), o mapa fica muito escuro (X112-C): no salão ainda há um pouco de luz, e nas outras salas quase só a lanterna mostra o caminho. As luzes do mapa estão no [05-arte-e-som.md](05-arte-e-som.md), em "Direção artística".

- **Sem bateria** (N91-A): ela nunca acaba.
- **Tecla F** liga e desliga, e a partida começa com ela ligada (N92-A). Ela também volta ligada quando a partida recomeça e quando o espectador volta.
- **Quem caiu** continua com ela, e pode ligar e desligar; quem vira espectador fica sem (N95-A).
- **Sem aviso na tela** (N96-A). Ligar e desligar faz um clique, que os colegas ouvem até 10 m (N124-A).
- **Todos veem as lanternas de todos** (N93-A), para saber para onde cada um aponta. Só a própria faz sombra, porque as sombras pesam. Por isso, a luz de um colega atravessa as paredes, e o alcance dela é menor.
- **Os zumbis não reagem à luz** (N94-A).

| O quê | Valor | Decisão |
|---|---|---|
| Alcance da própria lanterna | 14 m | N93-A |
| Alcance da lanterna dos colegas | 8 m | N93-A |
| Abertura do facho | 48° (24° para cada lado) | PES-52 |

As regras ficam em `game/core/flashlight_rules.gd`, com testes no GUT.

## Zumbis de teste (M2)

- ~~Até as ondas do M3, o servidor mantém um **número fixo de zumbis vivos**. Quando um morre, outro surge depois de alguns segundos, num ponto de surgimento perto das paredes do mapa (W2-A).~~ (substituído no M3 pelas ondas, ver "Ondas") Os zumbis chegam em ondas, ~~num ponto de surgimento perto das paredes do mapa~~ (revisto na rodada 26, W9-A) do lado de fora, e entram pelas janelas e buracos das paredes (veja "Entradas e barricadas").
- O zumbi persegue e ataca o jogador mais próximo (RF-16). Ele é controlado pelo servidor e visto por todos.
- **Como ele anda** (Z4-A): segue um mapa de caminhos calculado pelo servidor, então contorna as paredes, o corredor e as caixas, e sobe a rampa e a ladeira. Nas curvas, segue o caminho de perto, sem cortar rente às quinas (Z20-A). Não pula nem escala: se você subir na caixa de 1,5 m, ele espera embaixo.
- **Quem ele persegue** (Z10-A): o jogador mais perto em linha reta, no mapa inteiro. A escolha é refeita a cada 0,5 s. Enquanto ainda está lá fora, entrando, não persegue ninguém (Z30-A). Desde a PES-47, quem está em outro andar conta como 30 m mais longe.
- **Em que ele esbarra** (Z11-A): nas paredes e nas Bias. ~~E nos outros zumbis.~~ (revisto em 2026-12-29, N314-Ok) Um zumbi atravessa o outro, então os corredores passam pelos lentos sem enroscar. Para não virarem um só, os que estão a menos de 0,7 m um do outro abrem para os lados, a até 1,5 m/s, sem perder velocidade para a frente. Vários zumbis podem te encurralar num canto.
- **Para onde ele fica virado** (Z12-A, Z14-A): andando, para onde anda. Perto do alvo, para de frente para ele. Ele vira aos poucos, até 360° por segundo: meia volta leva 0,5 s (N110-A). Enquanto o corpo vira, os pés já vão na direção nova, e o ataque não espera (N127-A).
- **Golpe** (Z16-A, Z17-A): o zumbi golpeia só o alvo que persegue, quando ele está ao alcance. O primeiro golpe sai um pouco depois de chegar, e os outros seguem num ritmo fixo enquanto o alvo continua ao alcance. Quem decide o golpe e o dano é o servidor (L10-A). Em cima da caixa de 1,5 m, a Bia fica fora do alcance.
- **Quem está caído fica em paz** (Z18-A): o zumbi só persegue e golpeia quem está em pé.
- **O golpe é visível** (X11-A): ~~ao golpear, a cápsula do zumbi inclina para a frente e volta, para todos.~~ (revisto na PES-34) ao golpear, o zumbi faz a animação de golpe, para todos. Arrancar uma tábua também mostra o golpe (N58-A).
- **Só com jogadores** (A5-A): no servidor dedicado, as ondas começam quando entra o primeiro jogador; quando o último sai, os zumbis somem todos, e a contagem volta à onda 1.
- **Vida** (N228-A): 70 na onda 1, e mais 10 a cada onda. ~~Com a vida zerada, o zumbi some na hora.~~ (revisto na rodada 35, N57-B) Com a vida zerada, o zumbi **cai** e fica no chão; 3 s depois do golpe fatal, some. Caído, não colide, não leva tiro e não conta como vivo para a onda (N57-B, X46-B, X51-A).
- ~~**Visual provisório até a arte do M4** (X4-Ok): uma cápsula verde-escura, do mesmo jeito das Bias. A arte final é um modelo 3D (X9-A, veja o 05).~~ (substituído na PES-34) **Visual** (X16-Ok, X42-A): um zumbi 3D animado, gerado na Meshy, com 1,8 m. Veja "Zumbi em 3D".

### Valores iniciais dos zumbis (proposto, a ajustar jogando; rodada 15)

| O quê | Valor | Decisão |
|---|---|---|
| Zumbis vivos ao mesmo tempo | ~~6~~ (revisto na rodada 22, ver "Ondas") | ~~Z5-B~~ Z24-A |
| Velocidade | ~~4 m/s; depois, 0,4 m/s em todas as ondas~~ (revisto na rodada 125, ver "Ondas") | ~~Z9-B, Z27-A, X49~~ N226-A |
| Pontos de surgimento | ~~4, um no meio de cada parede, a 2 m dela: (0, −18), (0, 18), (−18, 8) e (18, −8). Desde a PES-27, mais 1 em cada sala nova, que só vale com a sala aberta~~ (substituído na rodada 26) Os pátios das 6 entradas, do lado de fora; os das salas só valem com a sala aberta (veja "Entradas e barricadas") | ~~Z6-A~~, Z29-A, W9-A |
| Qual ponto é usado | Só os livres, sem um zumbi a menos de 1 m (Z28-A). Entre eles, sorteado entre os que estão a mais de 10 m de todos os jogadores; se nenhum estiver, o mais longe. Desde a PES-28, vale o mesmo para os pátios. Desde a PES-47, só contam as entradas perto do jogador sorteado (N204-A) | Z7-A, Z28-A, N204-A |
| Ritmo de surgimento | ~~No começo, um por segundo até completar; depois que um morre, outro em 3 s~~ (revisto na rodada 22, ver "Ondas") | ~~Z8-B~~ Z25-A |
| Distância em que para | ~1 m do alvo | Z12-A |
| Dano do golpe | 25 (4 golpes zeram a vida da Bia) | Z16-A |
| Ritmo do golpe | O primeiro 0,5 s depois de chegar ao alcance; depois, um a cada 1 s | Z16-A |
| Alcance do golpe | Até 1,5 m na horizontal e até 1,2 m de diferença de altura | Z17-A |
| Inclinação do golpe | ~~Até 25° para a frente, ida e volta em 0,2 s~~ (substituída pela animação de golpe na PES-34) | ~~X11-A~~ |

As contas ficam em `game/core/zombie_rules.gd` e `game/core/health_rules.gd`, com testes no GUT (Z3-Ok).

### Zumbi em 3D (PES-34)

- **O modelo** (X16-Ok, X28-B, X29-B, X30-A): um zumbi semirrealista de roupa rasgada, sem sangue, gerado na Meshy. Tem 10 mil triângulos e texturas de 1024 px (X18-Ok, X40-A), com 1,8 m de altura (X42-A).
- **Quatro animações** (N57-B): andar, parado, golpear e morrer. Cada PC escolhe a dele a partir do que já chega pela rede (L21-Ok):
  - **andar ou parado:** pela velocidade que o PC vê, numa média de cerca de 0,2 s; acima de 0,1 m/s, anda;
  - **golpear:** quando o número de golpes muda; o golpe mostra só o primeiro 1 s do clipe, em que os braços descem (X45-B);
  - ~~**morrer:** quando o servidor avisa que o zumbi morreu~~ (revisto em 2026-12-23: o corpo cai mole, X239-Ok).
- **Olhos** (X240-Ok): dois brilhos amarelos pequenos, em todos os tipos, que ajudam a vê-los no escuro. Apagam quando o zumbi morre.
- **Sem cortes** (X49, X50-A): o andar repete só o trecho do clipe em que o fim bate com o começo (de 0,23 a 1,80 s), e o clipe passa a andar no lugar: ele levava o corpo 19 cm para frente, que voltavam de uma vez a cada repetição (X59-A); a troca de uma animação para outra mistura as duas por ~~0,1 s~~ 0,25 s (revisto em 2026-12-21, N109-A).
- **Velocidade** (N226-A; era 0,4 m/s, o passo do próprio clipe, X49): o comum começa a 1 m/s na onda 1 e acelera aos poucos, até 4,5 m/s na onda 21 (N371-Ok; era na 11, N245-A). Nas ondas 1 a 9 ele anda, com o andar do Estufado, porque o dele é lento demais; da 10 em diante, ele corre. As pernas aceleram junto com o corpo, para o pé não escorregar.
- **Morte** (N57-B, X46-B, X51-A; revisto em 2026-12-23, X239-Ok): em vez de uma animação pronta, o corpo fica mole e cai de um jeito diferente a cada vez, empurrado pelo tiro que o matou. Fica no chão até completar 3 s; depois, some. É só visual, e cada PC calcula a sua queda.
- **Reação ao tiro** (RF-58, PES-65): a parte atingida (cabeça, tronco, um braço ou uma perna) balança para trás, na direção do tiro, e volta (N112-A). É só visual: não muda o dano, o passo nem o ataque.
  - **Como um tranco** (N129-A): vai em 0,05 s e volta em 0,20 s. Vários tiros somam até 30° (N128-A).
  - **Num tiro com várias bolinhas**, cada parte atingida balança uma vez (N130-A). A régua balança o tronco (N131-A).
  - **Todos veem o mesmo balanço** (N111-A), e a área da cabeça que leva tiro acompanha (N132-A).
  - O tiro que mata também balança, junto com a queda. O Formatar não.

| O quê | Valor | Decisão |
|---|---|---|
| Altura | 1,8 m | X42-A |
| Velocidade | 1 m/s na onda 1, mais 0,175 por onda, até 4,5 m/s na onda 21 | N226-A, ~~N245~~ N371-Ok |
| Corpo que leva tiro | Do chão até 1,45 m | X56-A |
| Cabeça que leva tiro | Esfera de 15 cm de raio, presa à cabeça da animação | X52-A, X53-A |
| Golpe na tela | 1 s, a cada golpe e a cada tábua | X45-B, N58-A |
| Mistura entre animações | 0,25 s | N109-A |
| Giro do corpo | Até 360° por segundo | N110-A |
| Balanço da parte atingida | 15° por tiro, até 30° somados; vai em 0,05 s e volta em 0,20 s | N112-A, N128-A, N129-A |
| Morto na tela | 3 s | X46-B, X51-A |

### Tipos de zumbi (M5, PES-41, RF-28)

Os tipos novos ocupam o lugar de zumbis comuns: o total da onda não muda. A vida de cada um acompanha a do comum da mesma onda, e todos pagam o mesmo dinheiro (G36-A). Os nomes ficam só nos docs e nas notas da release (X187-A). O Estufado (gordo explosivo) tem uma tabela só dele, mais abaixo.

| | Comum | Estagiário (rápido) | Segurança (tanque) | Decisão |
|---|---|---|---|---|
| Corpo | Roupa rasgada | Jovem e magro, de camisa social, gravata frouxa e crachá | Enorme e largo, de uniforme escuro rasgado e colete | X183-A, X184-A, X185-A |
| Animações | As dele, com o andar do Estufado | As do comum | O andar é o do próprio arquivo; o resto é do comum | ~~X192-A~~ X246 |
| Altura | 1,8 m | 1,76 m | 2,10 m | X186-A, X191-A |
| Velocidade | 1 a 4,5 m/s, conforme a onda | 6,5 m/s: alcança quem anda, mas não quem corre (era 4) | 1,5 m/s (era 0,5) | N226-A, N241-A, N242-A |
| Vida | A da onda | Metade | 4 vezes | N139-A, N143-A |
| Golpe | ~~25~~ 10 nas ondas 1 e 2; 15 nas 3 e 4; 20 na 5; 25 da 6 em diante. Vale a onda em que ele nasceu | 15, no mesmo ritmo | 50, no mesmo ritmo: dois derrubam | N262-A, N140-A, N144-A |
| Quando vem | Sempre | Da onda 4 em diante: 20% da onda, mais 5% por onda, até 40%, arredondado para baixo e sorteado no meio dos comuns | Da onda 7 em diante: 1, e mais 1 a cada 3 ondas, só na segunda metade da onda. Em grupo, aumenta como o total (Z23-A), arredondado para baixo | N141-A, N145-A, N147-A |
| Tábuas | Uma a cada 1,5 s | Igual | Uma a cada 0,75 s | N146-A |
| Reação ao tiro | 15° por tiro, até 30° | Igual | 5° por tiro, até 10° | N155-A |
| Corpo que leva tiro | 70 cm de largura, até 1,45 m; cabeça de 15 cm de raio | Igual | 90 cm de largura, até 1,70 m; cabeça de 17 cm de raio; e uma área nos ombros e nos braços | N156-A, N157-A |
| Voz | A dos arquivos | Os mesmos sons, 25% mais agudos | Os mesmos sons, 25% mais graves | X188-A, X193-A |

- **A área dos ombros e dos braços do Segurança** é só para os tiros: vale como corpo, acompanha a animação e não esbarra em nada, então ele passa pelas entradas (N157-A).
- **Correndo, o Estagiário larga o golpe:** se o alvo foge no meio da animação de golpe, ele volta a correr na hora, para não deslizar golpeando o ar.

#### Estufado, o zumbi que explode (E18, X190-A)

Ele não golpeia: quando alcança o alvo, para, rosna e incha por 1 s, e então explode. Se morrer antes, explode na hora.

| Item | Valor | Decisão |
|---|---|---|
| Corpo | Funcionário da copa, muito gordo, de barriga verde que brilha no escuro, sem sangue; 1,80 m | X189-A, X196-A |
| Velocidade | 2,5 m/s, com o andar do próprio arquivo (era 0,8) | N243-A, X197-A |
| Vida | A do comum da mesma onda | N152-A |
| Quando vem | Da onda 5 em diante: 10% da onda, arredondado para baixo e sorteado no meio dos comuns | N153-A |
| Tábuas e reação ao tiro | Iguais às do comum | N154-A |
| Quando explode | 1 s depois de chegar a 1,5 m do alvo (o alcance do golpe), ou na hora, ao morrer | N148-A |
| Dano da explosão | 80 no centro, caindo até 20 a 3 m; nada além disso | N149-A |
| Quem ela atinge | Jogadores e outros zumbis; ninguém ganha dinheiro pelos zumbis que ela mata, e eles não deixam power-up | N150-A |
| O que ela não atravessa | Paredes e portas fechadas. As tábuas não a param, e ela não as quebra | N158-A, N154-A |
| Em cadeia | Um Estufado morto por uma explosão também explode | N159-A |
| Com o Limpa Tudo | Ele só cai, sem explodir | N160-A |
| Corpo que leva tiro | 90 cm de largura, até 1,60 m; cabeça de 15 cm de raio; e uma área fina nos ombros e nos braços, só para os tiros | N161-A |
| Na tela | Uma nuvem verde de gosma e fumaça até os 3 m, que some em cerca de 1 s, sem clarão; o corpo some junto | X194-A |
| Voz | Os mesmos sons, 10% mais graves | X198-A |

Matar um Estufado com um tiro ou com a faca paga como qualquer abate (G36-A).

#### Vulto, o zumbi da névoa (M6, PES-68, X238-A, X257)

Ele só existe na névoa, e é perigoso o bastante para que andar nela a pé seja a última opção (N231-Ok). Vem correndo, dá um golpe, recua até sumir, dá a volta por fora da vista e ataca por outro lado.

| Item | Valor | Decisão |
|---|---|---|
| Corpo | O do zumbi comum, como uma sombra escura, de olhos brancos acesos | X237-A |
| Velocidade | 10 m/s: alcança quem corre | N240-A |
| Vida | Metade da vida do comum da mesma onda | N220-A |
| Golpe | 40: três derrubam | N240-A |
| Quando vem | Um a cada 6 s para cada jogador a pé na névoa, até 3 por jogador, também na pausa entre as ondas | N221-A, N240-A |
| Onde aparece | De 13 a 17 m do jogador, fora da vista, sem sair do chão | N220-A |
| O recuo | Até 12 m; depois, de um quarto a quase meia volta em torno do jogador, a 14 m | N220-A |
| Som | Não geme: só rosna ao golpear | N220-A |
| Quando desiste | Quando o jogador sai da névoa, entra no túnel, sobe no ônibus ou cai | N222-A, W88-A, W89-A |
| O que rende | Nada: não conta na onda, não dá dinheiro e não deixa power-up | N221-A |
| Leitor a Laser | Enche a barra em 0,75 s, como no Estagiário | — |

#### Lobisomem (M6, RF-78)

Raro e forte. O uivo avisa o mapa todo de que ele chegou. De longe, ele salta sobre o jogador; de perto, usa as garras.

| Item | Valor | Decisão |
|---|---|---|
| Corpo | Um lobo em pé, de calça rasgada, com 2,10 m | X286-A, altura (proposto) |
| Velocidade | 7,5 m/s: alcança quem anda, mas não quem corre | N338-A |
| Vida | 6 vezes a do comum da mesma onda: 960 na onda 10 | N337-A |
| Quando vem | Um só, nas ondas 10, 13, 16..., no lugar de um comum, também em grupo. Sai do chão ou entra pelas barricadas, como os outros | N336-A |
| Garras | 30 por golpe, no ritmo dos outros zumbis | N340-A |
| Salto | De 4 a 9 m do alvo, no mesmo andar. Ele se agacha e rosna por 0,7 s, virado para o alvo, e salta para onde o alvo está nesse momento. Fica 0,6 s no ar, e andar para o lado já desvia | N339-A, tempo no ar (proposto) |
| Dano do salto | 40 em todos a até 1,5 m de onde ele cai, sem atravessar paredes | N340-A, alcance (proposto) |
| De novo | Só 6 s depois de cair | N339-A |
| O que ele salta | A barreira do João e o que for baixo. Paredes, portas fechadas e tábuas o impedem: sem caminho livre, ele corre | N341-A |
| Tábuas | Uma a cada 0,75 s | N341-A |
| Reação ao tiro | 5° por tiro, até 10°, como no Segurança | (proposto) |
| Corpo que leva tiro | 84 cm de largura, até 1,70 m; cabeça de 19 cm de raio; e uma área nos ombros e nos braços | (proposto) |
| O que rende | R$ 200, com ou sem tiro na cabeça, e sempre um power-up, que não conta no limite de 2 por onda | N342-A, limite (proposto) |
| Onde cai o power-up | No chão embaixo dele, se morrer no ar, ou do lado de dentro da barricada, se morrer do lado de fora | (proposto) |
| Ônibus | Não sobe com ele em movimento e não salta em quem está dentro | (proposto) |
| Leitor a Laser | Enche a barra em 9 s: pela vida, na mesma conta dos outros | (proposto) |
| Voz | O uivo ao aparecer, ouvido no mapa todo e do lado de onde ele vem; de resto, os sons dos outros, 30% mais graves | X297-A |

Como nos outros zumbis, só paga e deixa power-up quando é um jogador que o mata.

#### Cachorro zumbi (M6, RF-78)

Fraco e muito rápido, sempre em matilha. Um só é fácil; o perigo é ser cercado por todos.

| Item | Valor | Decisão |
|---|---|---|
| Corpo | Grande e magro, de pelo escuro e falhado, costelas marcadas e olhos amarelos, sem sangue | X299-A |
| Velocidade | 8 m/s: alcança quem anda, mas não quem corre | N347-A |
| Vida | Um terço da do comum da mesma onda: 47 na onda 8 | N346-A |
| Quando vem | Nas ondas 8, 11, 14..., nunca nas do lobisomem, no lugar de comuns | N343-A |
| Quantos | 4 com um jogador, e mais 2 por jogador extra: 10 em grupo de 4 | N344-A |
| Em que parte da onda | No segundo quarto dela, um a cada 0,1 s. A matilha espera até caber inteira no limite de zumbis vivos | (proposto) |
| Onde aparece | Todos juntos, perto do mesmo jogador. Na rua, saem do chão lado a lado; no escritório, podem se dividir entre as entradas próximas | N345-A |
| Mordida | 10, uma a cada 0,7 s. Ele se ergue nas patas de trás para morder | N348-A |
| Tábuas | Uma a cada 1,5 s, como o comum | N349-A |
| Corpo que leva tiro | 50 cm de largura, até 80 cm de altura; cabeça de 14 cm de raio; e uma área no tronco, no pescoço e nas pernas | (proposto) |
| O que rende | R$ 30 pela morte, com ou sem tiro na cabeça. Pode deixar um power-up, como os outros | N350-A |
| Ônibus | Não sobe com ele em movimento | (proposto) |
| Leitor a Laser | Enche a barra em 0,5 s, na mesma conta de vida dos outros | (proposto) |
| Voz | Dois latidos com rosnado, sorteados a cada vez; não faz som ao morrer | X300-A, X301-Ok |

Ele também só paga e deixa power-up quando é um jogador que o mata.

## Vida da Bia (M2)

- **Vida de 100** (B3-A). Depois de ~~4 s~~ **8 s** sem levar dano, ela **recupera sozinha** ~~25~~ **10 por segundo**, até 100: 10 s para encher do zero (N263-B). O Café com Leite e a classe do João aumentam esse máximo, e aí demora mais. Para curar na hora, há o kit médico (veja abaixo).
- **Quem decide é o servidor** (L10-A, L13-A): ele aplica os golpes e conta a recuperação; os PCs só mostram o valor.
- **Na tela, só para o dono** (H4-A): ~~uma barra vermelha de 200 × 16 px no canto inferior esquerdo, com o número dentro~~ (desde a PES-57, H25-A, H27-B) no canto inferior esquerdo, o número grande (sem a palavra "VIDA" ao lado desde a H55-A) e, embaixo, uma barra fina branca, que fica vermelha (sem piscar) quando a vida baixa de 30. A munição fica no canto inferior direito (veja a pistola).
- **Aviso de dano** (H5-A): ao levar um golpe, a tela inteira pisca num vermelho transparente que some em 0,3 s.
- ~~**Vida zerada no M2** (N11-A): até a PES-20 trazer o "cair", a Bia continua jogando, com o aviso "Sem vida (cair chega na PES-20)" no centro de baixo da tela; a vida volta sozinha do mesmo jeito.~~ (substituído na rodada 18) Com a vida zerada, a Bia **cai** (veja "Cair e reanimar"). Caída ou espectadora, a vida não volta sozinha.

As contas ficam em `game/core/health_rules.gd`, com testes no GUT (Z3-Ok).

### Kit médico (M6, RF-74)

Uma maleta que cura toda a vida na hora em que o jogador precisar (N264-C). Sai de um **armário de primeiros socorros**, uma peça solta que qualquer mapa pode receber (W50-Ok).

- **Comprar** (N265-A): a até 1,5 m do armário, em pé, um toque no E. Custa R$ 500 (R$ 450 para o Coronel). O armário nunca fica vazio.
- **Levar** (N264-C): 1 por pessoa. Com um kit, o armário mostra "Você já tem um kit médico", sem tecla.
- **Usar** (N266-A): a tecla **H**, em qualquer lugar. Leva 2 s, em que dá para andar, mas não para correr, atirar, mirar, recarregar nem dar golpe de régua. No fim, a vida enche até o máximo da pessoa.
- **Quando não dá:** com a vida cheia, caído ou bebendo café. O kit não é gasto.
- **Cair no meio** cancela, e o kit continua com a pessoa. Quem é eliminado também o mantém. Numa partida nova, todos começam sem kit.
- **Na tela:** uma maleta verde com cruz branca e a tecla, na ponta direita da barra de vida, só para quem tem um kit. No uso, a maleta sobe no lugar da arma.
- **O som** é o de roupa da reanimação, e os colegas perto também ouvem.
- **No mapa** (W95-A): um no salão do escritório, entre a escopeta e o logotipo, e um dentro da loja do posto, do data center e da farmácia do centro comercial.
- **Textos:** **[E]** "Kit médico · R$ 500", vermelho sem dinheiro.

As contas ficam em `game/core/medkit_rules.gd`, com testes no GUT.

## Ondas (M3)

- **Infinitas:** cada onda tem mais zumbis, e eles têm mais vida. Entre uma onda e outra há uma pausa curta (N5-A).
- **Progressão** (W3-Ok): os zumbis não começam fortes. O jogo cresce com a variedade de zumbis e de armas, mais zumbis por onda, mais dano, mais vida etc. (M3 e M5). Os números do M2 são o ponto de partida dessa curva.
- Quem não encontrar o puzzle secreto joga para ver até que onda chega. O puzzle leva ao Fabiano e à fuga (N5-A, M8), e só é liberado depois de religar a internet (E13-A).
- **Como uma onda funciona** (N19-A): cada onda tem um total de zumbis, que surgem aos poucos, com um limite de vivos ao mesmo tempo. A onda acaba quando o último morre. Depois vem uma pausa curta, e a onda seguinte tem mais zumbis, com mais vida. As ondas substituem o número fixo de zumbis do M2 (W2-A).
- **A partida começa com uma pausa** (N20-A): quando entra o primeiro jogador, vêm 10 s de pausa antes da onda 1, para o grupo se espalhar.
- **Os zumbis surgem dois por segundo** (N227-A; era um, Z25-A), enquanto houver vaga abaixo do limite de vivos e ainda faltarem zumbis na onda. Quem entra no meio de uma onda aumenta o limite na hora; o total da onda é contado quando ela começa.
- **Mais jogadores, mais zumbis** (Z23-A, Z24-A): o total da onda e o limite de vivos crescem com o número de jogadores.
- **Quem está caído no fim da onda continua caído** (N21-A), com o relógio correndo: o colega ainda precisa reanimar.
- **O espectador volta no fim da onda** (N7, N22-A): em pé, com vida 100 e pente cheio, na sua vaga (N1 a N4), no começo da pausa.
- **Um zumbi não surge em cima de outro** (Z21-A, Z28-A): um ponto de surgimento com um zumbi a menos de 1 m fica de fora do sorteio. Com todos ocupados, o diretor espera e tenta de novo no quadro seguinte.
- **Na tela** (H8-A, H25-A): "ONDA" e o número grande, em vermelho, no canto superior direito, a partida inteira. Durante a pausa, o canto já mostra a onda que vem, e o som de suspense avisa que ela está chegando (H51-A; antes havia a contagem "Próxima onda em 10"). O painel do servidor dedicado ganha a linha "Onda 3".
- **No fim de jogo** (N16-A, H9-A): a tela mostra a onda alcançada, e o recomeço volta à onda 1. Se todos caírem durante a pausa, conta a última onda enfrentada.

### Valores das ondas (rodada 22, revistos na 125 para o ritmo de FPS frenético e na 173 para pesar menos)

| O quê | Valor | Decisão |
|---|---|---|
| Zumbis por onda, com 1 jogador | 6 na onda 1, mais 3 a cada onda (onda 10: 33) | ~~Z22-A, N227-A~~ N369-Ok |
| Com mais jogadores | O total vezes 1,5 com 2 jogadores, 2 com 3 e 2,5 com 4, arredondado para baixo | Z23-A |
| Zumbis vivos ao mesmo tempo | 8 com 1 jogador, mais 1 por jogador a mais (11 com 4) | ~~Z24-A, N227-A~~ N370-Ok |
| Ritmo de surgimento | Dois por segundo | ~~Z25-A~~ N227-A |
| Vida do zumbi | 70 na onda 1, mais 10 a cada onda (onda 10: 160) | ~~Z26-A~~ N228-A |
| Velocidade do comum | 1 m/s na onda 1, mais 0,175 por onda, até 4,5 m/s na onda 21 | ~~Z27-A, X49~~ N226-A, ~~N245~~ N371-Ok |
| Pausa | 10 s entre as ondas e antes da onda 1 | N20-A |
| Ponto ocupado | Um zumbi a menos de 1 m | Z28-A |

| Quando | Texto |
|---|---|
| A partida inteira (canto superior direito) | "ONDA **3**", com o número grande em vermelho (H25-A) |
| Painel do servidor dedicado | "Onda 3" |
| Fim de jogo (centro da tela) | "Vocês chegaram à onda 7" |

As contas ficam em `game/core/wave_rules.gd`, com testes no GUT (F11-A).

## Dinheiro (M3)

- **Cada jogador tem o seu** (N18-A): ganha ao acertar e ao derrubar zumbis (RF-21). Quem abre uma porta paga por ela.
- **Quem decide é o servidor** (L15-A): ele traça o tiro e paga quem atirou.
- **Acerto e abate** (G10-A, N23-A): cada tiro que acerta um zumbi paga um valor. O tiro que mata paga o abate no lugar do acerto, e o abate vai só para quem deu esse tiro. Um tiro num zumbi que já morreu não paga nada.
- **A caída também ganha** (N24-A): ela atira como em pé (N12-A), e o tiro vale igual. Cair não custa dinheiro (N27-A).
- **Nas ondas altas, cada zumbi rende mais:** ele tem mais vida (N228-A), leva mais tiros, e cada tiro paga o acerto.
- **Começo e recomeço** (G11-A, N25-A, N26-A): todos começam com o dinheiro inicial. No fim de jogo, todos voltam a ele. Quem entra no meio da partida também começa com ele, e quem sai e volta recomeça do inicial.
- **Na tela, só para o dono** (H10-A, H11-A, H12-A, H26-B): "R$ 1.250", com ponto nos milhares, no canto inferior esquerdo, logo acima da vida, em branco e grande. Ao ganhar, "+50" aparece ao lado, em verde, por 1 s; ganhos seguidos nesse tempo se somam ("+80" depois de 3 acertos e o abate). No M3, cada um vê só o seu dinheiro, e o painel do servidor dedicado não muda.

### Valores iniciais do dinheiro (proposto, a ajustar jogando; rodada 23)

| O quê | Valor | Decisão |
|---|---|---|
| Dinheiro inicial | 500 | G11-A |
| Acerto (tiro que não mata) | 10 | G10-A |
| Abate no corpo | 50, no lugar do acerto | G10-A |
| Abate com tiro na cabeça | 80, no lugar do acerto | G10-A |
| Zumbi da onda 1, no corpo (70 de vida: 2 acertos e o abate) | 70 (era 80) | G10-A, N228-A |
| Zumbi da onda 10, no corpo (160 de vida: 6 acertos e o abate) | 110 (era 160) | G10-A, N228-A |

Cada zumbi rende menos, mas vêm mais: a onda 1 inteira, no corpo, paga R$ 700 (eram R$ 480), e a onda 10, R$ 6.050 (eram R$ 5.280), contando só comuns.

As contas ficam em `game/core/money_rules.gd`, com testes no GUT (F11-A).

## Armas na parede (M3)

- **Até 2 armas por jogador** (G9-A): a pistola do começo e mais 1 comprada. Comprar com as duas cheias troca a arma que está na mão. Desde a PES-39, a arma da mão cai no chão, com a munição que tinha (N39, N43-A; veja "Armas no chão").
- **2 armas novas na parede** (G9-A, G12-A, G13-A): a **Escopeta** (era Daily) e a **Metralhadora** (era Sprint), automática. ~~Os nomes brincam com a rotina do time.~~ (revisto na rodada 139, X257) Armas temáticas mais elaboradas, como uma que acumula tarefas no zumbi até ele explodir, ficam para depois, na PES-30 (G15-A). São duas, que só saem na caixa: o Deploy (veja "Deploy, o megafone") e a Deadline, a que explode o zumbi (veja "Deadline, o leitor de código de barras").
- **Trocar de arma** (N30-A): o **1** pega a primeira vaga, o **2** a segunda, e a roda do mouse alterna. A troca leva 0,4 s: uma arma desce e a outra sobe, e nesse tempo não dá para atirar. Trocar cancela a recarga.
- **A munição de reserva das armas da parede acaba** (G9-A); a da pistola, não (N28-A). A munição é comprada na mesma parede da arma e enche o pente e a reserva. Com tudo cheio, o E não faz nada (G14-A).
- **Bolinhas da Daily** (N29-A): cada tiro solta 8 bolinhas. Cada zumbi atingido paga uma vez por tiro (o acerto, ou o abate no lugar dele), na cabeça se alguma bolinha pegou na cabeça.
- **Comprar** (K5-A, K6-A): um toque no E a até 1,5 m da placa, sem precisar olhar para ela. Uma colega caída ao alcance tem prioridade: o E reanima. Caída, não dá para comprar. Quem decide a compra é o servidor (L15-A).
- **Quando as armas voltam ao começo** (N31-A): a caída fica com a arma da mão; o espectador volta no fim da onda com as suas armas e toda a munição cheia; no fim de jogo, e para quem entra no meio da partida, só a pistola.
- **No mapa** (W5-A, X13-A): uma placa escura de 1,2 × 0,6 m com o modelo da arma, a Daily na parede norte e a Sprint ~~na parede leste~~ (revisto na rodada 25, W7-B) na parede do fundo da Sala 1, de frente para a porta P1 (veja "Portas e barricadas").

### Mais armas nas paredes (rodada 175)

Cinco das armas de bala também ficam na parede (G52-Ok), espalhadas pelas regiões (W122-Ok). Continuam saindo na caixa, com as mesmas chances. Só na caixa ficam cinco: Gavião, Britadeira, Rojão, Megafone e Leitor a Laser.

| Arma | Preço | Munição | Onde |
|---|---|---|---|
| Trovão | R$ 1.000 | R$ 400 | Dentro da loja do posto e no fundo da loja de brinquedos |
| Marimbondo | R$ 1.000 | R$ 400 | Recepção do escritório e corredor norte da Central de Dados |
| Coice | R$ 1.500 | R$ 600 | Do lado de fora da loja do posto e no fundo da lanchonete, ao lado da máquina de café |
| Ferrão | R$ 1.750 | R$ 700 | Praça da Torre Eiffel, na parede do lado do pet shop |
| Sertão | R$ 2.000 | R$ 800 | Corredor sul da Central de Dados |

Os preços e os lugares são (proposto).

### Valores iniciais das armas (proposto, a ajustar jogando; rodada 24)

| O quê | Pistola | Escopeta | Metralhadora | Decisão |
|---|---|---|---|---|
| Dano | 25 (cabeça 50) | 8 bolinhas de 15 (cabeça 30) | 30 (cabeça 60) | G3-B, G12-A, G13-A |
| Intervalo entre tiros | 0,15 s, um por clique | 0,8 s, um por clique | 0,1 s, segurando | G5-A, G12-A, G13-A |
| Pente / reserva | 12 / infinita | 6 / 30 | 30 / 120 | G6-A, N28-A, G12-A, G13-A |
| Recarga | 1,5 s | 2,5 s | 2,0 s | G6-A, G12-A, G13-A |
| Precisão sem mirar / mirando | 1,5° / exata | 6° / 4° | 2,5° / exata | G7-A, G12-A, G13-A |
| Preço da arma | — | R$ 750 | R$ 1.250 | G14-A |
| Preço da munição | — | R$ 300 | R$ 500 | G14-A |
| Onde fica | Na mão, desde o começo | Parede norte, em (−10, −20) | ~~Parede leste, em (20, 8)~~ Sala 1, parede do fundo, em (37, −10) | W5-A, W7-B |

A troca de arma leva 0,4 s (N30-A), e a compra vale a até 1,5 m da placa (K6-A).

### Textos da tela (H13-A, H14-A)

| Quando | Texto |
|---|---|
| Perto de uma arma que não tem (centro de baixo) | **[E]** "Comprar Escopeta · R$ 750", em vermelho sem dinheiro |
| Perto de uma arma que já tem | **[E]** "Munição da Escopeta · R$ 300", em vermelho sem dinheiro |
| Perto, com a munição cheia | "Munição cheia", sem tecla |
| Munição (canto inferior direito, H25-A) | "ESCOPETA" em cima e "**6** / 30" embaixo, com o pente grande; a pistola é "GRAMPEADOR" e "**12** / ∞" (H24-A). A reserva fica vermelha quando zera. O nome some 2 s depois de a arma vir para a mão, e a recarga já não tem texto: a arma mostra (H55-A) |

**[E]** é a tecla num quadrado vermelho, com o texto ao lado (H28-A). Todos os avisos com tecla seguem esse desenho.

As contas ficam em `game/core/weapon_rules.gd`, com testes no GUT (F14-A).

### Armas de bala (RF-77, G46-A a G51-A)

Armas de verdade, com nomes inventados, que ~~só~~ saem na caixa misteriosa; desde a rodada 175, cinco delas também ficam na parede (G52-Ok). São 8, em duas partes. As 4 primeiras:

| O quê | Trovão | Marimbondo | Sertão | Coice | Decisão |
|---|---|---|---|---|---|
| O que é | Revólver | Submetralhadora | Fuzil | Escopeta de cano duplo | G45-A |
| Dano (na cabeça, o dobro) | 90 | 18 | 40 | 8 bolinhas de 30 | G47-A; as 8 bolinhas (proposto) |
| Pente / reserva | 6 / 36 | 32 / 160 | 30 / 120 | 2 / 24 | G47-A |
| Tiros por segundo | 2 | 15 | 8 | 2 | G47-A |
| Gatilho | Um por clique | Segurando | Segurando | Um por clique | (proposto) |
| Recarga | 2,4 s | 1,8 s | 2,2 s | 2,2 s | (proposto) |
| Precisão sem mirar / mirando | 2° / exata | 3° / 1° | 3° / exata | 7° / 5° | (proposto) |

As outras 4:

| O quê | Gavião | Britadeira | Ferrão | Rojão | Decisão |
|---|---|---|---|---|---|
| O que é | Rifle de precisão | Metralhadora pesada | Besta | Lança-granadas | G45-A |
| Dano (na cabeça, o dobro, menos no Rojão) | 250 | 35 | 200 | 250 no centro, caindo até 60 a 3,5 m | G50-A |
| Pente / reserva | 5 / 25 | 100 / 200 | 1 / 20 | 4 / 12 | G50-A |
| Tiros por segundo | 0,8 | 10 | Um por recarga | 1 | G50-A |
| Gatilho | Um por clique | Segurando | Um por clique | Um por clique | (proposto) |
| Recarga | 2,8 s | 5 s | 1,5 s | 3 s | G50-A; Gavião e Rojão (proposto) |
| Precisão sem mirar / mirando | 5° / exata | 4° / 1,5° | 2° / exata | 1° / exata | (proposto) |

- **A luneta do Gavião** (G50-A): mirar aproxima 4 vezes (proposto), com a tela preta em volta da lente. A arma some da tela, e o mouse fica mais lento na mesma medida. Recarregar tira a luneta.
- **O peso da Britadeira** (G50-A): com ela na mão, você anda e corre 20% mais devagar. O slide não muda (proposto).
- **A flecha do Ferrão** (G50-A): atravessa até 3 zumbis em linha, com o dano inteiro em cada um, e a besta recarrega sozinha depois do tiro. A flecha fica presa na parede por 6 s (proposto) e não dá para pegá-la de volta.
- **A granada do Rojão** (G50-A): voa num arco, a 30 m/s, e explode no primeiro toque, ou depois de 5 s no ar (proposto). Só machuca zumbis, sem bônus na cabeça. Paredes e portas fechadas protegem, e os objetos soltos são empurrados. Paga R$ 50 por morte; o acerto não paga, como no Leitor a Laser (proposto).
- **A explosão do Rojão** (proposto): uma bola de fogo que vira fumaça, com faíscas. Com "Luz piscando" desligada, ficam só a fumaça e as faíscas.
- **Munição:** o Trovão, o Marimbondo, o Sertão, o Coice e o Ferrão têm munição à venda na parede deles (G52-Ok). A do Gavião, da Britadeira e do Rojão só volta com a mesma arma na caixa, com o power-up de munição ou na Oficina.
- **O tiro** (proposto; menos no Ferrão e no Rojão, que não têm bala): um clarão na ponta do cano, um risco brilhante até onde a bala bate e uma faísca ali, menos em zumbi. Com "Luz piscando" desligada nas Opções, o clarão some em todas as armas (X287-A), porque as automáticas piscam mais de 3 vezes por segundo. O dano é na hora: o risco é só visual.
- **O coice** (proposto): o Trovão, o Coice, o Gavião e o Rojão levantam muito a arma, e as automáticas, pouco. Só o modelo se mexe: a mira não sai do lugar.

### Leitor a Laser, o leitor de código de barras (PES-30, X214-A, X257)

Uma arma que só sai na caixa misteriosa (G38-A): um leitor de código de barras com um laser que **gruda** num zumbi e enche uma barra em cima dele. Com a barra cheia, o zumbi explode em papéis.

- **Grudar** (N166-A): com o botão esquerdo segurado, o laser gruda no zumbi mais perto da mira, até 20 m, e o segue enquanto ele estiver perto dela e sem parede no meio. Com dois na mesma linha, gruda no da frente.
- **A barra** (N165-A, H44-A): enche num tempo fixo para cada tipo de zumbi, em qualquer onda, e vai do amarelo ao vermelho. Todos os jogadores a veem. Ela não tira vida enquanto enche: o zumbi que morre antes, por outro tiro, cai sem explodir (N182-A).
- **Soltar** (N167-A): sem laser, a barra espera 2 s e depois esvazia aos poucos.
- **Em grupo** (N167-A, G41-A): dois lasers no mesmo zumbi enchem a barra 2 vezes mais rápido. Quem encheu a maior parte recebe o dinheiro dele e o dos mortos na explosão.
- **A explosão** (N168-A, X217-A): 200 de dano no centro, caindo até 50 a 3 m, só em zumbis. Paredes e portas fechadas protegem. O Estufado morto assim também solta a explosão verde dele.
- **Munição** (N169-A, N181-A): conta em segundos, e só gasta com o laser grudado num zumbi.
- **Andando** (N179-A): com o laser ligado, dá para andar e pular, mas não correr.
- **Dinheiro** (G37-A): R$ 50 por morte; o acerto não paga.
- **O que se vê** (X216-A, X221-A, L28-A): um laser vermelho, fino e brilhante, e o vidro do leitor aceso enquanto ele está ligado. Os colegas também os veem.
- **O que se ouve** (X218-A, X219-A, L28-A): bipes cada vez mais rápidos conforme a barra enche, que os colegas ouvem até 25 m, e um estouro curto com papéis na explosão.

| O quê | Valor | Decisão |
|---|---|---|
| Tempo para encher | 1,5 s (comum e Estufado), 0,75 s (Estagiário), 6 s (Segurança), 9 s (lobisomem, proposto), 0,5 s (cachorro, proposto) | N165-A |
| Alcance | 20 m | N166-A |
| Distância da mira | 3° para grudar, 10° para continuar grudado, contados da borda do corpo | (proposto) |
| Barra sem laser | Espera 2 s e esvazia em 3 s, se estiver cheia | N167-A (os 3 s: proposto) |
| Explosão | 200 no centro, 50 a 3 m | N168-A |
| Pente / reserva | 10 s / 40 s | N169-A |
| Recarga | 3 s | N180-A |
| Bipes | Um a cada 0,4 s com a barra vazia, até um a cada 0,07 s com ela cheia | X218-A (os tempos: proposto) |

As contas ficam em `game/core/deadline_rules.gd`, com testes.

### Megafone (PES-30, X199-A, X200-A, X257)

Uma arma que só sai na caixa misteriosa (G38-A): um megafone que carrega na primeira palavra e depois **grita** "...Craudeeeee", causando dano num cone à frente enquanto o grito dura (rodada 115). "Craudeeeee" é só o apelido; na tela, ela se chama "Megafone" (era "Deploy").

~~**Ainda não sai no jogo** (D42-A)~~ (revisto em 2026-12-29) Sai na caixa desde a v0.5.28, com a voz gravada pela equipe (X285-A).

- **Carregar** (N162-A): segurar o botão esquerdo por 1 s, e o grito sai sozinho. Soltar antes cancela, sem gastar munição. Um anel em volta da mira enche nesse tempo (H43-A). Para gritar de novo, é preciso soltar e apertar outra vez.
- **O que cancela a carga** (N170-A): trocar de arma, usar a régua ou cair. O R também cancela, e recarrega. Abrir o menu cancela.
- **Gritar** (N173-A, N176-A): o grito dura 2 s, mesmo soltando o botão, e o cone segue a mira. Trocar de arma, usar a régua ou cair corta o grito, e a munição dele se perde (N177-A). O R não faz nada até ele acabar (N178-A), e abrir o menu não o corta.
- **Andando** (N170-A): dá para andar e pular, mas não correr, na carga e no grito.
- **Quem leva dano** (N174-A, N175-A): todos os zumbis no cone, sem bônus na cabeça. Paredes e portas fechadas protegem; colegas não levam dano, e os objetos soltos não se mexem.
- **Dinheiro** (G40-A, G37-A): R$ 10 por zumbi atingido, uma vez por grito, e R$ 50 por morte.
- **O que se vê** (X207-A): ondas laranja saindo do megafone. Os colegas também as veem.
- **O que se ouve** (L27-A, X209-A): só a voz, com efeito de megafone (X208-A). Todos por perto ouvem, até 40 m, e a voz para se a carga for cancelada ou o grito, cortado.
- **A primeira palavra** (X210-A, X211-A): ~~"Caralho..." de fábrica, com uma chave nas Opções para trocar~~ (revisto em 2026-12-29, X289-Ok) "Caraca...", que toca sempre enquanto o megafone carrega. A gravação não tem palavrão, então a chave fica escondida nas Opções.

| O quê | Valor | Decisão |
|---|---|---|
| Carga | 1 s | N162-A |
| Grito | 2 s | N173-A |
| Cone | 8 m de alcance e 40° de abertura | N174-A |
| Dano | 200 por segundo (400 no grito inteiro), em 8 golpes de 50, um a cada 0,25 s | N175-A |
| Pente / reserva | 4 / 20, um por grito | N164-A |
| Recarga | 3 s | N172-A |

As contas ficam em `game/core/deploy_rules.gd`, com testes no GUT.

## Portas e barricadas (M3)

- **O mapa cinza é ampliado** (W4-A): o galpão vira a sala inicial, e salas novas ficam atrás de **portas pagas** (RF-23). Abrir uma porta é um toque no E perto dela (K5-A), e a porta abre para todos.
- As paredes de fora ganham **janelas com barricadas** (RF-24). Os zumbis passam a surgir do lado de fora e quebram a barricada antes de entrar. O jogador reconstrói segurando o E (K5-A).
- ~~As janelas, os tempos e os textos das barricadas ficam para a rodada da PES-28.~~ (decididos na rodada 26, ver "Entradas e barricadas")

### Portas pagas (PES-27)

- **Duas salas em sequência** (W6-A): a **Sala 1**, a leste do galpão, abre pela porta **P1**; a **Sala 2**, ao sul da Sala 1, abre pela porta **P2**, que fica entre as duas. Só se chega à Sala 2 passando pela Sala 1. As salas são vazias, com paredes de 6 m, no mesmo cinza (veja o desenho em "Mapa cinza").
- **A Sprint fica na Sala 1** (W7-B), na parede do fundo, de frente para a P1: quem olha pela porta aberta vê a arma.
- **Abrir** (K7-A, N18-A): um toque no E a até 2 m do meio da porta, sem precisar olhar, só em pé. Uma colega caída ao alcance tem prioridade: o E reanima. Quem abre paga, e a porta abre para todos. Quem decide é o servidor (L15-A).
- **Como a porta é e como abre** (X14-B): uma placa marrom-madeira de 3 × 3 m. Ao abrir, a passagem libera na hora, e a porta sobe por dentro da parede em 0,5 s. No mapa do escritório, a P2 desce pelo chão, porque não há parede acima dela (W42-A). Quem entra no meio da partida já encontra as portas abertas, sem o movimento.
- **Zumbis nas salas** (Z29-A): cada sala tem ~~1 ponto de surgimento, no canto oposto à porta,~~ (revisto na rodada 26, W9-A) 1 entrada na parede de fora, que só vale depois que ela abre. Os zumbis do galpão também passam pelas portas abertas.
- **Nova partida** (N32-A): no fim de jogo, as portas fecham de novo. Num servidor dedicado, elas também fecham quando o último jogador sai, porque a próxima partida começa do zero.

#### Valores iniciais das portas (proposto, a ajustar jogando; rodada 25)

| O quê | Valor | Decisão |
|---|---|---|
| Preço da P1 (galpão → Sala 1) | R$ 750 | G16-A |
| Preço da P2 (Sala 1 → Sala 2) | R$ 1.000 | G16-A |
| Tamanho das salas | 16 × 20 m cada, menos a parede de 1 m entre elas (16 × 19,5 m de espaço livre) | W6-A |
| Tamanho da porta | 3 × 3 m | X14-B |
| Subida da porta | 0,5 s | X14-B |
| Distância para abrir | Até 2 m do meio da porta | K7-A |
| Ponto de surgimento | ~~Sala 1 em (34, −18); Sala 2 em (34, 18)~~ (revisto na rodada 26) A entrada da Sala 1 é a janela norte, em (29, −20); a da Sala 2, o buraco leste, em (37, 10) | Z29-A, W9-A |

| Quando | Texto, no centro de baixo da tela |
|---|---|
| Perto de uma porta fechada | **[E]** "Abrir porta · R$ 750", em vermelho sem dinheiro (H15-A, H28-A) |
| Porta aberta | Nenhum |

As contas ficam em `game/core/door_rules.gd`, com testes no GUT (F15-A).

### Entradas e barricadas (PES-28)

- **Entradas** (W8-A, X15-A): os zumbis entram por aberturas nas paredes de fora. Todas seguem a mesma regra; só o visual muda. A **janela** tem 1,6 m de largura e uma moldura cinza-escura; o **buraco na parede** tem 1,4 m e não tem moldura. No mapa do escritório há também o **vidro quebrado** (W41-A, W47-A), no escritório 2 e nas portas da varanda: a abertura tem 1,6 m, com bordas de vidro em volta, e as tábuas são mais largas, para apoiar no vidro. Todas têm 2,2 m de altura, a partir do chão.
- **Onde ficam** (W9-A): 6 entradas. No galpão, uma janela norte, uma janela sul, um buraco oeste e um buraco sul; na Sala 1, uma janela norte; na Sala 2, um buraco leste. As das salas só valem depois que a porta abre (Z29-A). Os pontos de surgimento de dentro do galpão saíram (veja o desenho em "Mapa cinza").
- **O pátio** (W10-A): do lado de fora de cada entrada, um pátio de 4 × 4 m com chão escuro e sem paredes. O zumbi surge nele, a 3 m da parede.
- **Como o zumbi entra** (Z30-A): anda em linha reta até a frente da abertura e passa por ela. Enquanto está lá fora, não persegue ninguém; do lado de dentro, persegue o jogador mais perto, como sempre.
- **Só os zumbis passam** (W10-A): uma barreira invisível na abertura segura as Bias, em pé ou caídas. Os tiros passam pela abertura, nos dois sentidos.
- **Barricadas** (G17-A, Z30-A, Z31-A, N33-A, X15-A): cada entrada tem uma barricada de 5 tábuas marrons horizontais, que somem uma a uma, de cima para baixo. O zumbi para na frente e arranca 1 tábua a cada 1,5 s; ele só arranca, sem golpear quem está do outro lado. Cada zumbi arranca no seu ritmo, então 2 zumbis na mesma entrada arrancam mais rápido (o segundo, encostado no primeiro, também alcança). O zumbi só passa quando não sobra tábua. O tiro atravessa as tábuas.
- **Reconstruir** (K8-A, G18-A): segurando o E a até 1,5 m da entrada, do lado de dentro e em pé, a Bia recoloca 1 tábua a cada 1 s; soltar o E zera o tempo. Uma colega caída ao alcance tem prioridade: o E reanima. Duas Bias na mesma entrada reconstroem cada uma no seu ritmo. Enquanto um zumbi passa pela abertura, nenhuma tábua entra: ela entra assim que ele sai. Cada tábua dá R$ 10, até R$ 100 por onda para cada jogador; o limite recomeça a cada onda.
- **Nova partida** (N34-A): as barricadas voltam inteiras.
- **Em duas partes** (D8-B): o primeiro PR trouxe as entradas e os zumbis vindo de fora; o segundo, as tábuas, a reconstrução e o dinheiro.

#### Valores iniciais das entradas e barricadas (proposto, a ajustar jogando; rodada 26)

| O quê | Valor | Decisão |
|---|---|---|
| Entradas | 6: 4 no galpão e 1 em cada sala | W9-A |
| Posições | Galpão: janela N (6, −20), janela S (8, 20), buraco O (−20, −8) e buraco S (−14, 20). Sala 1: janela N (29, −20). Sala 2: buraco L (37, 10) | W9-A |
| Janela | 1,6 × 2,2 m, com moldura | W8-A, X15-A |
| Buraco na parede | 1,4 × 2,2 m, sem moldura | W8-A, X15-A |
| Pátio | 4 × 4 m; o zumbi surge a 3 m da parede | W10-A |
| Tábuas | 5 por barricada | G17-A |
| Arrancar | 1 tábua a cada 1,5 s, por zumbi | G17-A, Z31-A |
| Onde o zumbi arranca | Até 1,5 m da frente da abertura, do lado de fora (cabem 2 em fila) | — |
| Reconstruir | 1 tábua a cada 1 s | G17-A |
| Distância para reconstruir | Até 1,5 m da entrada, do lado de dentro | K8-A |
| Dinheiro | R$ 10 por tábua, até R$ 100 por onda para cada jogador | G18-A |

| Quando | Texto, no centro de baixo da tela |
|---|---|
| Perto de uma barricada incompleta, do lado de dentro | **[E]** "Segure para reconstruir · 2/5" (H16-A, H28-A) |
| Barricada inteira | Nenhum (H16-A) |

As contas ficam em `game/core/barricade_rules.gd`, com testes no GUT (F16-A).

## Caixa misteriosa e power-ups (M4)

- **Caixa misteriosa** (RF-26, N35-B): vende uma arma aleatória por um preço, sorteada entre as armas que já existem (a Daily e a Sprint). Desde a PES-30, também a Deadline e, quando tiver a voz (D42-A), o Deploy (RF-29). ~~Preço, animação, lugar e o que acontece com a arma da mão ficam para a rodada da PES-32.~~ (decidido na rodada 29, veja "Caixa misteriosa (PES-32)" abaixo)
- **Power-ups** (RF-27, N36-B): caem dos zumbis e valem para o grupo todo. São 5: explosão que mata todos os zumbis, conserto de todas as barricadas, munição cheia, dinheiro em dobro por alguns segundos e abate com 1 tiro por alguns segundos. Desde a PES-61, são 7, com a Fotografia e o Café. Os nomes são próprios, sem nada do Call of Duty. ~~Chance de cair, tempos, visual e nomes ficam para a rodada da PES-33.~~ (decidido nas rodadas 33 e 34, veja "Power-ups (PES-33)" abaixo)
- **Quem decide é o servidor** (L16-Ok): o sorteio da caixa, a queda dos power-ups e quem pega cada um, como nas compras do M3 (L15-A).

### Caixa misteriosa (PES-32)

- **Preço** (N37-A): R$ 950, entre a Daily (R$ 750) e a Sprint (R$ 1.250). Às vezes sai no lucro, às vezes no prejuízo.
- **Dois toques** (K9-B): a até 1,5 m da caixa, em pé, um toque no E paga e começa o sorteio. No fim, a arma fica flutuando sobre a caixa, e outro toque no E a pega. Uma colega caída ao alcance tem prioridade: o E reanima. A caixa atende uma compra por vez.
- **Tempos** (K10-A): o sorteio dura 3 s; depois, a arma fica 8 s esperando.
- **Quem pega** (K11-B): qualquer jogador, não só quem pagou.
- **Ninguém pegou** (K12-A): depois dos 8 s, a arma some, o dinheiro não volta e a caixa fica livre de novo.
- **O que sai** (N38-B, G38-A, D42-A): ~~a Daily ou a Sprint, com a mesma chance,~~ (revisto na PES-30) ~~a Daily (40%), a Sprint (40%) ou a Deadline (20%)~~ (revisto nas G48-A, G49-A e G51-A) Trovão 13%, Marimbondo 13%, Escopeta 11%, Metralhadora 11%, Sertão 10%, Coice 9%, Ferrão 8%, Gavião 7%, Britadeira 6%, Leitor a Laser 5%, Megafone 4% e Rojão 3%, mesmo que você já tenha a arma. Quem pega uma arma que já tem enche a munição dela. Com a munição cheia, o E não faz nada, como na parede (G14-A).
- **A arma da mão** (N39, N40-A): com uma vaga livre, a arma nova entra nela; com as duas cheias, ela substitui a da mão, como na parede (G9-A). ~~Por enquanto, a arma da mão some; soltá-la no chão vem na PES-39.~~ (desde a PES-39) A arma da mão cai no chão (veja "Armas no chão").
- **Visual** (H17-Ok, X281-A): ~~uma caixa de blocos escuros~~ um baú antigo de madeira e ferro, de 1,2 × 0,8 × 0,6 m, com uma luz dourada na fresta, a 25 cm da parede. A tampa abre no sorteio e fecha quando a arma é pega ou some. Vazio, ele continua aberto e fecha logo antes de afundar (proposto). No sorteio, as armas que podem sair se alternam acima dele, cada vez mais devagar, e param na que saiu um pouco antes do fim. A arma que espera pisca nos últimos 2 s (H19-Ok).
- **Textos** (H18-Ok, H19-Ok, H28-A): **[E]** "Caixa misteriosa · R$ 950" (vermelho sem dinheiro); no sorteio, "Sorteando..." para quem pagou e "Caixa ocupada" para os outros, sem tecla; depois, **[E]** "Pegar Metralhadora" (ou o nome da que saiu), **[E]** "Munição da Escopeta" (ou "do Megafone") para quem já tem a arma, ou "Munição cheia", sem tecla.
- **Às vezes vem vazia** (RF-76, N315-A): os 3 primeiros sorteios em cada lugar sempre dão arma. Depois, cada sorteio tem 20% de chance de não dar nada: o dinheiro volta inteiro para quem pagou, e a caixa muda de lugar.
- **Como ela muda** (proposto): vazia, a caixa fica 3 s parada; no último segundo, afunda no chão, e sobe em 1 s no lugar novo, que nunca é o mesmo. A contagem dos 3 sorteios garantidos recomeça ali. Nesse tempo, quem pagou lê "Vazia! Seu dinheiro voltou", e os outros, "Caixa vazia".
- **No mapa** (~~W12-A, W13-A~~, W112-A): 5 lugares, um sorteado no começo de cada partida: a copa do escritório, a recepção, a loja do posto, a Central de Dados e o centro comercial (antes, o shopping), ao ar livre, ao lado da loja de brinquedos (proposto). Os lugares são marcadores soltos: qualquer mapa pode ter os seus, e com um só (ou nenhum) a caixa nunca vem vazia nem se muda.
- **O facho de luz** (W112-A): uma coluna dourada no céu em cima da caixa, vista do mapa inteiro. Ela começa acima dos telhados, a 12 m da caixa (proposto), então não aparece dentro dos prédios. Na névoa, fica mais fraca.
- **Nova partida:** a caixa volta a ficar livre, num lugar sorteado, junto com as portas e as barricadas.

As contas ficam em `game/core/box_rules.gd`, com testes no GUT (F17-Ok).

### Armas no chão (PES-39)

- **Quando uma arma cai** (N39, N44-A): ao pegar uma arma nova com as duas vagas cheias, na parede, na caixa ou do chão, a arma da mão cai. A pistola também.
- **O arremesso** (W14, W15-A, W16-Ok): a arma sai da altura do peito e cai 1 m à frente, num arco de 0,4 s, para onde a pessoa olha (só no plano). Ela nunca atravessa paredes: com uma parede, uma porta fechada, a caixa ou a barreira de uma entrada no caminho, cai a 0,3 m antes.
- **A munição vai junto** (N43-A): a arma caída guarda o pente e a reserva que tinha. A pistola continua com a reserva infinita.
- **Quem pega** (N41-A, K13-Ok): qualquer jogador, com um toque no E a até 1,5 m, em pé. Uma colega caída ao alcance tem prioridade: o E reanima. Se uma placa de arma, a caixa e uma arma caída estiverem ao alcance, vale a mais perto.
- **Arma que você já tem** (N45-A): não dá para pegar.
- **Com as duas vagas cheias** (N46-A): a arma do chão vai para a mão, e a da mão cai no lugar dela.
- **Tempo no chão** (N42-A): 30 s, piscando nos últimos 3 s; depois, ela some. Numa partida nova, as armas do chão somem.
- **Visual** (H20-Ok): o modelo da arma, deitado no chão, girando devagar.
- **Textos** (H20-Ok, N45-A, H28-A): **[E]** "Pegar Escopeta · 6 / 30" (a pistola é "Grampeador · 12 / ∞", H24-A) e "Você já tem a Escopeta", sem tecla.

As contas ficam em `game/core/drop_rules.gd`, com testes no GUT (F18-Ok).

### Faca e golpe corpo a corpo (PES-40)

- **A faca** (RF-45, K15-A, N49-A): todo jogador tem, numa terceira posição da mão, fora das 2 vagas de arma. Ela nunca cai, nunca é trocada numa compra e não tem munição.
- **Dois jeitos de golpear** (K14-A, K15-A): o **V** dá uma facada rápida com qualquer arma na mão, que volta logo depois; o **3** (ou a roda do mouse) põe a faca na mão, e o clique esquerdo golpeia. Um golpe por clique: segurar não repete (G26-Ok).
- **Onde acerta** (G20-A, G22-A, G23-A): o zumbi mais perto a até 1,5 m (de pé a pé) e num cone de 45° à frente, 22,5° para cada lado da mira. As contas são feitas no plano do chão: olhar para cima ou para baixo não muda nada.
- **Paredes** (G24-A): uma parede do mapa no caminho bloqueia o golpe; uma barricada não, como no tiro. Dá para esfaquear o zumbi que está na janela.
- **Dano e dinheiro** (G19-B, G21-A): 150 de dano, que mata com 1 golpe até a onda 3, sem bônus na cabeça. Paga como o tiro: R$ 10 pelo acerto, R$ 50 pelo abate.
- **Ritmo** (G20-A): um golpe a cada 0,6 s. Durante o golpe não dá para atirar, recarregar nem trocar de arma.
- **Com a recarga e a troca** (G25-A): o V interrompe a recarga; durante a troca de arma, o V não faz nada.
- **Mira** (G26-Ok): com a faca na mão, o botão direito não mira e o R não faz nada; no golpe rápido, a mira sai.
- **Comprar com a faca na mão** (N47-A, N49-A): com as duas vagas cheias, a arma nova (da parede, da caixa ou do chão) troca a última arma que estava na mão antes da faca, que cai no chão.
- **Caída** (N48-A, N51-A): a caída não usa a faca, só atira. Quem cai com a faca na mão volta sozinha para a última arma, e o 3 e a roda não põem a faca na mão.
- **Visual** (X25-Ok, X99-A): ~~uma faca de caixas cinza~~ (revisto na PES-36) uma régua de madeira, embaixo à direita. No golpe rápido, a arma desce, a faca sobe, faz uma estocada e volta, em 0,6 s. ~~Os colegas ainda não veem a faca, como as armas (X8-A).~~ Desde a PES-36, os colegas a veem na mão (X84-A).
- **Textos** (X25-Ok, H21-Ok, H24-A): com a faca na mão, o contador mostra "Régua", sem números. O acerto mostra a mesma marca do tiro, sempre branca.

As contas ficam em `game/core/knife_rules.gd`, com testes no GUT (F19-A).

### Oficina, a máquina de melhorar armas (M5, PES-62, X257)

Uma impressora 3D que melhora a arma da mão (RF-29, E14-A, X229-A). É uma peça solta: qualquer mapa, ou o ônibus, pode ter uma ou mais (W50-Ok).

- **Preço** (G42-A): R$ 2.500 por arma. Cada arma melhora uma vez só (N194-A).
- **Quais armas** (N196-A): todas, menos a régua. Com a régua na mão, vale a última arma usada, como nas compras (N47-A).
- **O que melhora** (N195-A): o dano dobra, e o pente e a reserva ficam 50% maiores. O resto não muda (ritmo, recarga, alcance).

| Arma melhorada | Dano (corpo) | Pente / reserva |
|---|---|---|
| Grampeador Turbo | 50 | 18 / ∞ |
| Escopeta Turbo | 30 por bolinha | 9 / 45 |
| Metralhadora Turbo | 60 | 45 / 180 |
| Trovão Turbo | 180 | 9 / 54 |
| Marimbondo Turbo | 36 | 48 / 240 |
| Sertão Turbo | 80 | 45 / 180 |
| Coice Turbo | 60 por bolinha | 3 / 36 |
| Gavião Turbo | 500 | 8 / 38 |
| Britadeira Turbo | 70 | 150 / 300 |
| Ferrão Turbo | 400 | 2 / 30 |
| Rojão Turbo | 500 no centro, caindo até 120 a 3,5 m | 6 / 18 |
| Megafone Turbo | 100 por golpe, 800 no grito inteiro | 6 / 30 |
| Leitor a Laser Turbo | A barra enche na metade do tempo, e a explosão causa o dobro: 400 no centro, caindo até 100 a 3 m | 15 s / 60 s |

- **Como funciona** (N197-A): a até 1,5 m, em pé, um toque no E paga e a arma entra na máquina. Ela trabalha por 3 s, e outro toque no E pega a arma de volta, com a munição cheia. Nesse tempo, a pessoa usa a outra arma; se só tinha aquela, fica com a régua (e, se cair, não atira).
- **Quem pega:** só quem pagou. Depois de 30 s sem ninguém pegar, a arma cai na frente da máquina e segue a regra das armas no chão: qualquer pessoa pega. A máquina atende uma arma por vez.
- **A arma continua melhorada** (N198-A): no chão e na mão de um colega que a pegar. Quem tem a Metralhadora comum não pega do chão a Turbo, como em qualquer arma repetida (N45-A).
- **Munição:** na parede, custa o mesmo e enche o pente maior. Quem compra a mesma arma enquanto a sua está na máquina fica só com a melhorada ao pegá-la.
- **Com o Café,** os efeitos somam: no Leitor a Laser Turbo, a barra enche 4 vezes mais rápido.
- **Visual** (X230-A): o nome ganha "Turbo" (era "2.0"), e a arma, um brilho azul que não pisca: na mão, na mão dos colegas e no chão. A máquina tem luzes azuis, para ser achada no escuro.
- **Textos:** **[E]** "Melhorar Metralhadora · R$ 2.500" (vermelho sem dinheiro), "Esta arma já foi melhorada" e "Nenhuma arma para melhorar", sem tecla; para quem pagou, "Melhorando..." e depois **[E]** "Pegar Metralhadora Turbo"; para os outros, "Oficina ocupada".
- **No mapa** (~~W49-A~~, W113-A): ~~no escritório 1, encostada no vidro da varanda, depois da P1~~ na Central de Dados, encostada na parede. O mapa cinza também tem uma, na Sala 1.
- **Nova partida:** a máquina volta a ficar livre.

As contas ficam em `game/core/upgrade_rules.gd` e `game/core/weapon_rules.gd`, com testes no GUT.

### Classes de jogador (M6, RF-69)

Cada personagem tem a sua classe, com duas vantagens (N233-A, N234-B, N244-A). Dois jogadores podem escolher o mesmo personagem, e aí os dois têm a mesma classe (N60-A).

| Personagem | Classe | Vantagens |
|---|---|---|
| Bia | Suporte | Reanima em 1,5 s, em vez de 3 s, e quem ela reanima volta com 100 de vida, em vez de 50 (N253-A) |
| Jobis | Dev | Recarrega 30% mais rápido (o grampeador cai de 1,5 s para 1,15 s) e leva 50% a mais na reserva: Escopeta 45, Metralhadora 180, Leitor a Laser 60 s (N254-A) |
| João | Infra | Prega uma tábua a cada 0,5 s, em vez de 1 s, e começa com 150 de vida |
| Coronel | Comercial | Ganha 20% a mais em tudo e paga 10% a menos em tudo: armas, munição, portas, caixa, impressora e café (N255-A) |

- **Com o café** (N256-A), os efeitos somam: o João com 3 Cafés com Leite tem 300 de vida, e o Jobis com 3 Cappuccinos recarrega 75% mais rápido.
- **O dinheiro do Coronel:** 12 por acerto, 60 por abate e 96 por abate na cabeça. Vale também para as tábuas e os prêmios dos power-ups. O começo é igual para todos, R$ 500, e o limite de R$ 100 por onda nas tábuas vira R$ 120 para ele. Os textos já mostram o preço com o desconto.
- **Dois reanimando a mesma pessoa:** vale a classe de quem está mais perto dela.
- **Arma no chão:** a arma do Jobis cai com toda a munição. Quem é de outra classe pega só o que cabe na sua reserva.
- **Arma melhorada:** a reserva maior do Jobis vale por cima da melhoria (Metralhadora Turbo: 270).
- **Na tela** (H58-A): só no menu, embaixo do personagem, com o nome da classe, as duas vantagens e a habilidade, se a classe já tiver a dela.

As contas ficam em `game/core/class_rules.gd`, com testes no GUT.

### Habilidades das classes (M6, RF-80)

Além das duas vantagens, que são a passiva (E26-A), cada classe ganha uma habilidade na tecla **Q** (K25-A). Elas chegaram uma por versão (D69-A), da v0.5.30 à v0.5.33.

**O quadradinho** (H64-A, H70-Ok): ao lado da barra de vida, com o desenho da habilidade e a tecla. Fica verde enquanto dá para usar e durante o uso, e cinza durante a espera, quando vai enchendo. Some para quem está no chão. As 4 classes usam o mesmo.

#### Raio de cura, do Suporte (E25-A, H63-A)

- **Curar um colega:** um toque no Q puxa o aparelho de cura, e o raio gruda no colega mais perto da mira, a até 15° dela (proposto). Depois disso, não é preciso continuar mirando.
- **Curar a si mesma** (N317-A): sem nenhum colega na mira, ela vira o aparelho para si e se cura pela metade. Com a vida cheia, o Q não faz nada; ao encher, a cura para.
- **Parar** (K26-A): outro toque no Q. O raio também solta se o colega cair, ou ficar longe demais ou atrás de uma parede por mais de 0,5 s (proposto).
- **A espera é proporcional** (N318-A): quem usou 3 s espera 12,5 s.
- **Colega caído não é curado** (N319-A): reanimar continua sendo de perto, com o E.
- **Enquanto cura** (N320-A): dá para andar, agachar e pular, mas não para correr, atirar, mirar, recarregar, tomar café nem usar o kit médico. Um golpe de régua ou uma troca de arma interrompe a cura. Uma recarga em andamento é cancelada (proposto).
- **Soma com a cura natural:** quem não leva golpes há 8 s recebe as duas.
- **O que se vê** (X291-A): um feixe verde-claro que se curva do aparelho até o peito do colega, e pontos verdes que sobem em volta de quem é curado. A própria pessoa curada vê só o feixe, mais fraco perto dos olhos, e a vida subindo.
- **Quem o Q vai curar** (H65-A): quatro cantinhos verdes em volta do peito do colega, quando o Q está pronto e ele está ao alcance e perto da mira. Durante a cura, eles fecham e ficam presos nele. Sem cantinhos, o Q cura a própria Bia.
- **A vida dos colegas** (H66-A a H68-A): só a Bia vê, embaixo do nome de cada um, uma barrinha que vai do verde ao amarelo e ao vermelho, a qualquer distância e através das paredes. De longe, o nome e a barrinha param de encolher num tamanho mínimo, para dar para ler (proposto). Com a vida cheia ou no chão, a barrinha some.
- **Quanto curou** (H69-A): um "+45" verde ao lado da barrinha, ou da vida da Bia quando ela se cura, que cresce durante a cura e some 1 s depois. Conta só o que o raio curou, sem a cura natural (proposto).

| O quê | Valor | Decisão |
|---|---|---|
| Alcance | 10 m | E25-A |
| Cura no colega | 20 de vida por segundo, até 120 | E25-A |
| Cura em si | 10 de vida por segundo, até 60 | N317-A |
| Duração | Até 6 s | E25-A |
| Espera | Até 25 s, proporcional ao uso | E25-A, N318-A |

As contas ficam em `game/core/heal_rules.gd`, com testes no GUT.

#### Barreira, da Infra (E25-A)

- **Colocar** (K27-A): o primeiro toque no Q mostra a barreira transparente, 2 m à frente do João e de frente para ele: verde onde cabe, vermelha onde não cabe. O clique coloca, e outro Q cancela. Enquanto escolhe, ele anda e corre, mas não atira, mira nem recarrega (proposto).
- **Onde não cabe** (N325-A): em cima de alguém ou de um zumbi, na abertura de uma barricada, dentro do ônibus, numa porta fechada, num chão com degrau ou do outro lado de uma parede. As pontas podem entrar em paredes e móveis, desde que o 1,2 m do meio esteja livre (proposto): sem isso, ela não fecharia uma passagem mais estreita que ela.
- **O que ela segura** (N321-A): zumbis e jogadores, e ninguém pula por cima. Em pé, os tiros passam por cima; agachado, batem nela. Os tiros e as granadas dos jogadores não a machucam (proposto).
- **O que os zumbis fazem** (N322-A): dão a volta, se houver caminho. Sem caminho, ou se a volta for mais de 40 m maior (proposto), batem nela até quebrar. Quem está atrás dela não leva o golpe.
- **O dano** (N323-A): cada golpe tira dela o mesmo que tiraria de um jogador (o tanque, 50). O zumbi explosivo acende ao chegar nela, e a explosão tira de 20 a 80, pela distância.
- **O ônibus** a quebra ao passar por cima (proposto).
- **Uma por João** (N324-A): a nova apaga a antiga, e a espera começa ao colocar. Ela some quando ele sai da partida e no recomeço, mas continua de pé se ele cair.
- **O que se vê** (X292-A, H71-A): uma barreira de obra, com faixas laranja e brancas e pés de metal, que entorta e racha conforme apanha. Nos últimos 5 s, ela pisca. Não há barrinha de vida.

| O quê | Valor | Decisão |
|---|---|---|
| Tamanho | 2 m de largura e 1,1 m de altura | E25-A, N321-A |
| Resistência | 300 de dano | E25-A |
| Duração | 30 s | E25-A |
| Espera | 40 s, a partir da colocação | E25-A, N324-A |

As contas ficam em `game/core/barrier_rules.gd`, com testes no GUT.

#### Torreta, do Dev (E25-A)

- **Colocar** (K28-A): como a barreira, com a mesma prévia, a mesma distância e as mesmas regras de lugar. Ela só precisa de 0,8 m livres (proposto).
- **Atirar** (N327-A): leva 0,45 s para se armar (proposto, dentro dos 15 s). Depois, gira para o zumbi mais perto que a bala alcança e atira. Paredes, portas fechadas e móveis altos param os tiros; as tábuas das barricadas, não. Por cima da barreira do João, ela atira (proposto). Sem ninguém, balança de um lado para o outro, procurando.
- **O dano** (N326-A): sem bônus na cabeça (proposto). Os power-ups de dano e de dinheiro em dobro valem para ela. Os tiros não machucam os jogadores.
- **Os zumbis a ignoram** (N328-A), e ela não tem corpo: zumbis e jogadores passam por ela (proposto). Assim, ela não vira uma parede que ninguém quebra.
- **O dinheiro** (N329-A): R$ 50 por morte para o Jobis; o acerto não paga.
- **Uma por Jobis** (N330-A): a espera começa ao colocar. Se ele cair, ela continua atirando; some se ele sair da partida, no recomeço ou se o ônibus passar por cima (proposto).
- **O que se vê** (X293-A): um tripé com uma arma pequena e uma luz verde em cima, vermelha nos últimos 3 s. No fim, ela se dobra e some. O clarão dos tiros obedece à opção "Luz piscando".

| O quê | Valor | Decisão |
|---|---|---|
| Dano | 25 por tiro, 4 tiros por segundo | N326-A |
| Alcance | 15 m, para todos os lados | N327-A |
| Duração | 15 s | E25-A |
| Espera | 60 s, a partir da colocação | E25-A, N330-A |

As contas ficam em `game/core/turret_rules.gd`, com testes no GUT.

#### Grito de guerra, do Comercial (E25-A)

- **Gritar** (K29-A): um toque no Q, mesmo correndo, atirando ou recarregando. No chão, ele não grita.
- **Quem recebe** (N331-A, N335-A): ele e todos a até 10 m naquele instante, através de paredes e mesmo caídos. O bônus acompanha a pessoa pelos 8 s, para onde ela for. Quem só assiste à partida não recebe.
- **O que fica mais forte** (N332-A): todo dano da pessoa nos zumbis. O Leitor a Laser enche a barra 25% mais rápido (proposto). A armadilha de fogo e o ônibus não são de ninguém, e não mudam.
- **Dois gritos não somam** (N333-A): o segundo recomeça os 8 s. Com o power-up de dano, que mata com qualquer golpe, o grito não muda nada.
- **O que se vê** (X295-A, H72-A): uma onda dourada que cresce no chão até os 10 m, em 0,7 s (proposto). A arma e a régua de quem recebeu brilham em dourado, no lugar do azul das melhoradas, e todos veem. Quem recebeu também vê um símbolo de duas setas à direita da habilidade, que esvazia nos 8 s.

| O quê | Valor | Decisão |
|---|---|---|
| Bônus | 25% mais dano | E25-A |
| Alcance | 10 m | E25-A |
| Duração | 8 s | E25-A |
| Espera | 45 s, a partir do grito | E25-A, N334-A |

As contas ficam em `game/core/rally_rules.gd`, com testes no GUT.

### Máquina de café, para melhorar o próprio jogador (M6, RF-70)

Uma máquina que melhora quem bebe, e não a arma (N236-A a N239-A). É uma peça solta: qualquer mapa pode ter uma ou mais (W50-Ok). Não confundir com o power-up Café, que acelera as armas do grupo por 30 s.

| Botão (X253-A) | Melhora | Cada nível | No nível 3 |
|---|---|---|---|
| Café com Leite | Vida | +50 | 250 de vida |
| Expresso | Velocidade | +5% andando, correndo e agachado | 6,9 m/s andando e 10,35 m/s correndo |
| Cappuccino | Recarga | 15% mais rápida | 45% mais rápida (a do grampeador cai de 1,5 s para 1,03 s) |

- **Preço** (N237-A): R$ 2.000, R$ 4.000 e R$ 8.000, para os níveis 1, 2 e 3 de cada bebida.
- **Como funciona** (N251-A): a até 1,5 m, em pé, o jogador olha para um dos três botões, que acende, e um toque no E paga e serve. Vale o botão mais perto do meio da tela, até 35° dele.
- **Beber leva 2 s** (N252-A): dá para andar, mas não para correr, atirar, mirar, recarregar nem dar golpe de régua. Uma recarga que já tinha começado continua. O nível vale desde o pagamento, então cair no meio do gole não perde nada.
- **Várias pessoas** usam a mesma máquina ao mesmo tempo: ela nunca fica ocupada.
- **Vida:** a barra tem sempre o mesmo tamanho, e o número mostra a vida de verdade. O nível novo não cura na hora: a vida sobe sozinha até o novo máximo, ~~25~~ 10 por segundo (N263-B).
- **O slide não muda.** Com o power-up Café, os efeitos na recarga se multiplicam.
- **Perder** (N239-A): quem é eliminado (vira espectador) perde um nível de cada. Quem cai e é reanimado não perde nada. Numa partida nova, todos começam do zero.
- **Na tela** (H57-A): uma xícara pequena para cada bebida comprada, à direita do número da vida, com 1 a 3 pontinhos. Coração, raio e seta em volta são a vida, a velocidade e a recarga, com as mesmas cores dos botões.
- **Textos:** **[E]** "Expresso nível 1 · +5% de velocidade · R$ 2.000" (vermelho sem dinheiro) e "Expresso já está no nível 3", sem tecla.
- **No mapa** (W94-A, W113-A): ~~na copa do escritório, no andar de cima, encostada no vidro;~~ dentro da loja do posto e do data center, na parede à esquerda de quem entra pela porta da frente; e na lanchonete do centro comercial.

As contas ficam em `game/core/coffee_rules.gd`, com testes no GUT.

### Power-ups (PES-33, PES-61)

| Nome (X257, X224-A) | Cor (X27-Ok, X225-A) | O que faz |
|---|---|---|
| **Limpa Tudo** | Vermelho | Mata na hora todos os zumbis vivos, inclusive os do pátio. Os que ainda faltam na onda continuam vindo. Cada jogador ganha R$ 400 (G27-A) |
| **Reparo Geral** | Laranja | Todas as barricadas ficam inteiras. Cada jogador ganha R$ 200 (G28-B) |
| **Munição Cheia** | Amarelo | Enche o pente e a reserva de todas as armas de todos os jogadores, inclusive dos caídos (G29-Ok) |
| **PLR em Dobro** | Verde | Por 30 s, o dinheiro dos zumbis (acerto e abate, por tiro ou faca) e o das tábuas vale o dobro (G30-A, G31-A) |
| **Fúria** | Roxo | Por 30 s, qualquer acerto mata: cada bala, cada bolinha da Escopeta e a faca. Paga como abate (G30-A, G32-Ok) |
| **Fotografia** | Branco | Por 10 s, congela todos os zumbis (N183-A). Veja abaixo |
| **Café** | Café com leite | Por 30 s, as armas trabalham em dobro (N188-A, N189-A). Veja abaixo |

- **Quando cai** (N52-A, N53-A, N193-A): cada zumbi morto por tiro ou faca tem 4% de chance de deixar um power-up, no máximo 2 por onda. ~~Os 5~~ (desde a PES-61) Os 7 têm a mesma chance.
- **Mais munição** (N372-Ok): quando não cai nenhum desses, há outro sorteio, de 8%, só da Munição Cheia, no máximo 2 por onda, que não contam no limite dos outros.
- **O que não deixa** (W17-A, N54-Ok): um zumbi morto no pátio, antes de entrar, porque ninguém alcança o pátio; e os zumbis mortos pelo Formatar.
- **Pegar** (K16-A): passando por cima, a até 1 m, sem apertar nada. Só quem está em pé.
- **Tempo no chão** (N55-B): 30 s, piscando nos últimos 3 s; depois, ele some.
- **Pegar de novo** (G30-A): pegar a PLR, o Overclock, a Fotografia ou o Café enquanto ainda valem reinicia o tempo, sem somar.
- **Dinheiro em dobro e o teto das tábuas** (G33-A): o teto continua R$ 100 por onda, contando o valor já dobrado. Com a PLR, ele só é alcançado mais rápido.
- **Prêmios que não dobram** (G34-A): os R$ 400 do Formatar e os R$ 200 do Hotfix.
- **Nova partida** (N56-Ok): os power-ups do chão somem e os efeitos acabam. A conta de "2 por onda" zera a cada onda.
- **Visual provisório** (X27-Ok): um cubo aceso de 0,35 m, flutuando a 1 m do chão e girando, com o nome em cima, na cor do power-up. No Formatar e na Fotografia, a tela pisca branco por 0,3 s para todos.
- **Ícones** (H53-A; no lugar dos textos da H22-A, da H23-Ok e da H46-A): cada power-up tem um ícone na cor dele, no canto de baixo à esquerda, acima do dinheiro. Os que duram mostram os segundos ao lado, até acabar; os que agem na hora (Formatar, Hotfix e Backup) mostram só o ícone, por 2 s. O nome continua em cima do cubo, no chão.

**Fotografia** (PES-61):
- **A cor** (N183-A, H45-A): um clarão branco, 6 s em preto e branco e 4 s com a cor voltando aos poucos, como uma foto sendo revelada. Só o cenário 3D perde a cor; vida, munição e textos continuam coloridos.
- **Os zumbis** (N184-A): viram estátuas: não andam, não giram, não atacam e não arrancam tábuas. Voltam a andar quando a cor volta por completo.
- **Dano** (N185-A): normal, com o dinheiro normal. O congelado balança com o tiro, e o morto cai.
- **Zumbis novos** (N186-A): nenhum chega; depois, a onda continua de onde parou. A contagem entre as ondas não para.
- **Estufado** (N187-A): o pavio também para e depois continua. Morto por um tiro, ele explode na hora, como sempre.

**Café** (PES-61):
- **Tiros e recarga** (N189-A): em dobro: a Daily a cada 0,4 s, a Sprint a cada 0,05 s, e cada recarga na metade do tempo. A régua não muda.
- **Grampeador** (N190-A): segurar o botão atira sozinho, a cada 0,15 s.
- **Deploy** (N191-A): a carga cai para 0,5 s, com a voz acelerada; o grito não muda.
- **Deadline** (N192-A): a barra enche na metade do tempo, com o mesmo gasto de munição por segundo.

As contas ficam em `game/core/power_up_rules.gd`, com testes no GUT (F21-A).

## Cair e reanimar (M2)

- Com a vida zerada, o jogador **cai**: fica no chão e ainda pode atirar com uma pistola (N6-A).
- **O que a caída faz** (N12-A): fica parada no chão. Gira a câmera, atira, mira e recarrega como de pé, mas não anda, não pula e não agacha.
- **Como ela aparece** (X12-A): para os colegas, a cápsula fica deitada (com modelo 3D, o corpo fica deitado de lado, estendendo a mão, desde a PES-35), e o nome fica vermelho, com "(caída)", visível através das paredes. A câmera dela desce para 0,4 m. Ela não esbarra em zumbis nem em colegas, só no mapa (e, desde a PES-28, na barreira das entradas).
- Um colega reanima segurando o botão de interação (**E**) perto dele por alguns segundos (N6-A, K4-Ok). **Como** (N14-A): segurando E a até 2 m, sem precisar mirar. Quem reanima pode girar e atirar; soltar o E ou se afastar zera o progresso. Ela volta de pé, com metade da vida (B4-B), e pode cair de novo quantas vezes acontecer.
- **Tempo no chão** (N13-B): 30 s, com o relógio parado enquanto alguém a reanima.
- Se ninguém reanimar a tempo, o jogador vira **espectador** até a próxima onda, quando volta ao jogo (N7). ~~**No M2, sem ondas,** fica espectador até o fim da partida, com a câmera seguindo um colega vivo; no M3, passa a voltar na próxima onda (N9-A).~~ (revisto em 2026-12-11) **Desde o M3**, volta no fim da onda, em pé, com vida 100 e pente cheio, na sua vaga (N22-A), com as suas armas e toda a munição cheia (N31-A). Quem ainda está caído quando a onda acaba continua caído (N21-A).
- **Espectador** (N15-A): a câmera fica atrás e acima de um colega em pé, e o clique esquerdo troca de colega. Para os outros, a cápsula do espectador some. Desde a PES-37, com uma parede atrás do colega, a câmera chega mais perto e para 20 cm antes dela (W23-A).
- O jogo acaba quando **todos** caem. Jogando sozinho, cair é fim de jogo (N6-A). Vale também quando o último em pé sai da partida e só sobram caídos e espectadores.
- **Depois do fim de jogo** (N10-A, N16-A, N17-A): os zumbis somem na hora, e aparece "FIM DE JOGO" com "Recomeçando em 5", com todos parados como estão. Depois, a partida recomeça no mesmo servidor: todos de pé nas suas vagas, com vida 100 e pente cheio, e as ondas recomeçam da onda 1 (H9-A). Desde a PES-26, todos voltam só com a pistola (N31-A), e desde a PES-27 as portas fecham de novo (N32-A), e desde a PES-28 as barricadas voltam inteiras (N34-A). Ninguém se desconecta.
- Quem entra no meio da partida chega em pé, mesmo com os outros caídos.

### Textos da tela (H6-A)

| Quando | Texto, no centro de baixo da tela |
|---|---|
| Caída | "Você caiu! Espere um colega · 0:30", com a contagem |
| Caída, sendo reanimada | "Bia está te reanimando", com uma barra |
| Em pé, perto de um colega caído | **[E]** "Segure para reanimar Carlos" (H28-A) |
| Segurando E | "Reanimando Carlos", com uma barra |
| Espectador | "Espectador · seguindo Carlos · clique para trocar" |
| Fim de jogo (no centro da tela) | "FIM DE JOGO", "Vocês chegaram à onda 7" (desde o M3, H9-A) e "Recomeçando em 5" |

### Valores iniciais (proposto, a ajustar jogando; rodada 18)

| O quê | Valor | Decisão |
|---|---|---|
| Tempo no chão até virar espectador | 30 s, parado enquanto alguém reanima | N13-B |
| Tempo segurando E | 3 s | N14-A |
| Distância para reanimar | Até 2 m | N14-A |
| Vida ao voltar | 50 | B4-B |
| Altura da câmera caída | 0,4 m | X12-A |
| Câmera do espectador | 3 m atrás e 1,5 m acima do colega, ou 20 cm antes da parede | N15-A, W23-A |
| Tela de fim de jogo | 5 s | N17-A |

As contas ficam em `game/core/down_rules.gd`, com testes no GUT (Z3-Ok, F10-A).

## Cooperativo (M1)

- Até **4 jogadores** na rede local (E8-B).
- Três jeitos de começar (E7-A):
  - **Hospedar e jogar:** um jogador é o anfitrião e joga ao mesmo tempo.
  - **Entrar:** digita o IP do anfitrião, que aparece na tela de quem hospeda (L3-A).
  - **Servidor dedicado:** um PC (ex.: o notebook) só hospeda e todos os outros entram. A janela vira um painel com o IP, a porta e quem está conectado, sem desenhar o mapa. Também dá para rodar sem janela nenhuma (U2-C).
- Jogar sozinho é "hospedar sem ninguém conectado" (E6-A).
- Cada jogador escolhe um **nome** no menu. O jogo lembra o nome da última vez, e ele aparece flutuando sobre a cabeça de cada um (U1-Ok), **inclusive através das paredes**, para achar o grupo (O3-A).
- **Regras do nome** (O1-Ok): de 1 a 16 caracteres, sem espaços nas pontas e sem caracteres invisíveis; vazio vira "Jogador"; nomes repetidos são permitidos. O servidor também confere o nome que chega.
- No M1, todos os jogadores são **cápsulas coloridas** com o nome em cima. ~~Se os quatro são a Bia ou personagens diferentes fica para a rodada de arte do M4.~~ (decidido na rodada 28) **No M4**, são 4 personagens diferentes: a Bia e mais 3 colegas do time, que concordaram em aparecer (X19-B, X22-A, X24). Cada jogador escolhe o seu no menu, antes de entrar (X23-B). ~~A regra para dois jogadores com o mesmo personagem fica para a PES-35.~~ (decidido na PES-35)
- **Personagens** (U9-A, N60-A, L22-A, L23-A): **Bia, Jobis, João e Coronel**, nessa ordem na lista do menu. Dois jogadores podem escolher o mesmo; o nome sobre a cabeça diferencia. O personagem não muda no meio da partida, e o servidor confere o que chega: um personagem fora da lista vira a Bia.
- **Corpos em 3D** (PES-35, N64-A): quem escolhe um personagem que já tem modelo aparece para os colegas com o corpo dele, animado: parado, andando (para a frente, para trás e para os lados), correndo, agachado (parado ou andando), pulando e caída. Os **4 personagens** têm modelo. Um personagem novo sem modelo apareceria como **cápsula** na cor da vaga (N64-A). Cada corpo tem a altura do personagem (X60-A, N67-A), mas a colisão e a câmera são as mesmas para todos.
- **A arma na mão dos colegas** (PES-36, X21-A, X81-C): cada colega aparece com a arma que está usando, ou com a faca, na mão direita, com o braço levantado à frente do peito. Isso vale em todos os movimentos, inclusive caída. A arma aponta sempre reta para a frente: olhar para cima ou para baixo não a inclina. A cada tiro, os colegas veem o clarão na ponta da arma (N70-A). Na recarga, não veem nada diferente (N71-A).
- **A Sprint é um bloco de post-its** (PES-36, N79-A, X95-A): o jogador segura o bloco e atira os post-its **um por um**, 10 por segundo, com o botão segurado. Nome, preço, dano e munição não mudaram. Em vez do clarão, cada tiro solta um post-it de 12 cm (N76-B), amarelo, rosa, verde ou azul, que voa a 80 m/s (N77-B) **girando como uma shuriken** e gruda aberto onde bate, na parede ou no zumbi (N80-A). Fica **5 s** e some aos poucos no último meio segundo (N73-B). No zumbi, acompanha o osso mais próximo e cai junto com o corpo, até o tempo acabar ou o corpo sumir (N74-A, N78-A). Os colegas veem os mesmos post-its, com as mesmas cores. Cada PC mostra no máximo **200**: passando disso, o mais antigo some (N75-A). É só visual: o dano continua na hora do tiro.
- **A Daily atira bolinhas de papel** (PES-36, X94-A, N81-A, N82-Ok): em vez do clarão, cada tiro solta 8 bolinhas brancas de papel amassado, de 7 cm, a 80 m/s, cada uma na direção real da sua bolinha de dano. Elas quicam no que acertam, na parede ou no zumbi, caem no chão, ficam ali **3 s** e somem aos poucos. Os colegas veem as mesmas bolinhas. Cada PC mostra no máximo **200**, além dos 200 post-its. É só visual: depois de quicar, elas atravessam os zumbis e não machucam ninguém.
- **O próprio corpo** (X63-A): o jogador não vê o próprio corpo, só a arma, como antes.
- **A etiqueta sobre a cabeça** (U11-A, N66-A, N68-A): na **cor da vaga** (caída: vermelha). Com modelo 3D, mostra só o nome: "Nícolas" (caída: "Nícolas (caída)"). Com cápsula, mostra o nome e o personagem: "Nícolas · Bia" (caída: "Nícolas · Bia (caída)").
- **Vagas** (O2-Ok, N69-A): cada vaga tem um ponto de nascimento e uma cor: **N1 roxo, N2 azul, N3 verde, N4 amarelo**. ~~N1 vermelho~~ (revisto na PES-35: o vermelho é o nome de quem está caída). O servidor dá a menor vaga livre: quem hospeda fica com a 1, e a vaga de quem sai é reaproveitada. No servidor dedicado, que não é jogador, as 4 vagas são dos colegas, e o primeiro a entrar fica com a 1 (A3-Ok).
- Só entra quem tem a **mesma versão** do servidor. Com versão diferente, a conexão é recusada com uma mensagem como "Versão diferente: o servidor está na 0.1.0 e você na 0.2.0." (L4-Ok). O jogo sem número de versão (pelo editor, antes de uma release) é a **"versão de desenvolvimento"**, e dois jogos de desenvolvimento se conectam (L7-Ok).
- **Desconexões** (L5-Ok): se um jogador sai, ele some para os outros. Se o servidor fecha (Fechar servidor, o anfitrião sai ou o PC dele cai), todos voltam ao menu com o aviso "A conexão com o servidor caiu" (A4-Ok). Se o PC do servidor cai de repente, sem fechar o jogo, os colegas levam alguns segundos para perceber.

## Sons (M5, PES-60)

Os sons e as músicas vêm do Freesound, não de IA (X146-B). A origem, as licenças e os créditos ficam no [05-arte-e-som.md](05-arte-e-som.md), em "Sons e música".

- **Onde se ouve** (X140-A): os sons do mundo são 3D, saindo de um ponto do mapa: mais altos perto e do lado certo do fone. São os zumbis, os tiros dos colegas, as portas, a caixa, as tábuas, a lanterna dos colegas, a chuva e o trovão. A própria arma, a interface e a música tocam sem posição, e também a horda, a compra, o abate e o power-up pegado (X164-A, X165-A).
- **Pela rede** (L25-A): cada PC toca os sons a partir do que já chega (o tiro, o golpe, a morte, a porta). Nada novo passa pela rede por causa do som, com três exceções: a voz do Deploy, num recado quando a carga ou o grito começa ou é interrompido (L27-A); o abate, que só o servidor sabe de quem foi, chega num recado pequeno para quem matou (X161-A); e o aviso do relâmpago leva também quanto falta para o trovão e qual dos três toca, para todos ouvirem o mesmo (N122-A).
- **Música** (X139-A, N99-A): no menu, e um trecho curto no fim da onda. Antes da onda, toca um som de suspense que chega ao ápice quando ela começa, sem posição (X242-Ok). Durante a partida, só a chuva e o trovão.
- **Volume:** dois controles nas opções, "Efeitos" e "Música" (F29-B, F30-A; veja "Tela de opções").
- **Saem em 4 partes** (D27-A), cada uma com a sua release: as armas; os zumbis e o jogador; o mundo e a música da onda; o clima, a lanterna, os menus e a música do menu.

| Som | Quando toca | Desde |
|---|---|---|
| Tiro do Grampeador, da Daily e da Sprint | Cada tiro. Os da Sprint se sobrepõem, 10 por segundo | PES-60, parte 1 |
| Tiro dos colegas | O mesmo, em 3D, saindo do corpo deles, até 40 m (N101-A) | PES-60, parte 1 |
| Tiro das armas de bala | Cada uma tem o seu, quase todos gravados de armas de verdade. O do Gavião já traz o ferrolho | RF-77 |
| Explosão do Rojão | Quando a granada explode; em 3D, até 60 m | RF-77 |
| Recarga | No começo de cada recarga, em qualquer arma. As armas de bala têm cada uma a sua, que para se a recarga for interrompida | PES-60, parte 1; RF-77 |
| Clique sem munição | Um clique no gatilho com o pente e a reserva vazios | PES-60, parte 1 |
| Régua no ar e no zumbi | Cada golpe; o do zumbi junto, quando o golpe acerta | PES-60, parte 1 |
| Gemido do zumbi | De tempos em tempos, enquanto está vivo: cada zumbi sorteia uma espera de 4 a 10 s entre um gemido e outro, e um dos dois gemidos (N100-A, N102-A). No máximo 6 gemem ao mesmo tempo (N103-A) | PES-60, parte 2 |
| Rosnado do zumbi | Cada ataque, no jogador ou na tábua; sorteia um dos três (X152-A) | PES-60, parte 2 |
| Morte do zumbi | Um gemido final, quando ele cai (X153-A), 6 dB mais baixo que os outros sons do zumbi, para o som de abate aparecer (X172-A) | PES-60, parte 2 |
| Pancada | Cada vez que o jogador leva dano, sem voz, igual para todos os personagens (X154-A) | PES-60, parte 2 |
| Cair e reanimado | Quando o jogador cai e quando é reanimado (X155-A) | PES-60, parte 2 |
| Coração | Em loop, só para você, com a vida abaixo de 30, em pé ou caída; para com 30 ou mais ou como espectadora (X156-A, X159-A) | PES-60, parte 2 |
| Passos | Um a cada 2 m andados no chão: 2,5 por segundo andando, 4 correndo, 1,3 agachado (N105-A). Agachado, 8 dB mais baixo (N106-A). Tênis em piso duro (X158-A). Sem passos no ar, deslizando ou caída; os zumbis não têm passos (X157-A) | PES-60, parte 2 |
| Suspense | ~~Uma horda gemendo, nos últimos 5 s da pausa~~ (revisto em 2026-12-23) Nos últimos 8 s da pausa, um som de suspense que cresce até o ápice, no instante em que a onda começa e o texto "ONDA N" aparece grande no meio da tela, por 3 s; para todos, sem posição (X242-Ok) | v0.5.4 |
| Fim da onda | Uma música curta quando morre o último zumbi da onda, no volume "Música" (X139-A, N118-A) | PES-60, parte 3 |
| Abate | ~~Um carimbo batendo no papel~~ (revisto em 2026-12-22) Uma confirmação curta em madeira, de jogo, no lugar do carimbo (X170-A, X171), só para quem matou, sem posição, junto com o gemido final do zumbi e a caveira na mira; o mesmo em todo abate (X161-A, X162-A). O Formatar não toca | PES-60, parte 3 |
| Compra | Uma caixa registradora, só para quem compra (arma, munição, porta ou sorteio da caixa), na hora do E, se o dinheiro dá (X164-A, N120-A) | PES-60, parte 3 |
| Porta | A madeira deslizando, quando a porta abre (X163-A) | PES-60, parte 3 |
| Caixa misteriosa | Uma roleta enquanto a caixa sorteia, mais lenta e grave no último segundo, até parar com a arma (X167-B, N119-A) | PES-60, parte 3 |
| Power-up | Um toque curto quando alguém pega um power-up; para todos, sem posição (X165-A) | PES-60, parte 3 |
| Fotografia e Café | No lugar do toque do power-up: um clique de câmera com flash e um gole de café (X226-A) | PES-61 |
| Tábuas | Um estalo a cada tábua arrancada, sorteado entre dois; a madeira quebrando na última; um martelo a cada tábua pregada (X169-Ok) | PES-60, parte 3 |
| Chuva | Nas ondas com chuva, em loop (W67-A). No escritório, vem da varanda: mais alta perto dela (N121-A). Na rua, de toda a volta; nos outros lugares cobertos, abafada (X250-A). No menu principal, sempre (X176-A, X251-A) | PES-60, parte 4; v0.5.14 |
| Trovão | De 1 a 3 s depois de cada relâmpago, sorteado entre três, igual para todos (X174-A, N122-A). Sem chuva, só um bem longe, a cada 45 a 90 s (W92-A). Toca também com "Luz piscando" desligada (N123-A) e no menu principal (X176-A) | PES-60, parte 4 |
| Lanterna | Um clique ao ligar e ao desligar (N124-A) | PES-60, parte 4 |
| Menus | Um clique em cada botão e chave das telas; passar o mouse não faz som (X175-A) | PES-60, parte 4 |
| Música do menu | Em loop no menu principal, no volume "Música"; some em 1 s quando a partida começa e volta quando o jogador volta ao menu (N125-A) | PES-60, parte 4 |
| Deploy | A primeira palavra durante a carga e o "...Craudeeeee" durante o grito; para se um dos dois for interrompido (L27-A, X209-A) | PES-30; v0.5.28 |
| Bipe da Deadline | Enquanto o laser está grudado, cada vez mais rápido (X218-A, X222) | PES-30 |
| Estouro da Deadline | Quando a barra enche e o zumbi explode; em 3D, até 40 m (X219-A, X223) | PES-30 |
| Impressora "Refatorar" | O motor trabalhando durante os 3 s e um "plim" quando a arma fica pronta; em 3D, até 25 m | PES-62 |
| Máquina de café | O som da compra e o mesmo gole do power-up Café; os colegas ouvem o gole até 15 m, como os passos | RF-70 |
| Raio de cura | Enquanto a Bia cura; em 3D, até 25 m | RF-80 |
| Barreira | Ao ser colocada, a cada golpe e ao quebrar, com os sons das tábuas das barricadas (proposto); em 3D, até 25 m | RF-80 |
| Torreta | O tiro do Marimbondo, mais baixo e mais agudo (X294-A), até 40 m; ao armar e ao dobrar, a trava de uma arma (proposto), até 25 m | RF-80 |
| Grito de guerra | Uma corneta, até a equipe gravar o grito (X296-A); em 3D, até 40 m | RF-80 |

**Até onde se ouve** (3D): a chuva até 25 m da varanda (N121-A) e o trovão no mapa todo; a lanterna dos colegas até 10 m (N124-A); os tiros e a voz do Deploy dos colegas até 40 m (N101-A); os bipes da Deadline dos colegas até 25 m (L28-A); os zumbis até 25 m (N104-A); a pancada, o cair e o reanimado dos colegas até 40 m (N108-B); os passos dos colegas até 15 m (N107-A); a porta, a caixa e as tábuas até 25 m (N117-A). Os seus próprios sons tocam sem posição.

Dos sons das armas, os colegas ouvem só os tiros, a voz do Deploy e os bipes da Deadline uns dos outros: a recarga, o clique e a régua de um colega não chegam pela rede (L25-A).

## Tela e menus (M1)

- **A tela da partida, a HUD** (RF-31, PES-57), no estilo "emergência" do protótipo (X117-B, H25-A):

  ```
   Seu IP: ...                                            ONDA 7


   (×2) 30
   R$ 1.250 +50                [E] Comprar Daily · R$ 1.000       GRAMPEADOR
   72                                                               12 / ∞
   ▬▬▬▬▬▬▬▬▬▬
  ```

  - O dinheiro em branco, com o ganho em verde (H26-B); a barra de vida branca, vermelha abaixo de 30 (H27-B).
  - Os avisos com tecla mostram a tecla num quadrado vermelho (H28-A).
  - **Tela limpa** (RF-68, H56-Ok): só fica na tela o que não dá para ver jogando. Saíram a contagem da próxima onda, o texto de quem pegou o power-up, a próxima parada do ônibus, os textos do botão da parada sem ação, a palavra "VIDA" e o "RECARREGANDO"; o nome da arma some em 2 s. Os textos de ação, com a tecla, ficam.
  - Os segundos dos power-ups, o "Você caiu!", a barra de reanimar, o IP de quem hospeda, o contador de FPS e o nome sobre a cabeça dos colegas usam a mesma letra (U15-A). A mira, o "x" de acerto e o clarão vermelho de dano não mudam.

- **Menu principal** (H1-A), no visual padrão do Godot até a arte do M4/M5. No M5, ganha o estilo novo (X117-B): os itens ficam numa coluna à esquerda, sobre uma faixa escura (X132-A), e o escritório em 3D aparece no resto da tela, com a câmera passeando e o personagem escolhido parado em cada cena (X118-B, X133-C a X137-Ok). Veja o [05-arte-e-som.md](05-arte-e-som.md), em "Direção artística". No M4, ganha a escolha do personagem (X23-B, U8-A, U10-A): uma lista que abre ao clicar, logo abaixo do nome, lembrada da última vez como o nome. Quem nunca escolheu começa com a Bia. O servidor dedicado ignora a escolha, porque não tem jogador próprio.

  ```
          REFERÊNCIA APOCALÍPTICA

     Seu nome    [ Nícolas__________ ]
     Personagem  [ Bia             ▾ ]
     Classe: Suporte
     Reanima 2 vezes mais rápido
     Quem ela reanima volta com 100 de vida

          [   Hospedar e jogar   ]
          [  Servidor dedicado   ]

     IP do anfitrião [ 192.168.0.12 ]
          [        Entrar        ]

          [        Opções        ]
          [         Sair         ]

     (linha de mensagens: erros e "Conectando...")
  ```

- **Mensagens do menu** (H2-Ok, L4-Ok, L5-Ok):

  | Quando | Mensagem |
  |---|---|
  | Durante a conexão | "Conectando a 192.168.0.12..." |
  | Não conectou em 5 s | "Não foi possível conectar a 192.168.0.12. Confira o IP e se a partida está aberta." |
  | A porta já está em uso ao hospedar | "Não foi possível hospedar: a porta 7777 já está em uso." |
  | IP vazio | "Digite o IP do anfitrião." |
  | Versão diferente | "Versão diferente: o servidor está na 0.1.0 e você na 0.2.0." |
  | O servidor fechou ou caiu | "A conexão com o servidor caiu" |

  Partida cheia (o 5º jogador) cai na mensagem de "não foi possível conectar". Quem sai pelo menu do Esc volta ao menu sem mensagem (L8-A).
- **Painel do servidor dedicado** (A1-Ok): o botão Servidor dedicado troca o mapa por este painel. Desde a PES-35, cada linha mostra também o personagem (U11-A). O mapa continua carregado por baixo, sem ser desenhado, para os zumbis (A2-A).

  ```
               SERVIDOR DEDICADO

     IP: 192.168.1.213 · porta 7777
     Versão 0.1.0

     Jogadores (2 de 4)
       N1 · Nícolas (Bia)
       N2 · Carlos (Coronel)

            [  Fechar servidor  ]
  ```

- **Servidor sem janela** (B1-A, B2-Ok): `ReferenciaApocaliptica.exe --headless` abre o servidor dedicado direto, e o terminal mostra:

  ```
  Servidor dedicado aberto · versão 0.1.0 · IP 192.168.1.213 · porta 7777
  Entrou: Bia (N1)
  Saiu: Bia (N1)
  ```

  Com a porta ocupada, mostra o mesmo erro do menu e fecha.
- O jogo **lembra o nome, o último IP e as opções** entre sessões (H3-A, Y13-A), no arquivo `settings.cfg` da pasta de dados do Godot (`%APPDATA%\Godot\app_userdata\Referência Apocalíptica`).
- **IP na tela** (O4-Ok): durante a partida, quem hospeda vê "Seu IP: ... · porta 7777" no canto superior esquerdo. Aparecem só os endereços de rede local; se o PC tiver mais de um (ex.: Wi-Fi e cabo), aparecem todos.
- O jogo abre em **tela cheia sem bordas**; Alt+Enter alterna para janela (U3-A). Rodando pelo editor do Godot, abre em janela, para dar para abrir vários jogos no mesmo PC (J1-B).
- **Contador de FPS** (F27-A): o F3 mostra e esconde, em qualquer tela, quantas imagens o PC desenha por segundo, no canto superior esquerdo, abaixo do IP. O jogo abre com ele escondido. Serve para o teste nos PCs fracos (RNF-01). Com o V-Sync ligado, o número não passa da frequência do monitor (60, num monitor comum).
- **Esc durante a partida** abre um menu com **Voltar**, **Opções** e **Sair para o menu**, por cima do jogo escurecido e sem título. O jogo **não pausa**, porque os outros continuam jogando (U4-Ok, U5-Ok).
  - Com o menu aberto, o mouse fica solto e a Bia ignora teclado e mouse; a gravidade continua. Esc de novo é o mesmo que Voltar (U6-Ok).
  - Só para o anfitrião, abaixo dos botões: "Você é o anfitrião: sair fecha a partida para todos." (U7-A)
- **Tela de opções** (PES-56, RF-44, U12-A): abre pelo botão Opções, no menu principal e no menu do Esc. Cada mudança vale na hora e fica salva neste PC (Y13-A). O Esc e o botão Voltar voltam um passo.

  | Opção | Valores | Padrão | Decisão |
  |---|---|---|---|
  | Sensibilidade do mouse | De 0,2× a 3× | 1,0× | K20-A |
  | Campo de visão | De 60° a 90° | 75° | K20-A |
  | Efeitos | O volume dos sons do jogo, de 0% a 100%, de 5 em 5% | 100% | F29-B, F30-A |
  | Música | O volume da música, de 0% a 100%, de 5 em 5% | 50% | F29-B, F30-A |
  | Luz piscando | Ligada ou desligada. Desligada, não há relâmpago nem clarão dos tiros, e a lâmpada que falha fica acesa, só neste PC | Ligada | X114-A, X115-A, X287-A |
  | Balanço da câmera | Ligado ou desligado. Desligado, a câmera também não inclina no slide, para quem sente enjoo | Ligado | N114-A, U16-A |
  | ~~Palavrão no grito do Megafone~~ (escondida, X289-Ok) | Só volta se a equipe gravar a versão com palavrão | | X210-A, X211-A, X212-A |
  | Desempenho | Abre a tela de desempenho | | X316-Ok |
  | Teclas | Abre a tela de teclas | | U13-A |
  | Restaurar padrão | Volta ao padrão todas as de cima, com as de desempenho, menos as teclas | | Y13-A |
- **Tela de desempenho** (RF-81, X316-Ok): o que cada PC pode desligar para o jogo ficar mais leve. Vale só neste PC, na hora, e não muda nenhuma regra da partida (os valores são propostos).

  | Opção | Valores | Padrão | No "mais leve" |
  |---|---|---|---|
  | Deixar o mais leve possível | Um botão que muda todas as de baixo de uma vez | | |
  | Resolução do 3D | De 50% a 100%, de 10 em 10%. Os textos da tela continuam nítidos | 100% | 50% |
  | Limite de FPS | 30, 60, 120 ou sem limite | Sem limite | 60 |
  | Sombras | Desligadas, cada zumbi fica com uma mancha escura no chão (X131-A, X111-A) | Ligadas | Desligadas |
  | Brilho das luzes e ajuste de cor | Os dois juntos. Desligados, a Fotografia ainda deixa o mapa em preto e branco | Ligados | Desligados |
  | Detalhes | Desligados, o milho tem metade das plantas, a chuva tem metade das gotas e não há folhas ao vento. O milho esconde as Bias do mesmo jeito | Ligados | Desligados |
  | V-Sync | Ligado, cada imagem espera o monitor: ela não aparece cortada, mas os FPS podem cair | Ligado | Desligado |
  | Restaurar padrão | Volta só as opções desta tela | | |
- **Tela de teclas** (U13-A): uma linha para cada ação, com a tecla dela, no teclado ou no mouse (K21-A). O agachar tem duas linhas, "Agachar" e "Agachar (alternativa)" (K23-A).
  - Um clique na tecla mostra "Aperte uma tecla...", e a próxima tecla ou botão do mouse vale na hora. O Esc cancela.
  - Se a tecla já é de outra ação, as duas trocam, e nenhuma fica sem tecla (K22-A).
  - Esc, F3, a tecla Windows e a roda do mouse não são aceitos.
  - O "Restaurar padrão" desta tela volta só as teclas.
  - Os avisos na tela mostram a tecla escolhida (K24-Ok): com interagir no G, a porta mostra **[G]** "Abrir porta · R$ 750".

## Mapa da Referência Digital (M4)

Desde a PES-37, é o mapa do jogo (RF-25), inspirado no escritório da Referência Digital. Ele segue a disposição e o **tamanho aproximado do escritório** (W18, W24-B). Onde as seções acima falam de lugares do mapa cinza (armas, portas, entradas e caixa), vale esta seção.

```
 ┌─────┬────────────────────┐
 │     │                    ├─────────┐
 │  V  ▮ caixa    COPA      P3 escada │  nicho verde
 │  A  │         6 × 4,5 m  ├─────────┘
 │  R  ├───────────┬─▯ P2 ──┤
 │  A  E ESCRIT. 2 ▯        │
 │  N  ├── vidro ──┤PASSAGEM│
 │  D  │ ESCRIT. 1 ▯2,5 × 6 ▮ Sprint
 │  A  ├───────────┴─▯ P1 ──┤ 3 degraus
 │     E  N1  N2  N3  N4    │
 │  4  │      ┌──────┐      ▮ Daily
 │     E      │ mesa │      │
 │  m  │      │2 × 10│ SALÃO│
 │     │      │      │6 × 12├─────────┐
 │     E      │      │      E banheiro│
 └─────┴──────┴──────┴──────┴─────────┘  parede verde
 E = entrada de zumbis    P1, P2, P3 = portas pagas    ▯ = passagem
```

- **A partida começa no salão** (W19-A), com as 4 vagas lado a lado (N1 a N4), entre a parede preta e a mesa, de frente para o salão.
- **Percurso:** a **P1** (R$ 750) leva do salão à passagem, com a Sprint e os dois escritórios de vidro. A **P2** (R$ 1.000) é o único caminho até a copa, um dos 5 lugares da caixa misteriosa (W112-A). ~~A impressora "Refatorar" (PES-62) fica no escritório 1, encostada no vidro da varanda (W49-A).~~ (a Oficina foi para a Central de Dados, W113-A) ~~A passagem e os dois escritórios formam uma volta, para ninguém ficar encurralado.~~ (revisto na PES-44)
- **Os dois escritórios** (W37-A) são caixas de vidro com molduras pretas, como no escritório de verdade. Elas têm 3,1 m de altura e são abertas em cima (W40-A): um tiro por cima do vidro passa, mas ninguém consegue pular para o outro lado. Entre eles há uma divisória de vidro inteira, sem passagem. Cada um tem uma saída só, para a passagem, então dá para ficar encurralado lá dentro. No escritório 2, os zumbis também entram pela varanda, por um vidro quebrado (W41-A). ~~Uma janela de vidro acima do balcão dele dá para a copa, e deixa ver a caixa misteriosa antes de pagar a P2.~~ (revisto na PES-46) Entre ele e a copa, a divisória é igual à dos escritórios: de vidro, baixa e aberta em cima (W42-A). Ela deixa ver a copa antes de pagar a P2.
- **A P2** (W42-A) fica no fim da passagem, numa moldura preta da altura dos vidros. Acima dela não há parede, então a porta abre descendo pelo chão.
- **A parede da varanda, no salão** (W47-A, X107-A), é quase toda de vidro, como no escritório de verdade: 3 portas de correr de 3,4 m de altura, com molduras pretas finas, puxador e pilares cinza-claros entre elas. Cada porta tem uma folha quebrada, por onde os zumbis entram, e uma folha inteira, mais estreita. O vidro fica do lado de fora da parede, e os jogadores param na linha dos pilares. No alto de cada porta há uma persiana preta enrolada, só visual.
- **Entradas dos zumbis:** ~~6, como no mapa cinza~~ 5 no andar de cima (revisto na PES-47). São as 3 portas de vidro da varanda e o banheiro, no salão; e o vidro quebrado do escritório 2, pela varanda, só depois da P1. ~~A escada, na copa, só depois da P2.~~ A escada virou a P3 (G43-A).
- **Só os zumbis** usam a varanda e o banheiro ~~e a escada~~ (W20-A, G43-A). Dá para vê-los chegando pelo vidro da varanda.
- **Vidro** (G35-A): o vidro fixo é uma parede transparente. Ele segura os tiros, os jogadores e os zumbis, e os post-its grudam nele. Só se acerta um zumbi lá fora pela abertura das entradas. A parede preta do salão tem um vidro grande para o escritório 1, com o letreiro "REFERÊNCIA DIGITAL" na faixa preta acima dele (W25-Ok, X102-A).
- **Segundo andar** (W27-Ok): o escritório fica no segundo andar. A varanda é fechada do chão ao teto por uma chapa preta furada, e pelos furos dá para ver o céu, as copas das árvores e a rua lá embaixo.
- **A escada** (W26-Ok) desce para a recepção e a rua, depois da P3 (veja "Andar de baixo e rua").
- **Degraus** (W22-A): do salão para a passagem descem 3 degraus pretos, 54 cm ao todo, com uma rampa invisível por baixo. Os jogadores e os zumbis sobem e descem sem pular.
- **Teto** (W23-A): branco, a 4 m do chão do salão; verde na varanda.
- **A mesa** do salão (W31-Ok) tem 2 × 10 m, o mesmo tamanho da grade de luz do teto, e encosta na parede verde. O salão vira um "U": não dá para dar a volta pelo fundo, e sobram 2 m de cada lado. Dá para pular para cima da mesa, e os zumbis contornam pela frente, mas alcançam quem está em qualquer ponto dela.
- **O que bloqueia** (W29-A): só os móveis grandes seguram jogadores, zumbis e tiros: a mesa do salão, as mesas de vidro e os balcões dos escritórios, a bancada e a mesinha da copa. Computadores, frigobares, trilhos de luz, ar-condicionado e o pano do estúdio são só visuais.
- **Objetos que se mexem** (N86-B, N87-A, N88-A): 14 cadeiras de escritório, uma por computador (W32-A), 2 cadeirinhas na copa, a samambaia e o extintor. Jogadores, zumbis e tiros os empurram, e eles nunca bloqueiam ninguém: quem corre não perde velocidade, e o tiro atravessa. A cadeira desliza cerca de 1 m com um esbarrão e uns 20 cm com um tiro, igual para as três armas. A samambaia e o extintor tombam. O vidro e as paredes protegem os objetos dos tiros. Quando a partida recomeça, tudo volta ao lugar.

| O quê | Valor | Decisão |
|---|---|---|
| Salão | 6 × 12 m | W24-B |
| Passagem | 2,5 × 6 m | W24-B |
| Cada escritório | 3,3 × 2,9 m | W24-B |
| Copa | 6 × 4,5 m | W24-B |
| Varanda | 4 m de largura, para caber o pátio dos zumbis | W10-A |
| Portas pagas | 2 × 3 m (no mapa cinza, 3 × 3 m) | PES-37 |

**Por que o tamanho original** (W24-B): o mapa foi montado primeiro com cerca do dobro do tamanho (W18-A) e testado nos dois. Esta é a parte inicial do jogo, com zumbis lentos, e o espaço menor funcionou melhor. Uma parte maior do mapa, com o grupo circulando de ônibus, chega no M6 (E9-A).

### Andar de baixo e rua (M6, PES-47)

O caminho do escritório até o ônibus (RF-47), por enquanto em blocos cinza (D45-A).

- **A P3** (G43-A) fica na copa, onde era a entrada de zumbis da escada, e custa R$ 1.500. Como a P2, ela abre descendo pelo chão. Até ela abrir, nenhum zumbi vem dali; depois, eles sobem e descem a escada livremente, atrás dos jogadores (W56-A).
- **A escada** tem dois lances, com um patamar no meio, onde ela dobra. Quem anda sobe e desce sem pular.
- **A recepção** (W54-Ok) tem 6 × 8,5 m e fica embaixo da copa e dos escritórios. Tem 2 janelas com tábuas, a norte e a sul (W57-A), que só valem depois da P3, um balcão, a **Daily** na parede (N209-A) e portas de vidro sempre abertas para a rua.
- **A rua** (W58-A) tem 15 × 40 m, com 4 carros parados e 2 postes de luz. Os carros seguram jogadores, zumbis e tiros, e ninguém consegue subir neles. As duas pontas dão na estrada do ônibus, e a faixa ao lado da calçada do escritório é dele. Em frente ao prédio, a rua se abre para o descampado (W63-A).
- **Zumbis que saem do chão** (N208-A): na rua não há entradas nem tábuas. O zumbi sai do chão em 1,5 s, a 10 a 15 m do jogador (N210-A), longe também dos outros jogadores e nunca dentro de um carro. Com o grupo espalhado pela rua, pode não haver um lugar a 10 m de todos: aí vale o mais longe possível, como nas entradas (Z7-A), nunca a menos de 5 m de alguém. Enquanto sai, não anda nem ataca, mas já leva tiro na parte que aparece.
- **Perto de cada jogador** (N204-A): para cada zumbi novo, o jogo sorteia um jogador em pé. Se ele está na rua, o zumbi sai do chão perto dele; senão, vem por uma entrada do mesmo andar, a até 30 m. Do meio da escada, valem os dois andares. Com o grupo dividido, os zumbis se dividem também.
- **Quem o zumbi persegue** continua sendo o jogador mais perto, mas quem está em outro andar conta como 30 m mais longe. Assim ele não troca alguém do mesmo andar por alguém logo embaixo dos pés dele.

| O quê | Valor | Decisão |
|---|---|---|
| Preço da P3 | R$ 1.500 | G43-A |
| Rua | 15 × 40 m | W58-A |
| Altura entre os andares | 4 m | — |
| Subida do chão | 1,5 s | proposto |
| Distância do jogador ao sair do chão | 10 a 15 m | N210-A |

As contas ficam em `game/core/rise_rules.gd` e `game/core/zombie_rules.gd`, com testes no GUT.

## Ônibus e cidade (M6, PES-48 e PES-67)

O ônibus liga a rua do escritório a três regiões da cidade, na mesma partida (E19-A). A cidade ainda está em blocos cinza (D45-A); o ônibus já é um modelo antigo, amarelo e enferrujado (X241-Ok). Antes dele, houve um teste num mapa à parte (PES-49), que já saiu do projeto.

- **As paradas** (W51-B, W52-A, W53-Ok), sempre nesta ordem: escritório → posto de gasolina → data center → centro comercial (antes, shopping; X274-A) → escritório.
- **A rota** (W72-A) é um laço irregular, de curvas abertas. As distâncias entre as paradas mudam: 214, 297, 217 e 286 m, ou de 19 a 25 s de ônibus (eram 220 m iguais, num quadrado, W55-A).
- **O descampado** (W63-A): tudo fora do escritório é aberto, sem paredes, e dá para sair da estrada em qualquer ponto e cortar caminho. O terreno tem uns 340 × 416 m e acaba numa cerca de madeira, com um barranco de terra atrás (W65-A). Ninguém passa por ela, nem pulando.
- **O milharal** (W64-A, W76-A) cobre quase todo o descampado. É seco e tem uns 2,5 m de altura, mais que o jogador: lá dentro, só se vê o que está bem perto. Ficam livres uma faixa de 4 m de cada lado da estrada, outra junto da cerca e uma clareira em cada parada.
- **Andar e atirar no milho** (N247-A, N248-A): ele não atrasa ninguém, nem jogador nem zumbi, e os tiros o atravessam. Ele esconde, mas não protege.
- **O milho denuncia os zumbis** (N249-A): as plantas balançam e farfalham por onde alguém passa, zumbi ou jogador. O som se ouve a até 18 m e vem do lado certo.
- **A torre de energia** (W74-A, W75-A, W77-A) fica no meio do mapa e tem 40 m. A luz vermelha no topo pisca a cada 2 s, se vê do mapa inteiro e serve para não se perder. De perto, ouve-se um zumbido elétrico (X247-A). Por enquanto ela só aparece; o chefe secreto vem no M8.
- **As trilhas** (W78-B): três, de uns 3 m de largura, cada uma saindo do outro lado da estrada em frente à parada do posto, do data center e do centro comercial. Elas fazem curvas, então da estrada não se vê o fim. Do escritório não sai nenhuma: dali, só pelo meio do milho.
- **A clareira da torre** (W79-A) tem uns 30 m de largura, com uma cerca de arame quebrada em volta. A cerca segura os jogadores, mas não os tiros. Entra-se por onde chegam as trilhas ou por onde a cerca caiu; os zumbis usam as mesmas passagens.
- **A estrada de terra** (W80-A): do data center ao centro comercial, o asfalto se quebra aos poucos, vira terra com marcas de roda e volta perto da parada. Na terra não há postes, só a lanterna e os faróis do ônibus.
- **O túnel** (W81-A, W82-A), de 40 m, fica entre o centro comercial e o escritório. Tem três luzes alaranjadas, uma delas falhando, e dois carros abandonados do lado esquerdo; o ônibus passa pelo direito. Os zumbis não nascem lá dentro, só entram pelas pontas (N250-A).
- **A sujeira** (W83-A): papéis, pneus, sacos de lixo, caixas, cones e placas tortas na beira da estrada e nas paradas, que não atrapalham ninguém. As latas rolam quando alguém as chuta.
- **Os postes** (W84-A): cerca de 1 em cada 5 falha de vez em quando, e alguns já estão apagados. Os acesos têm um halo em volta (W86-A). Na névoa, ele se vê de mais longe que o poste, a até uns 15 a 20 m, e ajuda a seguir a estrada.
- **O céu** (RF-72): noite de nuvens pesadas, com a lua cheia do lado de onde vem a luz dela. Ele clareia junto com os relâmpagos. Dentro da névoa, não aparece.
- **A chuva** (RF-62, W67-A): da onda 2 em diante, cada onda tem 30% de chance de chover, igual para todos (W93-A). Ela começa aos poucos com a onda e para quando a onda acaba; a pausa é sempre seca (W91-A). Traz gotas, som e relâmpagos, dentro e fora do escritório (W68-A), e não cai embaixo de teto nem dentro do ônibus. Das paradas, enxerga-se de 30 a 40 m, em vez de 60 a 80; na névoa e no túnel, nada muda (W90-A). Os zumbis não ficam diferentes.
- **O vento** (W86-A) leva folhas secas e poeira em volta do jogador, só a céu aberto: não há nenhuma nos prédios, no túnel nem no ônibus. É só visual.
- **A névoa rasteira** (W86-A) fica no chão das paradas, fora dos prédios e do caminho do ônibus. É só visual: não esconde ninguém nem chama o 404.
- **Partir** (N199-C, N200-A, N205-A, N207-A): ele fica parado até alguém mandar, e é de graça. No painel da frente, um toque no **E** faz o ônibus buzinar e sair 5 s depois, para a próxima parada. Outro toque no E, antes de sair, cancela.
- **Chamar** (N206-A): cada parada tem uma placa com um botão. Com o ônibus parado em outra, o **E** o chama: ele buzina, espera 10 s e vem direto, sem parar no caminho, com quem estiver dentro. A **luz do botão** diz o resto (H54-A): verde, dá para chamar; amarela, ele está vindo para cá; vermelha, está em viagem para outro lugar; apagada, está parado aqui.
- **Avisos** (X231-A, X232-A, H52-A): ninguém dirige. Uma placa luminosa dentro do ônibus, acima do vidro da frente, mostra "PRÓXIMA PARADA" (antes, era um texto na tela), com um sinal de duas notas na partida, um "ding-dong" de terminal rodoviário (X265-A). A voz de GPS entra quando a equipe gravar, numa versão pequena depois da v0.6.0 (D57-A). Na frente, acima do vidro, uma placa luminosa mostra o destino, com o texto correndo da direita para a esquerda (X241-Ok).

- **Entrar e sair** (K19-Ok, W44-A): é só andar, sem tecla. O ônibus tem duas aberturas sem porta, do lado direito, e dá para usá-las com ele andando.
- **Lá dentro**, o jogador anda, corre, pula e atira como sempre, e o ônibus o leva junto. Nas curvas, a câmera vira com o ônibus. As janelas não têm vidro, então os tiros passam.
- **A partida do ônibus** (W43-B): ele sai devagar e leva 5 s para chegar a 14 m/s (N246-B; eram 9, a velocidade de quem corre). Quem ficou até uns 14 m para trás ainda alcança correndo; depois disso, só chamando de volta ou indo a pé.
- **Pular para fora com ele andando:** o embalo continua por um instante, e o jogador para em seguida.
- **Quem está na frente:** os jogadores são empurrados, sem dano (N90-A). Os zumbis morrem, e ninguém ganha dinheiro por eles (N212-A); o Estufado cai sem explodir.
- **Zumbis que sobem na viagem** (N203-A, N214-A; revisto em 2026-12-23, N224-Ok): com o ônibus andando, alguns se agarram do lado de fora, ficam **pendurados numa janela**, vão até a porta ao lado e entram, em 5,7 s (eram 2 s). Dá para atirar neles o tempo todo. Uma batida na lataria, do lado certo, e um rosnado avisam (X233-A). Eles preferem a porta sem ninguém na frente, e até dois sobem ao mesmo tempo, um por janela. Com alguém no caminho, o zumbi espera na porta e ataca dali. O que morre subindo cai na estrada.
- **Quantos sobem** (N215-A, N216-A, N217-A): 3 por viagem, mais 1 por jogador extra a bordo, espalhados pelo caminho. Nas viagens mais curtas, com 3 ou 4 jogadores a bordo, os últimos ainda estão pendurados quando o ônibus chega. Eles saem do total da onda, respeitam o limite de vivos e dão dinheiro normal. Só sobem o comum e o Estagiário. Na pausa entre as ondas, ou sem ninguém em pé a bordo, nenhum sobe.
- **Zumbis que já estavam dentro** (N218-A): os que estão no ônibus quando ele parte viajam junto e continuam atacando, de qualquer tipo. Com ele andando, só vão atrás de quem está a bordo.
- **O que está no chão do ônibus** (N219-A): as armas soltas e os power-ups viajam junto, e dá para pegá-los no caminho.
- **A pé** (N201-A): dá para ir de uma parada à outra pela estrada ou pelo descampado, onde os zumbis também saem do chão. O caminho tem névoa, e nela vive o 404.
- **A névoa** (RF-52, W66-A) cobre a estrada e o milharal: a pé, vê-se a uns 8 m (X235-A). As paradas e a clareira da torre ficam limpas (W88-A), e ela fecha aos poucos nos primeiros 16 m depois delas. De um lugar limpo, vê-se até uns 60 a 80 m. No túnel, ela é mais fina, com uns 20 m de visão (W89-A). De dentro do ônibus, o corredor fica limpo e vê-se a mesma névoa do lado de fora (X236-A).
- **Na névoa, a torre** aparece só como um borrão vermelho, fraco e piscando (W87-A).
- **Zumbis deixados para trás** (N211-A): o zumbi a mais de 60 m de todos os jogadores some e volta para a fila da onda, para aparecer perto de alguém, com a vida cheia. Não conta como morto nem dá dinheiro. Para quem está no ônibus em movimento, os únicos zumbis novos são os que sobem nele.
- **Quem volta do espectador** (N213-A) aparece na parada mais perto de um colega em pé, ou no salão, se for mais perto. Com esse colega no ônibus em viagem, aparece na parada para onde o ônibus vai.

**As regiões** (W59-A): cada uma é uma área aberta de 40 × 40 m ao lado da rua da parada, com um prédio em que dá para entrar e o descampado em volta (W63-A). Os zumbis saem do chão do lado de fora, nunca embaixo de um teto, e entram pelas portas.

| Parada | O prédio | Armas na parede (G44-A) |
|---|---|---|
| Escritório | — | Escopeta, na recepção |
| Posto de gasolina | Cobertura com 2 bombas e uma loja de 12 × 10 m, com 1 porta e 2 janelas | Escopeta |
| Data center (no jogo, "Central de Dados", X258-A) | 20 × 16 m, com 4 fileiras de armários e 2 portas | Metralhadora |
| Centro comercial (no lugar do shopping, W98-A) | Um calçadão aberto em T, com 22 lojas de 5,5 × 6 m; em 6 dá para entrar | Escopeta, na loja de ferragens, e Metralhadora, na de pesca |

**O centro comercial** (rodada 144) sai da parada por uma rua de pedestres de 24 m, chega à pracinha e segue para os dois lados, 26 m para cada um (W98-A, W99-A; em T, porque uma rua reta de 60 m passaria da cerca do descampado). É a céu aberto, então a chuva e a névoa chegam até lá (W100-A). As lojas abertas são a farmácia (kit médico), a lanchonete (café), a joalheria (cofre), a de ferragens, a de pesca e a de brinquedos (N287-A, N290-A). Um beco entre a papelaria e a loja de brinquedos leva ao descampado, e atrás da rua de entrada há um estacionamento de cada lado.

**A Praça França** (rodada 145), de 14,5 × 16,5 m, é o meio do centro comercial. No centro dela fica a réplica da Torre Eiffel, de 20 m (W103-A, W104-A): passa-se por baixo, entre os 4 pés, onde está o palco. As luzes douradas dela se veem da parada e das outras áreas limpas; na névoa, só o clarão do topo aparece, fraco, como o da torre de energia (proposto). Em volta há um chafariz, 3 canteiros redondos com banco e 4 postes de globo (W105-A). Ninguém sobe no chafariz, nos canteiros nem nos balcões das lojas, para não ficar fora do alcance dos zumbis, mas os tiros passam por cima (proposto).

**O que sobrou do movimento** (W121-A, v0.7.12): duas mesas de lanchonete com guarda-sol, uma na frente da lanchonete e outra na praça, o carrinho de pipoca e duas lixeiras. Pessoas e zumbis dão a volta, e ninguém sobe neles. As bandeirinhas ficam a mais de 3 m do chão, e o caminho da parada até a praça continua livre (proposto).

**O portal da cidade** (W106-A) fica sobre a estrada, na chegada ao escritório. De um lado se lê "Bem-vindos a Ivaiporã" e, do outro, "Volte sempre" (proposto).

**Os lugares da beira da estrada** (W107-A), um em cada trecho da volta, só de cenário (a ordem e os detalhes são propostos):

| Trecho | Lugar | Como é |
|---|---|---|
| Escritório → posto | Torii vermelho, à direita do ônibus | Dá para passar por baixo. Tem um caminho de pedras, duas lanternas de pedra e uma cerejeira |
| Posto → Central de Dados | Lago com 3 pedalinhos de cisne, à esquerda | Tem um deque de madeira com guarda-corpo. Ninguém entra na água, nem jogador nem zumbi, mas os tiros passam por cima |
| Central de Dados → centro comercial | Araucária de uns 12 m, à direita | Iluminada por um refletor no chão, com a placa "Ivaiporã · Centro" na estrada de terra |
| Centro comercial → escritório | Igreja de tijolo, de 13,5 m, à direita | Fechada, com as luzes acesas nos vitrais |

Cada um fica numa clareira sem milho. Em volta, a névoa é mais fina: vê-se a uns 17 m, em vez de 8, para dar para ver do ônibus. Ainda assim, é terreno do zumbi da névoa: seguras contra ele, só as paradas, a clareira da torre e o túnel (proposto).

**As armadilhas** (RF-50, N257-A): cada região fora do escritório tem uma, para usar quando o grupo quiser. Um toque no **E** perto do painel paga e liga. Todos veem o painel mudar de cor: verde, livre; vermelho, ligada; amarelo, recarregando. Só dá para ligar com a luz verde.

| Região | O que faz (N258-A) | Situação |
|---|---|---|
| Posto de gasolina | O chão em volta das bombas pega fogo e queima os zumbis que passarem por ali. O painel fica ao lado da porta da loja | v0.5.17 |
| Data center | O gás contra incêndio enche o prédio e deixa lentos os zumbis lá dentro. O painel fica do lado de dentro, ao lado da porta da frente (W96-A) | v0.5.19 |
| Centro comercial | Uma música toca no palco e atrai todos os zumbis da região para a pracinha. O painel fica na parede da floricultura, de frente para o palco (N290-A; antes, W97-A) | v0.5.20, no shopping |

| O quê | Valor | Decisão |
|---|---|---|
| Preço | R$ 1.000 (R$ 900 para o Coronel) | N259-A, N255-A |
| Duração | 15 s | N259-A |
| Recarga | 60 s, contados do fim do efeito | N259-A |
| Área do fogo | 12 × 9 m, em volta das 2 bombas | (proposto) |
| Dano do fogo | 20% da vida cheia do zumbi por segundo: qualquer um morre em 5 s, em qualquer onda | N261 (proposto, testado na v0.5.17) |
| Jogadores | O fogo não machuca | N260-A |
| Dinheiro | Os zumbis que o fogo mata não pagam ninguém | N260-A |
| Zumbi no gás | Anda a 40% da velocidade e leva 2,5 vezes mais tempo entre os golpes. Fora do prédio, volta ao normal na hora | N267-A, N268-A, N270-A |
| Pavio do Estufado no gás | O mesmo de sempre | (proposto) |
| Jogadores no gás | Não perdem vida nem velocidade, mas enxergam só uns 7 m | N269-A; os 7 m são (proposto) |
| Dinheiro no gás | Quem mata um zumbi lento ganha o normal: o gás sozinho não mata | (proposto) |
| Zumbis no som | Deixam os jogadores e se juntam em volta do palco, a uma distância de 3 a 4,8 m do meio dele | N271-A; as distâncias são (proposto) |
| Jogador perto deles | A até 2 m, o zumbi larga o som e ataca essa pessoa. Quando ela se afasta, ele volta para o som | N272-A |
| Quem o som chama | Todos na área de 44 × 56 m do centro comercial, dentro e fora das lojas, menos o Vulto e os que estão no ônibus | N273-A; o ônibus é (proposto) |
| Fim do som | Em até meio segundo, voltam a perseguir o jogador mais perto | N274-A |

Uma partida nova começa com todas as armadilhas livres.

| O quê | Valor | Decisão |
|---|---|---|
| Tamanho | 3 × 9 m, corredor livre, sem bancos | W46-Ok |
| Velocidade | ~~9 m/s, a de quem corre~~ 14 m/s | W43-B, N246-B |
| Arrancada e freada | 5 s para chegar à velocidade; 2,5 s para parar | W43-B |
| Entre as paradas | ~~220 m, cerca de 28 s~~ 214 a 297 m, de 19 a 25 s | W55-A, W72-A, N246-B |
| Espera depois da buzina | 5 s pelo painel; 10 s pelo botão da parada | N205-A, N206-A |
| Aberturas | 2, de 1,6 m | W44-A |
| Zumbi deixado para trás | mais de 60 m de todos | N211-A |
| Zumbis que sobem por viagem | 3, mais 1 por jogador extra a bordo | N215-A |
| Tempo para subir | ~~2 s~~ 5,7 s: 1 s para se agarrar, 3 s pendurado, 1 s até a porta e 0,7 s para entrar | N214-A, N224-Ok |

As contas ficam em `game/core/bus_route.gd` (a rota e as paradas), `game/core/bus_rules.gd` (a velocidade e o que o ônibus toca), `game/core/bus_trip.gd` (a viagem, os textos e a luz do botão) e `game/core/boarding_rules.gd` (os zumbis que sobem), com testes no GUT.

## Puzzles das regiões (M7, RF-51)

Cada região fora do escritório tem um puzzle que conserta uma parte da internet (E20-A). Eles se resolvem em qualquer ordem, com as ondas normais, e as respostas mudam a cada partida (N275-A, N276-A). Resolver um paga **R$ 1.500 a cada jogador**, o mesmo para todas as classes, inclusive a quem está caído ou como espectador (N280-A; os detalhes são (proposto)).

**A luz em cima da placa da parada** diz o que falta (H59-A): vermelha, há um puzzle a resolver ali; verde, está resolvido.

### Posto: os galões e o gerador (N277-A)

O gerador, ao lado da loja, está sem combustível. Há **3 galões** vermelhos espalhados pelo posto, em 3 de 8 lugares sorteados a cada partida.

| O quê | Valor | Decisão |
|---|---|---|
| Pegar | Um toque no E, a até 1,5 m, um galão por pessoa | N277-A; o resto é (proposto) |
| Carregando | Só anda: não corre, não atira, não usa a régua, o kit nem o café. A arma some da mão. Das habilidades, só o grito de guerra funciona | N277-A; não correr e as habilidades são (proposto) |
| Soltar | Um clique; o galão fica no chão, onde a pessoa está | (proposto) |
| Despejar | Segurar o E por 3 s a até 1,8 m do gerador, uma pessoa por vez. Soltar a tecla recomeça os 3 s | (proposto) |
| Quem cai ou sai da partida | O galão fica no chão, onde a pessoa estava | (proposto) |
| Entrar no ônibus ou ir a mais de 45 m do gerador | O galão volta ao lugar em que nasceu, para não se perder | (proposto) |
| Fim | Com os 3 despejados, o gerador liga e fica roncando | (proposto) |

Três luzes no painel do gerador mostram quantos galões já foram. As contas ficam em `game/core/fuel_rules.gd`, com testes no GUT.

### Central de Dados: a sequência de luzes (N278-A)

Cada uma das 4 fileiras de armários tem uma cor e um símbolo: triângulo amarelo, círculo azul, quadrado vermelho e cruz roxa. Na mesa de controle, ao lado da porta da frente, alguém pede a sequência: as fileiras acendem uma de cada vez, cada uma com o seu tom. Depois, o grupo repete a ordem nos painéis, na ponta de cada fileira. O símbolo e o tom ajudam quem não distingue bem as cores.

| O quê | Valor | Decisão |
|---|---|---|
| Tamanho | 5 luzes, sorteadas a cada partida, nunca a mesma duas vezes seguidas | N278-A; 5 é (proposto) |
| Ver a sequência | Um toque no E na mesa, quantas vezes quiser. Cada luz dura 0,7 s, com 0,35 s entre elas: cerca de 6 s no total | (proposto) |
| Repetir | Um toque no E em cada painel, a até 1,4 m, sem limite de tempo. Qualquer pessoa aperta qualquer painel, então o grupo pode dividir | (proposto) |
| Ver de novo no meio | Recomeça a contagem dos acertos | (proposto) |
| Errar | Tudo pisca em vermelho e recomeça: é preciso pedir a sequência de novo, que continua a mesma | (proposto) |
| Fim | As 4 fileiras acendem e ficam acesas | (proposto) |

Cinco luzes no quadro em cima da mesa mostram quantas já foram certas. As contas ficam em `game/core/sequence_rules.gd`, com testes no GUT.

### Centro comercial: o cofre e a peça da antena (N279-A)

O cofre, no fundo da joalheria, guarda a peça da antena. A senha tem 3 números, cada um numa etiqueta de uma loja diferente, no meio de etiquetas de preço comuns (N289-A). Só as da senha têm 3 quadradinhos embaixo do número, e o vermelho diz a posição dele na senha.

| O quê | Valor | Decisão |
|---|---|---|
| Senha | 3 números de 0 a 9, sorteados a cada partida; pode repetir número | N279-A; o resto é (proposto) |
| Etiquetas | Em 3 das 22 lojas, a pelo menos 13 m umas das outras, cada uma num de 5 lugares: na vitrine ou, nas lojas abertas, também do lado de dentro | N288-A; os 13 m e os lugares são (proposto) |
| Preços comuns | De 2 a 5 por loja, sempre os mesmos. A etiqueta da senha fica no lugar de um deles | N289-A; a quantidade é (proposto) |
| Digitar | E no cofre, a até 1,9 m, e depois as teclas de 0 a 9, da fileira de cima ou do teclado numérico. Enquanto digita, 1, 2 e 3 não trocam a arma. Andar para longe ou outro E sai | (proposto) |
| Teclado do cofre | Um só para o grupo: todos veem os números digitados. 8 s sem ninguém digitar apagam tudo | (proposto) |
| Errar | O visor fica vermelho e o teclado trava por 2 s | (proposto) |
| Fim | A porta abre, e a peça é recolhida sozinha depois de 3 s | (proposto) |

As contas ficam em `game/core/safe_rules.gd`, com testes no GUT.

### Escritório: religar a internet (RF-53, E21-A)

O armário de rede fica na copa, na parede de tijolinho, ao lado da porta (o lugar é (proposto)). Três luzes nele mostram o que falta: energia, cabos e antena (H59-A). Com as três verdes, uma pessoa aperta as teclas que ele pede, e as outras a protegem (N281-A). As ondas continuam normais (N276-A).

| O quê | Valor | Decisão |
|---|---|---|
| Começar | Um toque no E, a até 1,9 m do armário. Antes das três partes prontas, não aparece texto: só as luzes | E21-A, H59-A; o resto é (proposto) |
| Teclas | 10, com 1,5 s para cada | N282-A |
| Quais | Sorteadas entre Q, W, E, R, A, S, D e F, nunca a mesma duas vezes seguidas | (proposto) |
| Errar ou demorar | Volta 2 teclas; a próxima vem 0,8 s depois | N283-A; demorar valer como erro e os 0,8 s são (proposto) |
| Enquanto aperta | Só olha em volta: não anda, não atira, não usa o kit nem reanima. A tecla da habilidade (Q) vale só como resposta | (proposto) |
| Sair | Atirar | (proposto) |
| Cair, sair da partida ou desistir | As teclas já feitas ficam, e outra pessoa continua dali | N281-A; ficarem é (proposto) |
| Ninguém no teclado | 3 teclas seguidas sem apertar nada liberam o armário | (proposto) |
| Prêmio | A arma da mão de cada jogador fica Turbo, com a munição cheia. Se ela já for Turbo, R$ 5.000. Não há os R$ 1.500 das regiões | N284-A; a munição e não somar os R$ 1.500 são (proposto) |
| Com a Régua na mão | Melhora a última arma que ainda não é Turbo; sem nenhuma, R$ 5.000 | (proposto) |
| Fim | As luzes do escritório acendem até o fim da partida, e a lâmpada que falhava fica firme | N284-A; a lâmpada é (proposto) |

A luz da parada do escritório fica verde quando a internet volta. As contas ficam em `game/core/internet_rules.gd`, com testes no GUT.

### O gato guia (RF-30, E17-B)

A alma de um gato, azulada e transparente (X268-A), aparece quando o grupo está parado num puzzle: anda até a próxima pista, senta e mia (N285-A). Ninguém o acerta, e os zumbis o ignoram (N286-A; os zumbis são (proposto)).

| O quê | Valor | Decisão |
|---|---|---|
| Quando aparece | 60 s na região sem nada novo no puzzle. Depois disso, fica até resolver | N292-A; ficar é (proposto) |
| Quantos | Um só, igual para todos, na região com mais gente. Empate não o faz mudar | N294-A; o empate é (proposto) |
| Região | Até 75 m do puzzle. Quem está no ônibus, caído, ou onde não há nada a fazer não conta | (proposto) |
| Onde aparece | 4 m à frente de quem está mais perto de uma pista, já no caminho | (proposto) |
| Velocidade | 6 m/s | N293-A |
| Espera | Com todos a mais de 10 m, até alguém chegar a 7 m. Não espera se alguém já passou à frente dele | N293-A; os 7 m e a exceção são (proposto) |
| Perdido | A mais de 30 m de todos, some e volta perto do grupo 5 s depois | (proposto) |
| Miado | Ao aparecer, ao sentar e a cada 7 s, ouvido a até 25 m | (proposto) |
| Posto | O galão mais próximo; com alguém carregando um, o gerador | N291-A |
| Central de Dados | A mesa, nunca a ordem das luzes | N291-A |
| Centro comercial | A frente de cada loja com etiqueta. Depois de 15 s com alguém a até 5 m, vai para outra; por fim, o cofre, e recomeça | N291-A; os 15 s e a volta são (proposto) |
| Escritório | O armário de rede, com os três puzzles prontos. Se uma porta fechada impede, senta perto dela | N295-A; a porta é (proposto) |

As contas ficam em `game/core/guide_rules.gd`, com testes no GUT.

## Fabiano e fuga (M8)

### O fantasma do Fabiano (RF-33, E22-A)

De vez em quando, desde as primeiras ondas, o fantasma do Fabiano aparece longe, parado, olhando para o grupo. Só assusta: não fere ninguém, ninguém o acerta e os zumbis o ignoram.

| O quê | Valor | Decisão |
|---|---|---|
| Quando aparece | A cada 4 min, com 1 min a menos por puzzle resolvido | N304-A |
| Mínimo | 1 min, com todos os puzzles resolvidos | (proposto) |
| Distância | De uns 11 a 22 m de quem o vê (a N304-A diz até uns 25 m) | N304-A; os números são (proposto) |
| Quando some | Alguém chega a 10 m, ou depois de 6 s | N304-A |
| Quem vê primeiro | Um jogador de pé e fora do ônibus, sorteado. O fantasma aparece à frente dele, sem parede nem milho no meio. Todos os outros veem o mesmo fantasma | (proposto) |
| Onde | Em qualquer chão onde um zumbi anda, no mesmo andar do jogador e a mais de 6 m do ônibus. Sem lugar bom, tenta de novo a cada 3 s | (proposto) |
| Som | Um só, ao aparecer, ouvido a até 45 m. Sem fala | X278-B; a distância é (proposto) |

As contas ficam em `game/core/haunt_rules.gd`, com testes no GUT.

### O puzzle secreto (RF-34, E23-A)

**Os objetos** (v0.7.8). Com a internet de volta, 3 monitores do salão mostram o desenho de 3 lugares da beira da estrada. Em cada um há um objeto do Fabiano, e o grupo leva os três à caixa de energia, no pé da torre.

| O quê | Valor | Decisão |
|---|---|---|
| Objetos | Crachá, caneca e relógio, até a equipe escolher outros | N306-A |
| Lugares | 3 dos 4 (torii, lago, araucária e igreja), sorteados a cada partida, um objeto em cada | E23-A, N297-A |
| Pista | Só o desenho do lugar. Não diz qual objeto está lá, nem para onde levar | N351-A |
| Ponto | Um de 4 em cada lugar, no chão, com um brilho fraco. Um toque no E pega, a até 1,5 m | N352-A; os 4 pontos e a distância são (proposto) |
| Quem leva | Qualquer um, até os 3, no bolso: dá para correr, atirar e andar de ônibus | N305-A, N353-A |
| Quem cai ou sai da partida | Deixa os objetos no chão. Se estava no ônibus, eles voltam ao lugar de onde vieram | N305-A; o ônibus é (proposto) |
| Ícones | 3, embaixo do número da onda, iguais para todos. Acendem com o objeto no bolso de alguém ou na caixa, e só aparecem depois do primeiro achado | H73-A; o "depois do primeiro" é (proposto) |
| Caixa | Um toque no E, a até 2 m, guarda tudo o que a pessoa tem. Não dá para tirar | N354-A; o resto é (proposto) |
| Gato guia | Não ajuda | E27-A |

**O cerco** (v0.7.9). Com a caixa completa, o grupo defende a torre até o Fabiano surgir (N298-A).

| O quê | Valor | Decisão |
|---|---|---|
| Começo | Um toque no E na caixa, "Ligar a caixa", com todos os que estão de pé dentro da cerca. Se faltar alguém, o texto avisa | N354-A; os textos são (proposto) |
| Cerca | Fecha com eletricidade, também nas aberturas das trilhas e nos painéis caídos. Ninguém passa, nem zumbi; os tiros passam. Encostar nela não machuca | N299-A; o resto é (proposto) |
| Tempo | 60 s, no alto da tela de todos, com "RESISTA" | N307-A; o texto é (proposto) |
| Zumbis | Saem do chão dentro da cerca, sem parar, com a força, os tipos e o limite de vivos da onda atual. Valem dinheiro | N307-A, N355-A |
| Onda atual | Espera. Os zumbis dela que estavam fora da cerca voltam para a fila e aparecem depois. Na pausa, a contagem recomeça do início | N355-A; o resto é (proposto) |
| Eliminados | Voltam perto da torre, quando os 60 s acabam | N356-A; o lugar é (proposto) |
| Todos caídos | Fim de jogo | N356-A |
| Só resta de pé quem está fora (entrou no meio) | A cerca abre, a onda continua, e dá para tentar de novo | (proposto) |
| Fim | 3 raios descem pela torre em 3 s. O primeiro mata os zumbis de dentro, sem dinheiro. Com o último, o fantasma surge no meio. 7 s depois do primeiro raio, cai mais um, e o Fabiano toma o lugar do fantasma, em forma física | N357-A; os tempos são (proposto) |
| Luz piscando | Os raios vêm a cada 1,4 s, abaixo do limite de 3 clarões por segundo. Com a opção desligada, só se ouvem os trovões. A cerca se move, mas não pisca | (proposto) |
| Repetir | Só na próxima partida, depois de vencer o Fabiano | (proposto) |

O fantasma não aparece em outro lugar durante o cerco nem durante a luta.

### A luta contra o Fabiano (RF-35, v0.7.10; com o modelo, v0.7.11)

Começa logo depois do cerco, com a cerca ainda fechada. Ele tem 2,5 m e faíscas da torre em volta (X277-A), e o corpo avisa o que vem: abaixa antes de correr, levanta uma pedra antes de arremessar e bate as mãos no chão no choque. Desde a v0.7.12, cada golpe tem o seu som, e o escudo e as caixas de energia também (D81-A). As cenas curtas saíram do plano (D82-Ok).

| O quê | Valor | Decisão |
|---|---|---|
| Vida | 9.000, mais 6.000 por jogador extra, dividida em 3 fases iguais | N300-A, N308-A |
| Escudo | Enquanto está de pé, nada o fere. Cai por 15 s quando as 3 caixas de energia quebram e volta com 3 caixas novas | N301-A, N309-A |
| Caixas | 3, a uns 10 m da torre, em lugares sorteados e longe uma da outra. Vida de 400, mais 200 por jogador extra. Qualquer arma quebra | N364-A |
| Onde os tiros valem | A cabeça vale em dobro | N366-A |
| Andar | Vai atrás do jogador mais perto: 3,5, 4 e 4,5 m/s, por fase | N358-A |
| Tapa | 20 de dano em quem está colado nele (até 2 m), no máximo um por segundo | N360-A; o alcance é (proposto) |
| Golpes | Fase 1: corrida. Fase 2: também o arremesso. Fase 3: também o choque. Um a cada 5, 4 e 3 s, sem repetir o mesmo duas vezes seguidas | N359-A; o "sem repetir" é (proposto) |
| Fim de fase | O escudo volta na hora, com 3 caixas novas, e ele fica 3 s parado, soltando faíscas. A vida já tirada não volta | N365-A |
| Zumbis | Só comuns, com a força da onda: até 4 vivos, mais 1 por jogador extra, um a cada 4 s | N367-A |
| Eliminados | Voltam perto da torre no começo da fase seguinte e na vitória | N368-A |
| Todos caídos | Fim de jogo | N356-A |
| Só resta de pé quem está fora | A cerca abre e ele some. Dá para chamar de novo pela caixa | (proposto) |
| Barra | No alto da tela, "FABIANO", em 3 partes: azul com o escudo, vermelha quando os tiros valem. No começo, avisa "Quebre as 3 caixas de energia" | H74-A; o aviso é (proposto) |
| Vitória | R$ 5.000 e munição cheia para cada um. Os zumbis de dentro morrem, a cerca abre, as ondas continuam e o ônibus vem buscar o grupo. O corpo fica 5 s. Ele não volta na mesma partida | N312-A, D79-A; os 5 s são (proposto) |

Os golpes:

| Golpe | Dano | Como é | Como escapar |
|---|---|---|---|
| Corrida | 40 | Prepara 1 s e corre em linha reta a 12 m/s. Fere cada jogador uma vez (N310-A, N361-A) | Sair da frente: ele para de mirar no último 0,25 s. Se bate na torre ou na cerca, fica tonto 2 s |
| Arremesso | 25 | Um pedaço de pedra a 15 m/s, que acerta até 2 m da queda. Na fase 3, são 3 seguidos (N310-A, N362-A) | Sair do círculo laranja no chão |
| Choque | 35 | Círculos de 3 m brilham por 1,5 s: um embaixo de cada jogador e mais 3 sorteados (N310-A, N363-A) | Sair do círculo azul. Pular não adianta |

Detalhes (proposto):

- Acertar o Fabiano ou uma caixa não dá dinheiro: o prêmio vem na vitória. Os zumbis pagam como sempre.
- Todas as armas o ferem, também a régua e a torreta, e o grito de guerra aumenta o dano como nos zumbis. O Leitor a Laser não gruda nele: tira 60 a cada 0,25 s enquanto aponta.
- A corrida destrói a barreira da Infra. Andando, ele para e bate nela até quebrar.
- O limite de power-ups por onda recomeça na luta e a cada fase, para eles continuarem caindo (N302-A).

Os power-ups na luta (N311-A): a Fúria só dobra o dano, a Fotografia o para por 3 s (mas não o que ele já arremessou), e o Limpa Tudo só mata os zumbis.

**Luz piscando:** os avisos no chão só crescem, sem piscar. Com a opção desligada, o choque não mostra os raios em volta do círculo. (proposto)

### A fuga no ônibus (RF-36, E24-A, v0.7.12)

É o final do jogo. Com o Fabiano derrotado, o ônibus vem buscar o grupo na torre e sai da cidade.

| O quê | Como é | Decisão |
|---|---|---|
| Quando chega | 20 s depois da vitória. Se estava no meio de uma viagem, termina essa viagem antes | N313-A; terminar antes é (proposto) |
| De onde vem | É o mesmo ônibus da cidade: sai da parada em que está, entra no milharal, amassa as plantas por onde passa e para do lado de fora da cerca, ao norte da torre | E24-A; o lugar e o milho são (proposto) |
| Espera | O tempo que for. As ondas e os zumbis continuam normais | N313-A |
| Partida | 3 s depois de todos os que estão de pé entrarem. Quem quiser continuar jogando é só não embarcar | N303-A; os 3 s são (proposto) |
| Caídos e eliminados | Não impedem a partida, e também veem a vitória | (proposto) |
| Na saída | As portas fecham, ninguém mais se fere, e os zumbis que estavam dentro somem | (proposto) |
| Caminho | Pelo milharal até a estrada, pela rua do escritório, pelo portal da cidade e pelo túnel, onde a tela escurece | E24-A; o trajeto é (proposto) |
| Botões das paradas e painel | Não funcionam desde que ele parte para a torre: a luz fica vermelha | (proposto) |
| Todos caídos durante a espera | Fim de jogo, como sempre, e o ônibus volta para a parada do escritório | (proposto) |

**Textos na tela** (proposto): "O ônibus está vindo buscar vocês" e, com ele parado, "Entrem no ônibus para fugir da cidade · 1 de 3". A placa do ônibus mostra "DESTINO: LONGE DAQUI".

**A tela de vitória** (E24-A): "VOCÊS ESCAPARAM" (sozinho, "VOCÊ ESCAPOU"), a onda, o tempo da partida e uma linha por jogador, com abates, abates na cabeça, quedas, reanimações e dinheiro ganho, de quem abateu mais para quem abateu menos. Depois de 25 s, começa uma nova partida, da onda 1 (os números, a ordem e os 25 s são (proposto)).

As contas ficam em `game/core/keepsake_rules.gd`, `game/core/siege_rules.gd`, `game/core/fabiano_rules.gd`, `game/core/escape_rules.gd` e `game/core/tally.gd`, com testes no GUT.

## Mapa cinza (M1)

Desde a PES-37, o mapa cinza saiu do jogo, mas o arquivo fica para testes (W21-A).

Um galpão de **~40 × 40 m**, em blocos sem textura, para testar o movimento e a rede: caixas para pular, um corredor estreito, uma rampa, uma ladeira para testar o slide e 4 pontos de nascimento espalhados (W1-Ok). O mapa de verdade, a Referência Digital, chega no M4 (PES-37), montado em blocos a partir de um croqui do escritório feito pelo usuário, com móveis gerados por IA (W11-A). As fotos do escritório ficam fora do repositório (X20-A).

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

Desde a PES-27, o galpão é a sala inicial, e duas salas novas ficam a leste, atrás de portas pagas (W6-A):

```
 z=−20 ┌──────────────────J─────────┬──────J─────┐
       │ N1                     N2  │   Sala 1   │
       B                            ▯P1  Sprint ▮│
       │      Galpão (40 × 40)      │  16 × 20   │
       │      sala inicial          ├─────▯──────┤ z=0
       │                            │     P2     │
       │                            │   Sala 2   B
       │ N3                     N4  │  16 × 20   │
       │                            │  ▮ Caixa   │
 z=20  └────B──────────────J────────┴────────────┘
      x=−20                       x=21         x=37
```

Desde a PES-32, a caixa misteriosa fica na Sala 2, encostada no meio da parede sul (W12-A).

Desde a PES-28, as paredes de fora têm 6 entradas para os zumbis (W9-A): **J** é uma janela e **B** é um buraco na parede, cada uma com um pátio de 4 × 4 m do lado de fora (veja "Entradas e barricadas").

- Sem teto, com paredes de 6 m. A caixa de 1,5 m não dá para subir pulando, de propósito: testa o limite do pulo (X3-Ok).
- Cada jogador nasce no ponto da sua vaga (N1 a N4), olhando para o centro.
- Montado com **CSG**, as formas simples do Godot com colisão embutida (X1-A), em `game/world/test_map.tscn`.
- Desde o M2, o mapa também tem ~~os 4 pontos de surgimento dos zumbis (Z6-A)~~ (substituídos pelas entradas na PES-28) o mapa de caminhos dos zumbis (Z4-A). Veja "Zumbis de teste".
- No M3, o mapa ganha salas atrás de portas pagas e janelas com barricadas, e os zumbis passam a surgir do lado de fora delas (W4-A). Veja "Portas e barricadas". As salas e as portas chegaram na PES-27; as entradas, na PES-28.
- Um "sol" sem sombras, luz ambiente suave e 3 tons de cinza: chão, paredes e obstáculos (X2-A).

## A decidir nas próximas rodadas

~~Armas temáticas (PES-30, sem fase definida)~~ (no M5, E16-A); no M4, ~~os detalhes da caixa misteriosa (PES-32)~~ (decididos na rodada 29), ~~soltar a arma no chão (PES-39)~~ (decidido na rodada 30), ~~os detalhes dos power-ups (PES-33)~~ (decididos nas rodadas 33 e 34), ~~os detalhes dos personagens (PES-35)~~ (decididos a partir da rodada 40) e ~~a planta do mapa (PES-37)~~ (decidida nas rodadas 57 a 60); tipos de inimigos, armas novas, power-ups novos, máquina de melhorar a arma e sons (M5, rodada 87); andar de baixo e ônibus (M6); puzzles, gato guia e internet (M7, E17-B); puzzle secreto e Fabiano (M8); ~~direção artística (PES-50, sem fase definida)~~ (decidida nas rodadas 74 a 77, no M5).
