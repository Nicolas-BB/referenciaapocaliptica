# 02 · Escopo

**Nada fora deste arquivo é implementado.** Os requisitos são numerados e nunca renumerados: o que sai fica riscado, com a data e o motivo.

- **RF** = requisito funcional (o que o jogo faz).
- **RNF** = requisito não funcional (como ele precisa ser: onde roda, limites, regras).

As fases M2 a M8 estão em alto nível. Cada uma ganha uma rodada de decisões antes de começar, e os requisitos dela são detalhados nessa hora.

## Requisitos gerais (valem para todas as fases)

| ID | Requisito | Origem |
|---|---|---|
| RNF-01 | O jogo roda nos PCs fracos da empresa, inclusive sem placa de vídeo dedicada | T1-B |
| RNF-02 | Só Windows (`.exe`) | E3-A |
| RNF-03 | Multijogador só na rede local, com até 4 jogadores | E2, E8-B |
| RNF-04 | Toda mecânica nasce sincronizada pela rede; jogar sozinho é hospedar sem ninguém conectado | E6-A |
| RNF-05 | Código e arte gerados por IA (regra do desafio). ~~Som também~~ (revisto em 2026-12-21, X146-B): sons e músicas vêm do Freesound, com licença CC0, CC BY ou CC BY-NC (X147-C) e crédito a cada autor | Desafio, X146-B |
| RNF-06 | Nenhum nome, personagem, arte, música ou som do Call of Duty | Visão |
| RNF-07 | ~~Cada versão sai de uma release publicada pelo usuário, com o `.exe` gerado a partir da `main`~~ (revisto em 2026-12-11, ver R5-Ok) Cada versão sai de uma release, publicada pelo agente depois do OK do usuário (ou pelo próprio usuário), com o `.exe` gerado a partir da `main` | I4-A, R5-Ok |

## M0 · Base (sem versão)

| ID | Requisito | Origem |
|---|---|---|
| RF-01 | Repositório público com docs, CI e proteção da `main` | E4-A, I3-B, T3-A |
| RF-02 | Projeto Godot 4.8 em GDScript, com renderizador Compatibility | E5-A, T1-B |
| RF-03 | Testes automáticos das regras de cálculo com o GUT | I3-B |
| RF-04 | Workflow que gera o `.exe` e o anexa na release | I4-A |

## M1 · Movimento e rede (v0.1.0)

| ID | Requisito | Origem |
|---|---|---|
| RF-05 | Andar e correr com Shift; correr não gasta fôlego | N1-B, K1-Ok |
| RF-06 | Pular e agachar (agacha enquanto a tecla estiver apertada) | N2-B, K2-A |
| RF-07 | Slide ao agachar enquanto corre | N2-B |
| RF-08 | Pular durante o slide mantém a velocidade do deslize | N2-B |
| RF-09 | Menu com **Hospedar e jogar**, **Entrar** (pelo IP do anfitrião) e **Servidor dedicado** | E7-A, L3-A |
| RF-10 | Servidor dedicado também roda sem janela nenhuma (modo `--headless`) | E7-A, U2-C |
| RF-11 | 2 a 4 jogadores no mesmo mapa, vendo uns aos outros se mexer | E8-B |
| RF-12 | Mapa cinza de teste (blocos sem textura, ~40 × 40 m) com caixas, corredor, rampa, ladeira e 4 pontos de nascimento | Fases, W1-Ok |
| RF-13 | Teste de conexão na rede real do escritório (usuário) | Fases |
| RF-37 | Nome do jogador num campo do menu, lembrado da última vez e mostrado flutuando sobre a cabeça | U1-Ok |
| RF-38 | O anfitrião e o servidor dedicado mostram o próprio IP na tela, para os outros digitarem | L3-A |
| RF-39 | O botão **Servidor dedicado** transforma a janela num painel com o IP, a porta e quem está conectado, sem desenhar o mapa | U2-C |
| RF-40 | Conexão recusada quando as versões são diferentes, com uma mensagem dizendo as duas versões | L4-Ok |
| RF-41 | Jogador que sai some para os outros; se o servidor fecha, todos voltam ao menu com o aviso "A conexão com o servidor caiu" | L5-Ok |
| RF-42 | Esc durante a partida abre um menu com **Voltar** e **Sair para o menu**, sem pausar o jogo | U4-Ok |
| RF-43 | Tela cheia sem bordas, alternando para janela com Alt+Enter | U3-A |

## M2 · Combate (v0.2.0)

