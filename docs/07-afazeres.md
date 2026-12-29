# Afazeres

O que falta fazer no jogo, em ordem. Desde 2026-12-23 (D46-Ok), esta lista fica aqui e não no Linear: assim, ela muda junto com o código, no mesmo PR. Os códigos `PES-xx` das tarefas antigas continuam valendo como referência; tarefa nova não ganha código.

**Como usar:** quem termina uma tarefa a marca com `[x]`, com a versão em que ela saiu. Quando a fase acaba, as marcadas saem daqui: o histórico fica no [06-decisoes.md](06-decisoes.md) e nas notas das releases.

## Agora: M6 · Ônibus (v0.6.0)

- [x] Andar de baixo e a rua do escritório (PES-47, v0.5.1)
- [x] Ônibus com 4 paradas (PES-48, v0.5.2)
- [x] Zumbis no ônibus (PES-67, v0.5.3)
- [x] Ônibus antigo com a placa do destino, zumbis pendurados nas janelas, corpos moles, olhos amarelos e o suspense antes da onda (v0.5.4)
- [x] Ritmo de FPS frenético (RF-61, N226-A a N229-A, v0.5.5). O FPS com 14 e 20 zumbis foi medido no PC de desenvolvimento; falta medir num PC fraco
- [x] Tela mais limpa (RF-68, H51-A a H55-A, v0.5.5)
- [x] Velocidade dos zumbis especiais no ritmo novo (N241-A a N243-A, v0.5.6)
- [x] Mapa livre, parte 1: rota orgânica e descampado sem paredes (RF-60, W63-A, W72-A, v0.5.7)
- [x] Mapa livre, parte 2: o milharal e a cerca com barranco (RF-60, W64-A, W65-A, W76-A, v0.5.8)
- [x] Só desenhar o que se vê, para o jogo ficar mais leve (D50-Ok, v0.5.9)
- [x] Torre de energia no meio do mapa, com as trilhas até ela, ainda sem a invocação (RF-67, W74-A, W75-A, W77-A a W79-A, v0.5.10)
- [x] Ambientação: sujeira, latas, poste piscando, estrada de terra e túnel (RF-66, W73-A, W80-A a W84-A, N250-A, v0.5.11)
- [x] Névoa na estrada e no milharal, com o zumbi 404 (PES-68, RF-52, N240-A, W87-A a W89-A, v0.5.12)
- [x] Skybox: a imagem do céu, gerada pelo usuário, no lugar da cor lisa (RF-72, D53-A, v0.5.13)
- [x] Efeitos atmosféricos: névoa rasteira nas paradas, folhas e poeira no vento e halo nos postes (RF-72, W86-A, v0.5.13)
- [x] Chuva como evento aleatório (RF-62, RF-57, W67-A, W68-A, W90-A a W93-A, v0.5.14)
- [x] Melhorar o próprio jogador na máquina de café (RF-70, N236-A a N239-A, N251-A, N252-A, W94-A, v0.5.15)
- [x] Dividir o `gun.gd`, para as classes caberem (D54-A, sem release)
- [x] Classes de jogador (RF-69, N233-A a N235-A, N244-A, N253-A a N256-A, H58-A, v0.5.16)
- [x] Arte do posto de gasolina, com a armadilha de fogo (RF-50, N257-A a N260-A, X254-A, D55-A, v0.5.17)
- [x] Nomes sem piadas de programação, dano menor nas primeiras ondas, regeneração mais lenta e kit médico (RF-74, X256-B, X257, N262-A a N266-A, W95-A, v0.5.18)
- [x] Arte do data center, com a armadilha de gás (RF-50, N258-A, D56-A, N267-A a N270-A, X258-A, X259-A, W96-A, v0.5.19)
- [x] Arte do shopping, com a armadilha de som (RF-50, N258-A, D56-A, N271-A a N274-A, X261-A, X262-A, W97-A, v0.5.20)
- [x] Sons definitivos do motor do ônibus e do sinal dos avisos (X264-A, X265-A, v0.5.21)
- [x] Texturas compactadas, para gastar menos memória de vídeo nos PCs fracos (D65-A, v0.5.22)
- [x] Zumbis sem colisão entre si, para os corredores não enroscarem nos lentos (N314-Ok, v0.5.23)
- [x] Motor de física Jolt, para o jogo não travar com muitos zumbis (D66-A, v0.5.24)
- [x] Caixa misteriosa que muda de lugar, e a Oficina na Central de Dados (RF-76, N315-A, W112-A, W113-A, v0.5.25)
- [x] Texturas, parte 1: madeira das tábuas e portas, metal, tecido e paredes (RF-73, X283-A, D68-A, v0.5.26)
- [x] Armas novas, parte 1: revólver, submetralhadora, fuzil e escopeta de cano duplo (RF-77, G45-A, G47-A, G48-A, v0.5.27)
- [x] Megafone na caixa misteriosa, e o clarão dos tiros na opção "Luz piscando" (X285-A, X287-A, X289-Ok, G49-A, v0.5.28)
- [x] Armas novas, parte 2: rifle de precisão, metralhadora pesada, besta e lança-granadas (RF-77, G45-A, G50-A, G51-A, v0.5.29)
- [x] Habilidade do Suporte: o raio de cura, com a vida dos colegas e a marca em quem ele cura (RF-80, E25-A, H63-A a H69-A, D69-A, D70-A, N317-A a N320-A, v0.5.30)
- [x] Habilidade da Infra: a barreira (RF-80, E25-A, K27-A, N321-A a N325-A, X292-A, H71-A, v0.5.31)
- [x] Habilidade do Dev: a torreta (RF-80, E25-A, K28-A, N326-A a N330-A, X293-A, X294-A, v0.5.32)
- [x] Habilidade do Comercial: o grito de guerra (RF-80, E25-A, K29-A, N331-A a N335-A, X295-A, X296-A, H72-A, v0.5.33)
- [x] Lobisomem (RF-78, N316-A, D71-A, N336-A a N342-A, X297-A, v0.5.34)
- [x] Cachorro zumbi, em matilha (RF-78, N316-A, D71-A, N343-A a N350-A, X299-A a X301-Ok, v0.5.35)
- [ ] Teste em grupo e release v0.6.0, sem esperar a voz do GPS (D57-A, D58-A)
- [ ] Voz do GPS do ônibus: a equipe grava, e ela entra depois numa versão pequena (X232-A, D57-A)
- [ ] Voz do grito de guerra: a equipe grava um grito de 1 a 2 s, que entra depois numa versão pequena, no lugar da corneta ou junto com ela (X296-A)

