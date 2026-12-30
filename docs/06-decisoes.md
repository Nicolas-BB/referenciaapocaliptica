# 06 · Decisões

Todas as decisões tomadas com o usuário, com o código de cada rodada. Os códigos nunca são reaproveitados. Uma decisão revista fica riscada (`~~texto~~`), com a data e a nova decisão ao lado.

## Contexto (2026-12-11)

- O jogo é uma **brincadeira interna** da equipe da Referência Digital, para um desafio de "quem faz o melhor jogo". As pessoas reais citadas sabem e toparam.
- **Regra do desafio:** tudo gerado por IA. **Prazo:** nenhum.

## Rodada 1 · Escopo (2026-12-11)

| Código | Decisão |
|---|---|
| E1-A | A v1.0 é só a Referência Digital, completa: ondas, salas, barricadas, armas, caixa misteriosa, power-ups, gato guia e o Fabiano no final. ~~Ônibus e cidade ficam para depois~~ (revisto em 2026-12-16, ver E9-A) |
| E2 | Cooperativo na rede local (resposta livre do usuário) |
| E3-A | Exportar só para Windows |
| E4-A | Repositório público |
| E5-A | GDScript |
| E6-A | Rede desde o primeiro dia; o modo solo é um anfitrião sem ninguém conectado |
| E7-A | Servidor dedicado (sem tela) **e** "hospedar e jogar" |
| E8-B | Até 4 jogadores |

## Rodada 2 · Núcleo do jogo (2026-12-11)