| ID | Requisito | Origem |
|---|---|---|
| RF-14 | Pistola com tiro instantâneo (hitscan) | N4-A |
| RF-15 | ~~Mira com o botão direito: zoom leve, tiro mais preciso e imagem da arma "mirando"~~ (revisto em 2026-12-11, ver X9-A) Mira com o botão direito: zoom leve, tiro mais preciso e a arma 3D no centro da tela | N3-B, X9-A, X10-A |
| RF-16 | Um tipo de zumbi que persegue e ataca o jogador mais próximo | Fases |
| RF-17 | Vida dos jogadores e dos zumbis | Fases |
| RF-18 | Jogador sem vida fica **caído**, atirando com pistola, e um colega o reanima segurando o botão de interação | N6-A |
| RF-19 | Quem cai e não é reanimado a tempo vira espectador até a próxima onda. O jogo acaba quando todos caem; jogando sozinho, cair é fim de jogo | N6-A, N7 |

O M2 ainda não tem ondas (elas chegam no M3). Até lá:
- o servidor mantém um número fixo de zumbis vivos (W2-A);
- quem não é reanimado fica espectador até o fim da partida (N9-A);
- no fim de jogo, a partida recomeça no mesmo servidor (N10-A).

## M3 · Ondas e dinheiro (v0.3.0)

| ID | Requisito | Origem |
|---|---|---|
| RF-20 | Ondas infinitas, cada uma com mais zumbis e mais vida, com pausa curta entre elas | N5-A |
| RF-21 | Dinheiro por acerto e por abate | Fases |
| RF-22 | Armas compradas na parede | Fases |
| RF-23 | Portas pagas que abrem novas salas | Fases |
| RF-24 | Barricadas que os zumbis quebram e os jogadores reconstroem | Fases |

Decisões gerais do M3 (rodada 21):
- o mapa cinza é ampliado, com salas atrás de portas e janelas com barricadas; o mapa real fica para o M4 (W4-A);
- cada jogador tem o seu dinheiro (N18-A);
- até 2 armas por jogador, com 2 armas novas na parede, e a munição de reserva passa a acabar (G9-A);
- a tela continua provisória, e a final fica para o M5 (H7-A, RF-31).

## M4 · Referência Digital (v0.4.0)

| ID | Requisito | Origem |
|---|---|---|
| RF-25 | ~~Mapa da Referência Digital, com as salas abrindo conforme o grupo avança, e arte 2D~~ (revisto em 2026-12-11, ver X9-A) Mapa da Referência Digital, com as salas abrindo conforme o grupo avança, e arte em modelos 3D | E1-A, X9-A |
| RF-26 | Caixa misteriosa (arma aleatória por um preço) | E1-A |
| RF-27 | Power-ups que caem dos zumbis (ex.: explosão que mata todos, conserto das barricadas, munição cheia) | E1-A |
| RF-45 | Faca fixa numa terceira posição da mão (tecla 3), que nunca cai nem tem munição, e golpe corpo a corpo rápido no V com qualquer arma | K14-A, K15-A |

Decisões gerais do M4 (rodada 28):
- 8 issues, com as mecânicas primeiro, no mapa cinza, e a arte depois (D9-A);
- a caixa misteriosa sorteia entre as armas que já existem, a Daily e a Sprint; armas novas chegam no M5 (N35-B, RF-29);
- 5 power-ups, que valem para o grupo todo: explosão que mata todos os zumbis, conserto de todas as barricadas, munição cheia, dinheiro em dobro e abate com 1 tiro, esses dois por alguns segundos (N36-B);
- 4 personagens: a Bia e mais 3 colegas do time, escolhidos no menu (X19-B, X22-A, X23-B);
- modelos 3D gerados por IA, com a ferramenta escolhida no teste de arte: a Meshy (X16-Ok); o mapa é montado em blocos a partir de um croqui do escritório, com móveis em blocos ou gerados por IA (W11-A, X101-B);
- os colegas passam a ver a arma na mão dos outros (X21-A).

Decisões do M4 na rodada 29:
- ao pegar uma arma nova com as duas vagas cheias, na parede ou na caixa, a arma da mão passa a cair no chão, numa issue própria, a PES-39 (N39, N40-A).

Decisões do M4 na rodada 31:
- a faca e o golpe corpo a corpo entram no M4 numa issue própria, a PES-40, antes dos power-ups (RF-45, D10-A). O M4 passa a ter 10 issues.

## M5 · Variedade (v0.5.0)