## Pendências do M5 · Variedade

- [ ] Teste em grupo da v0.5.0 (PES-63)
- [ ] Modelo 3D da impressora "Oficina" (PES-62). Pronto numa branch, com os outros objetos da X281-A
- [x] Voz do Megafone (PES-30, X285-A, v0.5.28)

## Depois

M7 · Puzzles e internet (v0.7.0), uma versão por peça (D59-A):

- [ ] Puzzle do posto: os galões e o gerador (RF-51, N277-A, N280-A, H59-A). Pronto numa branch, espera a v0.6.0
- [ ] Puzzle da Central de Dados: a sequência de luzes (RF-51, N278-A). Pronto numa branch, espera a v0.6.0
- [ ] Puzzle do cofre e da peça da antena (RF-51, N279-A). Pronto numa branch, espera a v0.6.0
- [ ] Centro comercial no lugar do shopping, na mesma branch: a rua e a busca (W98-A a W100-A, N287-A a N290-A, X274-A)
- [ ] Centro comercial: a arte de cada loja, os nomes inventados, a praça com a Torre Eiffel e o portal da cidade, na mesma branch (X273-A, W101-A, W103-A a W106-A, W108-A, D61-A)
- [ ] Religar a internet: o armário de rede no escritório, com o QTE (RF-53, E21-A, N281-A a N284-A, H59-A). Pronto numa branch, espera a v0.6.0
- [ ] Mais lugares de Ivaiporã na beira da estrada: o lago com pedalinhos, o torii, a igreja e a araucária (W107-A). Pronto numa branch, espera a v0.6.0
- [ ] Gato guia (RF-30, PES-64, N285-A, N286-A, N291-A a N295-A, X268-A, X275). Pronto numa branch, espera a v0.6.0
- [ ] Teste em grupo e release v0.7.0

Jogo cinemático (RF-75), entre a v0.7.0 e o Fabiano, em versões pequenas (D64-A):

- [ ] Armas: mãos, recarga visível, coice e peso de cada uma (X279-A, X280-A)
- [ ] Câmera e imagem: coice, tremor, baque, cores e bordas, com as opções de desligar (H60-A, H61-A)
- [ ] Modelos da Meshy: caixa misteriosa, Oficina (PES-62), máquina de café, gerador, cofre e armário de rede (X281-A). Pronto numa branch, espera a v0.7.0
- [ ] Texturas e acabamento do cenário (RF-73, X281-A)

As cenas curtas (W109-A, W110-A, H62-A) entram com cada parte do M8.

M8 · Fabiano e fuga (v1.0.0), uma versão por peça (D63-A):

- [x] Os números do M8: vida, dano e tempos (N304-A a N313-A)
- [ ] Os nomes dos 3 objetos do Fabiano, com a equipe (N306-A)
- [ ] Fantasma do Fabiano (RF-33, E22-A, N296-A)
- [ ] Puzzle secreto: os 3 objetos e o cerco na torre (RF-34, E23-A, N297-A, N298-A)
- [ ] Luta, em blocos cinza (RF-35, N299-A a N302-A)
- [ ] Arte e sons do Fabiano (X277-A, X278-B)
- [ ] Fuga no ônibus e tela de vitória (RF-36, E24-A, N303-A)
- [ ] Teste em grupo e release v1.0.0

Outras:

- [ ] Ambientação de cada região e da estrada, uma por versão, começando pelo posto, logo depois do M7 (RF-79, W111-A)
- [ ] Metralhadora do teto do ônibus funcionando (RF-71, X244-B), sem data
- [ ] Texturas, parte 2: o chão, a estrada e o que ainda estiver liso, junto com a ambientação de cada região (RF-73, D68-A)
- [ ] Ponto de ônibus melhor, na ambientação (pedido do usuário em 2026-12-29). Pela foto de referência, que fica fora do repositório: pilares largos de metal preto, cobertura curva azul e translúcida com nervuras escuras, painéis de vidro fosco com moldura preta e um banco comprido

## Ideias sem data

Nada daqui entra no jogo antes de ir para o [02-escopo.md](02-escopo.md).

- Lista automática das partidas abertas na rede local (PES-15)
- Um monstro diferente na névoa (pedido do usuário em 2026-12-29, para depois)