| Código | Decisão |
|---|---|
| N1-B | Andar + correr com Shift, sem limite de fôlego |
| N2-B | Slide ao agachar correndo, e o pulo durante o slide mantém o impulso |
| N3-B | ~~Arma 2D na tela, com mira no botão direito (zoom + imagem "mirando")~~ (revisto em 2026-12-11, ver X9-A e X10-A) Mira no botão direito, com zoom; a arma é 3D |
| N4-A | Tiro instantâneo (hitscan) nas armas de fogo |
| N5-A | Ondas infinitas; o Fabiano e a fuga vêm pelo puzzle secreto |
| N6-A | Caído e reanimável; todos caídos (ou sozinho caído) = fim |
| N7 | Quem não é reanimado a tempo vira espectador até a próxima onda (decidido na revisão do PR #1) |

## Rodada 3 · Base (2026-12-11)

| Código | Decisão |
|---|---|
| Fases | Fases M0 a M6 aprovadas (tabela no [README](README.md)) |
| I1 | Nome do jogo: "Referência Apocalíptica"; repositório ~~`nbbrdev/referenciaapocaliptica`~~ `Nicolas-BB/referenciaapocaliptica` (revisto em 2026-12-11, ver R1-A) |
| R1-A | O repositório foi transferido da conta `nbbrdev` para a conta pessoal `Nicolas-BB` (2026-12-11) |
| I2-A | Sem licença: o código fica visível, sem permissão de reuso |
| I3-B | CI com formatação, lint, exportação de teste e testes automáticos das regras de cálculo (GUT) |
| I4-A | A release publicada pelo usuário gera o `.exe` e o anexa sozinha |

## Rodada 4 · Detalhes técnicos (2026-12-11)

| Código | Decisão |
|---|---|
| T1-B | Renderizador Compatibility, porque os PCs da empresa são fracos e poucos têm placa de vídeo |
| T2-A | Python local com gdtoolkit; o `gdformat` segue a regra do Prettier (só muda a forma) |
| T3-A | CodeQL só nos workflows + Dependabot nas actions |
| T4-Ok | Docs: `README`, `01-visao` a `06-decisoes`, sem arquivo de segurança |

## Rodada 5 · Projeto Godot base (2026-12-11)

| Código | Decisão |
|---|---|
| S1-A | Pastas por assunto (`game/core`, `game/network`, `game/player`, `game/world`, `game/ui`), com as regras puras em `game/core` |
| S2-A | GUT 9.7.1 copiado para `addons/gut/`, com autorização para os arquivos binários dele |
| S3-A | Regras padrão do `gdlint` |
| S4-A | Todos os arquivos de texto com fim de linha LF (`.gitattributes`) |

## Rodada 6 · CI (2026-12-11)

| Código | Decisão |
|---|---|
| C1-A | O CI baixa o Godot do GitHub oficial e guarda no cache só o necessário |
| C2-A | O `.exe` sai em um arquivo só, com o jogo embutido |
| C3-A | Nome do arquivo: `ReferenciaApocaliptica.exe` |

## Rodada 7 · Release (2026-12-11)

| Código | Decisão |
|---|---|
| V1-A | A release grava a versão no `.exe` (propriedades do arquivo) e no projeto (`config/version`), para saber qual versão cada colega tem |
| R2-B | O `pr-title.yml` usa o gatilho `pull_request`, porque o GitHub bloqueia o `pull_request_target` em repositórios públicos |

## Rodada 8 · M1, movimento e rede (2026-12-11)

| Código | Decisão |
|---|---|
| L1-A | Cada PC calcula o movimento do próprio jogador e avisa o servidor; o servidor continua mandando em todo o resto |
| K1-Ok | Teclas: W A S D, Shift corre, Espaço pula, Ctrl (ou C) agacha e faz o slide, Esc abre o menu e solta o mouse |
| K2-A | Agachar segurando a tecla |
| K3-A | Valores fixos no M1; a tela de opções fica para o M5 (RF-44) |
| M1-Ok | Valores iniciais do movimento, como "proposto" e a ajustar jogando (tabela no [03-mecanicas.md](03-mecanicas.md)). O código é da rodada; não confundir com a fase M1 |
| L2-Ok | Porta 7777 |
| L3-A | Entrar digitando o IP, que aparece na tela de quem hospeda; a lista automática de partidas vai para o Backlog (PES-15) |
| L4-Ok | Conexão recusada quando as versões são diferentes, com mensagem |
| L5-Ok | Jogador que sai some para os outros; servidor fechado leva todos ao menu com aviso |
| U1-Ok | Nome no menu, lembrado da última vez, flutuando sobre a cabeça |
| U2-C | Servidor dedicado pelo botão do menu (painel com IP, porta e conectados) e também sem janela (`--headless`); sem `.exe` de console |
| U3-A | Tela cheia sem bordas, alternando para janela com Alt+Enter |
| U4-Ok | Esc abre um menu com Voltar e Sair para o menu, sem pausar |
| W1-Ok | Mapa cinza: galpão de ~40 × 40 m com caixas, corredor, rampa, ladeira e 4 pontos de nascimento |
| D1-Ok | O M1 dividido em 6 issues, cada uma com seu PR (PES-9 a PES-14) |

## Rodada 9 · Mapa cinza e a Bia andando, PES-10 (2026-12-11)

| Código | Decisão |
|---|---|
| G1-A | Até a PES-11, o jogo usa o modo offline do Godot: é o servidor nº 1, sem abrir porta |
| G2-Ok | Cenas: `main` (partida, com o mapa, os jogadores e a "fábrica" `MultiplayerSpawner`), `world/test_map` e `player/player`; contas em `core/movement.gd` |
| P1-Ok | Cápsula de 1,8 m × 0,35 m; mouse a 0,1° por pixel; olhar até 89°; arrancar e parar em ~0,1 s; no ar, 30% da força do chão; subir até 45° |
| P2-A | Contas puras do movimento em `game/core/movement.gd`, com testes no GUT; sai o teste provisório |
| X1-A | Mapa cinza montado com CSG |
| X2-A | Um sol sem sombras, luz ambiente e 3 tons de cinza |
| X3-Ok | Planta do mapa cinza: galpão sem teto com paredes de 6 m, caixas de 0,5/1/1,5 m, corredor de 2 × 12 m, rampa de 20° até uma plataforma de 2 m, ladeira de 15 m a ~8° e um ponto de nascimento em cada canto |
| J1-B | Tela cheia só no `.exe`; pelo editor, o jogo abre em janela. Alt+Enter alterna nos dois |
| J2-Ok | Até o menu do Esc (PES-13), o Esc só solta o mouse, e um clique prende de novo |

## Rodada 10 · Hospedar e Entrar, PES-11 (2026-12-11)

| Código | Decisão |
|---|---|
| F1-A | O código da rede fica no autoload `Network` (`game/network/network.gd`), vivo o tempo todo |
| F2-A | A posição de cada Bia é enviada a cada quadro (60 vezes por segundo), sem suavização |
| F3-Ok | Ordem de entrada: conecta → entra na partida → avisa o servidor com o nome → o servidor cria a Bia na menor vaga livre |
| F4-A | Quem fecha o jogo some para os outros já na PES-11; "o servidor caiu" fica na PES-13 |
| F5-Ok | 5 s de espera ao entrar, depois a mensagem de erro |
| F6-A | O menu é uma camada por cima da partida: Hospedar ou Entrar só esconde o menu. Evita a "corrida" de o servidor mandar Bias para quem ainda não carregou a partida |
| H1-A | Menu com nome, Hospedar e jogar, IP + Entrar, Sair e linha de mensagens; o botão Servidor dedicado só aparece na PES-13 |
| H2-Ok | Mensagens do menu (tabela no [03-mecanicas.md](03-mecanicas.md)) |
| H3-A | O jogo lembra o nome e o último IP digitado |
| O1-Ok | Nome de 1 a 16 caracteres, sem espaços nas pontas; vazio vira "Jogador"; repetidos permitidos; o servidor também confere |
| O2-Ok | Vagas com ponto e cor: N1 ~~vermelho~~ roxo (revisto em 2026-12-14, ver N69-A), N2 azul, N3 verde, N4 amarelo; o servidor dá a menor vaga livre |
| O3-A | O nome sobre a cabeça aparece através das paredes |
| O4-Ok | Quem hospeda vê "Seu IP: ... · porta 7777" no canto superior esquerdo, só com endereços de rede local |
| Z1-Ok | Tela cheia e Alt+Enter no autoload `WindowMode` (`game/ui/window_mode.gd`), valendo em todas as telas |
| Z2-Ok | Regras puras do nome, da vaga e do IP de rede local em `game/core`, com testes no GUT |

## Rodada 11 · Movimento completo, PES-12 (2026-12-11)

| Código | Decisão |
|---|---|
| Q1-B | Correr só para a frente (incluindo as diagonais da frente); para trás e para os lados, 5 m/s |
| Q2-Ok | Agachada, a cápsula vai de 1,8 m para 1,2 m; não levanta se tiver algo em cima; a câmera desce e sobe em ~0,1 s |
| Q3-A | Pular agachada levanta e pula |
| Q4-Ok | O slide começa com Ctrl/C no chão, segurando Shift e acima de 5 m/s, com 0,5 s de intervalo; sai a 11 m/s e cai em linha reta até 2,5 m/s em 0,8 s (no plano); direção travada; soltar a tecla acaba o slide |
| Q5-B | Na descida, a gravidade empurra o slide (dura mais e pode ganhar velocidade). Números na Q10 |
| Q6-Ok | Pular no slide levanta e mantém a velocidade; no ar, as teclas só mudam a direção, sem frear; ao cair, volta à velocidade normal em ~0,1 s; dá para encadear |
| Q7-Ok | Os outros veem a cápsula baixa (1,2 m) e o nome desce junto; o "agachado" é enviado quando muda |
| Q8-B | O campo de visão abre +5° ao correr e no slide. Detalhes na Q11 |
| Q9-Ok | Regras novas em `game/core/movement.gd`, com testes no GUT |
| Q10-A | O slide tem um freio fixo (11 → 2,5 m/s em 0,8 s no plano), e a gravidade inteira do jogo (20 m/s²) soma na descida e subtrai na subida; termina a 2,5 m/s; máximo de 16 m/s |
| Q11-Ok | O campo de visão vai de 75° a 80° correndo para a frente no chão ou no slide; no ar, fica como estava; a mudança leva ~0,2 s |

## Rodada 12 · Servidor dedicado, versão, desconexões e menu do Esc, PES-13 (2026-12-11)

| Código | Decisão |
|---|---|
| A1-Ok | Painel do servidor dedicado com título, IP e porta, versão, "Jogadores (2 de 4)" com uma linha por jogador ("N1 · Bia") e o botão Fechar servidor; sem lista de acontecimentos. O botão Servidor dedicado fica entre Hospedar e jogar e o IP |
| A2-A | No servidor dedicado, o mapa fica carregado, com o desenho 3D desligado (pronto para os zumbis do M3) |
| A3-Ok | No servidor dedicado, as 4 vagas são dos colegas; o primeiro a entrar é o N1 |
| A4-Ok | Fechar servidor volta ao menu, e os jogadores recebem "A conexão com o servidor caiu" |
| B1-A | `ReferenciaApocaliptica.exe --headless` abre o servidor dedicado direto |
| B2-Ok | Sem janela, o terminal mostra a abertura (versão, IP e porta) e quem entra e sai; porta ocupada mostra o erro e fecha |
| L6-A | A versão é conferida na autenticação do Godot, antes de entrar na partida |
| L7-Ok | Sem número de versão, o jogo é a "versão de desenvolvimento"; dois jogos de desenvolvimento se conectam |
| L8-A | Voltar ao menu recarrega a partida inteira; a mensagem fica guardada no `Network`; quem sai por vontade própria volta sem mensagem |
| L9-Ok | Regras puras (versões, mensagem, linhas do painel) em `game/core`, com testes no GUT |
| U5-Ok | Menu do Esc com Voltar e Sair para o menu, por cima do jogo escurecido, sem título |
| U6-Ok | Com o menu do Esc aberto, a Bia ignora teclado e mouse (a gravidade continua); Esc de novo volta; o clique para prender o mouse (J2-Ok) sai |
| U7-A | Só para o anfitrião, o aviso "Você é o anfitrião: sair fecha a partida para todos." abaixo dos botões |

## Rodada 13 · Teste no escritório e release v0.1.0, PES-14 (2026-12-11)

| Código | Decisão |
|---|---|
| R3-A | Notas "Como jogar" completas: baixar e o aviso do Windows, mesma rede e versão, os três jeitos de começar, o Firewall e os controles. Entram na `main` antes da release |
| R4-A | O servidor sem janela (`--headless`) fica só nos docs, fora das notas |
| Y1-A | A v0.1.0 é publicada antes do teste no escritório, e o teste usa o `.exe` da release; problema achado vira uma v0.1.1 |
| Y2-A | O roteiro do teste no escritório fica na issue PES-14 |
| Y3-Ok | O PR que fecha o M1 vem depois do teste no escritório; antes da release, só o PR das notas |
| R5-Ok | O agente cria as releases (e as tags) deste projeto, sempre depois do OK do usuário. Exceção à regra global "releases só pelo usuário" |

**Fechamento do M1 (2026-12-11):** a release v0.1.0 foi criada pelo agente, com autorização expressa do usuário. No teste no escritório, com o `.exe` da v0.1.0, o jogo funcionou na rede real, e tudo estava ok (RF-13).

## Rodada 14 · M2, combate (2026-12-11)

| Código | Decisão |
|---|---|
| D2-Ok | O M2 em 6 issues, cada uma com seu PR: docs (PES-16) → zumbi que persegue (PES-17) → pistola (PES-18) → zumbi ataca e vida do jogador (PES-19) → cair, reanimar e fim de jogo (PES-20) → teste e release v0.2.0 (PES-21) |
| L10-A | O servidor decide se o tiro acertou; o efeito aparece na hora em quem atirou, e só o dano espera o servidor |
| N8-A | Sem fogo amigo: o tiro atravessa os colegas, sem dano |
| K4-Ok | Atirar no botão esquerdo, mirar segurando o botão direito, recarregar no R, interagir (reanimar) segurando E |
| N9-A | No M2, quem não é reanimado a tempo fica espectador até o fim da partida (câmera num colega vivo); no M3, volta na próxima onda (detalhado em 2026-12-11 pela N22-A: volta no fim da onda) |
| N10-A | No fim de jogo, "FIM DE JOGO" por alguns segundos e a partida recomeça no mesmo servidor, sem desconectar ninguém |
| W2-A | ~~No M2, o servidor mantém um número fixo de zumbis vivos; quando um morre, outro surge depois de alguns segundos num ponto perto das paredes~~ (substituído em 2026-12-11 pelas ondas, ver N19-A e a rodada 22) |
| X4-Ok | Visual provisório até o M4: zumbi como cápsula verde-escura; ~~pistola em 2D de retângulos cinza (no centro, mirando)~~ (revisto em 2026-12-11, ver X10-A: pistola 3D de caixas); cruz no centro da tela e "x" ao acertar |
| Z3-Ok | As contas do combate em `game/core`, com testes no GUT |

## Rodada 15 · PES-17, zumbi que persegue (2026-12-11)

| Código | Decisão |
|---|---|
| Z4-A | Mapa de caminhos (navmesh) calculado pelo servidor quando a partida abre; cada zumbi tem um guia de caminho. O zumbi não pula nem escala |
| Z9-B | ~~Velocidade do zumbi: 4 m/s (proposto)~~ (revisto em 2026-12-14, ver X49) |
| Z11-A | O zumbi colide com paredes, com as Bias ~~e com outros zumbis~~ (revisto em 2026-12-29, ver N314-Ok) |
| Z12-A | O zumbi para a ~1 m do alvo, de frente para ele; o ataque fica para a PES-19 (feito na rodada 17) |
| Z10-A | Alvo: o jogador mais perto em linha reta, no mapa inteiro, reavaliado a cada 0,5 s |
| Z5-B | ~~6 zumbis vivos ao mesmo tempo (proposto)~~ (revisto em 2026-12-11, ver Z24-A) |
| Z6-A | 4 pontos de surgimento, um no meio de cada parede do mapa cinza, a 2 m dela |
| Z7-A | O ponto é sorteado entre os que estão a mais de 10 m de todos os jogadores; se nenhum estiver, o mais longe |
| Z8-B | ~~No começo, um zumbi por segundo até completar; depois que um morre, outro surge em 3 s~~ (revisto em 2026-12-11, ver Z25-A) |
| A5-A | Os zumbis só existem com pelo menos 1 jogador na partida; quando o último sai, somem todos |
| L11-A | O servidor envia posição e rotação dos zumbis a cada quadro, sem suavização (como F2-A) |
| F7-A | Zumbi em `game/zombie/`, o diretor (`horde.gd`) só no servidor, as regras em `game/core/zombie_rules.gd`; nós `Zombies`, `ZombieSpawner` e `Horde` na partida |
| Z13-A | Mapa de caminhos com alturas de 0,05 m (em vez de 0,25 m), degrau máximo de 0,1 m e 0,5 m de folga das paredes. Corrige o zumbi que empacava na lateral da ladeira |
| X5-A | ~~Zumbis e personagens com um desenho para cada lado (frente, esquerda, direita e costas), escolhido pelo ângulo. Revê o "sempre virados para a câmera" do 05. Espelhar a lateral fica para a rodada de arte do M4~~ (revisto em 2026-12-11, ver X9-A: modelos 3D) |
| X6-A | ~~Os desenhos por lado valem também para as Bias~~ (revisto em 2026-12-11, ver X9-A) |
| Z14-A | Andando, o zumbi fica virado para onde anda; parado perto do alvo, de frente para ele |

## Rodada 16 · PES-18, pistola e troca para 3D (2026-12-11)

| Código | Decisão |
|---|---|
| X9-A | O jogo deixa de ser 2.5D: personagens, zumbis, armas, objetos e cenário em modelos 3D leves (poucos polígonos, texturas pequenas, RNF-01); só a interface em 2D. Ferramenta de IA para 3D e animação na rodada de arte do M4, com o risco do esqueleto e das animações. Revê o 2.5D da visão, N3-B, X5-A, X6-A, RF-15 e RF-25 |
| X10-A | Pistola provisória 3D de caixas cinza presa à câmera, no canto inferior direito; mirando, desliza para o centro em 0,15 s. Recuo e clarão amarelo ao atirar; desce e volta na recarga. Cruz, "x" de acerto (branco no corpo, vermelho na cabeça) e número da munição em 2D |
| X8-A | Os colegas não veem a sua pistola no M2 |
| D3-A | A troca para 3D é registrada no PR da PES-18 |
| G3-B | Zumbi com 100 de vida; pistola com 25 de dano (4 tiros no corpo, 2 na cabeça) |
| G4-A | Cabeça: ~~o tiro pegou acima de 1,5 m da cápsula~~ (revisto em 2026-12-14, ver X52-A: o tiro pegou na esfera da cabeça); dano em dobro |
| G5-A | Um tiro por clique, com intervalo mínimo de 0,15 s |
| G6-A | Pente de 12, reserva infinita no M2, recarga de 1,5 s. Clicar com o pente vazio recarrega; R com o pente cheio não faz nada; não atira durante a recarga |
| G7-A | Sem mirar, cone de 1,5°; mirando, exato no centro. Andar e pular não mudam a precisão |
| G8-A | Mirar leva o campo de visão de 75° a 60° em 0,15 s, deixa o mouse ×0,8 e impede correr (anda a 5 m/s) |
| Z15-A | ~~O zumbi some na hora ao morrer~~ (revisto em 2026-12-14, ver N57-B); ~~outro surge em 3 s~~ (revisto em 2026-12-11, ver Z25-A) |
| L12-A | O servidor só confere se o tiro veio do dono da Bia; munição, cadência e precisão ficam no PC de quem atira |
| F8-A | Regras em `game/core/weapon_rules.gd`; pistola em `game/player/pistol.tscn`, presa à câmera; vida no zumbi; teclas `shoot`, `aim` e `reload`; camadas de física `world`, `players` e `zombies` |

## Rodada 17 · PES-19, golpe do zumbi e vida da Bia (2026-12-11)

| Código | Decisão |
|---|---|
| Z16-A | Golpe de 25 de dano, a cada 1 s; o primeiro sai 0,5 s depois de o zumbi chegar ao alcance (proposto) |
| Z17-A | Alcance de até 1,5 m na horizontal e até 1,2 m de diferença de altura; o zumbi golpeia só o alvo que persegue |
| X11-A | ~~Ao golpear, a cápsula do zumbi inclina para a frente e volta em 0,2 s, para todos~~ (substituído em 2026-12-14 pela animação de golpe, ver N57-B) |
| B3-A | Vida da Bia: 100; depois de 4 s sem levar dano, recupera 25 por segundo até 100 (proposto) |
| H4-A | Barra vermelha de 200 × 16 px no canto inferior esquerdo, com o número dentro |
| H5-A | Ao levar dano, a tela inteira pisca num vermelho transparente que some em 0,3 s |
| N11-A | ~~Até a PES-20, com a vida zerada a Bia continua jogando, com o aviso "Sem vida (cair chega na PES-20)"; a vida volta sozinha~~ (substituído em 2026-12-11 pela rodada 18: a Bia cai) |
| L13-A | A vida vai por um `MultiplayerSynchronizer` próprio, que pertence ao servidor e envia só quando muda |
| F9-A | Regras em `game/core/health_rules.gd`, com testes; vida em `game/player/health.tscn` e `health.gd`, uma peça da Bia; golpe no `zombie.gd` |
| W3-Ok | Observação do usuário: os zumbis não começam fortes. O jogo terá progressão (variedade de zumbis e armas, mais zumbis por onda, mais dano, mais vida etc.) no M3 e no M5; os números do M2 são o ponto de partida |

## Rodada 18 · PES-20, cair, reanimar, espectador e fim de jogo (2026-12-11)

| Código | Decisão |
|---|---|
| N12-A | A caída fica parada no chão; gira a câmera, atira, mira e recarrega como de pé, mas não anda, não pula e não agacha |
| Z18-A | Os zumbis ignoram a caída e vão atrás do colega em pé mais perto |
| X12-A | Para os colegas, a cápsula da caída fica deitada; a câmera dela desce para 0,4 m; ela não esbarra em zumbis nem em colegas, só no mapa; o nome fica vermelho com "(caída)", visível através das paredes |
| N13-B | 30 s no chão até virar espectador (proposto); o relógio para enquanto alguém reanima |
| N14-A | Reanimar: segurar E por 3 s a até 2 m da caída, sem mirar (proposto); quem reanima pode girar e atirar; soltar o E ou se afastar zera o progresso |
| B4-B | Volta com 50 de vida (proposto); dá para cair e ser reanimada quantas vezes acontecer no M2 |
| N15-A | Espectador com a câmera 3 m atrás e 1,5 m acima de um colega em pé; o clique esquerdo troca de colega; a cápsula do espectador some para os outros |
| N16-A | Tela de fim com "FIM DE JOGO" e "Recomeçando em 5"; a onda alcançada entra no M3 |
| N17-A | Quando todos caem, os zumbis somem na hora; a tela fica 5 s, com todos parados; depois, todos voltam de pé às vagas, com vida 100 e pente cheio, e os zumbis recomeçam do zero |
| L14-A | Estado (em pé, caída, espectador), relógio do chão e progresso da reanimação na peça `Health`, do servidor, enviados quando mudam; "segurando E" pelo carteiro da Bia; no recomeço, um recado (RPC) do servidor manda cada dono voltar à vaga |
| F10-A | Regras em `game/core/down_rules.gd`, com testes; estado em `health.gd`; câmera do espectador dentro da Bia; tela de fim em `game/ui/game_over.tscn`, na partida |
| H6-A | Textos: "Você caiu! Espere um colega · 0:30", "Bia está te reanimando" (com barra), "Segure E para reanimar Carlos", "Reanimando Carlos" (com barra), "Espectador · seguindo Carlos · clique para trocar", "FIM DE JOGO" e "Recomeçando em 5". Sai o aviso "Sem vida" da N11-A |

Consequências apresentadas ao usuário, sem objeção: caída e espectador não recuperam vida; sozinho (ou com uma pessoa só no servidor dedicado), cair é fim de jogo; se o último em pé sai da partida, também é fim de jogo; quem entra no meio da partida chega em pé.

## Rodada 19 · PES-22, zumbi empacado perto da ladeira (2026-12-11)

| Código | Decisão |
|---|---|
| D4-A | Corrigir o zumbi que empaca perto da ladeira ainda no M2, antes da release v0.2.0 |
| Z19-A | ~~Baixar o degrau máximo do mapa de caminhos de 0,1 m para 0,05 m~~ (revisto em 2026-12-11 pela Z20-A: sozinho, quebrava o caminho pela rampa até a plataforma) |
| Z20-A | O degrau máximo continua em 0,1 m (Z13-A); o zumbi passa para o próximo ponto da rota a 0,3 m dele, não a 1 m, e para de cortar a curva perto da lateral da ladeira |

## Rodada 20 · PES-21, teste do combate e release v0.2.0 (2026-12-11)

| Código | Decisão |
|---|---|
| Y4-A | Mesma ordem da v0.1.0: PR das notas, release v0.2.0, teste em grupo com o `.exe` da release (problema achado vira uma v0.2.1) e PR de fechamento do M2 |
| R6-B | As notas "Como jogar" ganham os controles do combate (atirar, mirar, recarregar, reanimar) e uma seção curta "Sobreviver", antes de "Controles" |
| Y5-Ok | O roteiro do teste em grupo fica na issue PES-21, com o notebook como servidor dedicado; cobre também o teste com janela das PES-20 e PES-22 |
| Y6-A | O PR que fecha o M2 vem depois do teste em grupo (M2 "Concluída" no README, resultado do teste no 06, fase atual do `CLAUDE.md` passando para o M3) |

**Fechamento do M2 (2026-12-11):** a release v0.2.0 foi criada pelo agente depois do OK do usuário (R5-Ok). No teste em grupo, com o `.exe` da v0.2.0 e o roteiro da PES-21, tudo estava ok: pistola, zumbis, golpe e vida, cair e reanimar, espectador e fim de jogo.

## Rodada 21 · M3, ondas e dinheiro (2026-12-11)

| Código | Decisão |
|---|---|
| D5-A | O M3 em 7 issues, cada uma com seu PR: docs (PES-23) → ondas (PES-24) → dinheiro (PES-25) → armas na parede (PES-26) → portas pagas (PES-27) → barricadas (PES-28) → teste e release v0.3.0 (PES-29) |
| W4-A | O mapa cinza é ampliado: o galpão vira a sala inicial, salas novas ficam atrás de portas pagas, e as paredes de fora ganham janelas com barricadas, com os zumbis surgindo do lado de fora. A planta fica para as issues de portas e de barricadas |
| N18-A | Cada jogador tem o seu dinheiro; quem acerta ganha, e quem abre a porta paga |
| N19-A | Cada onda tem um total de zumbis, que surgem aos poucos, com um limite de vivos ao mesmo tempo; acaba quando o último morre; depois, uma pausa curta, e a onda seguinte tem mais zumbis, com mais vida |
| G9-A | Até 2 armas por jogador (a pistola do começo + 1 comprada); comprar com as duas cheias troca a arma da mão (complementado em 2026-12-12 pela N39 e pela rodada 30: a arma da mão cai no chão); 1, 2 e a roda do mouse trocam de arma; 2 armas novas na parede (ex.: espingarda e fuzil automático), com visual provisório de caixas; a munição de reserva passa a acabar e é comprada na mesma parede |
| K5-A | Comprar com um toque no E, perto da arma ou da porta, com um texto como "E: comprar Espingarda · 500"; segurar o E continua para reanimar e reconstruir |
| L15-A | O servidor decide o dinheiro, as compras, as portas e as barricadas e guarda quais armas cada jogador tem (o dano depende da arma); munição e ritmo de tiro continuam no PC de quem atira (L12-A) |
| H7-A | Textos simples na tela, no estilo atual (dinheiro, "Onda N", texto de compra); a tela final continua no M5 (RF-31) |
| Z21-A | Impedir que um zumbi surja em cima de outro entra na issue das ondas |
| F11-A | Regras puras em `game/core/` (ex.: `wave_rules.gd`, `money_rules.gd`), com testes no GUT, como a Z3-Ok |

## Rodada 22 · PES-24, ondas infinitas (2026-12-11)

| Código | Decisão |
|---|---|
| Z22-A | Onda 1 com 6 zumbis (1 jogador), mais 3 a cada onda (proposto) |
| Z23-A | Com mais jogadores, o total da onda vezes 1,5 (2 jogadores), 2 (3) e 2,5 (4), arredondado para baixo (proposto) |
| Z24-A | Limite de vivos: 6, mais 2 por jogador a mais (12 com 4) (proposto). Revê a Z5-B |
| Z25-A | Um zumbi por segundo, quando há vaga; sai a espera de 3 s depois de uma morte. Revê a Z8-B |
| Z26-A | Vida do zumbi: 100 na onda 1, mais 20 a cada onda (proposto) |
| Z27-A | Velocidade fixa ~~de 4 m/s~~ em todas as ondas (Z9-B; o valor foi revisto em 2026-12-14, ver X49) |
| N20-A | Pausa de 10 s entre as ondas e também antes da onda 1 (proposto) |
| N21-A | Quem está caído no fim da onda continua caído, com o relógio correndo |
| N22-A | O espectador volta no fim da onda, em pé, com vida 100 e pente cheio, na sua vaga |
| H8-A | "Onda 3" no canto superior direito, 28 px, branca com contorno; "Próxima onda em 10" no centro de cima durante a pausa; linha "Onda 3" no painel do servidor dedicado |
| H9-A | Tela de fim: "FIM DE JOGO", "Vocês chegaram à onda 7" e "Recomeçando em 5"; o recomeço volta à onda 1 |
| Z28-A | Um ponto de surgimento com um zumbi a menos de 1 m conta como ocupado; o sorteio é entre os livres; com todos ocupados, tenta de novo no quadro seguinte |
| F12-A | As ondas ficam no próprio diretor (`Horde`); as contas em `game/core/wave_rules.gd`, com testes; o carteiro do diretor envia a onda e a pausa; saem `ALIVE_COUNT` e `RESPAWN_DELAY` do `zombie_rules.gd` |

## Rodada 23 · PES-25, dinheiro por acerto e por abate (2026-12-11)

| Código | Decisão |
|---|---|
| G10-A | Acerto: 10; o tiro que mata paga o abate no lugar do acerto: 50 no corpo, 80 na cabeça (proposto) |
| G11-A | Cada jogador começa com 500 (proposto) |
| N23-A | O abate vai para quem deu o tiro que zerou a vida |
| N24-A | A caída também ganha dinheiro com os tiros |
| N25-A | No fim de jogo, todos voltam ao dinheiro inicial |
| N26-A | Quem entra no meio da partida começa com o dinheiro inicial; quem sai e volta também |
| N27-A | Cair não custa dinheiro |
| H10-A | "R$ 1.250", com ponto nos milhares, no canto inferior esquerdo, logo acima da barra de vida; 24 px, verde-claro com contorno preto |
| H11-A | Ao ganhar, "+50" ao lado do valor por 1 s |
| H12-A | No M3, cada um vê só o seu dinheiro; o painel do servidor dedicado não muda |
| F13-A | Peça `Wallet` da Bia (`game/player/wallet.tscn`), do servidor, com carteiro próprio que envia o valor quando muda; contas em `game/core/money_rules.gd`, com testes; o `take_damage` do zumbi responde se matou |

## Rodada 24 · PES-26, armas compradas na parede (2026-12-11)

| Código | Decisão |
|---|---|
| D6-A | A PES-26 em 2 PRs: primeiro renomear a pistola para `Gun` (só nomes), depois as armas |
| G12-A | Daily, espingarda: 8 bolinhas de 15 (cabeça 30), 0,8 s entre tiros, pente 6, reserva 30, recarga 2,5 s, precisão de 6° sem mirar e 4° mirando (proposto) |
| G13-A | Sprint, fuzil automático: 30 (cabeça 60), 0,1 s entre tiros segurando o botão, pente 30, reserva 120, recarga 2,0 s, precisão de 2,5° sem mirar e exata mirando (proposto) |
| N28-A | A reserva da pistola continua infinita |
| G14-A | Daily a R$ 750 (munição R$ 300); Sprint a R$ 1.250 (munição R$ 500); comprar munição enche o pente e a reserva; com tudo cheio, o E não faz nada (proposto) |
| N29-A | Cada zumbi paga uma vez por tiro, mesmo atingido por várias bolinhas; conta como cabeça se alguma bolinha pegou na cabeça |
| N30-A | 1 e 2 escolhem a vaga, e a roda do mouse alterna; a troca leva 0,4 s, sem atirar, e cancela a recarga (proposto) |
| N31-A | A caída fica com a arma da mão; o espectador volta com as suas armas e toda a munição cheia; no fim de jogo e para quem entra no meio, só a pistola |
| W5-A | Daily na parede norte, em (−10, −20); Sprint na parede leste, em (20, 8) |
| X13-A | Placa escura de 1,2 × 0,6 m com o modelo de caixas da arma; os colegas não veem a arma na mão (como a X8-A) |
| K6-A | Compra a até 1,5 m da placa, sem precisar olhar; uma colega caída ao alcance tem prioridade, e o E reanima (proposto) |
| H13-A | "E: comprar Daily · R$ 750" e "E: munição da Daily · R$ 300", em vermelho sem dinheiro; "Munição cheia" com tudo cheio |
| H14-A | "Daily · 6 / 30" e "Pistola · 12 / ∞" no canto inferior direito, com a reserva em vermelho quando zera |
| F14-A | A peça `Gun` cuida de todas as armas, com os valores num dicionário em `game/core/weapon_rules.gd`; modelos 3D em `game/player/models/`; a placa em `game/world/wall_weapon.tscn`; o servidor guarda as armas de cada jogador e vende pela `Wallet` |
| G15-A | A arma que acumula tarefas no zumbi até ele explodir e as próximas ideias do time ficam na issue de Backlog PES-30, "Armas temáticas (ideias do time)" |

## Rodada 25 · PES-27, portas pagas e salas novas (2026-12-12)

| Código | Decisão |
|---|---|
| D7-A | A PES-27 em 1 PR, com o mapa e as portas juntos |
| W6-A | Duas salas em sequência, vazias, com paredes de 6 m: a Sala 1 (16 × 20) a leste do galpão, pela porta P1, e a Sala 2 (16 × 20) ao sul dela, pela porta P2 |
| W7-B | A Sprint vai para a parede do fundo da Sala 1, de frente para a P1. Revê o lugar da W5-A |
| G16-A | P1 a R$ 750, P2 a R$ 1.000 (proposto) |
| Z29-A | 1 ponto de surgimento por sala, no canto oposto à porta, que só vale depois que a sala abre; vira janela na PES-28 |
| X14-B | Porta de 3 × 3 m, marrom-madeira; sobe por dentro da parede em 0,5 s, com a passagem livre na hora; quem entra no meio já encontra aberta, sem a subida (proposto) |
| K7-A | Abrir com um toque no E a até 2 m do meio da porta, sem precisar olhar, só em pé; uma colega caída ao alcance tem prioridade (proposto) |
| H15-A | "E: abrir porta · R$ 750", em vermelho sem dinheiro; aberta, sem texto |
| N32-A | No fim de jogo, as portas fecham de novo |
| F15-A | A porta cuida de si (`game/world/door.tscn`, `Door`): texto e pedido no PC do jogador, conferência e abertura no servidor, carteiro com "aberta"; o diretor refaz o mapa de caminhos e liga o ponto da sala; contas em `game/core/door_rules.gd`; preço como valor de cada porta no mapa |

## Rodada 26 · PES-28, barricadas nas janelas (2026-12-12)

| Código | Decisão |
|---|---|
| D8-B | A PES-28 em 2 PRs: o primeiro com as entradas e os zumbis vindo de fora, pelas aberturas livres; o segundo com as tábuas, a reconstrução e o dinheiro |
| W8-A | Uma regra só para todas as entradas, com 2 visuais: a janela (com moldura) e o buraco na parede (sem moldura) |
| W9-A | 6 entradas: no galpão, janela N (6, −20), janela S (8, 20), buraco O (−20, −8) e buraco S (−14, 20); na Sala 1, janela N (29, −20); na Sala 2, buraco L (37, 10). As das salas só valem com a porta aberta. Os 4 pontos de dentro saem: substitui a Z6-A e o ponto das salas da Z29-A |
| W10-A | Do lado de fora, um pátio de 4 × 4 m de chão escuro; o zumbi surge a 3 m da parede; uma barreira invisível na abertura segura os jogadores |
| Z30-A | O zumbi anda até a barricada e só arranca tábuas, sem golpear quem está do outro lado; passa quando não sobra tábua |
| Z31-A | Cada zumbi arranca no seu ritmo: 2 na mesma entrada arrancam mais rápido |
| G17-A | 5 tábuas; o zumbi arranca 1 a cada 1,5 s; a Bia reconstrói 1 a cada 1 s (proposto) |
| N33-A | O tiro atravessa as tábuas |
| K8-A | Reconstruir segurando o E a até 1,5 m, do lado de dentro, só em pé; uma colega caída ao alcance tem prioridade, e o E reanima (proposto) |
| G18-A | R$ 10 por tábua, até R$ 100 por onda para cada jogador (proposto) |
| H16-A | "Segure E para reconstruir · 2/5" |
| N34-A | Na partida nova, as barricadas voltam inteiras |
| X15-A | Janela de 1,6 × 2,2 m com moldura; buraco de 1,4 × 2,2 m sem moldura (proposto) |
| F16-A | A entrada cuida de si (`game/world/barricade.tscn`, `Barricade`); o zumbi ganha o estado "lá fora"; a reconstrução usa o "segurando E" (`reviving`) que já é enviado; camadas novas de física para as barricadas e para a barreira das Bias; contas em `game/core/barricade_rules.gd` |

## Rodada 27 · PES-29, teste das ondas e release v0.3.0 (2026-12-12)

| Código | Decisão |
|---|---|
| Y7-A | Mesma ordem da v0.2.0: PR das notas, release v0.3.0, teste em grupo com o `.exe` da release (problema achado vira uma v0.3.1) e PR de fechamento do M3 |
| R7-A | As notas "Como jogar" ganham a seção "Sobreviver" reescrita (zumbis vindo de fora, espectador voltando na onda seguinte, onda no fim de jogo), uma seção "Ondas e dinheiro" e os controles de trocar de arma, comprar e reconstruir. Sem preços: eles aparecem na tela e mudam com o equilíbrio do jogo |
| Y8-Ok | O roteiro do teste em grupo fica na issue PES-29, com o notebook como servidor dedicado; cobre também o teste com janela das PES-24 a PES-28 |
| Y9-A | O PR que fecha o M3 vem depois do teste em grupo (M3 "Concluída" no README, resultado do teste no 06, fase atual do `CLAUDE.md` passando para o M4); os itens "Teste com janela" das PES-24 a PES-28 são marcados pelo resultado do teste |

**Fechamento do M3 (2026-12-12):** a release v0.3.0 foi criada pelo agente depois do OK do usuário (R5-Ok). No teste em grupo, com o `.exe` da v0.3.0 e o roteiro da PES-29, tudo estava ok: ondas, dinheiro, armas na parede, portas, barricadas e entrar no meio.

## Rodada 28 · M4, Referência Digital (2026-12-12)

| Código | Decisão |
|---|---|
| D9-A | O M4 em 8 issues, cada uma com seu PR: docs (PES-31) → caixa misteriosa (PES-32) → power-ups (PES-33) → teste da ferramenta de arte, com um zumbi animado no jogo (PES-34) → personagens e zumbis (PES-35) → armas em 3D (PES-36) → mapa da Referência Digital (PES-37) → teste e release v0.4.0 (PES-38). As mecânicas vêm primeiro, no mapa cinza |
| X16 | ~~A ferramenta de IA dos modelos 3D fica a decidir~~ (decidido em 2026-12-14, ver X16-Ok) |
| X16b-Ok | A ferramenta é escolhida no começo do teste de arte: ~~o usuário gera o mesmo zumbi na Meshy e na Tripo, e o resultado é comparado no jogo~~ (revisto em 2026-12-14, ver X38-Ok) |
| X17-A | O usuário gera os modelos no site da ferramenta, com prompts escritos pelo agente, e salva o `.glb` em `assets/`; o agente importa e liga no jogo. Os `.glb` vão direto no git, até 5 MB cada; a citação pedida pela licença entra nas notas da release e no README |
| X18-Ok | Personagem ou zumbi com até 10 mil triângulos e textura de 1024 px; arma ou móvel com até 3 mil triângulos e textura de 512 px (proposto) |
| X19-B | 4 personagens diferentes, colegas do time. Resolve a pendência dos personagens do M1 |
| X22-A | A Bia é um dos 4, com mais 3 colegas |
| X23-B | Cada jogador escolhe o personagem no menu, antes de entrar; a regra para dois jogadores com o mesmo personagem fica para a PES-35 (decidida em 2026-12-14, ver N60-A) |
| X24 | O usuário confirma que todos os colegas estão de acordo em aparecer no jogo; os 3 nomes entram na PES-35 (ver U9-A) |
| X20-A | Fotos nunca entram no repositório nem nos docs; os personagens são gerados a partir de descrições em texto, ~~num estilo de desenho~~ (revisto em 2026-12-14, ver X62-B), sem enviar fotos à ferramenta (foto só com o OK da pessoa); as fotos do escritório servem só para descrever o espaço |
| W11-A | O mapa é montado em blocos, como o mapa cinza, a partir de um croqui do escritório feito pelo usuário, com as cores do escritório; os móveis são modelos gerados por IA, repetidos; textura nas paredes fica para depois |
| N35-B | A caixa misteriosa sorteia entre as armas que já existem (Daily e Sprint); armas novas chegam no M5 (RF-29) |
| N36-B | 5 power-ups, que valem para o grupo todo: explosão que mata todos os zumbis, conserto de todas as barricadas, munição cheia, dinheiro em dobro e abate com 1 tiro, esses dois por alguns segundos. Nomes próprios, sem nada do Call of Duty |
| L16-Ok | O servidor decide o sorteio da caixa, a queda dos power-ups e quem pega cada um (como a L15-A); as animações são escolhidas em cada PC a partir do que já chega pela rede (o zumbi ganhou o valor "morto", ver L21-Ok) |
| X21-A | Os colegas veem a arma na mão dos outros; a arma da mão passa a ir pela rede, só quando muda. Vale a partir do M4; a X8-A e a X13-A valeram para o M2 e o M3 |

## Rodada 29 · Caixa misteriosa, PES-32 (2026-12-12)

| Código | Decisão |
|---|---|
| N37-A | A caixa custa R$ 950, entre a Daily (R$ 750) e a Sprint (R$ 1.250) |
| N38-B | O sorteio é sempre entre a Daily e a Sprint; se sair uma arma que quem pega já tem, ela enche a munição dessa arma |
| N39 | Com as duas vagas cheias, a arma nova substitui a da mão, e a da mão cai no chão |
| N40-A | Soltar a arma no chão vira uma issue própria no M4 (PES-39), para a parede e a caixa juntas. Até lá, a arma da mão some, como na parede (G9-A). O M4 passa a ter 9 issues |
| K9-B | Dois toques: um toque no E paga e começa o sorteio; depois, outro toque no E pega a arma que flutua sobre a caixa. Até 1,5 m, como na parede; uma colega caída ao alcance tem prioridade; uma compra por vez |
| K10-A | O sorteio dura 3 s, e a arma fica 8 s esperando quem a pegue |
| K11-B | Qualquer jogador pode pegar a arma sorteada, não só quem pagou |
| K12-A | Se ninguém pegar em 8 s, a arma some, o dinheiro não volta e a caixa fica livre |
| H17-Ok | Visual provisório: uma caixa de blocos escuros; no sorteio, a Daily e a Sprint se alternam acima dela, cada vez mais devagar, e param na que saiu. Cada PC anima; o servidor só avisa o começo, quem pagou e a arma |
| H18-Ok | Textos: "E: caixa misteriosa · R$ 950" (vermelho sem dinheiro); durante o sorteio, "Sorteando..." para quem pagou e "Caixa ocupada" para os outros |
| H19-Ok | Com a arma esperando: "E: pegar Sprint" (ou Daily); "E: munição da Daily" para quem já tem a arma; sem contagem na tela, a arma pisca nos últimos 2 s (respondido "A") |
| W12-A | No mapa cinza, a caixa fica na Sala 2, encostada no meio da parede sul |
| W13-A | A caixa não muda de lugar no M4; a ideia volta no mapa de verdade (PES-37) |
| F17-Ok | Regras em `game/core/box_rules.gd`, com testes; a caixa em `game/world/mystery_box.tscn`; a compra e o pegar na `Gun` (`gun.gd`), que já guarda as armas de cada jogador |

## Rodada 30 · Soltar a arma no chão, PES-39 (2026-12-12)

| Código | Decisão |
|---|---|
| N41-A | Qualquer jogador pode pegar a arma do chão |
| N42-A | A arma fica 30 s no chão, piscando nos últimos 3 s, e some; numa partida nova, as armas do chão somem |
| N43-A | A arma caída guarda o pente e a reserva que tinha; o PC do dono informa a munição da arma da mão no pedido de compra |
| N44-A | A pistola cai como qualquer arma, com a reserva infinita |
| N45-A | Não dá para pegar do chão uma arma que você já tem: "Você já tem a Daily" |
| N46-A | Pegar do chão com as duas vagas cheias troca: a arma do chão vai para a mão, e a da mão cai |
| K13-Ok | Pegar com um toque no E a até 1,5 m, em pé; uma colega caída ao alcance tem prioridade; entre placa, caixa e arma caída ao alcance, vale a mais perto |
| W14 | A arma é arremessada levemente à frente de quem soltou (resposta livre do usuário) |
| W15-A | O arremesso sai da altura do peito e cai 1 m à frente, num arco de 0,4 s, na direção para onde a pessoa olha (só no plano); cada PC desenha o arco, e o servidor decide onde cai |
| W16-Ok | A arma nunca atravessa paredes: com parede, porta fechada ou a caixa no caminho, cai a 0,3 m antes |
| H20-Ok | O modelo de caixas da arma, deitado no chão e girando devagar; "E: pegar Daily · 6 / 30" (a pistola com "12 / ∞"); "Você já tem a Daily" |
| L17-Ok | O servidor cria a arma caída por uma fábrica nova (`MultiplayerSpawner`), com a arma, o lugar e a munição; pegar é um pedido ao servidor, que apaga a arma para todos e entrega com a munição dela; o tempo é contado no servidor, e o piscar em cada PC |
| F18-Ok | Regras em `game/core/drop_rules.gd`, com testes; a arma em `game/world/dropped_weapon.tscn`; a fábrica e o soltar em `game/world/drops.gd`, com os nós `Drops` e `DropSpawner` na partida; a munição no pedido de compra e o pedido de pegar no `gun.gd` |

## Rodada 31 · Faca e golpe corpo a corpo, PES-40 (2026-12-14)

Pedido do usuário: um golpe corpo a corpo rápido e uma faca que não pode ser solta, numa terceira posição.

| Código | Decisão |
|---|---|
| D10-A | Issue nova no M4 (PES-40), antes dos power-ups, no mapa cinza; o modelo 3D da faca entra com as outras armas (PES-36). O M4 passa a ter 10 issues |
| K14-A | O golpe rápido é no V |
| K15-A | O V dá uma facada rápida com qualquer arma na mão, que volta logo depois; o 3 (e a roda do mouse) põe a faca na mão, e o clique esquerdo golpeia. A faca nunca cai, nunca é trocada numa compra e não tem munição |
| N47-A | Comprar com a faca na mão e as duas vagas cheias troca a última arma que estava na mão antes da faca, que cai no chão |
| G19-B | 150 de dano (mata com 1 golpe até a onda 3), sem bônus na cabeça |
| G20-A | Alcance de 1,5 m, no zumbi mais perto num cone de 45° à frente; um golpe a cada 0,6 s; sem atirar durante o golpe |
| G21-A | Dinheiro igual ao do tiro: acerto R$ 10, abate R$ 50 |
| N48-A | A caída não usa a faca, só atira |
| X25-Ok | Faca provisória de caixas cinza; no golpe rápido, a arma desce, a faca faz uma estocada e volta, em 0,6 s; com a faca na mão, o contador mostra "Faca", sem números |

## Rodada 32 · Rede e detalhes da faca, PES-40 (2026-12-14)

| Código | Decisão |
|---|---|
| L18-A | O golpe vai pela rede como o tiro: o PC manda "golpeei daqui, nesta direção"; o servidor procura o zumbi mais perto no cone, aplica o dano e paga. Confere se veio do dono, se ela está em pé e se os números são válidos; não confere o ritmo. A marca de acerto aparece logo, por uma conta local |
| F19-A | Regras em `game/core/knife_rules.gd` (`KnifeRules`), com testes; a faca fica fora do `WeaponRules` |
| F20-A | O código da faca fica no `gun.gd`; o modelo em `game/player/models/knife_model.tscn` |
| N49-A | As vagas (`slots`) continuam só com armas, até 2, e o servidor não sabe da faca; a mão ganha o valor 2 para a faca, e a `Gun` guarda a última vaga de arma. A N47-A vale também para pegar da caixa e do chão |
| N50-A | A roda do mouse, nos dois sentidos, segue a ordem vaga 1 → vaga 2 → faca → vaga 1 |
| N51-A | Quem cai com a faca na mão volta sozinha para a última arma (troca de 0,4 s); caída, o 3 e a roda não põem a faca na mão |
| G22-A | O cone de 45° é no total: 22,5° para cada lado da mira |
| G23-A | Alcance e ângulo medidos só no plano do chão, de pé a pé |
| G24-A | Uma parede do mapa entre ela e o zumbi bloqueia o golpe; uma barricada não, como no tiro |
| G25-A | O V interrompe a recarga; durante a troca de arma, o V não faz nada |
| G26-Ok | O acerto é decidido na hora do aperto; com a faca na mão, um golpe por clique, sem mira e sem R; no golpe rápido, a mira sai |
| H21-Ok | O acerto mostra a mesma marca do tiro, sempre branca |

## Rodada 33 · Power-ups, PES-33 (2026-12-14)

| Código | Decisão |
|---|---|
| N52-A | 4% de chance por abate, no máximo 2 power-ups por onda |
| N53-A | Os 5 power-ups têm a mesma chance |
| W17-A | Um zumbi morto antes de entrar (no pátio) não deixa power-up |
| N54-Ok | Os zumbis mortos pela explosão não deixam power-up; os mortos por tiro e faca podem deixar |
| K16-A | Pega passando por cima, a até 1 m, sem apertar nada; só quem está em pé |
| N55-B | 30 s no chão, piscando nos últimos 3 s, igual à arma do chão |
| G27-A | Explosão: mata na hora todos os zumbis vivos, inclusive os do pátio; os que faltam na onda continuam vindo; cada jogador ganha R$ 400 |
| G28-B | Conserto: todas as barricadas inteiras; cada jogador ganha R$ 200 |
| G29-Ok | Munição cheia: pente e reserva de todas as armas de todos os jogadores, inclusive os caídos |
| G30-A | O dinheiro em dobro e o abate com 1 tiro duram 30 s; pegar de novo reinicia o tempo, sem somar |
| G31-A | O dinheiro em dobro dobra o dinheiro dos zumbis (acerto e abate, por tiro ou faca) e o das tábuas |
| G32-Ok | Abate com 1 tiro: qualquer acerto mata (bala, bolinha da Daily, faca), pagando como abate |
| N56-Ok | Nova partida: os power-ups do chão somem e os efeitos acabam; a conta de 2 por onda zera a cada onda |
| X26-A | Nomes: Formatar (explosão), Hotfix (conserto), Backup (munição), PLR em Dobro (dinheiro) e Overclock (abate com 1 tiro) |
| X27-Ok | Um cubo aceso de 0,35 m, a 1 m do chão, girando, com o nome em cima; cores vermelho, laranja, amarelo, verde e roxo; no Formatar, a tela pisca branco por 0,3 s |
| H22-A | Ao pegar, o nome aparece grande no alto, no meio, por 2 s, para todos; enquanto um efeito com tempo vale, um contador fica no canto de baixo à esquerda ("PLR em Dobro · 23 s") |

## Rodada 34 · Rede e detalhes dos power-ups, PES-33 (2026-12-14)

| Código | Decisão |
|---|---|
| G33-A | O teto das tábuas continua R$ 100 por onda, contando o valor já dobrado: com a PLR, ele só é alcançado mais rápido (o usuário respondeu "AB" e esclareceu depois) |
| G34-A | Os prêmios do Formatar (R$ 400) e do Hotfix (R$ 200) não dobram com a PLR |
| L19-A | Como as armas do chão: o servidor sorteia no abate e cria o cubo por uma fábrica nova; conta os 30 s e apaga; confere a cada quadro quem, em pé, está a até 1 m e aplica o efeito; um recado a todos mostra o aviso |
| L20-A | O servidor guarda quanto falta da PLR e do Overclock, e um carteiro manda os segundos inteiros a todos, só quando mudam |
| F21-A | Regras em `game/core/power_up_rules.gd`, com testes; o cubo em `game/world/power_up.tscn`; a fábrica e os efeitos em `game/world/power_ups.gd`, com os nós `PowerUps` e `PowerUpSpawner` na partida; a tela em `game/ui/power_up_hud.tscn`; ligações no `gun.gd` e no `horde.gd` |
| H23-Ok | O texto grande fica um pouco abaixo do "Próxima onda em 10" e diz quem pegou ("Ana pegou: PLR em Dobro!"); os contadores ficam no canto de baixo à esquerda, acima do dinheiro |

## Rodada 35 · Teste da ferramenta de arte, PES-34 (2026-12-14)

| Código | Decisão |
|---|---|
| X28-B | Estilo semirrealista, dentro do limite da X18-Ok |
| X29-B | Um zumbi genérico, de roupa rasgada |
| X30-A | Sem sangue: pele esverdeada, olheiras e roupa rasgada |
| X31-A | Duas etapas: o prompt gera uma imagem de conceito na ferramenta, o usuário escolhe, e a imagem vira o 3D em pose de T; o prompt é em inglês, aprovado antes |
| N57-B | Animações: andar, parado, golpear e morrer. O zumbi morto cai, fica no chão sem colisão, sem levar tiro e sem contar como vivo, e some (revê a Z15-A) |
| N58-A | Arrancar tábua usa a animação de golpe: o servidor conta cada tábua como um golpe |
| L21-Ok | Andar ou parado: cada PC compara a posição (média de 0,2 s); golpe: quando `attacks` muda; morrer: valor novo "morto" na rede, só quando muda (ajuste pequeno na L16-Ok) |
| X32-Ok | Critérios da comparação: visual, triângulos e textura (X18-Ok), até 5 MB (X17-A), esqueleto e animações no Godot e licença. Só o escolhido entra no git, em `assets/zombie/zombie.glb`; a cápsula de colisão continua; o modelo sai com 1,8 m |
| X33-A | ~~Começar no plano grátis das duas ferramentas e só pagar se travar~~ (revisto em 2026-12-14: o usuário usa o plano pago da Meshy, ver X16-Ok) |
| X34-Ok | O prompt em inglês aprovado: imagem de conceito, prompt negativo, pose de T, cerca de 10 mil triângulos, textura de 1024 px, 1,8 m; clipes andar, parado, golpear e morrer |
| X35-Ok | Os `.glb` da comparação ficam em `assets/zombie/meshy/` e `assets/zombie/tripo/`, fora do git |
| X36-A | ~~O zumbi que o usuário já tinha, feito por outra ferramenta, entra como terceiro candidato~~ (revisto em 2026-12-14, ver X37-C) |
| X37-C | O zumbi do triverse.ai fica de fora: veio com compressão Draco (que o Godot não lê), 50 mil triângulos, sem esqueleto e sem animações |
| X38-Ok | O teste segue só com a Meshy (revê a X16b-Ok): se o zumbi dela passar nos critérios da X32-Ok, a Meshy vira a ferramenta (X16) |
| X39-A | Esqueleto humanoide com os nomes do padrão Unity Humanoid, os mesmos do perfil humanoide do Godot |
| X40-A | O agente faz uma cópia com texturas de 1024 px em WebP, com o `gltf-transform` (via `npx`), sem mexer no original de 42 MB |
| X41-Ok | O usuário procura os clipes que faltavam (parado, golpear e morrer) na biblioteca da Meshy |
| X42-A | O modelo vem com 1,70 m; o Godot aumenta a escala para 1,8 m |
| X43-A | Antes de decidir os tempos, o agente mostra os clipes numa janela do Godot, com um script fora do repositório |

## Rodada 36 · Tempos dos clipes, PES-34 (2026-12-14)

| Código | Decisão |
|---|---|
| X44-A | O zumbi usa o andar de zumbi, e o zumbi fica mais lento |
| X44b-B | ~~O zumbi anda a 2 m/s (era 4 m/s)~~ (revisto em 2026-12-14, ver X49) |
| X45-B | O golpe mostra só o trecho de 1 s do clipe em que os braços descem, recomeçando a cada golpe |
| X46-B | O zumbi morto fica 3 s na tela: a queda e o tempo no chão |
| X47-A | Gerar de novo os clipes que não serviam (o andar "teleportava" ao recomeçar; o golpe tinha 3 s); ampliada pela X48-Ok |
| X48-Ok | Gerar os 4 clipes de novo, com prompts em inglês de até 400 caracteres: no lugar, sem *root motion* (o deslocamento embutido no clipe), último quadro igual ao primeiro, nos tempos do jogo |

## Rodada 37 · Clipes novos e velocidade, PES-34 (2026-12-14)

| Código | Decisão |
|---|---|
| X49 | O zumbi anda na velocidade do próprio clipe: 0,4 m/s, repetindo só o trecho de 0,23 a 1,80 s, em que o fim bate com o começo. Aprovado no teste de jogo; o mapa real é mais apertado. Revê a Z9-B, a Z27-A e a X44b-B |
| X50-A | Cada troca de clipe, e cada golpe novo, mistura as poses por ~~0,1 s~~ 0,25 s (revisto em 2026-12-21, N109-A) |
| X51-A | A morte fica como a Meshy entregou: cai em cerca de 0,5 s e fica no chão até completar os 3 s da X46-B |

## Rodada 38 · Cabeça e escolha da ferramenta, PES-34 (2026-12-14)

| Código | Decisão |
|---|---|
| X52-A | A cabeça acompanha a animação: uma esfera presa à cabeça do esqueleto, em cada PC; tiro na esfera vale cabeça, na cápsula vale corpo; quem decide é o servidor, com a animação dele. Revê a G4-A |
| X53-A | A esfera da cabeça tem 15 cm de raio |
| X54 | O campo de visão (FOV) continua como está |
| X55-A | Os tipos novos de zumbi (rápido, explosivo, tanque e rastejante) ficam fora do escopo atual (RF-16) e viram a PES-41, no backlog |
| X56-A | A cápsula do corpo vai do chão até 1,45 m (os ombros no andar); no golpe, o tronco inclinado pode sair dela |
| X16-Ok | A Meshy é a ferramenta de arte do projeto, também para os personagens (PES-35); o usuário usa o plano pago (revê a X33-A) |

## Rodada 39 · Créditos, arquivos e o corte do andar, PES-34 (2026-12-14)

| Código | Decisão |
|---|---|
| X57-A | A Meshy é citada como crédito, mesmo sem ser obrigatório no plano pago: uma seção "Créditos" no README e uma linha nas notas da release |
| X57b-Ok | O texto do crédito: "O modelo e as animações do zumbi foram gerados com a Meshy", com link para o site |
| X58-B | Dos arquivos da comparação (X35-Ok), fica só o original do zumbi, com as texturas de 4096 px, para reduzir de novo se preciso; o resto foi apagado |
| X58b-A | Um arquivo vazio `.gdignore` em `assets/zombie/meshy/` faz o Godot não importar o original (nem extrair as texturas grandes) |
| X59-A | O andar ainda tinha um corte: o clipe leva o corpo 19 cm para frente (*root motion*), e cada repetição voltava de uma vez. O código tira esse avanço do quadril, só no sentido do chão |

## Rodada 40 · Personagens, PES-35 (2026-12-14)

| Código | Decisão |
|---|---|
| X60-A | Uma ficha em texto por personagem (a Bia incluída): nome no jogo, altura, cabelo, roupa típica e um detalhe marcante. A altura muda o tamanho do modelo; a câmera fica a 1,6 m para todos |
| X61-A | No repositório (público), só os nomes; as fichas e os prompts ficam na issue PES-35, no Linear |
| X62-B | Personagens semirrealistas, como o zumbi. Revê o "estilo de desenho" da X20-A |
| X63-B | ~~O próprio jogador vê o próprio corpo (pernas e tronco ao olhar para baixo); se o resultado não ficar bom, volta a ver só a arma~~ (revisto em 2026-12-14, ver X63-A na rodada 44) |
| X64-A | Cada personagem vem da Meshy com os seus clipes, como o zumbi |
| X65-A | Clipes "segurando arma" da biblioteca da Meshy, se existirem, para a arma da PES-36 |
| N59-B | Animações dos personagens: parado, andar, correr, agachado e caída, mais andar agachado, pulo e andar para os lados; a lista exata sai da biblioteca da Meshy |
| N60-A | Dois jogadores podem ter o mesmo personagem; o nome sobre a cabeça diferencia |
| U8-A | No menu, uma lista com os 4 personagens abaixo do nome, lembrada da última vez |
| L22-A | O personagem vai junto do nome e da vaga, no pacote de criação do jogador; não muda no meio da partida |
| X66-A | A PES-35 sai em dois PRs: o primeiro com a escolha no menu e na rede, ainda com as cápsulas; o segundo com os modelos e as animações |

## Rodada 41 · Escolha do personagem, PES-35 (2026-12-14)

| Código | Decisão |
|---|---|
| U9-A | Os 4 personagens, nesta ordem: Bia, Jobis, João e Coronel |
| U10-A | A linha "Personagem" fica logo abaixo do nome, com uma lista que abre ao clicar; quem nunca escolheu começa com a Bia; o servidor dedicado ignora a linha |
| U11-A | Até os modelos, a etiqueta sobre a cabeça mostra "Nome · Personagem" (caída: "Nome · Personagem (caída)"); o painel do servidor dedicado mostra "N1 · Nome (Personagem)", de vez |
| L23-A | O servidor não confia no personagem que chega: um número fora da lista vira a Bia |

## Rodada 42 · Modelos dos personagens, PES-35 (2026-12-14)

| Código | Decisão |
|---|---|
| X67-A | O usuário pode mandar fotos dos colegas ao agente, com o OK de cada um, só para escrever as fichas e os prompts. As fotos ficam fora da pasta do projeto e não vão para o repositório, os docs, o Linear nem a Meshy; a geração continua a partir do texto (X31-A). A altura vem por escrito |
| X70-Ok | Andar para os lados reaproveita os clipes de andar para frente e para trás (não há clipe próprio para os lados); o usuário adiciona na Meshy os clipes que faltam (pulo, caída, agachado parado e andar agachado) |
| X70b-A | Andar só para o lado, sem ir para frente nem para trás, usa o clipe de andar para frente; nas diagonais, frente usa o de frente e trás usa o de trás |
| X68-A | Como o zumbi: a cópia reduzida (texturas de 1024 px em WebP) em `assets/characters/jobis.glb`, no git; o original em `assets/characters/meshy/jobis.glb`, fora do git e com `.gdignore` |
| X69-A | Antes de escolher os clipes, o agente mostra cada um numa janela do Godot, com um script fora do repositório |
| N61-Ok | Clipes do Jobis: parado `Idle_02`; andar (frente e lados) `Walking`; trás ~~`Walk_Backward_with_Gun`~~ (revisto em 2026-12-14, ver X72-A); correr `Running`; pulo `Jump_Over_Obstacle_2`; caída um trecho de `SideLying_Reach_Help`; andar agachado `Cautious_Crouch_Walk_Forward` |
| N62-A | Agachado parado: um quadro do andar agachado, congelado (sem clipe próprio) |

## Rodada 43 · Animação dos personagens, PES-35 (2026-12-14)

| Código | Decisão |
|---|---|
| N63-C | Os clipes aceleram até o passo do jogo, no máximo 2,5× (andar e trás ficam com um pouco de escorregão) |
| N64-A | O PR 2 da PES-35 sai com o sistema e o Jobis; a Bia, o João e o Coronel continuam cápsulas até os modelos, cada modelo num PR pequeno |
| N65-A | Pulo dos outros: cada PC olha a altura que já chega pela rede, sem dado novo |
| X71-A | ~~Próprio corpo: a cabeça e os braços encolhem a zero só no próprio PC; vê-se o tronco e as pernas, e a arma de primeira pessoa continua~~ (deixou de valer em 2026-12-14, com a X63-A) |

## Rodada 44 · Teste do PR 2, PES-35 (2026-12-14)

| Código | Decisão |
|---|---|
| X63-A | O próprio jogador não vê o próprio corpo, só a arma: o PC dele nem monta o modelo. Volta da X63-B, como previsto, depois do teste com janela |
| N66-A | A etiqueta sobre a cabeça usa a cor da vaga; caída, continua vermelha (X12-A) |
| N68-A | Com modelo 3D, a etiqueta mostra só o nome (caída: "Nome (caída)"); com cápsula, continua "Nome · Personagem" |
| X72-A | Andar para trás é o clipe de andar para frente tocado ao contrário (o `Walk_Backward_with_Gun` anda agachado) |
| N69-A | A cor do N1 passa de vermelho para roxo claro, para não confundir com o nome vermelho de quem está caída (revê a O2-Ok) |

## Rodada 45 · Modelo da Bia, PES-35 (2026-12-14)

| Código | Decisão |
|---|---|
| N67-A | A altura de cada personagem fica escrita no código, junto do modelo (o jogo já mostra a diferença de altura). A cápsula de colisão e a câmera continuam iguais para todos |
| X73-A | A roupa da Bia é a da foto de referência (roupa esportiva) |
| X74-A | O rabo de cavalo cai pelas costas, não sobre o ombro (o modelo não tem física de cabelo) |
| X75-Ok | O prompt da Bia foi usado como estava no rascunho (o prompt fica na issue PES-35, X61-A) |

## Rodada 46 · Modelo do João, PES-35 (2026-12-14)

| Código | Decisão |
|---|---|
| X76-A | A calça e os sapatos do João, que não aparecem na foto de referência: calça jeans azul reta e tênis branco simples |
| X77-Ok | O prompt do João foi aprovado como estava e usado na geração; o colar e o relógio ficam |

## Rodada 47 · Modelo do Coronel, PES-35 (2026-12-14)

| Código | Decisão |
|---|---|
| X78-A | A calça e os sapatos do Coronel, que não aparecem na foto de referência: calça jeans azul-escura reta e tênis preto |
| X79-Ok | O prompt do Coronel foi aprovado como estava e usado na geração; a corrente prateada fica |
| X80-A | Nada mais dos zumbis fica na PES-35: ela fecha com o modelo do Coronel; melhorias de zumbi vão para a PES-41 (X55-A) ou para uma issue nova |

## Rodada 48 · Armas em 3D, PES-36 (2026-12-14)

| Código | Decisão |
|---|---|
| R8-A | O próximo teste em grupo é só no fim do M4, com a v0.4.0 (PES-38), sem pré-release |
| X81-C | A arma vai na mão direita, com o braço direito levantado por código, à frente do peito, por cima do clipe. Confirmada no teste com janela (2026-12-15) |
| X82 | Armas bem boladas e criativas, sem cara de arma genérica (resposta livre do usuário). Só o visual muda |
| X83-A | Original da Meshy em `assets/weapons/meshy/`, fora do git; cópia reduzida em `assets/weapons/`, no git; até 3 mil triângulos e textura de 512 px (X18-Ok); sem esqueleto |
| X84-A | A faca também ganha modelo da Meshy e aparece na mão dos outros |
| N70-A | No tiro, os colegas veem o clarão na ponta da arma |
| N71-A | Na recarga, os colegas não veem nada: a arma fica parada na mão |
| L24-B | O PC do dono avisa o servidor o que está na mão; o servidor confere se ela tem essa arma e repassa a todos, só quando muda |

## Rodada 49 · Visual das armas, PES-36 (2026-12-14)

| Código | Decisão |
|---|---|
| X85-B | Pistola: um grampeador pesado de metal virado pistola |
| X86 | Daily: uma lixeira que atira ~~os 8 post-its~~ (resposta livre do usuário) (revisto em 2026-12-15, ver X94-A) |
| X87-C | ~~Sprint: um fuzil com um headset gamer preso no corpo e cabos coloridos enrolados no cano~~ (revisto em 2026-12-15, ver N79-A) |
| X88-C | ~~Faca: uma régua de metal com a ponta afiada~~ (revisto em 2026-12-15, ver X99-A) |
| N72-C | ~~No tiro da Daily, saem 8 post-its coloridos, cada um na direção real da sua bolinha, que ficam grudados onde batem; sem clarão. Os colegas veem os mesmos. Só visual~~ (revisto em 2026-12-15, ver N79-A e X94-A) |
| X89-Ok | Os prompts das 4 armas foram aprovados como estavam (ficam na issue PES-36); o da pistola foi refeito depois (ver X92-B) |

## Rodada 50 · Post-its e PRs, PES-36 (2026-12-14)

| Código | Decisão |
|---|---|
| N73-B | O post-it fica grudado 5 s, sumindo aos poucos no último meio segundo |
| N74-A | O post-it gruda no zumbi e anda junto com ele ~~(no zumbi como um todo, não no osso)~~ (revisto em 2026-12-15, ver N78-A); se ele morre, fica no corpo até o tempo acabar ou o corpo sumir |
| N75-A | No máximo 200 post-its em cada PC; passando disso, o mais antigo some |
| X90-B | A PES-36 sai em dois PRs: o primeiro com a arma na mão dos colegas, o braço levantado e o clarão, ainda com as armas de caixas; ~~o segundo com os modelos da Meshy e os post-its~~ (revisto em 2026-12-15, ver X98-A) |

## Rodada 51 · Primeiro modelo da pistola, PES-36 (2026-12-15)

| Código | Decisão |
|---|---|
| X91-B | Os modelos das armas passam pelo Remesh da Meshy, com 3.000 triângulos, sem separar em partes (o primeiro veio com cerca de 530 mil) |
| X92-B | A primeira pistola, azul, parece uma pistola comum: o usuário gera outra, mais parecida com um grampeador, com um prompt novo |
| X93-A | O grampeador é vermelho, com a base de aço |

## Rodada 52 · Tamanho e voo dos post-its, PES-36 (2026-12-15)

| Código | Decisão |
|---|---|
| N76-B | Cada post-it tem 12 cm, um pouco maior que o de verdade |
| N77-B | O post-it voa a 80 m/s: dá para ver de relance |

## Rodada 53 · O post-it vira shuriken, PES-36 (2026-12-15)

Ideia do usuário depois de testar os post-its na Daily.

| Código | Decisão |
|---|---|
| N79-A | A Sprint vira um bloco de post-its, atirados um por um na mesma cadência (10 por segundo). Nome, preço, dano e munição não mudam; sem clarão |
| X94-A | A Daily continua escopeta, com o visual da lixeira, e passa a atirar 8 bolinhas de papel amassado |
| N80-A | O post-it voa girando como uma shuriken e gruda de chapa, com o papel aberto |
| X95-A | O bloco fica na mão direita, e os post-its saem dele, com um tranco a cada tiro. O bloco é feito no próprio jogo, sem a Meshy |
| N78-A | No zumbi, o post-it segue o osso mais próximo e cai junto com o corpo |

## Rodada 54 · As bolinhas de papel da Daily, PES-36 (2026-12-15)

| Código | Decisão |
|---|---|
| N81-A | A bolinha de papel quica onde bate e cai no chão |
| N82-Ok | Bolinhas brancas de 7 cm, a 80 m/s, sem clarão; ficam 3 s no chão e somem aos poucos; no máximo 200 em cada PC |
| X96-Ok | O prompt novo da lixeira, com bolinhas de papel na boca, foi aprovado (fica na issue PES-36) |

## Rodada 55 · O tamanho do bloco e as armas novas, PES-36 e PES-30 (2026-12-15)

| Código | Decisão |
|---|---|
| X97-A | O bloco de post-its fica 2,5 vezes maior na parede, na caixa misteriosa e no chão; na mão, continua com 12 cm |
| N83-A | As armas novas (o laser "Craudeeeee", o laser que enche uma barra no zumbi e as próximas ideias) entram no M5, como o escopo já previa. As ideias ficam na PES-30 |
| X98-A | Os papéis dos tiros (post-its e bolinhas) saem num PR próprio, antes dos modelos da Meshy, que vêm em outro PR (muda a X90-B) |

## Rodada 56 · Os modelos das armas e os power-ups novos, PES-36 e PES-30 (2026-12-15)

| Código | Decisão |
|---|---|
| X99-A | A faca é uma régua de madeira de 30 cm, sem ponta afiada (muda a X88-C) |
| H24-A | Na tela, a pistola se chama "Grampeador" e a faca, "Régua". Daily e Sprint continuam com os mesmos nomes |
| N84-A | Os power-ups novos (a fotografia, que congela os zumbis, e o café, que dobra a velocidade de disparo) entram no M5, junto com as armas novas. As ideias ficam na PES-30 |

## Rodada 57 · O tamanho do mapa e o logo, PES-37 (2026-12-15)

| Código | Decisão |
|---|---|
| W18-A | O mapa segue a disposição do escritório, ~~mas maior (cerca do dobro), para caberem 4 jogadores e a horda~~ (revisto em 2026-12-15, ver W24-B). Era um experimento, a rever no teste |
| X100-A | O logo e o letreiro da Referência Digital entram no mapa. O logo só depois da autorização de quem responde pela marca, porque o repositório é público |

## Rodada 58 · A planta do mapa, PES-37 (2026-12-15)

| Código | Decisão |
|---|---|
| W19-A | A partida começa no salão principal |
| W20-A | Só os zumbis saem do banheiro; os jogadores não entram nele |
| W21-A | O mapa cinza sai do jogo, mas o arquivo fica para testes |
| D11-A | A PES-37 sai em dois PRs: primeiro paredes, portas e cores; depois os móveis e o logo |

## Rodada 59 · Degraus, teto e vidro, PES-37 (2026-12-15)

| Código | Decisão |
|---|---|
| W22-A | Os 3 degraus entre o salão e a passagem entram, com uma rampa invisível por baixo |
| W23-A | O mapa tem teto: branco a 4 m, e verde na varanda. A câmera do espectador é ajustada |
| G35-A | O vidro fixo segura os tiros, como uma parede transparente; os post-its grudam nele |

## Rodada 60 · O tamanho original, PES-37 (2026-12-15)

O usuário testou o mapa com o dobro do tamanho e pediu um alternativo, no tamanho original, para comparar.

| Código | Decisão |
|---|---|
| W24-B | O mapa fica no tamanho original do escritório (muda a W18-A). É a parte inicial do jogo, com zumbis lentos; ~~uma parte maior, com o ônibus, é ideia para depois da v1.0~~ (revisto em 2026-12-16, ver E9-A e E11-Ok) a parte maior, com o ônibus e a cidade, também entra na v1.0 |

## Rodada 61 · Ajustes depois do teste do mapa, PES-37 (2026-12-15)

Pedidos do usuário depois de testar o PR das paredes. Saem num PR próprio, antes dos móveis (D11-A).

| Código | Decisão |
|---|---|
| W25-Ok | Um vidro entre o salão e o escritório 1, na parede preta, com o lugar do letreiro acima dele |
| W26-Ok | A escada da copa desce para a rua. É por ela que os jogadores vão sair do escritório no futuro, para pegar o ônibus. Por enquanto, é só visual |
| W27-Ok | O escritório fica no segundo andar, e a varanda é fechada com a chapa preta furada, como no escritório de verdade |

## Rodada 62 · Os móveis, PES-37 (2026-12-15)

| Código | Decisão |
|---|---|
| W28-A | Entram os móveis essenciais e os enfeites de todas as salas |
| X101-B | Misto: os móveis retos são montados em blocos; a cadeira de tela, a samambaia, o extintor, o mapa-múndi e a cadeirinha da copa são gerados na Meshy (muda a W11-A) |
| W29-A | Só os móveis grandes bloqueiam jogadores, zumbis e tiros. As cadeiras e os enfeites podem ser empurrados, com física |
| X102-A | O uso do letreiro e do logo está autorizado (confirmado pelo usuário) |
| X103-Ok | Os 5 prompts da Meshy, guardados na PES-37 |

## Rodada 63 · A física dos objetos, PES-37 (2026-12-15)

| Código | Decisão |
|---|---|
| N85-B | O servidor calcula a física dos objetos e manda a posição para todos, só enquanto eles se mexem. Todos veem o mesmo |
| N86-B | Jogadores, zumbis e tiros empurram os objetos. A bala atravessa, mas dá um tranco |
| N87-A | Mexem-se as cadeiras de escritório, as cadeirinhas da copa, a samambaia e o extintor. Podem tombar e voltam ao lugar quando a partida recomeça |

## Rodada 64 · Ajustes dos móveis, PES-37 (2026-12-15)

Depois de ver os móveis no jogo, com mais fotos do escritório.

| Código | Decisão |
|---|---|
| W30-A | A copa tem paredes cinza e chão claro, como nas fotos |
| D12-A | Dois PRs para os móveis: primeiro os móveis em blocos e o letreiro; depois os objetos com física, os modelos da Meshy e o logo |
| W31-Ok | A mesa do salão tem o mesmo tamanho da grade de luz, 2 × 10 m, com vários computadores de duas telas, e encosta na parede verde. A grade é um retângulo e fica meio metro para a frente. O salão em "U" foi testado e aprovado |

## Rodada 65 · Os objetos que se mexem, PES-37 (2026-12-15)

| Código | Decisão |
|---|---|
| W32-A | Uma cadeira de escritório por computador: 12 na mesa do salão e 2 nos escritórios |
| N88-A | Os objetos reagem de forma realista: a cadeira desliza cerca de 1 m com um esbarrão, o tiro dá um tranco, e a samambaia e o extintor podem tombar |
| X104-Ok | A Meshy fica só para os modelos complexos. A cadeirinha da copa é montada em blocos (muda a X101-B) |
| D13-B | O segundo PR dos móveis espera o mapa-múndi e o logo, para sair tudo junto |
| W33-A | O logo entra em três lugares, como no escritório: grande no tijolinho do salão, na parede cinza acima da bancada da copa, e pequeno e verde no balcão do escritório |

## Rodada 66 · Editor de mapa e ajustes do mapa, PES-42 e PES-43 (2026-12-16)

O usuário pediu uma ferramenta para montar o mapa. Depois de testá-la, deixou o editor de lado no mesmo dia ("Esquece o editor de mapa"): ele diz o que mudar, e o agente muda os arquivos. O editor não entrou no projeto.

| Código | Decisão |
|---|---|
| F22-B | ~~Um modo construção dentro do jogo, em vez de um painel no editor do Godot ou de uma planta no navegador~~ (deixado de lado em 2026-12-16) |
| W34-A | ~~A ferramenta serve para ajustar o escritório atual. Criar mapas novos fica de fora~~ (deixado de lado em 2026-12-16) |
| D14-A | ~~A ferramenta começa depois do segundo PR dos móveis, numa issue e num PR próprios~~ (deixado de lado em 2026-12-16) |
| F23-A | ~~Dois PRs: primeiro os móveis e enfeites; depois paredes, portas, armas e entradas de zumbis~~ (deixado de lado em 2026-12-16) |
| K17-A | ~~Abre com F2, só jogando sozinho; voar com WASD e mouse, clicar para pegar ou soltar, girar com a roda, desfazer com Ctrl+Z~~ (deixado de lado em 2026-12-16) |
| W35-A | ~~Ctrl+S grava no arquivo do mapa e guarda antes uma cópia do anterior~~ (deixado de lado em 2026-12-16) |
| N89-A | ~~Encaixe de 10 em 10 cm e de 15 em 15 graus; Alt solta da grade~~ (deixado de lado em 2026-12-16) |
| F24-A | ~~O que está em cima de uma mesa anda junto com ela~~ (deixado de lado em 2026-12-16) |
| W36-A | O mapa-múndi da passagem desce 80 cm, com o centro a 1,74 m do chão dela, e o logo do salão desce 75 cm, com o centro a 2,00 m do chão |
| X105 | O quadro da Daily se afasta do logo do salão, que o encobria em parte: 80 cm na direção da parede preta (resposta livre do usuário: "Move o quadro da arma") |

## Rodada 67 · PES-38, teste do M4 e release v0.4.0 (2026-12-16)

| Código | Decisão |
|---|---|
| D15-B | A release v0.4.0 vem antes de novos ajustes no mapa, que ficam para depois do teste em grupo |
| Y10-A | Mesma ordem da v0.3.0: PR das notas, release v0.4.0, teste em grupo com o `.exe` da release (problema achado vira uma v0.4.1) e PR de fechamento do M4 |
| R9-A | As notas "Como jogar" ganham a escolha do personagem, o golpe de régua, as armas no chão, uma seção "Caixa e power-ups", os controles novos e os créditos da Meshy. Sem preços, como na R7-A |
| Y11-Ok | O roteiro do teste em grupo fica na issue PES-38, com o notebook como servidor dedicado: personagens, mapa, objetos que se mexem, armas, régua, caixa, power-ups, fim de jogo, entrar no meio e PCs fracos |
| Y12-A | O PR que fecha o M4 vem depois do teste em grupo, com o resultado dele |

**Fechamento do M4 (2026-12-16):** a release v0.4.0 foi criada pelo agente depois do OK do usuário (R5-Ok). No teste em grupo, com o `.exe` da v0.4.0 e o roteiro da PES-38, tudo estava ok: personagens, mapa, objetos que se mexem, armas, régua, caixa misteriosa, power-ups, fim de jogo, entrar no meio e PCs fracos.

## Rodada 68 · Salas de vidro e modo de pings, PES-44 e PES-45 (2026-12-16)

O usuário notou que a passagem entre as duas salas ao lado do corredor não existe no escritório de verdade, e pediu um jeito de voar pelo mapa e marcar o que quer mudar.

| Código | Decisão |
|---|---|
| W37-A | As duas salas ficam como nas fotos: divisória de vidro inteira entre elas, no lugar da passagem; o balcão da primeira encostado nessa divisória, com o logo verde nas costas; o lado do corredor quase todo de vidro, com molduras finas; e uma janela de vidro acima do balcão da segunda, para a copa. Cada sala passa a ter uma saída só para os jogadores |
| K18-A | O modo de pings abre com F2, só jogando sozinho e sem zumbis. WASD e mouse voam; o clique põe um ping e abre uma caixa de texto, e Enter salva. Clicar num ping deixa editar, e Delete apaga |
| W38-A | Cada ping guarda o texto, a posição, o nome da peça na mira e uma foto da tela |
| W39-A | Os pings ficam numa pasta do PC do usuário, fora do projeto, porque o repositório é público. O usuário avisa quando estão prontos, e o agente lê, muda o mapa e apaga os resolvidos |
| F25-A | O modo de pings só existe no PC de desenvolvimento, fora do `.exe` da release |
| D16-A | Primeiro as salas, depois os pings, cada um no seu PR |
| W40-A | As caixas de vidro ficam abertas em cima, como nas fotos, sem a parede preta até o teto. Tiros passam por cima |
| X106-A | As costas do balcão da segunda sala aparecem na copa: um painel claro com moldura preta e o logo verde |

## Rodada 69 · Primeiros pings do mapa, PES-46 (2026-12-16)

O usuário marcou 4 pings com o modo novo: o vidro quebrado da varanda (pings 2 e 3), a divisória da copa (ping 4) e a descida para o andar de baixo (ping 1).

| Código | Decisão |
|---|---|
| W41-A | A entrada dos zumbis na segunda sala vira um vidro com um buraco de bordas quebradas até o chão, com as tábuas atravessadas. A barricada continua funcionando |
| W42-A | Entre a segunda sala e a copa, um vidro baixo, aberto em cima, no lugar da parede. A P2 continua no corredor, com uma moldura preta da altura dos vidros, e abre descendo pelo chão |
| D17-A | Os pings 2 a 4 saem na PES-46. O andar de baixo vira uma issue própria (PES-47), com a sua rodada de decisões |

O usuário também pediu que o ônibus e os puzzles secretos para invocar o Fabiano, as partes principais do jogo, sejam os mais bem feitos e polidos. Ficou registrado no [01-visao.md](01-visao.md).

## Rodada 70 · Ônibus na v1.0, PES-48 (2026-12-16)

| Código | Decisão |
|---|---|
| E9-A | O ônibus entra na v1.0, numa fase própria antes do Fabiano (muda a E1-A) |
| E11-Ok | As regiões da cidade, a névoa, religar a internet e os puzzles por região também entram na v1.0: essas mecânicas são a ideia central do jogo. ~~Falta decidir a fase de cada uma~~ (decidido na rodada 72, ver E12-A) |
| K19-Ok | Para entrar no ônibus, basta andar para dentro, sem apertar E nem outra tecla. Lá dentro, o jogador anda, pula e atira normalmente, e o movimento dele fica preso ao do ônibus. A mecânica é parecida com a do mapa TranZit, com nome, visual e sons próprios |
| E10-A | ~~Ordem das fases: M5 · Variedade, M6 · Ônibus (v0.6.0) e M7 · Fabiano e fuga (v1.0.0)~~ (revisto em 2026-12-16, ver E12-A) |
| D18-A | Antes do M5, um teste do ônibus: de blocos, dando voltas no mapa cinza, para entrar e andar dentro com 2 PCs |

## Rodada 71 · Teste do ônibus, PES-49 (2026-12-16)

| Código | Decisão |
|---|---|
| F26-A | O código do ônibus entra no jogo, mas só abre com um comando especial. Ele é aproveitado no M6 |
| W43-B | O ônibus anda a 8 m/s, a velocidade de quem corre. Ele sai devagar, para dar tempo de o jogador correr e alcançar antes que ele parta |
| W44-A | Duas aberturas sempre livres, na frente e atrás. Dá para entrar e sair com ele andando |
| N90-A | Quem fica na frente do ônibus é empurrado, sem dano |
| W45-A | Sem zumbis no teste: primeiro, só o movimento e a rede |
| W46-Ok | Ônibus de 3 × 9 m, com corredor livre e sem bancos; uma volta no galpão do mapa cinza, sem as caixas e rampas do caminho; 2 paradas de 8 s |

## Rodada 72 · Fases da cidade, PES-48 (2026-12-16)

| Código | Decisão |
|---|---|
| E12-A | Uma fase nova para os puzzles. Ordem: M5 · Variedade (v0.5.0), M6 · Ônibus, com as regiões e a névoa (v0.6.0), M7 · Puzzles e internet (v0.7.0) e M8 · Fabiano e fuga (v1.0.0) (muda a E10-A) |
| E13-A | O Fabiano é invocado pelas duas coisas, em sequência: os puzzles das regiões permitem religar a internet, e a internet de volta libera o puzzle secreto que invoca o Fabiano |

## Rodada 73 · Portas de vidro da varanda, PES-51 (2026-12-16)

O usuário marcou um quinto ping, nas entradas da varanda do salão: elas devem ser portas de vidro quebradas, fiéis às fotos.

| Código | Decisão |
|---|---|
| W47-A | A parede da varanda do salão vira 3 portas de correr, com molduras pretas finas, puxadores e pilares cinza-claros entre elas. Cada uma tem uma folha quebrada, por onde o zumbi entra, e uma folha inteira, mais estreita. As entradas continuam no mesmo lugar e com as mesmas regras |
| X107-A | Persianas pretas enroladas no alto das portas, com um pedaço curto de tecido aparecendo |
| D19-A | Depois das portas, o planejamento do M5 começa pela direção artística (PES-50), porque a HUD final depende dela |

## Rodada 74 · Direção artística: clima, PES-50 (2026-12-16)

| Código | Decisão |
|---|---|
| X108-A | Clima: noite, com a luz falhando. Azul-escuro, poucas lâmpadas acesas, brilho dos monitores e uma luz vermelha de emergência |
| X109-A | Texturas simples só no tijolinho, no porcelanato do piso e no cimento queimado, desenhadas por código |
| X110-A | Visual sério, com o humor nos textos |

## Rodada 75 · Direção artística: sombras e luz, PES-50 (2026-12-16)

| Código | Decisão |
|---|---|
| X111-A | Sombras de verdade, com opção de desligar no menu de opções. Desligadas, fica uma mancha no chão embaixo de cada zumbi |
| X112-C | Muito escuro, com lanterna. A lanterna é uma mecânica nova e entra no escopo (RF-54) |
| X114-A | Tempestade lá fora: um relâmpago de vez em quando, com clarão suave e opção de desligar; chuva, e trovão quando entrarem os sons |
| X115-A | Uma lâmpada falha de vez em quando, e o resto fica fixo. Segue a mesma opção de desligar do relâmpago |

## Rodada 76 · Lanterna e efeitos, PES-50 (2026-12-16)

| Código | Decisão |
|---|---|
| X113-B | Efeitos na tela: bordas escuras, monitores mais fortes, halo de luz e cores mais fortes |
| X116-A | No salão, duas lâmpadas fracas acesas, uma delas falhando; o resto fica apagado |
| N91-A | Lanterna sem bateria |
| N92-A | A tecla F liga e desliga; a partida começa com ela ligada |
| N93-A | Todos veem as lanternas de todos, mas só a própria faz sombra. Alcance de 14 m a própria e 8 m a dos colegas |
| N94-A | Os zumbis não reagem à luz |

## Rodada 77 · Menus, HUD e ordem, PES-50 (2026-12-16)

| Código | Decisão |
|---|---|
| X117-B | Menus e HUD no estilo "emergência": vermelho e branco, números grandes, letra Barlow Condensed |
| X118-B | No fundo do menu principal, o salão em 3D, com a lâmpada falhando e o relâmpago |
| D20-A | Ordem, com um PR pequeno para cada item: docs → lanterna → noite (luz, sombras, lâmpadas e efeitos) → tempestade → texturas → menus com a tela de opções (RF-44) → HUD (RF-31) |
| R10-Ok | Uma release pequena a cada PR que muda o jogo, para testar nos PCs fracos durante a implementação |
| R11-A | As releases pequenas sobem só o último número (v0.4.1, v0.4.2...). O número do meio sobe no fim de cada fase |
| R12-A | O OK do usuário no PR vale também para a release pequena. A release de fim de fase continua com um OK separado |
| R13-A | Enquanto não der para desligar a luz piscando, as notas da release avisam que ela existe |
| R14-A | Uma v0.4.1 antes da lanterna, com a luz atual, para ter com o que comparar nos PCs fracos |

## Rodada 78 · Contador de FPS e detalhes da lanterna, PES-58 e PES-52 (2026-12-16)

| Código | Decisão |
|---|---|
| F27-A | O F3 mostra e esconde os FPS no canto da tela, também no `.exe`. Sai num PR próprio, antes da lanterna |
| N95-A | Quem caiu continua com a lanterna ligada; quem morre e vira espectador fica sem ela |
| N96-A | Sem aviso na tela para a lanterna; a tecla F entra nos controles das notas da release |
| N97-A | O som do clique da lanterna fica para quando entrarem os sons (RF-32). Entrou na PES-60 (N124-A) |

## Rodada 79 · Detalhes da noite, PES-53 (2026-12-16)

| Código | Decisão |
|---|---|
| X119-B | Fora do salão, a arma na mão fica quase invisível no escuro, sem uma luz só para ela |
| X120-A | Uma luz fraca, sem sombra, em dois lugares: o verde do mapa-múndi ilumina a passagem, e a caixa misteriosa tem um brilho próprio |

## Rodada 80 · Tempestade, PES-54 (2026-12-16)

| Código | Decisão |
|---|---|
| X121-A | Um relâmpago a cada 20 a 45 s, sorteado |
| N98-A | O relâmpago é o mesmo para todos: o servidor sorteia a hora e avisa os PCs |
| X122-A | No escritório, a chuva é pintada na chapa da varanda e aparece pelos furos |
| W48-Ok | Observação do usuário: o jogador vai sair para a rua e pegar o ônibus, então a chuva não fica só na varanda. Ao ar livre, ela entra no M6, junto com a rua (RF-57) |

## Rodada 81 · Texturas, PES-55 (2026-12-16)

| Código | Decisão |
|---|---|
| X123-A | Tijolinho como no escritório: cerca de 24 × 7 cm, fileiras desencontradas, rejunte claro bem visível e o tom variando por tijolo |
| X124-A | O rejunte do tijolinho tem relevo na luz; o peso é medido e mostrado no PR |
| X125-A | Piso em placas de cerca de 90 × 90 cm, cinza-claras, com manchas suaves de cimento e uma linha fina entre elas |
| X126-A | O chão da varanda passa do cimento escuro para o mesmo piso claro, como nas fotos |
| X127-Ok | Pedido do usuário: os logos nas paredes têm um leve relevo, não são imagens planas |
| X128-A | As paredes em volta do nicho verde da copa passam de branco para tijolinho, como nas fotos |
| X129-Ok | Pedido do usuário: o logo da copa é maior. Passa de 2,3 m para 3 m de largura |
| X130-A | O verde do nicho da copa para um pouco acima da abertura, e dali até o teto vira tijolinho, com a borda reta |

## Rodada 82 · Tela de opções, PES-56 (2026-12-16)

| Código | Decisão |
|---|---|
| D21-A | A PES-56 sai em 3 PRs: a tela de opções, com a aparência atual; trocar teclas; e o visual novo, com o salão em 3D no fundo |
| U12-A | A tela de opções abre por um botão no menu principal e no menu do Esc, sem pausar o jogo |
| K20-A | Sensibilidade do mouse de 0,2× a 3× (1× é a de antes) e campo de visão de 60° a 90° |
| X131-A | Sombras: uma opção só, ligadas ou desligadas, que começa ligada |
| F28-A | O volume entra junto com os sons (RF-32), para não haver um botão que não faz nada |
| Y13-A | Cada mudança vale na hora e fica salva; há um botão "Restaurar padrão" |

## Rodada 83 · Trocar teclas, PES-56 (2026-12-16)

| Código | Decisão |
|---|---|
| K21-A | As 16 ações de jogo podem mudar, para teclas ou botões do mouse. Esc, Alt+Enter, F3 e a roda do mouse ficam fixos |
| K22-A | Se a tecla escolhida já é de outra ação, as duas trocam de tecla |
| K23-A | O agachar tem duas linhas: "Agachar" (Ctrl) e "Agachar (alternativa)" (C) |
| U13-A | Um botão "Teclas" na tela de opções abre outra tela, com a lista e um "Restaurar padrão" só das teclas |
| K24-Ok | Os avisos na tela mostram a tecla escolhida, no lugar do E fixo |

## Rodada 84 · Visual novo dos menus, PES-56 (2026-12-21)

| Código | Decisão |
|---|---|
| X132-A | No menu principal, os itens ficam numa coluna à esquerda, sobre uma faixa escura; o salão aparece no resto da tela |
| X133-C | A câmera do fundo do menu passeia pelo escritório |
| X134-A | No fundo do menu, o personagem escolhido fica parado, com a lanterna acesa, e troca junto com a escolha |
| U14-A | Mudam todas as telas de menu: principal, opções, teclas, Esc, fim de jogo e servidor dedicado. A HUD fica para a PES-57 |
| D22-A | Dois PRs: primeiro a letra, as cores e os botões; depois o salão no fundo |

## Rodada 85 · O passeio do fundo do menu, PES-56 (2026-12-21)

| Código | Decisão |
|---|---|
| X135-A | O passeio são cenas curtas: o letreiro do salão, a mesa comprida, a copa e a varanda com a chuva. A tela escurece entre uma e outra |
| X136-A | O personagem aparece em todas as cenas, num ponto diferente de cada uma, parado e com a lanterna acesa |
| X137-Ok | 12 s por cena, a câmera andando a cerca de 0,3 m/s, 0,5 s de escurecimento, e o passeio recomeça depois da última |

## Rodada 86 · HUD final, PES-57 (2026-12-21)

| Código | Decisão |
|---|---|
| H25-A | Como no protótipo: dinheiro e vida embaixo à esquerda, com números grandes; munição embaixo à direita, com o nome da arma em cima; "ONDA" em cima à direita, com o número grande em vermelho |
| H26-B | O dinheiro em branco; o ganho ("+50") em verde, por um instante |
| H27-B | A barra de vida branca, que fica vermelha (sem piscar) quando a vida baixa de 30 |
| H28-A | Os avisos com a tecla num quadrado vermelho e o texto ao lado: porta, barricada, arma na parede, caixa, arma no chão e reanimar |
| U15-A | Também mudam o aviso e os contadores dos power-ups, o "Você caiu!" e a barra de reanimar, a contagem da onda, o IP de quem hospeda, o contador de FPS e o nome sobre a cabeça dos colegas. A mira e o "x" de acerto continuam iguais |
| D23-A | Um PR só, com a release v0.4.11 |

## Rodada 87 · O resto do M5, PES-59 (2026-12-21)

| Código | Decisão |
|---|---|
| D24-A | Uma issue por item, aproveitando a PES-41 (tipos de zumbi) e a PES-30 (armas novas), que entram no M5. Issues novas para os sons, os power-ups novos, a progressão das armas, o gato e o teste final. Cada PR que muda o jogo continua com a sua release pequena |
| D25-A | A ordem: sons → zumbis → armas → power-ups → progressão → teste. Os sons vêm primeiro, para o que vem depois já nascer com som. A ferramenta de som por IA é escolhida na primeira rodada da issue dos sons, com um teste como o da Meshy e da Tripo |
| E14-A | A progressão das armas (RF-29) é uma máquina no mapa que melhora a arma da mão, com mais dano e pente maior, por um preço. É uma mecânica do gênero, com nome e visual próprios |
| E15-A | 2 tipos de zumbi novos no M5: o rápido e o tanque. O explosivo e o rastejante ficam na PES-41, para depois |
| E16-A | 2 armas novas no M5: o laser "Craudeeeee" e o laser que gruda, juntado com a arma das tarefas (enche uma barra no zumbi até ele explodir) |
| E17-B | O gato guia (RF-30) passa para o M7 · Puzzles e internet, onde guiar tem um motivo: ele mostra a pista dos puzzles |
| D26-A | O M5 fecha com a issue "Teste do M5 e release v0.5.0", com teste em grupo. A v0.5.0 precisa de um OK separado (R12-A) |

## Rodada 88 · Sons e música, PES-60 (2026-12-21)

| Código | Decisão |
|---|---|
| X138-A | ~~O teste compara a ElevenLabs e o Stable Audio, que fazem efeitos e música; a vencedora faz todos os sons~~ (revista na rodada 89 pela X146-B) |
| X139-A | Música no menu e um trecho curto quando a onda começa e quando termina. Na partida, só a chuva e o trovão. Nada que lembre o Call of Duty (RNF-06). ~~O trecho do começo da onda~~ (revisto pela N99-A) |
| X140-A | Os sons do mundo são 3D (zumbis, tiros dos colegas, portas, caixa, power-ups, trovão); a própria arma, a interface e a música tocam sem posição |
| L25-A | Cada PC toca os sons a partir do que já chega pela rede (tiro, golpe, morte, porta), sem nada novo na rede, como as animações (L16-Ok). Exceções: o abate (X161-A) e o trovão (N122-A) |
| F29-B | Dois controles de volume nas opções: "Efeitos" e "Música" |
| D27-A | 4 PRs, cada um com a sua release: (1) base, volume e armas; (2) zumbis e jogador; (3) mundo e as músicas da onda; (4) clima, lanterna, menus e a música do menu |
| X141-A | Efeitos em `.ogg` até 300 KB cada e músicas até 3 MB, em `assets/sounds/` e `assets/music/` |

## Rodada 89 · De onde vêm os sons, PES-60 (2026-12-21)

| Código | Decisão |
|---|---|
| X142 | ~~Os prompts do teste das ferramentas de IA~~ (deixou de valer com a X146-B) |
| X143-B | A comparação dos candidatos é no jogo, com um script temporário (fora do repositório) que toca cada um por uma tecla |
| X144-B | Os arquivos do teste ficam em `assets/sounds/test/`, fora do git; só o escolhido entra, já em `.ogg` |
| X145 | ~~O plano das ferramentas de IA no teste~~ (deixou de valer com a X146-B) |
| X146-B | Os sons e as músicas vêm do Freesound, não de IA. O RNF-05 muda só para os sons. Vale confirmar com quem organiza o desafio |
| X147-C | Valem sons CC0, CC BY e CC BY-NC (sem uso comercial), porque o jogo não vai ser vendido nem divulgado para uso comercial. Os CC BY e CC BY-NC ganham crédito no README e nas notas da release. ~~Só CC0 e CC BY (X147-B)~~ (revisto no mesmo dia) |
| X148-A | O nome de cada arquivo leva o som e o número do Freesound (ex.: `tiro_759397`); pelo número, o agente acha autor e licença, converte para `.ogg` e põe no teste |
| X149-Ok | As buscas do primeiro teste: tiro, zumbi, trovão e música do menu |
| N99-A | No começo da onda, o efeito de uma horda gemendo cada vez mais alto, sem posição, no lugar da música curta. A música curta fica só no fim da onda |

## Rodada 90 · Os sons das armas, PES-60 (2026-12-21)

| Código | Decisão |
|---|---|
| N100-A | Cada gemido de zumbi sorteia um dos dois arquivos escolhidos |
| X150-Ok | Os sons das armas que faltavam: Daily, Sprint, régua no ar e no zumbi, recarga e clique sem munição |
| X151-A | O agente busca no Freesound até 3 candidatos por som, só com as licenças aceitas, e o usuário escolhe ouvindo no jogo |
| F30-A | "Efeitos" e "Música" de 0 a 100%, de 5 em 5%, lembrados como as outras opções; começam em 100% e 50% |
| N101-A | Os tiros dos colegas se ouvem até 40 m, diminuindo com a distância |

## Rodada 91 · Sons dos zumbis e do jogador, PES-60 (2026-12-21)

| Código | Decisão |
|---|---|
| N102-A | O zumbi geme de tempos em tempos enquanto está vivo; cada um sorteia uma espera de 4 a 10 s entre um gemido e outro, e cada PC sorteia o seu |
| N103-A | No máximo 6 zumbis gemendo ao mesmo tempo em cada PC; com 6, o zumbi sorteia uma nova espera |
| N104-A | O zumbi se ouve até 25 m, diminuindo com a distância |
| X152-A | Um rosnado curto a cada ataque do zumbi, em 3D, no jogador e na tábua (o PC não sabe qual foi). No teste, o usuário escolheu os três candidatos, sorteados a cada ataque |
| X153-A | Um gemido final curto na morte do zumbi, em 3D |
| X154-A | Um som de pancada, sem voz, ao levar dano, igual para todos os personagens: sem posição para quem levou, em 3D para os colegas |
| X155-A | Um som ao cair e outro ao ser reanimado, em 3D para todos |
| X156-A | Coração batendo em loop com a vida abaixo de 30, só para o dono, sem posição |
| X157-A | Passos do próprio jogador e dos colegas (3D), no ritmo da velocidade, mais baixos agachado; cada PC calcula pela posição. Os zumbis não têm passos |
| X158-A | O passo é de tênis em piso duro; os candidatos de piso de cerâmica e de concreto não serviram |

## Rodada 92 · Valores dos sons do jogador, PES-60 (2026-12-21)

| Código | Decisão |
|---|---|
| N105-A | Um passo a cada 2 m andados no chão: 2,5 por segundo andando, 4 correndo e 1,3 agachado |
| N106-A | Agachado, o passo fica 8 dB mais baixo (cerca de 40% do volume) |
| N107-A | Os passos dos colegas se ouvem até 15 m |
| N108-B | A pancada, o cair e o reanimado dos colegas se ouvem até 40 m, como os tiros |
| X159-A | Caída, o coração continua batendo; ele para quando a vida volta a 30 ou mais ou quando ela vira espectadora |

## Rodada 93 · Tiro do Grampeador e animações do zumbi (2026-12-21)

No teste da v0.4.13, o usuário notou o tiro do Grampeador cerca de 1 s atrasado: o arquivo começava com um ruído baixo, e as batidas fortes só vinham em 0,6 e 0,9 s. Também pediu trocas de animação mais suaves e um balanço no membro atingido.

| Código | Decisão |
|---|---|
| X160-B | O tiro do Grampeador fica só com a batida principal, um "clac" seco de cerca de 0,2 s |
| D28-A | A correção do tiro sai num PR pequeno (release v0.4.14); as animações e o balanço viram uma issue nova no M5, "Zumbi: animações mais suaves e reação ao tiro", com o RF-58 |
| N109-A | A mistura entre as animações do zumbi passa de 0,1 s para 0,25 s, ~~e o ataque passa a misturar de verdade, sem pular para o começo~~ (medido em 2026-12-22: o ataque já misturava; só o tempo era curto). ~~X50-A (0,1 s)~~ |
| N110-A | O servidor gira o zumbi aos poucos, até 360° por segundo (meia volta em 0,5 s), sem mudar a rede |
| N111-A | A cada acerto, o servidor manda a todos um recado pequeno com o zumbi e o osso atingido |
| N112-A | O osso atingido (cabeça, tronco, braço ou perna) gira cerca de 15° para trás, na direção do tiro, e volta em 0,25 s; vários tiros somam até um limite |

## Rodada 94 · Som de abate e câmera (2026-12-21)

No mesmo teste, o usuário pediu um som de abate, um balanço leve da câmera ao andar e uma inclinação ao deslizar.

| Código | Decisão |
|---|---|
| D29-A | O som de abate entra na parte 3 da PES-60; o balanço e a inclinação da câmera viram uma issue nova no M5 (PES-66), com o RF-59 |
| X161-A | O abate toca um som curto só para quem matou, sem posição, junto com o gemido final do zumbi. O servidor avisa quem matou com um recado pequeno, porque o PC só via o dinheiro. É uma exceção à L25-A. Os colegas ouvem só o gemido |
| X162-A | O mesmo som em todo abate, também no tiro na cabeça |
| N113-A | O balanço da câmera é leve: sobe e desce cerca de 2 cm e vai 1 cm para o lado, no ritmo dos passos (N105-A). Correndo, um pouco mais forte; parada ou no ar, nada |
| N114-A | Uma chave "Balanço da câmera" nas Opções, ligada por padrão, que também tira a inclinação, por causa do enjoo |
| N115-A | No deslize, a câmera inclina 6° para a esquerda em 0,15 s e volta quando o deslize acaba |

## Rodada 95 · Ordem do resto do M5 (2026-12-21)

| Código | Decisão |
|---|---|
| D30-A | PES-60 parte 3 → parte 4 → PES-65 (zumbi mais vivo) → PES-66 (câmera) → PES-41 (zumbi rápido e tanque): fecha os sons primeiro, e os zumbis novos já nascem com as animações suaves |

## Rodada 96 · Sons do mundo e da onda (2026-12-21)

A parte 3 da PES-60 (D27-A), com o som de abate (D29-A).

| Código | Decisão |
|---|---|
| X163-A | Entram 8 sons: a horda no começo da onda, a música curta no fim da onda, o abate, a porta, a compra, o sorteio da caixa, pegar um power-up e as tábuas (arrancada e pregada). Ficam de fora o power-up aparecendo, pegar uma arma do chão e o fim de jogo |
| N116-A | A horda começa baixinho nos últimos 5 s da pausa, chega ao máximo quando a onda começa e some em 3 s |
| N117-A | A porta, a caixa e as tábuas se ouvem até 25 m, como os zumbis |
| N118-A | A música do fim da onda segue o volume "Música"; a horda e os outros, o volume "Efeitos" |
| X164-A | A compra, só quem comprou ouve, sem posição |
| X165-A | Pegar um power-up, todos ouvem, sem posição, porque ele vale para o grupo todo |
| X166-A | ~~O abate é um carimbo batendo no papel, no tema escritório, sem lembrar o Call of Duty (RNF-06)~~ (revisto em 2026-12-22, ver X170-A e X171: um som de jogo, não necessariamente de escritório) |
| X167-B | O sorteio da caixa toca uma roleta, com cliques que vão ficando mais lentos |
| X168-Ok | As buscas no Freesound: fim da onda (`horror stinger`, `dark music sting`), abate (`rubber stamp`, `stamp paper`), porta (`wooden door slide`, `wood scrape`), compra (`cash register`, `coins`), caixa (`roulette spin`), power-up (`notification chime`, `power up`), tábua arrancada (`wood plank break`, `wood crack`), tábua pregada (`hammer nail wood`) |

## Rodada 97 · Roleta e tábuas (2026-12-21)

| Código | Decisão |
|---|---|
| N119-A | A roleta repete enquanto a caixa sorteia; no último segundo, fica mais lenta e grave, até 70% da velocidade, e para quando a arma para |
| X169-Ok | Cada tábua arrancada sorteia um de dois estalos; quando sai a última, toca a madeira quebrando no lugar deles |

## Rodada 98 · Som de compra (2026-12-21)

| Código | Decisão |
|---|---|
| N120-A | A caixa registradora toca no PC de quem compra, na hora do E, se o dinheiro dá para pagar, sem esperar o servidor, como as marcas de acerto (L10-A). Num caso raro (duas pessoas pagam a caixa no mesmo instante), quem perdeu ouve o som mesmo assim |

## Rodada 99 · Efeito de abate na retícula (2026-12-21)

No teste da v0.4.15, o usuário pediu um efeito na retícula para o abate, além do carimbo.

| Código | Decisão |
|---|---|
| D31-A | Um PR pequeno na PES-60, antes da parte 4 (release v0.4.16) |
| H29-A | ~~No abate, o "x" da marca de acerto fica maior (de 30 para 44 px) (revisto em 2026-12-21, ver H31-A: de 16 para 24 px) e dourado.~~ (revisto em 2026-12-22, ver H33-A: no abate, uma caveira no lugar do "x"; o dourado continua, H35-B) Usa o mesmo recado do carimbo (X161-A) |
| H30-A | ~~A marca do abate fica 0,4 s, o dobro do acerto comum~~ (revisto em 2026-12-22, ver H37-B: 0,6 s) |

## Rodada 100 · Marca de acerto mais fina (2026-12-21)

No teste do PR #76, o usuário pediu um "x" mais fino e notou que o "x" do abate ficava abaixo do centro da retícula. A causa: o "x" era uma letra, e a letra minúscula fica na metade de baixo da caixa do texto, que só estava centrada no tamanho 30.

| Código | Decisão |
|---|---|
| H31-A | O "x" deixa de ser uma letra e vira duas linhas de 2 px cruzando no centro exato da retícula: 16 px de lado no acerto ~~e 24 px no abate (H29-A)~~ (o abate virou caveira, H33-A) |
| H32-A | As linhas não têm contorno escuro |

## Rodada 101 · Caveira e som de abate arcade (2026-12-21)

No teste do "x" fino, o usuário pediu uma caveira que aparece rápido, num "drop" com fade, e um som de abate mais arcade, não necessariamente de escritório.

| Código | Decisão |
|---|---|
| D32-A | A mudança continua no PR #76; a release v0.4.16 sai com a caveira e o som novo |
| H33-A | No abate, a caveira substitui o "x" dourado; o "x" fino continua nos acertos |
| H34-C | A caveira vem de um pacote de ícones livre (CC0 ou CC BY 4.0), escolhida entre candidatos |
| H35-B | Dourada (a cor do H29-A), com 32 px |
| H36 | (resposta do usuário) O "drop" é a caveira nascer grande e diminuir até o tamanho normal, sempre no centro. Os valores ficaram para a H40 |
| H37-B | A caveira fica 0,6 s |
| H38-B | O "x" fino dos acertos pode aparecer por baixo da caveira |
| X170-A | O carimbo dá lugar a um som arcade, escolhido no jogo entre candidatos do Freesound (CC0 ou CC BY 4.0, até 0,4 s, nada parecido com o Call of Duty, RNF-06) |

## Rodada 102 · Qual caveira e qual som (2026-12-22)

| Código | Decisão |
|---|---|
| H39-A | A caveira sólida, com olhos vazados, do Font Awesome Free 6.7.2 (CC BY 4.0, com crédito no README e nas notas da release). Ficaram de fora a caveira com ossos cruzados (Font Awesome), a do emoji (Twemoji) e duas do OpenGameArt (uma em pixel art e uma realista) |
| H40-B | A caveira nasce com 2 vezes o tamanho e transparente, encolhe até o tamanho normal em 0,1 s enquanto aparece e some aos poucos nos últimos 0,2 s |
| H41-A | A caveira cobre a cruz da mira enquanto aparece |
| X171 | (escolhido no teste) O som de abate é o "User Interface Elegant Wooden Confirmation Sound" (Freesound 822568, qubodup, CC0). Antes dele, dois grupos de candidatos não serviram: o primeiro, de moedas e power-ups de 8 bits, era animado demais; o segundo, de batidas e socos de fliperama, era pouco satisfatório |
| X172-A | O gemido final do zumbi fica 6 dB mais baixo para todos: no teste, ele cobria o som de abate |

## Rodada 103 · Clima, lanterna e menus, PES-60 (2026-12-22)

A parte 4 da PES-60 (D27-A), a última dos sons.

| Código | Decisão |
|---|---|
| X173-A | Entram a chuva, o trovão, a lanterna, o clique dos menus e a música do menu. O zumbido da lâmpada que falha fica de fora |
| N121-A | A chuva é em 3D, vinda da varanda, até 25 m |
| X174-A | Três trovões de até 9 s, sorteados |
| N122-A | O trovão vem de 1 a 3 s depois do relâmpago, igual para todos: o servidor manda o atraso e qual trovão no aviso do relâmpago, que já existia. É uma exceção à L25-A |
| N123-A | Com "Luz piscando" desligada, o trovão toca mesmo assim |
| N124-A | O clique da lanterna toca sem posição para o dono e em 3D, até 10 m, para os colegas |
| X175-A | Nos menus, som só ao clicar em botões e chaves |
| N125-A | A música do menu some em 1 s quando a partida começa e volta no menu principal |
| X176-A | A chuva e o trovão tocam também no menu principal, junto com a música |
| X177-Ok | As buscas no Freesound para a chuva, a lanterna e o clique dos menus |

## Rodada 104 · Os sons escolhidos no teste, PES-60 (2026-12-22)

| Código | Decisão |
|---|---|
| X178 | Chuva: "Gentle rain on metal roof" (509113, wlabarron, CC0) |
| N126 | A chuva toca no volume do arquivo (0 dB) |
| X179 | Os três trechos do trovão (681517, PNMCarrieRailfan, CC BY-NC 4.0) servem |
| X180 | Lanterna: "Small_Flashlight_Click_on_Fast.wav" (502506, Rudmer_Rotteveel, CC0) |
| X181 | Menus: "UI Click Soft Tap" (878237, Qvantor, CC0) |
| X182 | A emenda da música do menu (155139, burning-mir, CC0) está boa |

## Rodada 105 · Zumbi mais vivo, PES-65 (2026-12-22)

O que faltava decidir depois da rodada 93.

| Código | Decisão |
|---|---|
| D33-A | Dois PRs: primeiro a mistura das animações e o giro (v0.4.18), depois a reação ao tiro (v0.4.19) |
| N127-A | Enquanto o corpo gira, os pés já vão na direção nova, e o ataque não espera o giro |
| N128-A | Os balanços de vários tiros somam até 30° |
| N129-A | O balanço vai em 0,05 s e volta em 0,20 s, como um tranco |
| N130-A | Num tiro com várias bolinhas, cada parte atingida balança uma vez |
| N131-A | A régua balança o tronco para trás |
| N132-A | A área da cabeça que leva tiro acompanha o balanço |
| L26-A | Quem atira também espera o recado do servidor para ver o balanço |

## Rodada 106 · Câmera, PES-66 (2026-12-22)

O que faltava decidir depois da rodada 94. As medidas são de ponta a ponta.

| Código | Decisão |
|---|---|
| N133-A | Correndo, o balanço é de 3 cm de altura e 1,5 cm de lado (andando, 2 cm e 1 cm) |
| N134-A | Agachada, 1 cm de altura e 0,5 cm de lado |
| N135-A | Mirando, sem balanço |
| N136-A | O balanço cresce e some aos poucos, em 0,2 s, também ao pular e ao mirar |
| N137-A | Depois do slide, a câmera volta em 0,15 s, também ao sair dele pulando |
| H42-A | A arma acompanha a câmera e fica parada na tela |
| U16-A | O texto da chave é "Balanço da câmera (desligue se sentir enjoo)", logo abaixo de "Luz piscando" |
| D34-A | Um PR só, com a release v0.4.20 |

## Rodada 107 · Tipos de zumbi: os valores, PES-41 (2026-12-22)

| Código | Decisão |
|---|---|
| N138-A | O rápido anda a 4 m/s |
| N139-A | O rápido tem metade da vida do comum da mesma onda |
| N140-A | O rápido tira 15 por golpe, no ritmo do comum |
| N141-A | O rápido vem da onda 4 em diante: 20% da onda, mais 5% por onda, até 40%, no lugar de comuns |
| N142-A | O tanque anda a 0,5 m/s |
| N143-A | O tanque tem 4 vezes a vida do comum da mesma onda |
| N144-A | O tanque tira 50 por golpe |
| N145-A | O tanque vem da onda 7 em diante: 1, e mais 1 a cada 3 ondas. Em grupo, aumenta como o total da onda (Z23-A) |
| G36-A | Os dois pagam igual ao comum |
| D35-A | Dois PRs: o rápido (v0.4.21), depois o tanque (v0.4.22) |

## Rodada 108 · Tipos de zumbi: visual e comportamento, PES-41 (2026-12-22)

| Código | Decisão |
|---|---|
| X183-A | Um modelo novo na Meshy para cada tipo |
| X184-A | O rápido é um estagiário: magro e jovem, camisa social rasgada, gravata frouxa e crachá, sem sangue |
| X185-A | O tanque é um segurança do prédio: enorme e largo, uniforme escuro rasgado e colete |
| X186-A | O tanque tem 2,10 m |
| X187-A | Os nomes são "Estagiário" e "Segurança", só nas notas da release e nos docs |
| X188-A | Os sons atuais em outro tom: mais agudo no rápido, mais grave no tanque |
| N146-A | O rápido arranca uma tábua em 1,5 s, como o comum; o tanque, em 0,75 s |
| N147-A | Os rápidos são sorteados no meio dos comuns; os tanques vêm só na segunda metade da onda |
| D36-A | O código do rápido começa com o modelo atual correndo; o modelo novo entra no mesmo PR, antes da release |

## Rodada 109 · O zumbi gordo explosivo, PES-41 (2026-12-22)

Pedido do usuário ao responder a rodada 108.

| Código | Decisão |
|---|---|
| E18 | O zumbi gordo explosivo entra no M5 (revê a E15-A). O rastejante continua para depois |
| N148-A | Explode perto do jogador (encostou, incha por 1 s e explode) ou na hora, ao morrer |
| N149-A | A explosão tira 80 no centro, caindo até 20 a 3 m |
| N150-A | A explosão também atinge outros zumbis, sem pagar dinheiro |
| N151-A | Anda a 0,8 m/s |
| N152-A | Tem a mesma vida do comum da onda |
| N153-A | Vem da onda 5 em diante, 10% da onda, no lugar de comuns e sorteado no meio deles |
| N154-A | Arranca tábuas como o comum, e a explosão não quebra tábuas |
| X189-A | É um funcionário da copa: muito gordo, avental e camisa estourando, barriga inchada com um brilho verde, sem sangue |
| X190-A | O nome é "Estufado" |
| D37-A | Entra num terceiro PR, depois do Segurança (v0.4.23) |

## Rodada 110 · A altura do Estagiário, PES-41 (2026-12-22)

| Código | Decisão |
|---|---|
| X191-A | O Estagiário tem 1,76 m, um pouco mais baixo que o zumbi comum |

## Rodada 111 · O Segurança, PES-41 (2026-12-22)

| Código | Decisão |
|---|---|
| N155-A | A reação ao tiro é um terço da do comum: 5° por tiro, até 10° |
| N156-A | A área que leva tiro cresce com o corpo: 90 cm de largura, até 1,70 m, e 17 cm de raio na cabeça |
| X192-A | Ele usa o andar cambaleante do próprio arquivo; bater e cair são os do comum. O grito do arquivo fica de fora |
| X193-A | A voz é 25% mais grave |
| N157-A | Uma área extra, só para os tiros, cobre os ombros e os braços: com a N156-A, 62% dos tiros ali passavam direto |

## Rodada 112 · O Estufado, PES-41 (2026-12-22)

| Código | Decisão |
|---|---|
| X194-A | A explosão é uma nuvem verde, de gosma e fumaça, que se espalha até os 3 m e some em cerca de 1 s. Sem clarão e sem sangue |
| X195-A | O som é um estouro molhado e abafado, escolhido no jogo entre 3 do Freesound. Escolhido: o 3, "Messy Splat 3a" misturado com "Muffled Boom" |
| X196-A | Ele tem 1,80 m |
| X197-A | Ele usa o andar do próprio arquivo, mais lento, no passo dos 0,8 m/s |
| X198-A | A voz é 10% mais grave |
| N158-A | Paredes e portas fechadas param a explosão |
| N159-A | Um Estufado morto por uma explosão também explode |
| N160-A | Com o Formatar, os Estufados só caem |
| N161-A | A área que leva tiro tem 90 cm de largura |

## Rodada 113 · Os dois lasers, PES-30 (2026-12-22)

| Código | Decisão |
|---|---|
| N162-A | O "Craudeeeee" carrega por 1 s, segurando o botão, e dispara sozinho. Soltar antes cancela, sem gastar munição |
| N163-A | ~~O raio atravessa todos os zumbis da linha~~ (revisto na rodada 115: é um cone) |
| N164-A | ~~300 de dano, 600 na cabeça~~ (revisto na rodada 115, N175-A); pente de 4 e reserva de 20 |
| N165-A | O laser que gruda enche a barra em 1,5 s no comum e no Estufado, 0,75 s no Estagiário e 6 s no Segurança |
| N166-A | Ele gruda a até 20 m, enquanto o botão está segurado |
| N167-A | Solto, a barra espera 2 s e esvazia. Dois jogadores no mesmo zumbi enchem 2 vezes mais rápido |
| N168-A | Com a barra cheia, o zumbi explode: 200 de dano no centro, caindo até 50 a 3 m, só em zumbis |
| N169-A | O laser que gruda tem um pente de 10 s de uso e uma reserva de 40 s |
| G37-A | R$ 50 por zumbi morto, inclusive os da explosão do laser. O que gruda só paga a morte; o "Craudeeeee" paga também o acerto (R$ 10) ~~e o abate na cabeça (R$ 80)~~ (revisto na rodada 115, G40-A) |
| G38-A | Os dois saem só na caixa misteriosa: 15% cada um, 35% a Daily e 35% a Sprint |
| D38-A | Dois PRs: o "Craudeeeee" (v0.4.24) e o laser que gruda (v0.4.25) |

## Rodada 114 · O Deploy, PES-30 (2026-12-22)

| Código | Decisão |
|---|---|
| X199-A | O nome na tela é "Deploy"; "Craudeeeee" fica só como apelido |
| X200-A | A arma é um megafone |
| X201-A | ~~O raio é laranja, grosso e some rápido~~ (revisto na rodada 115, X207-A: ondas de som) |
| X202-A | Um grito gravado pela equipe ~~e sons do Freesound na carga e no disparo~~ (revisto na rodada 115, X209-A: só a voz) |
| L27-A | Todos por perto ouvem a voz, que é cortada se a carga for cancelada |
| N170-A | Carregando, dá para andar e pular, mas não correr. Trocar de arma, usar a régua ou cair cancela |
| N171-A | ~~O raio sai exato no centro da mira~~ (revisto na rodada 115: é um cone) |
| N172-A | A recarga leva 3 s |
| H43-A | Um anel em volta da mira enche no 1 s da carga |
| G39-A | Enquanto o laser que gruda não chega (v0.4.24), a caixa sorteia 15% de Deploy, 42,5% de Daily e 42,5% de Sprint |
| X203-Ok | O prompt do megafone para a Meshy, na issue |

## Rodada 115 · O Deploy vira um grito em cone, PES-30 (2026-12-22)

Depois do primeiro teste, o raio virou um grito: a carga toca a primeira palavra ("Caralho..."), e o ataque é o "...Craudeeeee", um cone que causa dano enquanto dura.

| Código | Decisão |
|---|---|
| X204-A | A equipe grava a própria imitação do grito; o áudio original do meme não entra |
| N173-A | O grito dura 2 s |
| N174-A | O cone tem 8 m de alcance e 40° de abertura. Ele segue a mira, as paredes protegem e os colegas não levam dano |
| N175-A | 200 de dano por segundo (400 no grito inteiro), sem bônus na cabeça |
| N176-A | Soltar o botão não corta o grito |
| N177-A | Trocar de arma, usar a régua ou cair corta o grito, e a munição dele se perde |
| G40-A | R$ 10 por zumbi atingido, uma vez por grito, e R$ 50 por morte |
| X207-A | Ondas de som laranja saem do megafone |
| X208-A | A voz tem efeito de megafone |
| X209-A | Só a voz, sem outros sons na carga e no disparo |
| X210-A | Duas versões da primeira palavra, "Caralho..." e "Caraca...", com uma chave nas Opções |

As perguntas X205 e X206 (os sons da carga e do disparo) perderam o sentido com a X209-A.

**Depois do teste do grito** (2026-12-22):

| Código | Decisão |
|---|---|
| X211-A | A chave do palavrão vem ligada de fábrica |
| X212-A | O texto da chave é "Palavrão no grito do Deploy" |
| N178-A | O R durante o grito não faz nada até ele acabar |
| X213-A | O crédito da voz é "Voz do Deploy: equipe da Referência Digital", sem o nome de quem gravou |

## Rodada 116 · A Deadline, PES-30 (2026-12-22)

| Código | Decisão |
|---|---|
| X214-A | O laser que gruda se chama "Deadline" na tela |
| X215-A | A arma é um leitor de código de barras |
| X216-A | O laser é vermelho, fino e brilhante |
| X217-A | Na explosão, voam papéis: as tarefas do zumbi |
| H44-A | A barra fica em cima do zumbi, e todos a veem |
| X218-A | Bipes cada vez mais rápidos conforme a barra enche |
| X219-A | A explosão é um estouro curto com papéis. Os sons vêm do Freesound, escolhidos no jogo |
| L28-A | Os colegas veem o laser e ouvem os bipes até 25 m |
| N179-A | Com o laser ligado, dá para andar e pular, mas não correr |
| N180-A | A recarga leva 3 s |
| N181-A | A munição só gasta com o laser grudado num zumbi |
| N182-A | A barra não tira vida. Quem morre antes por outro tiro cai sem explodir |
| G41-A | Com dois lasers no mesmo zumbi, quem encheu a maior parte recebe os R$ 50 dele e os dos mortos na explosão |
| X220-Ok | O prompt do leitor para a Meshy, na issue |
| X221-A | O vidro da frente fica escuro parado e acende em vermelho com o laser ligado |
| D39-A | O código começa antes de o Deploy sair, numa branch feita a partir da dele. O Deploy continua saindo primeiro |
| X222 | (escolhido no teste) O bipe é o 1, "Barcode Scanner Beep" (Freesound 883510, Qvantor, CC0) |
| X223 | (escolhido no teste) O estouro é o 1, "paper explosion.wav" (264167, Reitanna, CC0) misturado com "paper_debris.wav" (45825, themfish, CC BY 4.0) |

## Rodada 117 · Fotografia e Café, PES-61 (2026-12-22)

| Código | Decisão |
|---|---|
| D40-A | As perguntas da PES-61 começam enquanto a gravação do Deploy não chega |
| N183-A | A Fotografia dura 10 s: 6 s em preto e branco e 4 s com a cor voltando |
| N184-A | Os zumbis voltam a andar quando a cor volta por completo |
| N185-A | Os congelados levam dano e pagam dinheiro normais |
| N186-A | A chegada de zumbis novos pausa e depois continua de onde parou |
| N187-A | O pavio do Estufado também congela e depois continua |
| H45-A | Só o cenário 3D perde a cor |
| N188-A | O Café dura 30 s |
| N189-A | O Café dobra a velocidade dos tiros e da recarga; a régua não muda |
| N190-A | No Grampeador, segurar o botão atira sozinho, a cada 0,15 s |
| N191-A | No Deploy, a carga cai para 0,5 s, com a voz acelerada; o grito não muda |
| N192-A | Na Deadline, a barra enche na metade do tempo |
| X224-A | Os nomes na tela são "Fotografia" e "Café" |
| X225-A | As cores são branco (Fotografia) e café com leite (Café) |
| N193-A | Os 7 power-ups têm a mesma chance |
| H46-A | Contador na tela nos dois |
| X226-A | Sons próprios: um clique de câmera e um gole de café |
| D41-B | Um PR só, com os dois |
| D42-A | Publicar sem esperar a gravação do Deploy: a Deadline, a Fotografia e o Café saem juntos (revê a D38-A e a D39-A). O Deploy fica fora da caixa até ter a voz, e a caixa sorteia 40% de Daily, 40% de Sprint e 20% de Deadline |
| D43-A | Para acelerar: o agente decide os detalhes pequenos e os lista nos Pontos do PR; o usuário decide as ideias, as regras e os valores principais |

## Rodada 118 · A máquina de melhorar armas, PES-62 (2026-12-22)

| Código | Decisão |
|---|---|
| X229-A | A máquina é uma impressora 3D, "Refatorar" |
| W49-A | Ela fica num dos escritórios de vidro, depois da P1 |
| G42-A | Melhorar uma arma custa R$ 2.500 |
| N194-A | Cada arma melhora uma vez só |
| N195-A | Dano em dobro, pente e reserva 50% maiores. Na Deadline, a barra enche na metade do tempo e a explosão causa o dobro |
| N196-A | Todas as armas melhoram, menos a régua |
| N197-A | A pessoa paga, espera 3 s e pega a arma de volta; nesse tempo, usa a outra |
| N198-A | A arma continua melhorada no chão, e um colega pode pegá-la |
| X230-A | O nome ganha "2.0", e a arma, um brilho azul |
| W50-Ok | Observação do usuário: haverá outros mapas e o ônibus, então nada fica centralizado no escritório. Cada mecânica é uma peça que qualquer mapa pode receber |
| D44-A | O M5 fecha agora: a v0.5.0 sai com o que já existe, e as perguntas do M6 começam. O modelo da impressora e o Deploy entram depois, em versões pequenas |

## Rodada 119 · A cidade do ônibus, PES-48 (2026-12-22)

| Código | Decisão |
|---|---|
| E19-A | Os outros mapas são regiões da cidade, na mesma partida, ligadas pelo ônibus |
| W51-B | 4 paradas: a rua do escritório e 3 regiões |
| W52-A | O ônibus dá uma volta fixa, sempre no mesmo sentido |
| N199-C | Ele só parte quando alguém manda |
| N200-A | Andar nele é de graça |
| N201-A | Quem fica para trás espera a próxima volta ou vai a pé pela névoa, com risco |
| N202-A | A névoa tira a visão e traz zumbis que só existem nela |
| N203-A | Alguns zumbis sobem no ônibus durante a viagem |
| N204-A | A onda é uma só para todos, e os zumbis chegam perto de cada jogador |

## Rodada 120 · Como o ônibus anda, PES-48 (2026-12-22)

| Código | Decisão |
|---|---|
| N205-A | Um toque no E no painel da frente: o ônibus buzina e sai 5 s depois |
| N206-A | Cada parada tem um botão para chamar o ônibus: ele buzina, espera 10 s e vai até lá sem parar no caminho |
| N207-A | Outro toque no E cancela a saída |
| W55-A | Cerca de 30 s entre as paradas (uns 220 m) |
| X231-A | Ninguém dirige: o ônibus é automático, com voz de GPS |
| D45-A | Tudo em blocos cinza primeiro (térreo e rua → ônibus com 4 paradas → zumbis no ônibus → névoa), depois a arte de cada região |
| W53-Ok | As regiões: posto de gasolina, data center e shopping |
| W54-Ok | O andar de baixo é uma recepção pequena, com portas de vidro para a rua |

## Rodada 121 · O andar de baixo e a rua, PES-47 (2026-12-22)

| Código | Decisão |
|---|---|
| G43-A | Uma porta nova, a P3, de R$ 1.500, no lugar da entrada de zumbis da escada |
| W56-A | Até a P3 abrir, nenhum zumbi vem dali. Depois, eles sobem e descem a escada livremente |
| W57-A | A recepção tem 2 janelas com tábuas |
| N208-A | Na rua, os zumbis saem do chão perto do jogador, sem tábuas |
| W58-A | A rua é curta, de 15 × 40 m, com carros parados |
| N209-A | Uma arma na parede da recepção; o resto fica nas regiões |
| N210-A | Depois do teste: na rua, os zumbis saem do chão a 10 a 15 m do jogador (eram 5 a 8 m, muito perto) |

## Rodada 122 · O ônibus e as 4 paradas, PES-48 (2026-12-23)

| Código | Decisão |
|---|---|
| N211-A | O zumbi a mais de 60 m de todos os jogadores some e volta perto de alguém. Não conta como morto nem dá dinheiro |
| N212-A | O ônibus atropela e mata os zumbis, mas ninguém ganha dinheiro |
| N213-A | Quem foi eliminado volta na parada mais perto de um colega vivo; se ele estiver no escritório, volta no salão |
| W59-A | Cada região é uma área aberta de 40 × 40 m, com um prédio simples em que dá para entrar. Os zumbis saem do chão lá fora |
| G44-A | Daily no posto, Sprint no data center e as duas no shopping. As novidades de cada região vêm com a arte |
| X232-A | Por enquanto, um aviso na tela e um sinal sonoro; depois, alguém da equipe grava a voz do GPS |

## Rodada 123 · Os zumbis no ônibus, PES-67 (2026-12-23)

| Código | Decisão |
|---|---|
| N214-A | O zumbi aparece agarrado do lado de fora de uma abertura e leva 2 s para entrar. Dá para atirar nele antes |
| N215-A | 3 por viagem com 1 jogador a bordo, mais 1 por jogador extra (6 com 4), espalhados pela viagem |
| N216-A | Eles contam na onda e dão dinheiro normal. Na pausa entre as ondas, a viagem é tranquila |
| N217-A | Só sobem o zumbi comum e o Estagiário |
| N218-A | Os zumbis que já estão dentro quando o ônibus parte viajam junto e continuam atacando, sejam de que tipo forem |
| N219-A | As armas soltas no chão do ônibus viajam junto, e dá para pegá-las no caminho |
| X233-A | Uma batida na lataria, vinda do lado certo, e um rosnado avisam que um está subindo |
| X234 | A batida é a "metal bang.mp3" (414848, Link-Boy, CC0), escolhida no teste entre 4 |

## Rodada 124 · A névoa, PES-68 (2026-12-23)

| Código | Decisão |
|---|---|
| W60-A | A névoa fica só na estrada, entre as paradas. A rua do escritório e as regiões ficam limpas, e ela fecha aos poucos na saída |
| X235-A | A pé, na névoa, dá para ver a cerca de 8 m |
| X236-A | Do ônibus, vê-se a mesma névoa do lado de fora, e o corredor fica limpo |
| N220-A | A névoa tem um zumbi próprio, que ataca e some: quase sem som, dá um golpe, recua e volta por outro lado. Tem metade da vida do comum, tira 20 e corre a 6 m/s |
| N221-A | Um a cada 10 s por jogador a pé na névoa, até 2 por jogador. São extras: não contam na onda, não dão dinheiro e aparecem até na pausa |
| N222-A | Ele desiste e some quando o jogador sai da névoa |
| N223-A | Os zumbis comuns continuam saindo do chão na estrada |
| X237-A | Ele usa o corpo do zumbi comum, como uma sombra escura de olhos acesos |
| X238-A | O nome dele é 404 |

## Pedidos do usuário depois da v0.5.3 (2026-12-23)

| Código | Decisão |
|---|---|
| D46-Ok | As issues e os afazeres saem do Linear e ficam no [07-afazeres.md](07-afazeres.md), para ganhar tempo. Os títulos dos PRs deixam de levar o ID |
| D47-Ok | Só os poucos modelos que ficarem ruins de outro jeito são feitos na Meshy; os outros vêm de código ou de referências da internet |
| X239-Ok | O zumbi que morre fica mole no chão por um momento (*ragdoll*), no lugar da animação pronta (revê a X51-A) |
| X240-Ok | Pequenos brilhos amarelos nos olhos dos zumbis |
| X241-Ok | O ônibus fica parecido com o da foto de referência: velho, amarelo e enferrujado. O destino corre da direita para a esquerda numa placa na frente, acima do vidro |
| X242-Ok | O som antes da onda é de suspense, com o ápice quando ela começa e o texto da onda aparece na tela (revê a N99-A e a N116-A) |
| N224-Ok | Os zumbis se penduram na janela do ônibus antes de entrar, com a animação feita por código (revê os 2 s da N214-A) |
| N225-Ok | O jogo fica mais parecido com um FPS frenético. Os valores ficam para a rodada 125 |
| W61-Ok | O mapa fica mais livre: um descampado, sem paredes, com algo que atrapalhe a visão, como uma plantação. Os detalhes ficam para a rodada 125 |
| W62-Ok | A chuva vira um evento aleatório, que vale na cidade e no escritório. Os detalhes ficam para a rodada 125 |

## Rodada 125 · Ritmo, mapa livre e chuva (2026-12-23)

| Código | Decisão |
|---|---|
| N226-A | O zumbi comum anda a 1,5 m/s na onda 1 e acelera até 4,5 m/s na onda 6 (era 0,4 em todas; revê a X49) |
| N227-A | Com 1 jogador: 10 zumbis na onda 1, mais 5 por onda, até 14 vivos, 2 por segundo (eram 6, mais 3, até 6, 1 por segundo; revê a Z22-A, a Z24-A e a Z25-A). O FPS é medido antes, e o limite de vivos baixa se pesar |
| N228-A | Vida do zumbi: 70 na onda 1, mais 10 por onda (era 100, mais 20; revê a Z15-A e a Z26-A) |
| N229-A | O jogador anda a 6 e corre a 9 m/s (eram 5 e 8) |
| W63-A | Tudo fora do escritório fica aberto: a estrada cruza o descampado, e cada parada tem só o seu prédio |
| W64-A | A plantação é um milharal seco, mais alto que o jogador: lá dentro, vê-se uns 3 m |
| W65-A | O mapa acaba numa cerca com barranco, atrás do milharal |
| W66-A | A névoa cobre a estrada e o milharal, com o 404; as paradas ficam limpas (amplia a W60-A) |
| W67-A | A cada onda, 30% de chance de chover, durante a onda inteira |
| W68-A | A chuva traz gotas, som e relâmpagos, dentro e fora do escritório; na rua, enxerga-se menos |
| X243 | O suspense é o "Creepy Tension Rise Build Up 1" (506843, miksmusic, CC BY-NC 3.0), escolhido no teste entre 4 |
| X244-B | A metralhadora do teto do ônibus vai funcionar, numa tarefa futura |
| D48-A | Os docs deixam de ser copiados para o Linear e ficam só no repositório |

Pedidos do usuário na mesma resposta. Os detalhes ficam para a rodada 126:

| Código | Decisão |
|---|---|
| N230-Ok | Os jogadores terão classes, à escolha entre 4 |
| N231-Ok | O 404 fica mais perigoso, para que andar na névoa seja a última opção (revê os números da N220-A) |
| N232-Ok | O jogador também pode melhorar a si próprio, como a vida |
| W69-Ok | A posição das paradas fica mais orgânica, sem uma rota quadrada |
| W70-Ok | Mais ambientação pelo mapa: sujeira, latas, poste piscando, estrada de terra a partir de certo ponto e túnel |
| W71-Ok | No meio do mapa há uma torre de energia, onde o chefe secreto é invocado |
| X245-Ok | O ônibus buzina quando é ativado para partir. Ele já buzinava, mas com um som provisório, curto e fraco; agora é uma buzina gravada |
| H56-Ok | A tela fica mais limpa, sem os avisos do que já dá para ver jogando (saiu primeiro como H45-Ok, um código que já era de outra decisão) |

## Rodada 126 · Classes, melhorias do jogador, 404, rota e tela limpa (2026-12-23)

| Código | Decisão |
|---|---|
| X245 | A buzina é a opção 1 do teste (451697, CC0) |
| N233-A | As 4 classes. **Suporte:** reanima 2 vezes mais rápido e devolve mais vida. **Infra:** prega tábuas 2 vezes mais rápido e começa com 150 de vida. **Dev:** recarrega 30% mais rápido e leva mais munição na reserva. **Comercial:** ganha 20% a mais de dinheiro e paga 10% a menos |
| N234-B | Cada personagem tem a sua classe fixa. Falta decidir qual fica com qual |
| N235-A | As classes entram no M6, depois do mapa |
| N236-A | O jogador melhora vida, velocidade e recarga, com 3 níveis cada |
| N237-A | Cada nível dá mais 50 de vida, 5% de velocidade ou 15% na recarga, e custa R$ 2.000, 4.000 e 8.000 |
| N238-A | As melhorias são compradas numa máquina de café, uma por parada |
| N239-A | Quem é eliminado perde um nível de cada melhoria |
| N240-A | O 404 tira 40 de vida, corre a 10 m/s e aparece um a cada 6 s, até 3 por jogador (revê a N220-A e a N221-A) |
| W72-A | A rota do ônibus é um laço irregular, de curvas abertas, com 150 a 300 m entre as paradas |
| W73-A | Estrada de terra do data center ao shopping, e um túnel na volta ao escritório |
| W74-A | À torre se chega a pé, por uma trilha no milharal, com a névoa e o 404 |
| W75-A | Por enquanto a torre só aparece: alta, com uma luz vermelha piscando, vista de longe. A invocação é do M8 |
| H51-A | Sai a contagem "Próxima onda em 10": o suspense já avisa (revê a H8-A) |
| H52-A | Saem os textos de próxima parada do ônibus, e entra uma placa dentro dele |
| H53-A | "Ana pegou: PLR em Dobro!" vira um ícone com o tempo (revê a H22-A, a H23-Ok e a H46-A) |
| H54-A | Os textos do botão da parada viram uma luz: verde para chamar, amarela com ele vindo, vermelha em viagem |
| H55-A | O nome da arma some depois de 2 s, e a palavra "VIDA" sai (revê a H25-A) |
| D49-A | Ordem: ritmo e tela limpa → mapa, torre e ambientação → névoa e 404 → chuva → melhorias → classes |

As decisões H51-A a H55-A foram perguntadas e respondidas no chat como H46 a H50, números que em parte já eram de outras decisões.

## Rodada 127 · Ajuste do ritmo, zumbis especiais e classes (2026-12-23)

| Código | Decisão |
|---|---|
| N241-A | O Estagiário corre a 6,5 m/s: alcança quem anda, não quem corre (revê a N138-A) |
| N242-A | O Segurança anda a 1,5 m/s (revê a N142-A) |
| N243-A | O Estufado anda a 2,5 m/s (revê a N151-A e a X197-A) |
| X246-A | O Segurança troca o andar cambaleante pelo andar comum do próprio arquivo, porque o cambaleante é lento demais para 1,5 m/s (revê a X192-A) |
| N244-A | As classes: Bia é Suporte, Jobis é Dev, João é Infra e Coronel é Comercial (completa a N234-B) |
| N245-A | No teste, o usuário achou que o ritmo subia rápido demais: na onda 3 o zumbi já corria. O comum passa a começar a 1 m/s, ganhar 0,35 por onda e chegar a 4,5 m/s na onda 11; corre da onda 6 em diante (revê a N226-A) |

## Rodada 128 · Rota nova, velocidade do ônibus e milharal (2026-12-23)

| Código | Decisão |
|---|---|
| N246-B | O ônibus anda a 14 m/s (era 9, a mesma velocidade de quem corre), para que perdê-lo faça falta. A arrancada continua em 5 s (revê a W43-B) |
| W76-A | O milho cobre quase todo o descampado, com uma faixa livre dos lados da estrada e uma clareira em cada parada |
| N247-A | O milho não atrasa ninguém |
| N248-A | Os tiros atravessam o milho |
| N249-A | As plantas balançam e farfalham por onde um zumbi passa |

## Rodada 129 · Desempenho (2026-12-23)

| Código | Decisão |
|---|---|
| D50-Ok | Pedido do usuário no teste do milharal: o PC só desenha o que o jogador vê (*culling*), para o jogo ficar mais leve |

## Rodada 130 · Torre e trilhas (2026-12-23)

| Código | Decisão |
|---|---|
| D51-A | A parte 3 do mapa livre sai em dois PRs: primeiro a torre e as trilhas, depois a estrada de terra, o túnel e a sujeira |
| W77-A | A torre tem 40 m de altura |
| W78-B | Três trilhas levam à torre, uma de cada região da cidade |
| W79-A | Em volta da torre há uma clareira redonda de uns 30 m, com uma cerca de arame quebrada, que depois serve de arena para o chefe secreto |
| X247-A | A torre faz um zumbido elétrico baixo, que só se ouve de perto |
| X248 · 2 | O zumbido é o 649260 do Freesound, escolhido entre três no teste |

## Rodada 131 · Estrada de terra, túnel e sujeira (2026-12-23)

| Código | Decisão |
|---|---|
| W80-A | Do data center ao shopping, o asfalto se quebra aos poucos, vira terra no meio do caminho e volta perto do shopping. Na terra não há postes: só a lanterna e os faróis do ônibus |
| W81-A | O túnel tem uns 40 m (3 s de ônibus) e fica entre o shopping e o escritório |
| W82-A | Dentro dele, poucas luzes alaranjadas, uma delas falhando, e dois carros abandonados de um lado, fora do caminho do ônibus |
| N250-A | Os zumbis não nascem dentro do túnel: só entram pelas duas pontas |
| W83-A | Latas, papéis, pneus, sacos de lixo, cones e placas tortas na estrada e nas paradas. As latas rolam quando alguém as chuta; o resto é só visual |
| W84-A | Cerca de 1 em cada 5 postes falha de vez em quando, e alguns já estão apagados |

## Rodada 132 · Céu e texturas (2026-12-23)

| Código | Decisão |
|---|---|
| W85-Ok | Pedido do usuário: efeitos atmosféricos e uma skybox, com a imagem do céu gerada por ele. Quais efeitos, falta decidir |
| X249-Ok | Pedido do usuário: texturas em tudo, mas não para agora |

## Rodada 133 · Névoa, 404 e efeitos atmosféricos (2026-12-23)

| Código | Decisão |
|---|---|
| W86-A | Os efeitos atmosféricos são três, todos leves: névoa rasteira nas paradas, folhas e poeira levadas pelo vento e um halo em volta dos postes (completa a W85-Ok) |
| W87-A | Na névoa, a luz da torre aparece fraca, como um borrão vermelho piscando |
| W88-A | A clareira da torre não tem névoa, como as paradas, e o 404 desiste ali |
| W89-A | No túnel, a névoa é mais fina, com uns 20 m de visão, e o 404 não entra. Os zumbis comuns entram |
| D52-A | Primeiro a névoa com o 404 (v0.5.12), depois o céu e os efeitos (v0.5.13), para a imagem do céu não atrasar nada |

## Rodada 134 · Céu e efeitos (2026-12-23)

| Código | Decisão |
|---|---|
| D53-A | Os efeitos começam sem esperar a imagem do céu. Se ela chegar antes de eles ficarem prontos, entra na mesma versão, o que aconteceu (v0.5.13) |

## Rodada 135 · Chuva (2026-12-23)

| Código | Decisão |
|---|---|
| W90-A | Na chuva, das paradas se enxerga de 30 a 40 m, em vez de 60 a 80. Na névoa, continuam os 8 m |
| W91-A | A chuva começa aos poucos, em uns 5 s, junto com a onda, e para aos poucos quando a onda acaba. A pausa é sempre seca |
| W92-A | Os relâmpagos só vêm com a chuva, a cada 20 a 45 s. Sem ela, só um trovão bem longe de vez em quando (muda a X121-A) |
| W93-A | A primeira onda nunca tem chuva: os 30% da W67-A valem da onda 2 em diante |
| X250-A | O som da chuva vem de toda a volta na rua, da varanda no escritório e abafado, como num telhado, nos outros lugares cobertos |
| X251-A | No menu principal, chove sempre |
| X252 · 1 | A chuva na rua é a 860133 do Freesound, chuva forte ao ar livre, escolhida entre três no teste |

## Rodada 136 · Máquina de café (2026-12-23)

| Código | Decisão |
|---|---|
| N251-A | A máquina tem 3 botões, um por melhoria: o jogador olha para um, vê o nome, o nível e o preço, e aperta E |
| W94-A | No escritório, a máquina fica na copa, no andar de cima; nas outras três paradas, dentro do prédio |
| N252-A | Beber leva uns 2 s, andando, mas sem atirar |
| X253-A | Os nomes são Café com Leite (vida), Expresso (velocidade) e Cappuccino (recarga) |
| H57-A | Na tela, três xícaras pequenas perto da vida, com 1 a 3 pontinhos cada. Só aparece a que foi comprada |

## Rodada 137 · Classes (2026-12-28)

| Código | Decisão |
|---|---|
| N253-A | Quem a Bia (Suporte) reanima volta com 100 de vida; com os outros, continua voltando com 50 |
| N254-A | O Jobis (Dev) leva 50% a mais de munição na reserva: Daily 45, Sprint 180 e Deadline 60 s |
| N255-A | O desconto de 10% do Coronel (Comercial) vale em tudo o que ele paga: armas, munição, portas, caixa, impressora e café |
| N256-A | A classe soma com o café: o João com 3 Cafés com Leite chega a 300 de vida, e o Jobis com 3 Cappuccinos recarrega 75% mais rápido (30% + 45%) |
| H58-A | A classe aparece só no menu, com o nome e as duas vantagens embaixo do personagem. A tela da partida continua limpa |
| D54-A | Primeiro, um PR só para dividir o `gun.gd`, que chegou ao limite de linhas, sem mudar o jogo e sem release; depois, as classes (v0.5.16) |

## Rodada 138 · Arte das regiões e armadilhas (2026-12-28)

| Código | Decisão |
|---|---|
| N257-A | O evento único de cada região é uma armadilha paga, que o grupo liga com o E quando quiser |
| N258-A | As três: no posto, as bombas pegam fogo e queimam os zumbis que passam perto; no data center, o gás contra incêndio dispara e deixa lentos os zumbis dentro do prédio; no shopping, o som liga e atrai todos os zumbis da região para o meio do prédio |
| N259-A | Custa R$ 1.000, dura 15 s e recarrega em 60 s |
| N260-A | O fogo não machuca os jogadores e não paga pelos zumbis que mata |
| X254-A | A arte das regiões é montada pelo agente, com formas simples e texturas e modelos grátis (CC0). O usuário só faz na Meshy o que ficar ruim |
| D55-A | Uma região por versão, cada uma já com a sua armadilha: posto (v0.5.17), data center (v0.5.18) e shopping (v0.5.19) |
| N261 | (proposto) O fogo tira 20% da vida cheia do zumbi por segundo: qualquer um, em qualquer onda, morre em 5 s dentro dele |

## Rodada 139 · Jogo mais geral, vida e kit médico (2026-12-28)

O usuário pediu para parar com as piadas de programação e deixar o jogo mais geral, diminuir o dano dos primeiros zumbis, atrasar a regeneração e criar kits médicos.

| Código | Decisão |
|---|---|
| X256-B | Trocar as placas do posto e todos os nomes de programação. As classes (Dev, Infra...) e o zumbi Estagiário ficam como estão |
| X257 | Os nomes novos: Posto Estrela (era Cache), com preços comuns; Escopeta (Daily); Metralhadora (Sprint); Megafone (Deploy); Leitor a Laser (Deadline); arma Turbo (2.0); Oficina (Refatorar); Limpa Tudo (Formatar); Reparo Geral (Hotfix); Munição Cheia (Backup); Fúria (Overclock); Vulto (404) |
| N262-A | O golpe do zumbi comum tira 10 nas ondas 1 e 2, 15 nas 3 e 4, 20 na 5 e 25 da 6 em diante (era sempre 25, Z16-A) |
| N263-B | A vida volta 8 s depois do último golpe, 10 por segundo: 10 s para encher 100 (eram 4 s e 25 por segundo, B3-A) |
| N264-C | O kit é comprado num armário, a pessoa leva 1 consigo e usa quando precisar |
| N265-A | Custa R$ 500 e cura toda a vida |
| N266-A | Usa com a tecla H; leva 2 s, só andando e sem atirar |
| W95-A | Um armário no salão do escritório e um em cada prédio das paradas (posto, data center e shopping) |
| D56-A | Tudo isso sai primeiro, na v0.5.18. O data center passa para a v0.5.19, e o shopping, para a v0.5.20 (muda a D55-A) |

## Rodada 140 · Central de Dados e a armadilha de gás (2026-12-28)

| Código | Decisão |
|---|---|
| N267-A | No gás, os zumbis andam a 40% da velocidade: o Estagiário cai de 6,5 para 2,6 m/s |
| N268-A | O gás também atrasa os golpes, no mesmo ritmo |
| N269-A | O gás não machuca nem atrasa os jogadores, mas a névoa branca atrapalha a visão lá dentro |
| N270-A | O zumbi que sai do prédio volta ao normal na hora |
| X258-A | O data center ganha um visual frio e azulado: piso claro, fileiras de armários com luzinhas que mudam devagar, cabos no teto, cilindros de gás vermelhos e o nome "Central de Dados" na fachada, sem piadas de programação |
| X259-A | Ao ligar, um alarme curto e depois o chiado do gás |
| W96-A | O painel da armadilha fica dentro do prédio, ao lado da porta da frente |
| X260 | (proposto) O som do gás é a opção A, buzina de fábrica com ar comprimido: saiu na v0.5.19, sem o usuário ter escolhido entre as três |

## Rodada 141 · Shopping e a armadilha de som (2026-12-28)

| Código | Decisão |
|---|---|
| N271-A | Com o som ligado, os zumbis ignoram os jogadores e se juntam em volta do palco |
| N272-A | Quem chega a uns 2 m de um zumbi leva golpe, para o meio deles não virar um abrigo |
| N273-A | O som chama todos os zumbis da área do shopping, menos o Vulto, que é da névoa |
| N274-A | Quando o som acaba, eles voltam na hora a perseguir o jogador mais perto |
| X261-A | Um shopping abandonado: vitrines, manequins, bancos, plantas e um palco com caixas de som no meio |
| X262-A | Toca uma música animada de loja, em contraste com o terror |
| W97-A | O painel fica dentro, ao lado da porta da frente, longe do palco |
| X263 | (proposto) A música do shopping é a opção A, a bossa nova: saiu na v0.5.20, sem o usuário ter escolhido entre as três |

## Rodada 142 · Sons do ônibus (2026-12-28)

| Código | Decisão |
|---|---|
| X264-A | O motor é um diesel velho e pesado, como o ônibus da foto (X241-Ok) |
| X265-A | Antes dos avisos, toca um "ding-dong" de terminal rodoviário |
| D57-A | A v0.6.0 não espera a voz do GPS: sai com a placa e o sinal, e a voz entra depois, numa versão pequena, como no Megafone |
| D58-A | ~~O teste em grupo é depois dos sons do ônibus (v0.5.21), com tudo pronto~~ (revisto em 2026-12-29, ver D73-A) |
| X266-A | O motor é um ônibus escolar velho e chacoalhando |
| X267-A | O sinal tem duas notas, a segunda mais grave |

## Rodada 143 · Puzzles e internet (M7, 2026-12-28)

| Código | Decisão |
|---|---|
| Y14-A | ~~O grupo testa a v0.5.21; o que aparecer é corrigido, e só então sai a v0.6.0~~ (revisto em 2026-12-29, ver D73-A) |
| E20-A | Cada região conserta uma parte da internet: a energia no posto, os cabos na Central de Dados e uma peça da antena no shopping |
| E21-A | A internet é religada num armário de rede no escritório |
| N275-A | Os puzzles se resolvem em qualquer ordem |
| N276-A | As ondas continuam normais durante os puzzles |
| N277-A | Posto: achar 3 galões espalhados e levá-los ao gerador. Quem carrega não atira |
| N278-A | Central de Dados: as luzes dos armários piscam numa sequência, e o grupo a repete nos painéis, cada um com cor e símbolo |
| N279-A | Shopping: um cofre com senha de 3 números, escondidos nas vitrines |
| N280-A | Cada puzzle paga R$ 1.500 para cada jogador |
| N281-A | O QTE da internet é de uma pessoa, e as outras protegem. Se ela cair, outra assume |
| N282-A | O QTE tem 10 teclas, com 1,5 s para cada |
| N283-A | Errar volta 2 teclas |
| N284-A | Com a internet de volta, na v0.7.0, as luzes do escritório acendem e cada jogador ganha a arma da mão melhorada. Se ela já for melhorada, R$ 5.000 |
| N285-A | O gato aparece em toda região com puzzle pendente: anda até a próxima pista, senta e mia |
| N286-A | Ninguém acerta o gato: é uma alma |
| X268-A | O gato é transparente e azulado, com um brilho fraco |
| X269-A | O modelo do gato vem de um animado gratuito, com licença livre |
| H59-A | O que falta aparece em 3 luzes no armário de rede e uma em cada parada, sem texto na tela |
| D59-A | Uma versão por peça: posto, Central de Dados, shopping, internet, gato e, por fim, ~~o teste em grupo e~~ a v0.7.0 (o teste em grupo saiu em 2026-12-29, ver D73-A) |
| X270-A | Os sons do gerador e do combustível ficam como estão, aprovados no teste do puzzle do posto |
| X271-A | Os tons e o som de erro da sequência de luzes ficam como estão, aprovados no teste do puzzle da Central |

As respostas dos puzzles mudam a cada partida, e todos dão para fazer sozinho. Os puzzles são feitos em branches separadas e só entram na `main` depois da v0.6.0.

## Rodada 144 · Centro comercial (M7, 2026-12-28)

O usuário testou o puzzle do cofre e pediu para trocar o shopping por um centro comercial, com várias lojas bem ambientadas ao longo da rua, para a busca do código ficar mais difícil.

| Código | Decisão |
|---|---|
| W98-A | Uma rua só de pedestres, que sai da parada, com lojas dos dois lados |
| W99-A | Cerca de 60 m de rua e umas 20 lojas; o milharal recua um pouco |
| W100-A | A céu aberto, com toldos, postes e letreiros |
| N287-A | Em umas 6 lojas dá para entrar; as outras são só vitrine |
| N288-A | As 3 etiquetas da senha ficam em qualquer loja, na vitrine ou dentro das abertas, afastadas entre si |
| N289-A | Há etiquetas de preço comuns pelas lojas; as da senha são as que têm os quadradinhos |
| N290-A | O palco com a armadilha de som vai para uma pracinha no meio da rua; as armas, o kit, o café e o cofre (na joalheria) ficam dentro de lojas abertas |
| X273-A | Lojas de tipos variados, cada uma com fachada, letreiro e objetos próprios |
| X274-A | A parada se chama "Centro comercial" |
| D60-A | Entra no mesmo PR do cofre, depois da v0.6.0; o grupo testa a v0.5.21 com o shopping antigo |

É feito em duas etapas: primeiro a rua com os prédios simples, para testar o tamanho e a busca; depois, a arte de cada loja.

## Rodada 145 · A cidade é Ivaiporã (M7, 2026-12-28)

O usuário testou a rua e escolheu Ivaiporã, no Paraná, como base da cidade do jogo. As fotos dos lugares serviram só de referência e não entram no repositório.

| Código | Decisão |
|---|---|
| W101-A | O nome "Ivaiporã" aparece no portal e nas placas |
| W102 | ~~Nomes de lojas reais (B)~~: a escolha contava que nada seria público, mas o repositório e as releases são públicos. Trocada pela W108-A |
| W108-A | As lojas têm nomes inventados |
| W103-A | A réplica da Torre Eiffel fica na pracinha do centro comercial, iluminada, para ser vista de longe |
| W104-A | Ela tem uns 20 m (a da cidade tem 32 m), para caber na pracinha |
| W105-A | A pracinha é como a praça do centro: chafariz, canteiros, postes de globo e o palco |
| W106-A | O portal fica sobre a estrada, depois do túnel, na chegada ao escritório |
| W107-A | O lago, o torii, a igreja e a araucária ficam para depois, na beira da estrada, numa versão só deles |
| D61-A | A torre, a pracinha e o portal entram agora, com a arte das lojas; o resto, depois do puzzle da internet |
| X272-Ok | O som do cofre abrindo |

## Rodada 146 · Gato guia (M7, 2026-12-28)

| Código | Decisão |
|---|---|
| N291-A | No centro comercial, o gato senta na frente da loja certa, e achar a etiqueta continua com o grupo. No posto, leva ao galão mais próximo e depois ao gerador; na Central, só à mesa. Ele nunca mostra a ordem das luzes |
| N292-A | Aparece depois de 60 s na região sem avançar no puzzle |
| N293-A | Anda a 6 m/s, a velocidade de quem anda, e espera se todos ficarem a mais de 10 m |
| N294-A | Um só, igual para todos, na região onde o grupo está |
| N295-A | Depois dos três puzzles, aparece no escritório e leva até o armário de rede |
| X275 | ~~O modelo é o "Somali Cat Animated", do Sketchfab (A)~~: o usuário gerou o próprio gato na Meshy, já com as animações. Também troca a X269-A |
| X276-1 | O miado é o "cat meow", de tuberatanka |
| D62-A | Enquanto o grupo não testa a v0.5.21, só as perguntas do M8, sem código |

## Rodada 147 · Fabiano e fuga (M8, 2026-12-28)

| Código | Decisão |
|---|---|
| E22-A | O fantasma só assusta: aparece longe, olha para o grupo e some quando alguém chega perto |
| N296-A | Aparece de vez em quando, desde as primeiras ondas, e mais a cada puzzle resolvido |
| E23-A | O puzzle secreto: achar 3 objetos do Fabiano e levar à torre. Eles ficam no torii, no lago, na araucária ou na igreja |
| N297-A | Com a internet de volta, as telas do escritório mostram o desenho de 3 dos 4 lugares, sorteados a cada partida |
| N298-A | Com os 3 objetos na torre, vem um cerco: o grupo a defende por cerca de 1 minuto, e ele surge |
| N299-A | A cerca da clareira fecha com eletricidade até alguém vencer. O cerco só começa com todos os que estão de pé lá dentro |
| N300-A | A luta tem 3 fases, cada uma com um golpe novo: corre para cima; arremessa coisas; dá choques no chão, com aviso antes |
| N301-A | Um escudo ligado à torre o protege. O grupo quebra 3 caixas de energia, o escudo cai por um tempo, e aí os tiros valem |
| N302-A | Poucos zumbis na luta, para ainda caírem power-ups; a contagem de ondas para |
| E24-A | O ônibus busca o grupo perto da torre e sai da cidade pelo portal. Depois, a tela de vitória, com os números de cada um |
| N303-A | Dá para continuar: quem quiser não embarca, e as ondas seguem. A fuga acontece quando todos os que estão de pé entram |
| X277-A | Um modelo que o usuário gera na Meshy. O fantasma é o mesmo, transparente; na luta, tem uns 2,5 m e faíscas da torre |
| X278-B | Sem fala: só sons |
| D63-A | Uma versão por peça: fantasma, puzzle, luta em blocos cinza, arte e sons, fuga, e ~~o teste em grupo com~~ a v1.0.0 (o teste em grupo saiu em 2026-12-29, ver D73-A) |

O usuário também pediu que o jogo todo (cenas, armas, jogo de câmera) seja cinemático, com modelos muito bem feitos (RF-75). O que isso quer dizer em cada parte é da rodada 148.

## Rodada 148 · Jogo cinemático (RF-75, 2026-12-28)

O efeito vem de movimento, luz e cor, por causa dos PCs fracos (RNF-01), e nenhuma cena tira o controle no meio de um tiroteio.

**Retirado em 2026-12-30** (D82-Ok): o que está riscado aqui não será feito.

| Código | Decisão |
|---|---|
| X279-A | ~~Mãos segurando a arma e uma recarga visível para cada uma~~ |
| X280-A | ~~Cada arma tem um coice próprio, balança atrasada quando o jogador vira e se mexe quando ele cai de um pulo~~ |
| H60-A | ~~Câmera discreta: coice nos tiros, tremor perto de explosões, baque ao cair e solavanco ao levar dano. Desliga junto com "Balanço da câmera"~~ |
| H61-A | ~~Cores mais trabalhadas e bordas um pouco escuras, com opção de desligar~~ |
| W109-A | ~~Cinco cenas curtas, de 3 a 8 s: começo da partida, Fabiano surgindo, Fabiano derrotado, fuga no ônibus e todos caídos~~ |
| W110-A | ~~Durante a cena, os zumbis congelam e ninguém leva dano. Ela pula se todos apertarem uma tecla~~ |
| H62-A | ~~Câmera lenta só no golpe final no Fabiano~~ |
| X281-A | O usuário gera na Meshy os objetos vistos de perto que ainda são blocos: caixa misteriosa, Oficina, máquina de café, gerador, cofre e armário de rede. O agente cuida do cenário, com texturas e acabamento (RF-73) |
| D64-A | Depois da v0.7.0 e antes do Fabiano, em versões pequenas: armas, câmera e imagem, modelos e texturas. As cenas entram com cada parte do M8 |

## Rodada 149 · Os números do Fabiano (M8, 2026-12-28)

São valores iniciais, para ajustar jogando.

| Código | Decisão |
|---|---|
| N304-A | O fantasma aparece a cada 4 min, e 1 min mais rápido por puzzle resolvido, a até uns 25 m. Some se alguém chega a 10 m ou depois de 6 s |
| N305-A | O objeto vai no bolso: dá para correr e atirar. Quem cai o deixa no chão |
| N306-A | A equipe escolhe os 3 objetos do Fabiano. ~~**Faltam os nomes**~~ (2026-12-30: crachá, caneca e relógio até ela escolher, ver a rodada 169) |
| N307-A | O cerco dura 60 s, com zumbis de todos os lados na força da onda atual |
| N308-A | Vida de 9.000 para uma pessoa, mais 6.000 por jogador extra (27.000 com 4), dividida igualmente entre as 3 fases |
| N309-A | O escudo cai por 15 s depois de quebradas as 3 caixas; depois volta, com caixas novas |
| N310-A | Dano: corrida 40, arremesso 25, choque 35 |
| N311-A | Contra ele, Fúria dobra o dano, em vez de matar num tiro; Fotografia o para por 3 s; Limpa Tudo só mata os zumbis |
| N312-A | Prêmio: R$ 5.000 e a munição cheia para cada um |
| N313-A | O ônibus da fuga chega 20 s depois da vitória e espera o tempo que for |

Quem continua jogando não o enfrenta de novo na mesma partida.

## Rodada 150 · Memória de vídeo (2026-12-29)

| Código | Decisão |
|---|---|
| D65-A | Compactar as texturas antigas (personagens, zumbis, armas e móveis), num PR só para isso |

## Rodada 151 · Zumbis sem colisão entre si (2026-12-29)

| Código | Decisão |
|---|---|
| N314-Ok | Os zumbis não colidem mais uns com os outros: os corredores enroscavam nos lentos. Os que ficam em cima um do outro abrem para os lados, sem perder velocidade para a frente (a menos de 0,7 m, a até 1,5 m/s) |

## Rodada 152 · Física, baú que muda de lugar, armas, zumbis e ambientação (2026-12-29)

| Código | Decisão |
|---|---|
| D66-A | Trocar o motor de física do Godot pelo Jolt, antes do teste em grupo: com 20 zumbis perto do jogador, o FPS no PC de desenvolvimento era 6 |
| D67-A | Ordem: Jolt → caixa que muda de lugar → armas → zumbis novos → teste em grupo → M7 → ambientação |
| W111-A | A ambientação vem uma região por versão, começando pelo posto, com marca inventada. Das fotos do usuário: posto com cobertura grande, faixa colorida e totem de preços; ruas com árvores fechando por cima, meio-fio e mato; estrada com morros e árvores nas margens; casas de telhado laranja ao longe |
| N315-A | Os 3 primeiros sorteios da caixa sempre dão arma. Depois, há 20% de chance de vir vazia: o dinheiro volta, e ela muda de lugar |
| W112-A | 5 lugares para a caixa: escritório, recepção, posto, Central e shopping. Ela começa num sorteado, e um facho de luz no céu mostra onde está |
| W113-A | A Oficina vai para a Central de Dados, e a máquina de café sai do escritório (as das outras regiões ficam) |
| G45-A | Mais 8 armas, em duas versões de 4: revólver, submetralhadora, fuzil e escopeta de cano duplo; depois, rifle de precisão, metralhadora pesada, besta e lança-granadas |
| G46-A | São armas de verdade, com nomes inventados |
| N316-A | Dois zumbis novos: o cachorro, rápido e fraco, em matilha; e o lobisomem, raro e forte, que salta sobre o jogador |
| X282-A | ~~O usuário gera os modelos na Meshy, com os prompts do agente~~ (revisto na X284-Ok) |

## Rodada 153 · Texturas e modelos sem a Meshy (2026-12-29)

| Código | Decisão |
|---|---|
| X283-A | As texturas vêm do ambientCG (licença CC0), como as três que já existiam |
| D68-A | As texturas entram em duas partes: agora, antes das armas, a madeira das tábuas e portas, o metal, o tecido e as paredes; o resto, com a ambientação de cada região |
| X284-Ok | Acabaram os créditos da Meshy. Daqui para a frente, o agente faz os modelos 3D, com base em referências da internet. O chefe final e o lobisomem foram os últimos gerados lá |

## Rodada 154 · As 4 primeiras armas (2026-12-29)

| Código | Decisão |
|---|---|
| G47-A | Nomes e valores: **Trovão** (revólver), dano 90, 6 / 36, 2 tiros por segundo; **Marimbondo** (submetralhadora), 18, 32 / 160, 15; **Sertão** (fuzil), 40, 30 / 120, 8; **Coice** (escopeta de cano duplo), 30 por bolinha, 2 / 24, 2 |
| G48-A | As armas novas só saem na caixa misteriosa: Trovão 20%, Marimbondo 20%, Escopeta 15%, Metralhadora 15%, Sertão 12%, Coice 10% e Leitor a Laser 8% |

## Rodada 155 · Megafone, clarão dos tiros e as outras 4 armas (2026-12-29)

| Código | Decisão |
|---|---|
| X285-A | A voz do Megafone foi gravada pela equipe, e quem gravou sabe que ela fica pública: pode entrar no jogo |
| X286-A | O rosto do modelo do chefe final saiu só de texto, sem foto de ninguém: o modelo pode ser usado |
| X287-A | Com "Luz piscando" desligada, o clarão dos tiros some; o risco e a faísca da bala ficam |
| X288-A | ~~Com o palavrão desligado, toca só o grito~~ (revisto na X289-Ok) |
| X289-Ok | A primeira parte da gravação, "Caraca...", toca sempre enquanto o megafone carrega (revê a X210-A). Sem palavrão gravado, a chave das Opções fica escondida |
| X290-2 | O corte da voz: a palavra vai de 0,5 a 1,5 s da gravação, e o grito, de 1,5 a 3,5 s, sem cortes no meio |
| G49-A | O Megafone entra na caixa: Trovão 18%, Marimbondo 18%, Escopeta 14%, Metralhadora 14%, Sertão 12%, Coice 10%, Leitor a Laser 7% e Megafone 7% |
| G50-A | As outras 4 armas: **Gavião** (rifle de precisão), dano 250, 5 / 25, 0,8 tiro por segundo, com a mira que aproxima bem mais; **Britadeira** (metralhadora pesada), 35, 100 / 200, 10 por segundo, com o jogador 20% mais lento e recarga de 5 s; **Ferrão** (besta), 200, 1 / 20, recarga de 1,5 s, com a flecha que atravessa até 3 zumbis em linha; **Rojão** (lança-granadas), 250 no centro, caindo até 60 a 3,5 m, 4 / 12, 1 por segundo, sem machucar jogadores |
| G51-A | A caixa com as 12 armas: Trovão 13%, Marimbondo 13%, Escopeta 11%, Metralhadora 11%, Sertão 10%, Coice 9%, Ferrão 8%, Gavião 7%, Britadeira 6%, Leitor a Laser 5%, Megafone 4% e Rojão 3% |

## Rodada 156 · Classes com uma habilidade (2026-12-29)

| Código | Decisão |
|---|---|
| E25-A | Cada classe ganha uma habilidade ativa (os valores são um ponto de partida). **Suporte (Bia), Raio de cura:** gruda num colega a até 10 m e cura 20 de vida por segundo, por até 6 s; solta com uma parede no meio; espera de 25 s. **Infra (João), Barreira:** 2 m de largura, segura os zumbis e aguenta 300 de dano ou 30 s; espera de 40 s. **Dev (Jobis), Torreta:** uma arma no chão que atira sozinha por 15 s; espera de 60 s. **Comercial (Coronel), Grito de guerra:** todos a até 10 m causam 25% mais dano por 8 s; espera de 45 s |
| E26-A | As duas vantagens que cada classe já tem viram a passiva dela |
| K25-A | A habilidade fica na tecla **Q**, que dá para trocar nas Opções |
| H63-A | Com o Q, a Bia puxa um aparelho de cura, que se guarda sozinho no fim. Enquanto cura, ela não atira |
| D69-A | As habilidades vêm depois das outras 4 armas e antes dos zumbis novos, uma classe por versão, começando pelo Suporte. Todas entram no teste em grupo da v0.6.0 |

## Rodada 157 · Raio de cura (2026-12-29)

| Código | Decisão |
|---|---|
| N317-A | Sem colega na mira, a Bia cura a si mesma pela metade: 10 de vida por segundo, até 60 |
| K26-A | Um toque no Q liga o raio, e outro toque desliga antes do fim |
| N318-A | A espera é proporcional ao uso: 3 s de cura, 12,5 s de espera |
| N319-A | O raio não funciona em colega caído: reanimar continua sendo de perto, com o E |
| N320-A | Enquanto cura, ela anda e pula, mas não corre. A régua ou uma troca de arma interrompe a cura |
| X291-A | Um feixe verde-claro e curvo, com um brilho verde em quem é curado. O aparelho é uma pistola branca com uma cruz verde, feita por código |
| H64-A | Um quadradinho perto da vida, com o desenho da habilidade e a tecla, que escurece e enche durante a espera. As 4 classes usam o mesmo |
| H65-A | Quatro cantinhos verdes em volta do peito do colega que o Q vai curar. Durante a cura, fecham e ficam presos nele |
| H66-A | A vida de cada colega numa barrinha embaixo do nome, do verde ao amarelo e ao vermelho |
| H67-A | A Bia vê a barrinha sempre, a qualquer distância e através das paredes. Com a vida cheia, ela some |
| H68-A | Só a Bia vê a vida dos colegas |
| H69-A | Um "+45" verde ao lado da barrinha, ou da vida da Bia quando ela se cura, que some 1 s depois da cura |
| H70-Ok | Pedido do usuário no teste: o quadradinho fica verde enquanto a habilidade está disponível, e cinza enquanto recarrega |
| D70-A | Os indicadores entram no mesmo PR do raio de cura, e a v0.5.30 sai completa |

## Rodada 158 · Barreira (2026-12-29)

| Código | Decisão |
|---|---|
| K27-A | O primeiro toque no Q mostra a barreira transparente no chão, verde onde cabe e vermelha onde não cabe. O clique coloca, e outro Q cancela |
| N321-A | 1,1 m de altura: os tiros passam por cima, mas ninguém pula por cima, nem zumbi nem jogador |
| N322-A | Os zumbis dão a volta, se houver caminho livre. Sem caminho, batem nela até quebrar |
| N323-A | A explosão do zumbi explosivo e os golpes do tanque tiram da barreira o mesmo dano que tirariam de um jogador |
| N324-A | A espera começa ao colocar. Só existe uma barreira por João, e uma nova apaga a antiga |
| N325-A | Não pode em cima de alguém ou de um zumbi, dentro do ônibus nem em portas pagas fechadas. O resto do mapa vale |
| X292-A | Uma barreira de obra, com faixas laranja e brancas e pés de metal, feita por código, que entorta e racha conforme apanha |
| H71-A | Quanto ela aguenta aparece só na aparência, e ela pisca nos últimos 5 s |

## Rodada 159 · Torreta (2026-12-29)

| Código | Decisão |
|---|---|
| K28-A | Coloca-se como a barreira: o Q mostra a prévia, o clique coloca e outro Q cancela |
| N326-A | 25 de dano por tiro, 4 tiros por segundo |
| N327-A | Gira para todos os lados e atira no zumbi mais perto que enxerga, até 15 m, sem atravessar paredes |
| N328-A | Os zumbis não a atacam: continuam atrás dos jogadores |
| N329-A | R$ 50 por morte para o Jobis; o acerto não paga |
| N330-A | A espera de 60 s começa ao colocar. Só existe uma torreta por Jobis |
| X293-A | Um tripé de metal com uma arma pequena e uma luz verde em cima, feito por código. A luz fica vermelha nos últimos 3 s, e ela se dobra no fim |
| X294-A | O som do tiro é o de uma arma que já está no jogo, mais baixo e mais agudo |

## Rodada 160 · Grito de guerra (2026-12-29)

| Código | Decisão |
|---|---|
| K29-A | Um toque no Q e pronto: o Coronel grita sem parar o que está fazendo |
| N331-A | Quem está a até 10 m na hora do grito, incluindo ele, fica com o bônus os 8 s inteiros, mesmo se afastando. Paredes não atrapalham |
| N332-A | O bônus vale para todo dano da pessoa: tiros, régua, explosões, Megafone e a torreta do Jobis |
| N333-A | Dois gritos não somam: o segundo recomeça os 8 s |
| N334-A | A espera de 45 s começa no grito |
| N335-A | Os colegas no chão também recebem |
| X295-A | Uma onda dourada sai do Coronel pelo chão até os 10 m, e a arma de quem recebeu brilha em dourado |
| H72-A | Um símbolo dourado pequeno perto da vida, que esvazia nos 8 s, sem texto |
| X296-A | A equipe grava um grito curto, de 1 a 2 s. Até lá, toca uma corneta livre da internet, e a versão não espera |

## Rodada 161 · Lobisomem (2026-12-29)

| Código | Decisão |
|---|---|
| D71-A | O lobisomem sai na v0.5.34, e o cachorro zumbi, na v0.5.35, com as perguntas dele depois |
| N336-A | Um só, da onda 10 em diante, a cada 3 ondas (10, 13, 16...), no lugar de um zumbi comum |
| N337-A | 6 vezes a vida do comum da onda: 960 na onda 10 |
| N338-A | 7,5 m/s: alcança quem anda (6), mas não quem corre (9) |
| N339-A | Salta quando está de 4 a 9 m do alvo: se agacha e rosna por 0,7 s e salta para onde o jogador estava, o que dá para desviar. Só salta de novo depois de 6 s |
| N340-A | 40 de dano no salto e 30 em cada golpe de garra |
| N341-A | Salta por cima da barreira do João. Arranca as tábuas como os outros, uma a cada 0,75 s |
| N342-A | R$ 200 pela morte, e sempre deixa um power-up |
| X297-A | Um uivo que se ouve no mapa todo quando ele aparece, sem texto. O agente procura três uivos livres, e o usuário escolhe |
| X298-1 | O uivo escolhido é o "werewolf_howl_01", de superEGsonic (CC0) |

## Rodada 162 · Cachorro zumbi (2026-12-29)

| Código | Decisão |
|---|---|
| N343-A | A matilha vem nas ondas 8, 11, 14..., nunca nas do lobisomem (10, 13, 16...) |
| N344-A | 4 cachorros com um jogador, e mais 2 por jogador extra (10 em grupo de 4), no lugar de zumbis comuns |
| N345-A | Aparecem todos juntos, perto do mesmo jogador |
| N346-A | Um terço da vida do comum da onda: 47 na onda 8 |
| N347-A | 8 m/s: alcança quem anda (6), mas não quem corre (9) |
| N348-A | Mordida de 10, uma a cada 0,7 s |
| N349-A | Arranca as tábuas como o comum, uma a cada 1,5 s |
| N350-A | R$ 30 por morte |
| X299-A | Um cachorro grande e magro, de pelo escuro e falhado, costelas marcadas e olhos amarelos, sem sangue |
| X300-A | Latidos e rosnados livres da internet: o agente procura três opções, e o usuário escolhe |
| X301-Ok | Modelo aprovado, com dois dos latidos, sorteados a cada vez: "ANGRY DOG BARK SNARL with Reverb", de deleted_user_3424813 (CC BY 3.0), e "Animal Dog Bark And Growl 01", de abhisheky948 (CC0) |

## Rodada 163 · Enquanto o teste em grupo não acontece (2026-12-29)

| Código | Decisão |
|---|---|
| D72-A | Enquanto o teste em grupo da v0.6.0 não acontece, o agente atualiza os rascunhos do M7 com o que entrou no jogo desde então. Nenhum deles entra na `main` antes da v0.6.0 |

## Rodada 164 · A v0.6.0 e a entrada do M7 (2026-12-29)

| Código | Decisão |
|---|---|
| D73-A | O teste em grupo sai do plano, e nenhuma versão espera por ele. A v0.6.0 sai igual à v0.5.35, e os rascunhos do M7 entram em ordem, cada um com a sua versão pequena: posto, Central de Dados, centro comercial, internet, lugares de Ivaiporã e gato, que fecha a fase com a v0.7.0. Os modelos dos objetos saem na v0.7.1 |

## Rodada 165 · Ambientação do posto, chão e ponto de ônibus (2026-12-29)

| Código | Decisão |
|---|---|
| W114-A | Em volta do posto: árvores que fecham por cima da rua, meio-fio com mato e, ao longe, morros e casas de telhado laranja, só de cenário |
| W115-A | No posto: faixa colorida mais larga na cobertura, totem de preços maior e aceso, calibrador de pneus, máquina de gelo, tambores e um carro abandonado |
| X302-A | Texturas do ambientCG (CC0) no chão: asfalto gasto, concreto manchado, terra e grama. O asfalto novo vale para a estrada inteira, sem emenda |
| X303-A | Os modelos da ambientação são feitos por código, pelo agente |
| W116-A | O ponto de ônibus da foto entra já, nas quatro paradas, com a mesma peça |
| D74-A | Duas versões: o chão e o ponto de ônibus na v0.7.2; o posto e a volta dele na v0.7.3 |

## Rodada 166 · Ambientação da estrada e da Central de Dados (2026-12-29)

| Código | Decisão |
|---|---|
| D75-A | A estrada na v0.7.4 e a Central de Dados na v0.7.5; o centro comercial e a rua do escritório ficam para a v0.7.6 |
| W117-A | Na estrada: árvores soltas nas margens, morros atrás da cerca nos outros lados do mapa, postes de madeira com fios, placas de trânsito e mato na beira |
| W118-A | Na Central de Dados: cerca de tela com portão aberto, antena alta com luz vermelha, aparelhos de ar-condicionado grandes, gerador e uma guarita, com cara de lugar vigiado |
| X304-A | De longe, o jogo troca cada árvore por uma versão bem mais simples, também no posto |

## Rodada 167 · Rua do escritório, centro comercial e nova ordem (2026-12-30)

| Código | Decisão |
|---|---|
| W119-A | Na rua do escritório: árvores na calçada, meio-fio com mato, lixeiras, orelhão, banca de jornal fechada e uma barricada abandonada da polícia, com cavaletes e cones, que serve de proteção |
| W120-A | Do outro lado da rua: um muro baixo com pichações e um terreno baldio atrás, com aberturas para o milharal |
| W121-A | No centro comercial: vitrines fechadas com porta de enrolar, cartazes e pichações nas paredes da rua; no calçadão, mesas de lanchonete, carrinho de pipoca, bandeirinhas e mato nas frestas |
| X305-A | Os carros de bloco cinza viram carros feitos por código, em três tipos: pequeno, perua e picape |
| X306-A | Junto com a ambientação, achar o que mais pesa e aliviar, para não perder mais FPS |
| D76-A | A rua do escritório e os carros na v0.7.6; ~~o centro comercial na v0.7.7~~ (adiado pela D77-Ok: a v0.7.7 é o fantasma do Fabiano) |
| D77-Ok | Depois da v0.7.6, o próximo passo é o Fabiano e a fuga (M8). O centro comercial e o jogo cinemático ficam para depois dele (muda a D64-A) |

## Rodada 168 · O som do fantasma (M8, 2026-12-30)

| Código | Decisão |
|---|---|
| X307-1 | Quando o fantasma do Fabiano aparece, toca o "Horror Sting (Eyes in the dark) 2", do Freesound |

## Rodada 169 · Puzzle secreto (M8, 2026-12-30)

| Código | Decisão |
|---|---|
| N306-A | Os objetos começam como crachá, caneca e relógio. A equipe pode trocar depois |
| N351-A | As telas mostram só o desenho do lugar, em 3 monitores do salão |
| N352-A | O objeto fica no chão, num ponto sorteado do lugar, com um brilho fraco. Um toque no E pega |
| N353-A | Qualquer um pode levar, até os 3 de uma vez |
| H73-A | 3 ícones pequenos na tela de todos, que acendem um a um |
| E27-A | O gato guia não ajuda: o puzzle é secreto |
| N354-A | Os 3 vão para uma caixa no pé da torre, e alguém aperta E para começar o cerco. Só funciona com todos os que estão de pé dentro da cerca |
| N355-A | No cerco, a contagem de ondas para. Os zumbis saem do chão dentro da cerca, sem parar, e dão dinheiro |
| N356-A | Quem for eliminado no cerco volta quando ele acaba, a tempo da luta. Se todos caírem, é fim de jogo |
| D78-A | Duas versões: os objetos e as telas na v0.7.8, o cerco na v0.7.9 |
| N357-A | Enquanto a luta não existe, o cerco acaba com raios na torre: o fantasma aparece no meio, some, a cerca abre e as ondas voltam |
| X308-A | Modelos feitos por código e sons do Freesound, que o usuário escolhe no teste |

## Rodada 170 · Sons do puzzle secreto (M8, 2026-12-30)

| Código | Decisão |
|---|---|
| X309-1 | Quando alguém pega um objeto do Fabiano, toca o "Spooky Ring", do Freesound |
| X310-1 | Quando o objeto é guardado na caixa, toca o "Short Circuit", do Freesound |

## Rodada 171 · Luta contra o Fabiano (M8, 2026-12-30)

| Código | Decisão |
|---|---|
| N358-A | Ele anda atrás do jogador mais perto: 3,5, 4 e 4,5 m/s, por fase |
| N359-A | Os golpes se somam: corrida na fase 1, mais o arremesso na 2, mais o choque na 3. Um golpe a cada 5, 4 e 3 s |
| N360-A | Quem fica colado nele leva um tapa de 20, no máximo um por segundo |
| N361-A | Corrida: prepara 1 s e corre em linha reta a 12 m/s. Se bate na torre ou na cerca, fica tonto 2 s |
| N362-A | Arremesso: a 15 m/s, acerta até 2 m da queda. Na fase 3, são 3 seguidos |
| N363-A | Choque: círculos de 3 m brilham por 1,5 s, um embaixo de cada jogador e mais 3 sorteados |
| N364-A | 3 caixas de energia a uns 10 m da torre, em lugares sorteados, com vida de 400 mais 200 por jogador extra. Qualquer arma quebra |
| N365-A | No fim de cada fase, o escudo volta na hora com 3 caixas novas, e ele fica 3 s parado. A vida já tirada não volta |
| N366-A | A cabeça vale em dobro |
| N367-A | Até 4 zumbis vivos, mais 1 por jogador extra, só comuns, com a força da onda, um a cada 4 s |
| N368-A | Os eliminados voltam no começo da fase seguinte, perto da torre |
| H74-A | Barra no alto da tela, com "FABIANO", em 3 partes: azul com o escudo, vermelha quando os tiros valem |
| D79-A | Nesta versão, a luta inteira com um boneco de blocos cinza e sons que já existem. O modelo, os sons e as cenas curtas vêm na versão seguinte |

## Rodada 172 · O que falta para a entrega (M8, 2026-12-30)

| Código | Decisão |
|---|---|
| D80-A | O modelo do Fabiano entra na versão seguinte à da luta, a v0.7.11 |
| D81-A | A v0.7.11 sai só com o modelo; os sons dele e as caixas de energia vêm depois |
| D82-Ok | Fazer de uma vez tudo o que falta para a entrega: sons, caixas, fuga, centro comercial e texturas. A parte cinemática (RF-75) sai do plano |
| D83-Ok | Tudo isso num só PR e numa só versão, a v0.7.12, em vez de uma versão por peça (muda a D63-A). A v1.0.0 vem depois, com um OK separado |
| X311-1 | O cerco começa com o "Broken Siren", do Freesound |
| X312-1 | A cerca elétrica do cerco usa o "Force Field Hum Loop", do Freesound |
| X313-1 | O Fabiano surge com o "Deep Monster Roar", do Freesound |
| X314-1 | A derrota dele usa o "dyingBeast", do Freesound |
| X315-1 | A tela de vitória toca "Light at the End of the Tunnel", do Freesound |
| D84-A | A v1.0.0 sai logo depois da v0.7.12, com o mesmo jogo |

## Rodada 173 · Menos zumbis (2026-12-30)

O usuário pediu menos zumbis por onda, porque o jogo travava e estava difícil demais, já com a release. Os números foram escolhidos pelo agente.

| Código | Decisão |
|---|---|
| N369-Ok | Menos zumbis por onda: com 1 jogador, 6 na onda 1, mais 3 por onda (proposto; eram 10, mais 5; revê a N227-A) |
| N370-Ok | Menos zumbis vivos ao mesmo tempo: 8, mais 1 por jogador a mais (proposto; eram 14, mais 2; revê a N227-A) |

## Rodada 174 · Zumbis aceleram mais devagar e mais munição (2026-12-30)

O usuário pediu que os zumbis ganhem velocidade mais devagar e que caia munição com mais frequência, já com a release. Os números foram escolhidos pelo agente.

| Código | Decisão |
|---|---|
| N371-Ok | O zumbi comum ganha 0,175 m/s por onda (proposto; era 0,35) e chega aos mesmos 4,5 m/s na onda 21, não mais na 11. Ele passa a correr na onda 10, não mais na 6 (revê a N245-A) |
| N372-Ok | A Munição Cheia ganha um sorteio só dela: 8% por zumbi morto, no máximo 2 por onda, além dos outros power-ups (proposto; completa a N52-A e a N53-A) |

## Rodada 175 · Mais armas nas paredes (2026-12-30)

O usuário pediu mais estandes, com armas diferentes e em mais lugares das regiões, deixando algumas só na caixa, já com a release. As armas, os preços e os lugares foram escolhidos pelo agente.

| Código | Decisão |
|---|---|
| G52-Ok | Cinco armas da caixa também ficam na parede (proposto): Trovão e Marimbondo, R$ 1.000; Coice, R$ 1.500; Ferrão, R$ 1.750; Sertão, R$ 2.000. A munição custa 40% do preço. Só na caixa: Gavião, Britadeira, Rojão, Megafone e Leitor a Laser (revê a G48-A e a G50-A) |
| W122-Ok | São 8 estandes novos (proposto): 1 na recepção, 2 no posto, 2 na Central de Dados e 3 no centro comercial |

## Rodada 176 · Opções de desempenho (2026-12-30)

O usuário pediu mais opções no menu, para deixar o jogo o mais leve possível, já com a release. O agente escolheu as opções medindo, no vídeo integrado, quanto cada uma pesa.

| Código | Decisão |
|---|---|
| X316-Ok | Uma tela "Desempenho" dentro das opções (proposto): um botão que deixa tudo no mais leve, resolução do 3D, limite de FPS, sombras, brilho com ajuste de cor, detalhes e V-Sync. O padrão continua o mesmo de antes. O lixo e o mato do chão não ganham opção, porque desligá-los quase não muda os FPS |