| ID | Requisito | Origem |
|---|---|---|
| RF-28 | Mais tipos de inimigos: os simples nas primeiras ondas, os mais complexos depois. No M5, o rápido, o tanque e o gordo explosivo | E1-A, E15-A, E18 |
| RF-29 | Mais armas e progressão de armas | E1-A |
| ~~RF-30~~ | ~~Alma de um gato que guia o jogador~~ (passou para o M7, E17-B) | E1-A |
| RF-31 | HUD final (vida, munição, dinheiro, onda) | Fases |
| RF-32 | Sons e música | Fases |
| RF-44 | Tela de opções: sensibilidade do mouse, campo de visão, volume, trocar teclas, desligar as sombras, desligar a luz piscando, desligar o balanço da câmera e desligar o palavrão no grito do Megafone (escondida, porque a gravação só tem a palavra leve, X289-Ok). Sai em partes (D21-A): primeiro os ajustes, depois trocar teclas; o volume vem com os sons (RF-32, F28-A) | K3-A, X111-A, X114-A, D21-A, F28-A, N114-A, X210-A |
| RF-54 | Lanterna: cada jogador tem a sua, e o mapa fica muito escuro | X112-C |
| RF-55 | Noite com tempestade, no estilo definido na direção artística: luz, sombras, efeitos e texturas (veja o [05-arte-e-som.md](05-arte-e-som.md)) | X108-A |
| RF-56 | Contador de FPS: o F3 mostra e esconde, também no `.exe` | F27-A |
| RF-58 | Zumbi mais vivo: trocas de animação e de direção suaves, e o membro atingido por um tiro balança para trás | D28-A, N109-A a N112-A |
| RF-59 | Câmera que acompanha o corpo: um balanço leve ao andar e uma inclinação ao deslizar, com uma chave nas Opções para desligar | D29-A, N113-A a N115-A, N133-A a N137-A |

Decisões do M5 na rodada 87 (2026-12-21), depois da HUD:
- uma issue por item (D24-A), nesta ordem (D25-A): sons e música (PES-60) → tipos de zumbi (PES-41) → armas novas (PES-30) → power-ups novos (PES-61) → máquina de melhorar a arma (PES-62) → teste em grupo e release v0.5.0 (PES-63, D26-A). Os sons vêm primeiro, para o que vem depois já nascer com som;
- a progressão das armas (RF-29) é uma máquina no mapa que melhora a arma da mão, com mais dano e pente maior, por um preço (E14-A). Desde a PES-62, é a impressora 3D "Refatorar", uma peça que qualquer mapa pode receber (X229-A, W50-Ok);
- ~~2 tipos de zumbi novos, o rápido e o tanque (RF-28, E15-A); o explosivo e o rastejante ficam para depois;~~ (revisto em 2026-12-22, E18) 3 tipos de zumbi novos, o rápido, o tanque e o gordo explosivo (RF-28); o rastejante fica para depois;
- 2 armas novas, ~~o laser "Craudeeeee"~~ (revisto em 2026-12-22, rodada 115) o Deploy, um megafone que grita "Craudeeeee" num cone à frente, e a Deadline, um leitor de código de barras com o laser que gruda, juntado com a arma das tarefas (RF-29, E16-A, X214-A). As duas saem só na caixa misteriosa (G38-A), ~~cada uma no seu PR (D38-A)~~ (revisto em 2026-12-22, D42-A) a Deadline primeiro, junto com os power-ups novos; o Deploy entrou na caixa na v0.5.28, com a voz gravada pela equipe (X285-A, G49-A);
- o gato guia (RF-30) passa para o M7, onde guiar tem um motivo: ele mostra a pista dos puzzles (E17-B, PES-64).

Na rodada 95 (D30-A), entraram duas issues antes dos tipos de zumbi: sons e música (PES-60) → zumbi mais vivo (PES-65, RF-58) → câmera (PES-66, RF-59) → tipos de zumbi (PES-41) → o resto como acima.

## M6 · Ônibus (v0.6.0)

Fase criada na rodada 70 (E9-A, E10-A). Antes do M5, um teste no mapa cinza confere se entrar e andar no ônibus funciona bem pela rede (D18-A).

| ID | Requisito | Origem |
|---|---|---|
| RF-47 | Andar de baixo do escritório: descer a escada da copa, rumo à rua e ao ônibus | D17-A |
| RF-48 | Ônibus que circula pela cidade, com paradas, e leva o grupo | E9-A |
| RF-49 | Entrar e sair do ônibus só andando, sem apertar nenhuma tecla; lá dentro, o movimento do jogador fica preso ao do ônibus | K19-Ok |
| RF-50 | Regiões da cidade, cada uma com eventos únicos, nas paradas do ônibus | E11-Ok, E12-A |
| RF-52 | Névoa no caminho do ônibus, limitando o mapa | E11-Ok, E12-A |
| RF-57 | A tempestade continua ao ar livre: chuva e relâmpago na rua e no caminho do ônibus | W48-Ok |
| RF-60 | Mapa mais livre: um descampado com milharal alto, sem paredes, com as paradas numa rota orgânica, sem ser quadrada | W61-Ok, W63-A a W66-A, W69-Ok |
| RF-61 | Ritmo de FPS frenético: zumbis mais rápidos, mais numerosos e com menos vida, e jogador mais rápido | N225-Ok, N226-A a N229-A |
| RF-62 | Chuva como evento aleatório, igual na cidade e no escritório | W62-Ok, W67-A, W68-A |
| RF-63 | Ônibus antigo, com a placa do destino, e zumbis pendurados nas janelas | X241-Ok, N224-Ok |
| RF-64 | O zumbi que morre cai mole, sem animação pronta, e os vivos têm olhos amarelos | X239-Ok, X240-Ok |
| RF-65 | Som de suspense com o ápice no começo da onda, junto com o texto da onda na tela | X242-Ok |
| RF-66 | Ambientação pelo mapa: sujeira, latas, poste piscando, estrada de terra e túnel | W70-Ok, W73-A |
| RF-67 | Torre de energia no meio do mapa, onde o chefe secreto é invocado (a invocação em si é do M8, RF-34) | W71-Ok, W74-A, W75-A |
| RF-68 | Tela mais limpa, sem avisos do que já dá para ver jogando | H56-Ok, H51-A a H55-A |
| RF-69 | 4 classes de jogador (Suporte, Infra, Dev e Comercial), uma fixa para cada personagem | N230-Ok, N233-A a N235-A, N244-A, N253-A a N256-A, H58-A |
| RF-70 | Melhorar o próprio jogador (vida, velocidade e recarga) numa máquina de café | N232-Ok, N236-A a N239-A, N251-A, N252-A, W94-A |
| RF-71 | Metralhadora do teto do ônibus que funciona (tarefa futura, sem data) | X244-B |
| RF-72 | Skybox (a imagem do céu) e efeitos atmosféricos | W85-Ok |
| RF-73 | Texturas em tudo, em duas partes: madeira, metal, tecido e paredes; depois, o resto, com a ambientação | X249-Ok, X283-A, D68-A |
| RF-74 | Kit médico: comprado num armário, levado consigo (1 por pessoa) e usado quando precisar | N264-C a N266-A, W95-A |
| RF-76 | Caixa misteriosa que às vezes vem vazia e muda de lugar pelo mapa, e as máquinas espalhadas pelas regiões | N315-A, W112-A, W113-A |
| RF-77 | Mais 8 armas, em duas versões de 4, que saem na caixa misteriosa. As 4 primeiras: Trovão, Marimbondo, Sertão e Coice. As outras: Gavião, Britadeira, Ferrão e Rojão. Desde a rodada 175, as 4 primeiras e o Ferrão também ficam na parede | G45-A a G51-A, G52-Ok |
| RF-78 | Cachorro zumbi, em matilha, e lobisomem, raro e forte | N316-A, D71-A, N336-A a N350-A, X297-A, X299-A a X301-Ok |
| RF-79 | Ambientação de cada região e da estrada, a partir das fotos do usuário, uma região por versão, depois do M7 | W111-A, D67-A |
| RF-80 | Uma habilidade ativa para cada classe, na tecla Q: raio de cura, barreira, torreta e grito de guerra | E25-A, E26-A, K25-A a K29-A, H63-A a H69-A, H70-Ok, H71-A, H72-A, D69-A, D70-A, N317-A a N335-A, X291-A a X296-A |
| RF-81 | Tela de desempenho nas opções: um botão que deixa o jogo o mais leve possível, resolução do 3D, limite de FPS, sombras, brilho, detalhes do cenário e V-Sync | X316-Ok |

Decisões das rodadas 119 a 126 (2026-12-22 e 23):

- a névoa (RF-52) cobre a estrada e o milharal, com cerca de 8 m de visão a pé na estrada e um zumbi próprio, o 404, perigoso o bastante para que andar nela seja a última opção (rodada 124, W66-A, N231-Ok);
- as regiões (RF-50) ficam na mesma partida, ligadas por um ônibus de 4 paradas: a rua do escritório, o posto de gasolina, o data center e o shopping (E19-A, W51-B, W53-Ok);
- em blocos cinza, cada região tem uma área aberta, um prédio em que dá para entrar e armas na parede (W59-A, G44-A); os eventos únicos vêm com a arte e são armadilhas pagas contra os zumbis: fogo no posto, gás no data center e som no shopping (rodada 138, N257-A, N258-A);
- tudo nasce em blocos cinza, nesta ordem: andar de baixo e rua (PES-47) → ônibus com 4 paradas (PES-48) → zumbis no ônibus (PES-67) → névoa → arte de cada região (D45-A). A chuva em gotas na rua (RF-57) entra com a arte;
- a partir da v0.5.5, a ordem é: ritmo e tela limpa → mapa, torre e ambientação → névoa e 404 → chuva → melhorias do jogador → classes (D49-A), e a arte de cada região vem depois;
- desde a rodada 139 (2026-12-28), o jogo é para qualquer pessoa, sem piadas de programação: os nomes de armas, power-ups, lugares e zumbis são comuns (X256-B, X257). A lista do que mudou fica no começo do [03-mecanicas.md](03-mecanicas.md).

## M7 · Puzzles e internet (v0.7.0)

Fase criada na rodada 72 (E12-A).

| ID | Requisito | Origem |
|---|---|---|
| RF-51 | Puzzles em cada região; resolvê-los permite religar a internet | E11-Ok, E13-A |
| RF-53 | Religar a internet, com um QTE (a sequência de "aperte o botão na hora certa"); a internet de volta libera o puzzle secreto do Fabiano | E11-Ok, E13-A |
| RF-30 | Alma de um gato que guia o jogador e mostra a pista dos puzzles. Era do M5 (E17-B) | E1-A, E17-B |

Decisões da rodada 143 (2026-12-28):

- cada região conserta uma parte da internet, em qualquer ordem e com as ondas normais: a energia no posto, os cabos na Central de Dados e a peça da antena no shopping (E20-A, N275-A, N276-A);
- a internet é religada num armário de rede no escritório, por uma pessoa de cada vez (E21-A, N281-A);
- cada puzzle paga R$ 1.500 para cada jogador; a internet de volta melhora a arma da mão de cada um (N280-A, N284-A);
- uma versão por peça: posto → Central de Dados → shopping → internet → gato, que fecha a fase com a v0.7.0 (D59-A, D73-A);
- na rodada 144, o shopping virou um centro comercial a céu aberto, com umas 20 lojas ao longo de um calçadão, na mesma parada e com o mesmo puzzle (W98-A a W100-A, N287-A a N290-A);
- na rodada 145, a cidade do jogo passou a se basear em Ivaiporã: o portal, a praça e a réplica da Torre Eiffel entram com o centro comercial, e o lago, o torii, a igreja e a araucária, depois do puzzle da internet (W101-A, W103-A a W107-A, D61-A).

## M8 · Fabiano e fuga (v1.0.0)

Era o M6 até a rodada 70 (E10-A) e o M7 até a rodada 72 (E12-A).

| ID | Requisito | Origem |
|---|---|---|
| RF-33 | Fabiano aparece como fantasma, que só assusta | E1-A, E22-A, N296-A |
| RF-34 | Puzzle secreto que invoca o Fabiano em forma física, liberado depois de religar a internet: achar 3 objetos dele e levar à torre | E1-A, N5-A, E13-A, E23-A, N297-A, N298-A |
| RF-35 | Luta contra o Fabiano, na clareira da torre | E1-A, N299-A a N302-A, N358-A a N368-A |
| RF-36 | Fuga no ônibus, pelo portal da cidade: o final do jogo | E1-A, E24-A, N303-A |
| RF-75 | ~~Jogo cinemático (cenas, armas e câmera) e modelos muito bem feitos: mãos e recarga visíveis, câmera e cores trabalhadas, 5 cenas curtas e objetos vistos de perto com modelo próprio.~~ Retirado em 2026-12-30, a pedido do usuário (D82-Ok). Os modelos dos objetos vistos de perto já tinham entrado na v0.7.1 | Pedido do usuário, X279-A a X281-A, H60-A a H62-A, W109-A, W110-A |

## Ferramentas de desenvolvimento

Só existem no PC de quem desenvolve e não vão no `.exe` da equipe.

| ID | Requisito | Origem |
|---|---|---|
| RF-46 | Modo de pings: voar pelo mapa, marcar lugares e escrever o que mudar | K18-A, W38-A, W39-A, F25-A |

## Fora da v1.0

~~Ônibus, regiões da cidade, névoa, QTE da internet e puzzles por região.~~ (entraram na v1.0 em 2026-12-16, ver E9-A e E11-Ok) Nada, por enquanto.
