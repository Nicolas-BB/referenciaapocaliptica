# 05 · Arte e som

## Estilo: 3D (X9-A)

Até 2026-12-11 o estilo era **2.5D**: um mundo 3D com personagens, zumbis e armas em imagens 2D (N3-B, X5-A, X6-A). A decisão X9-A trocou tudo por **modelos 3D**, para facilitar.

- **Personagens, zumbis, armas, objetos e cenário são modelos 3D.** Um modelo 3D já mostra o lado certo sozinho, porque gira de verdade: não precisa de um desenho para cada lado.
- **Modelos leves:** poucos polígonos e texturas pequenas, para rodar nos PCs fracos da empresa (RNF-01).
- A **arma** é um modelo 3D preso à câmera, no canto de baixo da tela. Mirando, ela desliza para o centro (X10-A). Desde o M4, os colegas veem a arma na mão de cada personagem (X21-A).
- **Só a interface é 2D:** menus, cruz da mira, marca de acerto, caveira do abate e munição.
- **Até o M4**, tudo é provisório e feito de formas simples: cápsulas para as Bias e os zumbis e uma pistola de caixas cinza (X4-Ok, X10-A). Desde a PES-34, o zumbi é um modelo 3D animado (veja "Zumbi"), e, desde a PES-36, as armas têm os seus modelos (veja "Armas").

## Direção artística (rodadas 74 a 77, PES-50)

O estilo que o jogo inteiro segue. Enquanto cada parte não é implementada (a ordem está na D20-A, no [06-decisoes.md](06-decisoes.md)), o jogo continua com os menus padrão do Godot e as cores lisas. Já estão no jogo: a lanterna (PES-52), a noite (PES-53), que são a luz, as sombras, as lâmpadas e os efeitos na tela, a tempestade (PES-54), as texturas (PES-55) e o estilo novo das telas de menu (PES-56).

**Clima:** noite, com a luz falhando (X108-A). O visual é sério, e o humor fica nos textos (X110-A).

**Luz e sombras**

- **Muito escuro, com lanterna** (X112-C): azul-escuro, o brilho dos monitores e uma luz vermelha de emergência. As regras da lanterna estão no [03-mecanicas.md](03-mecanicas.md), em "Lanterna".
- **Lâmpadas do salão** (X116-A, X115-A): duas fracas acesas, e uma delas falha de vez em quando. As outras ficam apagadas.
- **Sombras de verdade** (X111-A): só a lua, as duas lâmpadas e a própria lanterna fazem sombra. Dá para desligar no menu de opções (RF-44); desligadas, cada zumbi fica com uma mancha escura no chão.
- **Tempestade lá fora** (X114-A), só nas ondas com chuva e no menu (W67-A, W92-A): a cada 20 a 45 s (X121-A), um relâmpago clareia o salão pela varanda, com um clarão suave de menos de 1 s, no mesmo instante para todos (N98-A). A chuva aparece pelos furos da chapa da varanda (X122-A); na rua, ela cai em volta do jogador (W48-Ok, RF-57). O trovão vem de 1 a 3 s depois do relâmpago (N122-A), e a chuva se ouve perto da varanda (N121-A).
- **Luz piscando:** uma opção só, no menu de opções, desliga o relâmpago, a lâmpada que falha e o clarão dos tiros (X114-A, X115-A, X287-A). Luz piscando pode fazer mal a quem tem epilepsia fotossensível.

**Efeitos na tela** (X113-B): bordas escuras, monitores mais fortes, um halo de luz em volta do que brilha e cores mais fortes.

**Texturas** (X109-A): simples e desenhadas por código, só no tijolinho, no porcelanato do piso e no cimento queimado. ~~O resto continua com cores lisas.~~ (revisto na D68-A) A madeira, o metal, o tecido e as paredes pintadas usam fotos do ambientCG (veja "Texturas", em "Regiões").

- **Tijolinho** (X123-A, X124-A): como no escritório, com tijolos de cerca de 24 × 7 cm, fileiras desencontradas, rejunte claro bem visível e o tom variando um pouco de tijolo para tijolo. O rejunte tem relevo: a lanterna, de lado, marca as bordas.
- **Piso** (X125-A): placas de 90 × 90 cm, cinza-claras, com manchas suaves de cimento e uma linha fina entre elas.
- **Cimento queimado:** manchas suaves entre dois tons de cinza, nas paredes cinza da copa.

**Menus e HUD** (X117-B): o estilo "emergência", em vermelho e branco sobre fundo quase preto, com números grandes e uma tecla em destaque nos avisos. A letra é a **Barlow Condensed**, gratuita e com licença aberta (OFL). O clarão vermelho de dano precisa continuar bem diferente do vermelho da interface.

- **Já nas telas de menu** (PES-56, U14-A): menu principal, opções, teclas, Esc, fim de jogo e servidor dedicado. Os botões são faixas escuras com uma borda vermelha à esquerda; com o mouse em cima, ficam vinho, e ao clicar, vermelhos. As telas por cima do jogo ficam num painel quase preto, com uma linha vermelha em cima. Os interruptores ficam vermelhos quando ligados.
- **Já na HUD** (PES-57, H25-A a U15-A): como no protótipo. Dinheiro e vida embaixo à esquerda, com números grandes; munição embaixo à direita, com o pente grande e o nome da arma em cima; "ONDA" em cima à direita, com o número grande em vermelho. O ganho de dinheiro aparece em verde; a barra de vida é branca e fica vermelha, sem piscar, abaixo de 30. Os avisos mostram a tecla num quadrado vermelho. Todo texto tem um contorno preto, para ser lido por cima do 3D. O clarão de dano continua sendo a tela inteira num vermelho transparente, bem diferente do vermelho sólido da interface.
- **Tela limpa** (H56-Ok, H51-A a H55-A): o que dá para ver jogando não vira texto. Os power-ups aparecem como ícones, na cor de cada um: 7 desenhos em SVG feitos por código, em `assets/ui/power_ups/`. O nome da arma some em 2 s, e a palavra "VIDA" saiu.
- **As cores:** vermelho `#E0302B`, branco quente `#F2F0EC`, cinza `#999A9E` nas dicas e fundo `#0A0A0D`.
- **A letra** fica em `assets/fonts/`, com a licença (`OFL.txt`). É a única peça do jogo que não foi gerada por IA: foi escolhida pelo usuário (X117-B).

**Fundo do menu principal** (X118-B): o escritório em 3D, à noite, com a lâmpada falhando e o relâmpago. A câmera passeia por ele (X133-C) em quatro cenas curtas, nesta ordem: o letreiro do salão, a mesa comprida, a copa com o logo e a varanda com a chuva (X135-A). Cada cena dura 12 s, com a câmera andando devagar (0,3 m/s), e a tela escurece por 0,5 s no fim de uma e no começo da outra; depois da última, o passeio recomeça (X137-Ok). O personagem escolhido aparece em todas, num ponto diferente de cada uma, parado e com a lanterna acesa, e troca na hora quando a escolha muda (X134-A, X136-A). Uma luz fraca na frente dele, só no menu, impede que ele suma no escuro da copa. Tudo fica do lado direito da tela, porque a coluna do menu cobre a esquerda.

**Peso** (RNF-01): medido no PC de desenvolvimento, com placa de vídeo integrada, em 1920 × 1080 e com 12 zumbis parados. São números do protótipo, para comparar as opções; a medida de verdade é feita nos PCs fracos, com as releases pequenas (R10-Ok).

| Cena do protótipo | Quadros por segundo |
|---|---|
| Sem sombras | 207 |
| Sombras de verdade | 134 |
| Muito escuro, com a própria lanterna | 167 |
| O mesmo, com os efeitos da X113-B | 127 |

Com a noite pronta no jogo (PES-53), no mesmo PC, no canto mais pesado do salão, com a própria lanterna e 12 zumbis **andando**:

| Cena no jogo | Quadros por segundo |
|---|---|
| Antes da noite (v0.4.3) | 256 |
| Com a noite | 101 |

O que mais pesa são as sombras das duas lâmpadas e o halo, cerca de 1,7 ms por quadro cada um. As texturas e o relevo dos logos (PES-55) somam cerca de 0,3 ms nesse mesmo canto (de 97 para 94 quadros por segundo, medidos um depois do outro).

Com as sombras desligadas nas opções (PES-56), no mesmo PC e também com 12 zumbis andando:

| Lugar | Com sombras | Sem sombras |
|---|---|---|
| Salão, no canto mais pesado | 95 | 142 |
| Copa | 177 | 215 |
| Passagem do mapa-múndi | 136 | 184 |

## Geração por IA

A regra do desafio é **tudo gerado por IA**. O código é gerado pelo Claude, que não gera imagens nem áudio. Por isso, ~~arte e som vão precisar~~ a arte precisa de outra ferramenta de IA. Os sons não são de IA: vêm do Freesound (X146-B, revisto em 2026-12-21; veja "Sons e música"). A caveira do abate também não: é um ícone do Font Awesome Free (CC BY 4.0), escolhido entre candidatos de pacotes livres (H34-C, H39-A), no arquivo `assets/ui/skull.svg`, com o crédito no README e nas notas da release.

- ~~**Qual ferramenta, o formato dos modelos e como eles entram no projeto:** a decidir numa rodada antes do M4.~~ (decidido na rodada 28, veja abaixo)
- ~~**Ferramenta** (X16, X16b-Ok): a decidir no começo do teste de arte (PES-34). O usuário gera o mesmo zumbi na **Meshy** e na **Tripo**, e o resultado é comparado no jogo. As duas têm plano grátis, com licenças diferentes: a da Meshy, por exemplo, pede para ser citada (CC BY 4.0).~~ (decidido na PES-34) **Ferramenta: Meshy** (X16-Ok, X38-Ok). O zumbi da Meshy passou nos critérios do teste (X32-Ok), e a Tripo nem precisou entrar. O usuário usa o **plano pago** (revê a X33-A). Um zumbi de outra ferramenta (triverse.ai) ficou de fora: veio comprimido num formato que o Godot não lê, com 50 mil triângulos e sem esqueleto (X37-C).
- **Sem a Meshy** (X284-Ok, 2026-12-29): os créditos acabaram. O agente faz os modelos novos, com base em referências da internet, que servem só para olhar: nada delas é copiado para o jogo.
- **Como um modelo entrava no jogo**, com a Meshy (X17-A):
  1. o agente escreve a descrição do modelo (o *prompt*);
  2. o usuário gera o modelo no site da ferramenta e baixa o `.glb`;
  3. o usuário salva o arquivo em `assets/`, com o nome combinado (ex.: `assets/zombie/zombie.glb`);
  4. o agente importa no Godot e liga no jogo.
- Os `.glb` vão direto no git, com **até 5 MB cada** (X17-A). A citação pedida pela licença entra nas notas da release e no README. No plano pago da Meshy, citar deixa de ser obrigatório, mas a citação continua, como crédito (X57-A): uma seção "Créditos" no README e uma linha nas notas da release.
- **Texturas reduzidas** (X40-A): a Meshy entrega texturas de 4096 px (cerca de 42 MB). O agente faz uma cópia com texturas de 1024 px em WebP, com o `gltf-transform` (via `npx`), sem mexer no original; o zumbi caiu para 1,6 MB.
- **Texturas compactadas** (D65-A): as dos personagens, zumbis, armas e móveis usam a compactação da placa de vídeo (`compress/mode=2` no arquivo `.import`). Com 12 zumbis na tela, a memória de vídeo caiu de 159 para 84 MB. O editor do Godot faz a troca sozinho ao mostrar o modelo numa cena, mas também religa os mipmaps: a cor da régua (`knife_0`) fica de fora, porque não pode usá-los.
- **Esqueleto e animações:** um modelo 3D de personagem ou zumbi precisa de um "esqueleto" e de animações (andar, atacar, cair). Gerar isso por IA costuma ser mais difícil do que gerar imagens (X9-A). O teste de arte (PES-34) confere se a ferramenta faz os dois. **Resultado:** a Meshy põe o esqueleto no padrão Unity Humanoid (X39-A), e os clipes vêm da biblioteca de animações dela, pedidos com prompts curtos em inglês (X48-Ok). Ela não respeitou os tempos pedidos (os clipes vieram com 2 a 3 s), então o jogo usa só um trecho de cada clipe (X45-B, X49). Ela também deixou o andar levando o corpo para frente, mesmo com o pedido de andar no lugar (X48-Ok); o código tira esse avanço (X59-A). Os detalhes ficam no 03, em "Zumbi em 3D".
- **Até o M4**, o jogo usa blocos e formas simples, sem arte final (mapa cinza).

### Peso dos modelos (proposto, a ajustar no teste de arte; X18-Ok)

| Modelo | Triângulos | Textura |
|---|---|---|
| Personagem ou zumbi | Até 10 mil | 1024 px |
| Arma ou móvel | Até 3 mil | 512 px |

Os triângulos são as "pecinhas" que formam a superfície do modelo: quanto menos, mais leve para os PCs fracos (RNF-01).

## Zumbi (PES-34)

- **Semirrealista** (X28-B), dentro do limite de peso da X18-Ok: um zumbi genérico, de roupa rasgada (X29-B), **sem sangue**, com pele esverdeada e olheiras (X30-A).
- **Gerado em duas etapas** (X31-A, X34-Ok): o prompt em inglês, aprovado pelo usuário, gera uma imagem de conceito na Meshy; a imagem escolhida vira o modelo 3D em pose de T (braços abertos), com esqueleto.
- **No jogo:** 10 mil triângulos, texturas de 1024 px e 1,8 m de altura (X42-A; o arquivo vem com 1,70 m).
- **Animações** (N57-B): andar, parado, golpear e morrer. Os tipos novos de zumbi (rápido, explosivo, tanque e rastejante) ficam para a PES-41 (X55-A).
- **Estagiário** (PES-41, X183-A, X184-A): o zumbi rápido, também gerado na Meshy, em `assets/zombie/intern.glb`: 3 mil triângulos, texturas de 1024 px, 0,8 MB. As animações são as do zumbi comum.
- **Segurança** (PES-41, X185-A, X192-A): o tanque, também da Meshy, em `assets/zombie/guard.glb`: 3 mil triângulos, textura de 1024 px, 1,1 MB. O andar cambaleante é do arquivo dele; as outras animações são as do zumbi comum.
- **Estufado** (PES-41, X189-A, X197-A): o zumbi que explode, também da Meshy, em `assets/zombie/bloated.glb`: 3 mil triângulos, textura de 1024 px, 0,9 MB. O andar é do arquivo dele; bater e cair são do zumbi comum. O brilho sai só da parte verde da textura.

- **Lobisomem** (RF-78, X284-Ok, X286-A): um dos dois últimos modelos gerados na Meshy, em `assets/zombie/werewolf.glb`: 3 mil triângulos, textura de 1024 px, 0,6 MB. Na cópia reduzida, o nó raiz do esqueleto mudou de nome, para ficar igual ao dos outros. A corrida e o andar são do arquivo dele; as outras animações são feitas por código.

- **Cachorro zumbi** (RF-78, D68-A, X299-A, X301-Ok): o primeiro zumbi feito todo por código, por IA, em `assets/zombie/hound.glb`: 4,5 mil triângulos, textura de 1024 px, 0,35 MB. Forma, esqueleto, textura e animações saem do mesmo gerador.

- **Olhos** (X240-Ok): um brilho amarelo pequeno em cada olho, em todos os tipos, desenhado por código.

## Ônibus (X241-Ok)

- **Um ônibus velho**, amarelo desbotado e com ferrugem, a partir de uma foto de referência do usuário, que fica fora do repositório. É montado por código (`game/world/bus_look.gd`), sem modelo da Meshy: cerca de 4,4 mil triângulos e um material só. A ferrugem é calculada por um shader, sem arquivo de textura.
- **A metralhadora do teto** é só enfeite, por enquanto.
- **A placa do destino** fica na frente, acima do vidro, com letras de LED.

## Regiões (X254-A)

A arte das regiões é montada pelo agente, com formas simples do Godot e texturas grátis. Nada delas vem da Meshy, por enquanto.

- **Posto Estrela** (v0.5.17; o nome é da v0.5.18, X257): vermelho e branco, com a cobertura acesa, 2 bombas, a loja "Estrela Conveniência" (gôndola, geladeira, balcão e cardápio) e a placa de preços na rua, com preços comuns: comum a 6,29, aditivada a 6,49 e diesel a 6,15. Desde a v0.7.3 (W115-A), a cobertura tem uma faixa larga e acesa, vermelha, amarela e branca, com o nome em três lados; o totem tem 7 m, é aceso por dentro e mostra os preços em números laranja; e no pátio há um calibrador de pneus, uma máquina de gelo, três tambores e um carro abandonado, de capô aberto e sem uma roda. Todos enferrujam com a mesma pintura do ônibus.
- **A volta do posto** (v0.7.3, W114-A), feita por código (X303-A): 11 árvores com a copa por cima da rua, meio-fio e calçada com mato e, atrás da cerca do norte, morros com 80 casinhas de telhado laranja, algumas com a janela acesa. Os morros se comportam como o céu: a névoa das paradas não os esconde, e a névoa grossa os cobre. Eles são menores do que os de verdade, para parecerem mais longe (proposto).
  - **Para usar em outro lugar:** a árvore (`street_tree.tscn`), o meio-fio (`kerb.tscn`), os morros (`hill_town.tscn`) e cada objeto do pátio são cenas separadas, em `game/world/`. O `SolidTool` (`solid_tool.gd`) monta esses modelos.
  - **Peso:** no PC de desenvolvimento, a 1920 × 1080, o FPS caiu de 142 para 124 na rua, embaixo das árvores, e de 145 para 133 de frente para o posto. Quase tudo vem das copas.
- **A estrada entre as paradas** (v0.7.4, W117-A), feita por código (X303-A). Tudo fica fora do asfalto, sempre nos mesmos lugares, e só os troncos e os postes seguram alguém (proposto):
  - **Árvores soltas** nas duas margens, a mesma do posto. Nenhuma tapa um poste de luz nem os quatro lugares de Ivaiporã.
  - **Postes de madeira** à direita do ônibus, um a cada 32 m, mais ou menos, com três fios; um em cada três tem transformador.
  - **Placas de trânsito**, um pouco tortas e enferrujadas: limite de 60, curva à esquerda ou à direita e uma verde, 110 m antes de cada parada, com o nome dela. As letras da verde brilham um pouco, para dar para ler na névoa.
  - **Mato** entre o asfalto e o milharal, e **morros com casas** também atrás das cercas do oeste e do sul, vistos da Central de Dados e do centro comercial. No leste não há: os prédios da rua do escritório os esconderiam.
- **Árvores de longe** (v0.7.4, X304-A): a mais de 26 m, cada árvore vira uma versão mais simples, numa malha só e sem sombra. Vale para todas, inclusive as do posto.
  - **Peso:** no PC de desenvolvimento, a 1920 × 1080, o FPS na rua do posto ficou em 124, como na v0.7.3, mesmo com as árvores novas à vista: a troca pagou por elas, mas não devolveu os 142 de antes. Na estrada, com névoa, foi de 162 para 152.
- **Central de Dados** (v0.5.19, X258-A): frio e azulado, com uma faixa de luz azul na fachada, piso claro, 4 fileiras de armários pretos com luzinhas azuis, verdes e laranja, cabos no teto, canos e cilindros de gás vermelhos e uma mesa de controle com 3 telas. As luzinhas mudam devagar, em 2 a 6 s, e ficam paradas com a opção "Luz piscando" desligada.
- **O pátio da Central de Dados** (v0.7.5, W118-A), com cara de lugar vigiado, feito por código (X303-A):
  - **Cerca de tela** de 2,4 m com arame farpado em volta de tudo. O portão fica aberto, com 7 m, e há mais três passagens de 3 m: dois buracos, com a tela caída no chão, e uma saída perto da porta lateral. Como na cerca da torre, ela segura os jogadores, os zumbis dão a volta e os tiros passam (proposto).
  - **Guarita** acesa e vazia ao lado do portão, com a cancela levantada, e postes com câmeras de luzinha vermelha.
  - **Quatro aparelhos de ar-condicionado grandes**, três deles com canos que passam por cima da cabeça até o prédio, e um **gerador** amarelo com painel. O gerador e o aparelho da frente trocam as caixas simples que estavam ali.
  - **Antena** de 25 m com pratos e uma luz vermelha que pisca a cada 2 s e fica acesa com a opção "Luz piscando" desligada.
  - **Meio-fio e mato** na rua e junto da cerca, as mesmas peças do posto.
  - **Peso:** no PC de desenvolvimento, a 1920 × 1080, o FPS caiu de 144 para 126 de frente para o portão, de 136 para 123 na rua e de 127 para 124 no pátio.
- **A rua do escritório** (v0.7.6, W119-A, W120-A), feita por código (X303-A), mostra que a cidade tentou resistir:
  - **Na calçada:** árvores, meio-fio com mato, lixeiras cheias, um orelhão fora do gancho e uma banca de jornal fechada, com as manchetes "Toque de recolher", "Hospitais lotados" e "Eles não param" (proposto).
  - **Barricada da polícia:** dois cavaletes e cones, só na metade da rua por onde o ônibus não passa. Os cavaletes seguram pessoas, zumbis e tiros; nos cones ninguém bate.
  - **Terreno baldio** no lugar do milharal, que recuou 9 m: um gol de galhos, um sofá velho, entulho e uma árvore, atrás de um muro de 1,35 m. O muro tem três passagens de 3,5 m, segura tiros e ninguém o pula (proposto). As frases pichadas são "Eles ouvem", "Não fique na rua" e "Abrigo", com uma seta para o escritório (proposto).
  - **Carros** (X305-A) em três tipos, pequeno, perua e picape, com a ferrugem do ônibus. Trocam os blocos cinza da rua, do túnel e do centro comercial, nos mesmos lugares. Não copiam nenhum modelo de verdade.
  - **Sombra da lua mais leve** (X306-A): o desenho dela passou de 4096 para 2048 pontos de lado. No PC de desenvolvimento, a 1920 × 1080, isso rendeu 7 a 8 FPS na rua do escritório e no centro comercial. Na rua, as peças novas gastam de 3 a 8, e o FPS no mesmo ponto foi de 121 para 124.
- **Centro comercial** (W98-A, X273-A), no lugar do shopping da v0.5.20: um calçadão a céu aberto, com 22 lojas de tipos variados, cada uma com cor, letreiro (o tipo da loja e, embaixo, um nome inventado, W108-A) e toldo próprios, e os objetos do que ela vende: pães e bolos, remédios, roupas em cabides, vasos de flores, lanches, cadeiras de barbeiro, livros, sapatos, colares, óculos, casinhas de cachorro, sofá, televisões, cadernos, ursos, perfumes, balões, ferramentas, violões, caixas térmicas, bolas e máquinas de lavar. As 6 abertas têm balcão e caixa registradora. A praça copia as de Ivaiporã (rodada 145): a Torre Eiffel com fios de luz dourada, o chafariz, os canteiros redondos com banco de madeira, os postes verdes de dois globos e os bancos de ferro com vasos verde-água. O portal da estrada é azul acinzentado, com o arco e os pilares inclinados do real. Debaixo da torre fica o palco com uma torre de caixas de som. Com o som ligado, uma luz passa devagar do rosa ao laranja e anéis saem do palco pelo chão, um a cada 1,4 s, sem piscar.
  - **As paredes lisas** (W121-A, v0.7.12): nas duas que dão para a rua do ônibus, uma vitrine fechada com porta de enrolar enferrujada ("Chaveiro · volto já" e "Aluga-se este ponto"), cartazes e as pichações "Socorro" e "Não durma"; na da praça, cartazes e "Eles voltam". (textos propostos)
  - **O calçadão** (W121-A, v0.7.12): mesas com guarda-sol listrado e uma cadeira caída, um carrinho de pipoca ainda com pipoca, lixeiras cheias, bandeirinhas que balançam com o vento e mato nas frestas do piso. Tudo por código.
- **A beira da estrada** (W107-A) copia quatro lugares de Ivaiporã, com formas simples: o torii da Praça do Japão, o lago do Jardim Botânico com os pedalinhos de cisne brancos e verdes, a araucária do trevo e a igreja de tijolo com o telhado que sobe em curva até a frente. Cada um tem luz própria, para aparecer na névoa. A igreja não leva nome.
- **O ponto de ônibus** (v0.7.2, W116-A) é a mesma peça nas quatro paradas, feita por código (X303-A) a partir de uma foto do usuário, que fica fora do repositório: 3 pilares largos de metal preto, nervuras curvas que sobem para o lado da rua, cobertura de vidro azul, painéis de vidro fosco com moldura preta e dois bancos compridos. As duas lâmpadas só brilham, sem iluminar em volta, para poupar os PCs fracos (proposto). Os vidros seguram pessoas e zumbis, mas os tiros passam (proposto). A chuva não cai embaixo dele.
- **Sem piadas de programação** (X256-B): os textos do cenário servem para qualquer pessoa.
- **O armário de primeiros socorros** e a maleta (v0.5.18, RF-74) são verdes, com a cruz branca, e feitos com formas simples. A cruz vermelha não é usada: é um emblema protegido por lei.

**Texturas**, do [ambientCG](https://ambientcg.com), em CC0, reduzidas para 512 × 512 pontos em WebP:

| Uso | Arquivo | Original |
|---|---|---|
| Paredes e piso de concreto | `assets/textures/plaster.webp` | [Concrete034](https://ambientcg.com/a/Concrete034) |
| Piso da loja | `assets/textures/tiles.webp` | [Tiles107](https://ambientcg.com/a/Tiles107) |
| Tábuas das barricadas e cerca do mapa | `assets/textures/wood_rough.webp` | [Wood049](https://ambientcg.com/a/Wood049) |
| Porta padrão (hoje, só no mapa de teste) | `assets/textures/planks.webp` | [Planks037A](https://ambientcg.com/a/Planks037A) |
| Portas do escritório, móveis e outras madeiras lisas | `assets/textures/wood_smooth.webp` | [Wood094](https://ambientcg.com/a/Wood094) |
| Máquinas, caixa misteriosa, prateleiras e bombas | `assets/textures/metal.webp` | [Metal046B](https://ambientcg.com/a/Metal046B) |
| Fundo de tecido do estúdio | `assets/textures/fabric.webp` | [Fabric030](https://ambientcg.com/a/Fabric030) |
| Paredes pintadas e teto do escritório | `assets/textures/paint.webp` | [PaintedPlaster017](https://ambientcg.com/a/PaintedPlaster017) |

- **Tons neutros** (proposto): as seis últimas foram clareadas e quase perderam a cor, em 2026-12-29. A cor vem do material de cada peça, então a mesma imagem serve para peças de cores diferentes.
- **Relevo:** só a madeira das tábuas e a da porta padrão têm a segunda imagem, a de relevo (`_normal`), porque é a que o jogador vê mais de perto.
- **As tábuas** das barricadas têm três tons, para não ficarem iguais (proposto).
- **Peso:** no PC de desenvolvimento, o FPS não mudou, e a memória de vídeo subiu de 300 para 302 MB.

**A segunda parte** (v0.7.12, D68-A) usa as mesmas imagens no que ainda era liso: todas as lojas do centro comercial, a igreja e o telhado dela, o portal, o torii, a Torre Eiffel, os prédios da rua do escritório, os painéis das armadilhas, a maleta do kit médico e o quadro das armas na parede. Continuam lisos, de propósito, o vidro, as telas, a louça, o plástico e as peças quase pretas, em que a textura não apareceria.

**O chão a céu aberto** (v0.7.2, X302-A) usa outras seis, do mesmo site e também em CC0, com 1024 × 1024 pontos e compactadas (D65-A):

| Uso | Arquivo | Original |
|---|---|---|
| Ruas, estrada e pátio do posto | `assets/textures/asphalt.webp` | [Asphalt027C](https://ambientcg.com/a/Asphalt027C) |
| Área aberta das regiões, piso das bombas e paredes do túnel | `assets/textures/concrete.webp` | [Concrete042A](https://ambientcg.com/a/Concrete042A) |
| Calçadas | `assets/textures/sidewalk.webp` | [Concrete047A](https://ambientcg.com/a/Concrete047A) |
| Descampado e o morro do túnel | `assets/textures/earth.webp` | [Ground103](https://ambientcg.com/a/Ground103) |
| Estrada de terra, marcas de roda e trilhas | `assets/textures/dirt.webp` | [Ground067](https://ambientcg.com/a/Ground067) |
| Gramados da beira da estrada | `assets/textures/grass.webp` | [Ground037](https://ambientcg.com/a/Ground037) |

- **Sem emenda:** o desenho segue o lugar no mapa, e não cada pedaço de chão, então a estrada inteira parece uma peça só. Manchas grandes, claras e escuras, escondem a repetição. Isso está em `game/world/ground.gdshader`, e cada tipo de chão é um arquivo `ground_*.tres` em `game/world/materials/`. Um mapa novo só precisa usar esses arquivos.
- **As cores** (proposto): perto das de antes, com a terra das estradas mais avermelhada, como a do norte do Paraná.
- **Peso:** com o chão e o abrigo novos, o FPS ficou igual no PC de desenvolvimento, a 1920 × 1080: 137 no posto e 104 na rua do escritório.

## Gato guia (X268-A, X275)

- **Azulado e transparente**, com as bordas mais claras e um brilho fraco próprio, sem luz na cena. A névoa não o esconde, mas ele se apaga entre 20 e 32 m.
- **O modelo** é do usuário, gerado na Meshy, em `assets/cat/cat.glb`: 2,9 mil triângulos, textura de 1024 px, 1,4 MB. O original fica em `assets/cat/meshy/`, fora do git. No jogo, tem uns 65 cm com a cauda.
- **As animações** são do arquivo dele: corre para guiar, fica parado em pé para esperar e, na pista, senta e lambe a pata de vez em quando.

## Fantasma do Fabiano (X277-A)

- **Pálido e transparente**, com as pernas sumindo antes do chão e um brilho fraco próprio, sem luz na cena. Fica um pouco mais claro de longe, e a névoa não o esconde. Não pisca, por causa de quem tem sensibilidade à luz. (proposto)
- **Parado**, com os braços para baixo, a cabeça baixa e a respiração lenta, virado para o jogador mais perto. A pose é feita por código. (proposto)
- **O modelo** é do usuário, gerado na Meshy só com texto (X31-A), em `assets/zombie/fabiano.glb`: 3 mil triângulos, textura de 1024 px, 0,5 MB. O original fica em `assets/zombie/meshy/`, fora do git. O fantasma tem 2 m (proposto).

## Fabiano na luta (X277-A)

- **O mesmo modelo do fantasma**, sólido, com 2,5 m e riscos azuis pequenos em volta, as faíscas da torre. Não piscam: são poucos e sorteados. (proposto)
- **As animações:** andar e correr vêm do arquivo do usuário. As outras (parado, começo da fase, preparo da corrida, tontura, levantar e arremessar, choque e tapa) são feitas por código em `game/dev/fabiano/build_clips.gd`, que grava `assets/zombie/fabiano_clips.res`. (proposto)
- **Derrotado**, o corpo cai mole, como o dos zumbis. (proposto)
- **O que ele arremessa** é um pedaço do concreto da torre, feito por código. (proposto)
- **As 3 caixas de energia** (v0.7.12, X308-A) são armários elétricos de metal enferrujado, feitos por código: base de concreto, grades, uma bobina e isoladores em cima e um triângulo de aviso na porta. Quebrada, a porta abre e mostra os fusíveis. (proposto)
- **Os sons** são do Freesound, um para cada coisa: surgir, preparar a corrida, bater na parede, arremessar, pedra caindo, choque, escudo caindo e voltando, caixa quebrando e a derrota.

## Fuga e tela de vitória (E24-A)

- **Sem cena pronta:** o jogador vai dentro do ônibus, olhando para onde quiser, e a tela escurece no túnel (D82-Ok).
- **A tela de vitória** tem as letras e cores da de fim de jogo, com o título em dourado e uma música calma. (proposto)

## Objetos do Fabiano e pistas (X308-A)

- **O crachá, a caneca e o relógio** são feitos por código (`game/world/keepsake.gd`), um pouco maiores que os de verdade, para serem achados no escuro. No chão, têm um brilho dourado fraco em volta, que a névoa não esconde.
- **As pistas** são 4 desenhos de linha azul-clara num fundo escuro, em `assets/ui/clues/`: o torii, um cisne na água, a araucária e a igreja. São SVGs feitos por código, como os ícones dos objetos, em `assets/ui/keepsakes/`.
- **A caixa de energia** é um armário de metal baixo, com a placa "ALTA TENSÃO". Os objetos guardados ficam em cima dela, e cada um acende uma luz amarela.

## Céu (RF-72)

- **A imagem** foi gerada pelo usuário com uma ferramenta de IA da OpenAI, a partir de um prompt escrito pelo Claude: noite, nuvens de tempestade e lua cheia, em volta inteira (360°). O arquivo original tem 1774 × 887 pontos.
- **No jogo** fica só a parte acima do horizonte (`assets/sky/night.png`, 0,7 MB), com a emenda das pontas suavizada.

## Personagens (X19-B, X22-A, X23-B, X24)

- **4 personagens diferentes:** a Bia e mais 3 colegas do time, que concordaram em aparecer. ~~Os 3 colegas e a descrição de cada um entram na PES-35.~~ (decidido na PES-35) **Bia, Jobis, João e Coronel** (U9-A).
- Cada jogador **escolhe o seu no menu**, antes de entrar.
- **Fichas fora do repositório** (X60-A, X61-A): cada personagem tem uma ficha em texto (nome, altura, cabelo, roupa típica e um detalhe marcante). Como o repositório é público, aqui ficam só os nomes; as fichas e os prompts ficam na issue PES-35, no Linear.
- **Semirrealistas, como o zumbi** (X62-B), gerados na Meshy (X16-Ok). Cada um no tamanho da ficha; a câmera fica a 1,6 m para todos (X60-A).
- **Clipes** (X64-A, X65-A, N59-B): cada personagem vem da Meshy com os seus, "segurando arma" se a biblioteca tiver: parado, andar, correr, agachado, caída, andar agachado, pulo e andar para os lados. A lista exata sai da biblioteca da Meshy.
- **Fotos para as fichas** (X67-A): com o OK de cada colega, o usuário pode mandar fotos ao agente, só para escrever a ficha e o prompt. As fotos ficam fora da pasta do projeto e não vão para o repositório, os docs, o Linear nem a Meshy; o modelo continua saindo do texto (X31-A).
- **Os arquivos** (X68-A): como o zumbi, a cópia reduzida (texturas de 1024 px em WebP) em `assets/characters/`, no git, e o original em `assets/characters/meshy/`, fora do git.
- **O Jobis** (N61-Ok, N62-A, X72-A), o primeiro a chegar (N64-A): 1,80 m, 10 mil triângulos e 4,6 MB. Clipes: parado, andar (também para os lados, X70-Ok e X70b-A, e para trás, tocado ao contrário), correr, pulo, caída, andar agachado e, para o agachado parado, um quadro do andar agachado, congelado.
- **A Bia** (X73-A, X74-A, X75-Ok), a segunda: 1,64 m, 10 mil triângulos e 2,6 MB, com roupa esportiva e o rabo de cavalo caindo pelas costas (o modelo não tem física de cabelo). Os mesmos clipes do Jobis, e só eles, para o arquivo ficar menor.
- **O João** (X76-A, X77-Ok), o terceiro: 1,70 m, 10 mil triângulos e 2,5 MB, de camiseta branca, calça jeans e tênis branco (a calça e os sapatos não apareciam na foto de referência). Os mesmos clipes da Bia.
- **O Coronel** (X78-A, X79-Ok), o quarto: 1,84 m, 10 mil triângulos e 2,5 MB, de cabeça raspada, camiseta vinho sem logo, calça jeans escura e tênis preto (a calça e os sapatos não apareciam na foto de referência). Os mesmos clipes da Bia. O apelido não entra no prompt, e o negative prompt evita farda.
- **A altura no código** (N67-A): a altura de cada personagem fica escrita junto do modelo. O jogo já mostra a diferença de altura, então o número não revela mais nada.
- **Os clipes aceleram** até o passo do jogo, no máximo 2,5× (N63-C): andando e correndo, os pés escorregam um pouco.
- ~~**O próprio corpo** (X63-B): o jogador vê as próprias pernas e o tronco ao olhar para baixo. Se não ficar bom, volta a ver só a arma.~~ (revisto no teste da PES-35) **O próprio corpo** (X63-A): o jogador não vê o próprio corpo, só a arma.

## Armas (PES-36, X82)

- **Criativas, com cara de escritório** (X82): nada de arma genérica. Só o visual muda; dano, ritmo e munição continuam os mesmos.

| Arma | Visual | Decisão |
|---|---|---|
| Pistola ("Grampeador" na tela, H24-A) | Um grampeador pesado de metal, vermelho com a base de aço, com cabo e gatilho | X85-B, X93-A |
| Daily | Uma lixeira de escritório que atira 8 bolinhas de papel amassado | X86, X94-A |
| Sprint | Um bloco de post-its coloridos, atirados um por um (feito no próprio jogo, sem a Meshy) | N79-A, X95-A |
| Faca ("Régua" na tela, H24-A) | ~~Uma régua de metal com a ponta afiada~~ (revisto em 2026-12-15) Uma régua de madeira de 30 cm | X88-C, X99-A |
| Deploy (PES-30) | Um megafone, com ondas laranja saindo da boca durante o grito (as ondas são feitas no próprio jogo) | X200-A, X207-A |
| Deadline (PES-30) | Um leitor de código de barras cinza-escuro com bordas vermelhas. O vidro da frente acende com o laser, que é vermelho, fino e brilhante. Na explosão, voam folhas de papel (o laser, a barra e as folhas são feitos no próprio jogo) | X215-A, X216-A, X217-A, X221-A |
| Trovão (RF-77) | Um revólver niquelado, com cabo de madeira e mira vermelha | G46-A (aparência proposta) |
| Marimbondo (RF-77) | Uma submetralhadora preta, com listras amarelas | G46-A (aparência proposta) |
| Sertão (RF-77) | Um fuzil de aço escuro, com coronha e guarda-mão de madeira | G46-A (aparência proposta) |
| Coice (RF-77) | Uma escopeta curta, com dois canos lado a lado, dois cães e madeira | G46-A (aparência proposta) |
| Gavião (RF-77) | Um rifle comprido de aço escuro, com coronha de madeira, ferrolho e luneta | G50-A (aparência proposta) |
| Britadeira (RF-77) | Uma metralhadora grande e preta, com a caixa de munição verde-oliva | G50-A (aparência proposta) |
| Ferrão (RF-77) | Uma besta de madeira e aço, com a flecha à mostra quando está carregada | G50-A (aparência proposta) |
| Rojão (RF-77) | Um lança-granadas verde-oliva, com um tambor grande e o cano curto e largo | G50-A (aparência proposta) |

- **Os arquivos** (X83-A, X84-A, X91-B): até 3 mil triângulos (com o Remesh da Meshy) e texturas de 512 px, sem esqueleto. A cópia reduzida fica em `assets/weapons/`, no git, e o original em `assets/weapons/meshy/`, fora do git. Os prompts ficam na issue PES-36, no Linear (os do megafone e do leitor, na PES-30).
- ~~**Até os modelos chegarem**, as armas continuam de caixas (X90-B).~~ (os modelos chegaram em 2026-12-15) **Tamanhos no jogo:** o grampeador tem 23 cm, a lixeira 80 cm e a régua 30 cm. Cada arquivo tem no máximo 0,4 MB.
- **A textura de cor da régua não usa mipmaps** (as versões menores da imagem, para ver de longe): com elas, o fundo preto da imagem vazava para a emenda da régua e aparecia um risco. Os números da régua saíram errados da Meshy, mas no tamanho do jogo não dá para ler.
- **Os post-its da Sprint** (N79-A, N76-B): papéis lisos de 12 cm, em amarelo, rosa, verde e azul, feitos no próprio jogo. O bloco tem 12 cm na mão e é 2,5 vezes maior na parede, na caixa misteriosa e no chão, para aparecer de longe (X97-A). A Sprint não mostra o clarão amarelo. O comportamento está em `03-mecanicas.md`.
- **As bolinhas de papel da Daily** (X94-A, N82-Ok): brancas, de 7 cm, com faces dobradas, também feitas no próprio jogo e sem clarão.
- **As armas de bala** (RF-77, X284-Ok) são feitas por código pelo agente (veja o `04-arquitetura.md`), com 2,9 a 3,8 mil triângulos e 8 materiais divididos entre elas, em `assets/weapons/materials/`. Fotos de armas de verdade serviram só para olhar as proporções. O tiro tem um clarão em estrela, um risco brilhante e uma faísca onde a bala bate.
- **O aparelho de cura** (RF-80, X291-A), também feito por código: uma pistola branca, com uma cruz verde em cada lado e atrás, um tanque verde em cima e três pontas em volta da boca. O feixe é verde-claro, para não se confundir com o azul das armas Turbo.
- **A barreira da Infra** (RF-80, X292-A), feita por código: duas tábuas com faixas laranja e brancas gastas, em dois cavaletes de metal. As rachaduras são desenhadas por um shader e crescem com o dano, enquanto as tábuas entortam e um cavalete tomba. Ela usa os sons das tábuas das barricadas.
- **A torreta do Dev** (RF-80, X293-A, X294-A), feita por código: um tripé de metal que se estica, uma arma pequena com escudo e caixa de munição, e uma luz verde em cima, vermelha nos últimos 3 s. O tiro é o do Marimbondo, mais baixo e mais agudo.
- **O grito de guerra** (RF-80, X295-A, H72-A), feito por código: um anel e uma cortina baixa de luz dourada que crescem no chão, o brilho dourado das armas e o símbolo de duas setas para cima.
- **As armas melhoradas** (PES-62, X230-A) usam o mesmo modelo, com um brilho azul mais forte nas bordas, que não pisca.
- **A impressora "Oficina"** (PES-62, X229-A, X257, X281-A): uma impressora 3D industrial de 1,2 × 0,6 × 1,5 m, com a câmara aberta, a cabeça que vai e volta e luzes azuis. O modelo é da Meshy; a cabeça e as luzes são do jogo.
- **A máquina de café** (RF-70): de 1 × 0,55 × 2 m, vermelha e preta, com o letreiro "CAFÉ", três botões coloridos (vermelho para a vida, amarelo para a velocidade e azul para a recarga) e uma xícara branca com faixa vermelha, a mesma que aparece na mão de quem bebe. O modelo é da Meshy (X281-A); o letreiro, os botões, a xícara e os desenhos (`assets/ui/coffee/`) são do jogo.
- **Os objetos vistos de perto** (X281-A): caixa misteriosa, Oficina, máquina de café, gerador, cofre e armário de rede. Cada arquivo tem uns 3 mil triângulos e até 0,7 MB. Ficam em `assets/furniture/`, e os originais, em `assets/furniture/meshy/`, fora do git. A escala de cada um é ajustada na cena, para caber no tamanho da tabela abaixo.
- **Texturas compactadas** (proposto): as desses modelos usam a compactação da placa de vídeo (`compress/mode=2`), que ocupa bem menos memória. O Godot faz isso sozinho quando a cena é aberta no editor.

## Prompts da Meshy (X281-A, X277-A)

Os objetos ficaram prontos em 2026-12-29, e o Fabiano, em 2026-12-30. Para a Meshy, só com texto (X31-A). Peso (proposto): até 5 mil triângulos e textura de 1024 px por objeto; até 10 mil no Fabiano. Letreiros, telas, luzes e tudo o que muda durante o jogo ficam de fora do modelo: o jogo põe por cima. O que abre vem em dois arquivos.

| Modelo | Tamanho (largura × fundo × altura) | Arquivo |
|---|---|---|
| Caixa misteriosa, sem a tampa | 1,2 × 0,6 × 0,65 m | `box_body.glb` |
| Tampa da caixa | 1,2 × 0,6 × 0,15 m | `box_lid.glb` |
| Oficina, sem a cabeça que se mexe | 1,2 × 0,6 × 1,5 m | `workshop.glb` |
| Máquina de café | 1 × 0,55 × 2 m | `coffee_machine.glb` |
| Gerador | 1,6 × 0,9 × 1,2 m | `generator.glb` |
| Cofre, sem a porta | 1,1 × 0,65 × 1,5 m | `safe_body.glb` |
| Porta do cofre | 1,04 × 0,07 × 1,44 m | `safe_door.glb` |
| Armário de rede | 0,84 × 0,46 × 2 m | `network_rack.glb` |
| Fabiano | 1,8 m, aumentado no jogo para 2,5 m | `fabiano.glb` |

**Caixa misteriosa**

> A heavy antique travel trunk without its lid, wide and low, open top, empty dark interior. Dark walnut planks, worn blackened steel bands and corner guards, brass rivets, leather side handles, scratches and dust. Semi-realistic video game prop, clean shapes, detailed hand-crafted wear, front view facing forward. No text, no symbols, no question marks, no lights, no base.

**Tampa da caixa**

> A slightly curved lid of a heavy antique travel trunk, only the lid, wide and thin, lying flat. Dark walnut planks, worn blackened steel bands and corner guards, brass rivets, a brass latch at the front. Semi-realistic video game prop, matching wear and scratches. No text, no symbols, no question marks, no trunk body, no base.

**Oficina**

> An industrial 3D printer cabinet, taller than wide, closed steel base with drawers and vents, open work chamber above with a flat metal build plate, solid back and side walls, two empty horizontal rails near the top. Graphite metal with worn edges, orange safety details, cables and bolts. Semi-realistic video game prop, clean shapes. No text, no logo, no screen content, no printing head, no base.

**Máquina de café**

> A tall retro coffee vending machine, glossy red and black metal, chrome trims, recessed niche in the middle with a drip tray and two nozzles, flat blank panel above the niche for buttons, blank rounded header at the top. Slightly worn paint, small dents. Semi-realistic video game prop, clean shapes, front facing forward. No text, no logo, no cup, no icons, no base.

**Gerador**

> A portable industrial diesel generator, wide and low, black tubular steel frame, metal engine block with cooling fins, yellow fuel tank on top with a round cap, short exhaust pipe, small blank control panel at the front. Oil stains, chipped paint, dust. Semi-realistic video game prop, clean shapes. No text, no logo, no wheels, no base.

**Cofre, sem a porta**

> An old heavy steel safe without its door, tall box, open front, thick walls, empty interior with one metal shelf in the middle, visible hinges on the left side. Dark green-gray painted steel, worn edges showing bare metal, scratches. Semi-realistic video game prop, clean shapes, front facing forward. No text, no logo, no door, no objects inside, no base.

**Porta do cofre**

> A thick flat steel door of an old heavy safe, only the door, tall rectangle, standing upright. Dark green-gray painted steel, worn edges, a round three-spoke steel handle at the lower right, large empty flat area at the upper half for a keypad. Semi-realistic video game prop. No text, no logo, no keypad, no numbers, no safe body, no base.

**Armário de rede**

> A tall narrow network equipment cabinet, open front, black metal frame with perforated sides, blank flat panels in the upper half, stacked equipment with many small ports in the middle, tidy bundles of blue, yellow and red cables hanging in the lower half. Slight dust and scratches. Semi-realistic video game prop, clean shapes, front facing forward. No text, no logo, no lights, no base.

**Fabiano** (o usuário completa os colchetes, com o OK dele; nenhuma foto)

> An imposing adult man, final boss of a video game, full body, T-pose, serious expression. [hair], [beard or no beard], [glasses or no glasses], [body type]. Wearing [usual clothes], torn and scorched by electricity, thin burn lines like lightning on the arms. Pale skin, strong posture. Semi-realistic game character, clean silhouette, no blood, no weapon, no text, no logo, no base.

- **Animações dele:** parado, andar, correr, arremessar, bater com os dois punhos no chão, levar um golpe forte, cair e rugir.

## Fotos e pessoas reais (X20-A)

O repositório é público, então:

- **fotos nunca entram no repositório** nem nos docs;
- os personagens são gerados a partir de **descrições em texto**, ~~num estilo de desenho~~ (revisto na PES-35: semirrealistas, X62-B), sem enviar fotos à ferramenta. Foto, só com o OK da pessoa;
- as fotos do escritório servem só para descrever o espaço.

## Mapa da Referência Digital (W11-A)

- **Paredes e chão em blocos** (CSG), como no mapa cinza, a partir de um croqui do escritório feito pelo usuário, com as cores do escritório. Assim, a colisão, as portas, as barricadas e o mapa de caminhos dos zumbis continuam funcionando.
- ~~**Móveis** (mesas, cadeiras, computadores) como modelos gerados por IA, repetidos pelo mapa.~~ (mudou na rodada 62) **Móveis mistos** (X101-B): os retos (mesas, balcões, computadores, luzes) são montados em blocos; a cadeira de tela, a samambaia, o extintor e o mapa-múndi são gerados na Meshy, só com texto. A Meshy fica só para os modelos complexos, e a cadeirinha da copa é montada em blocos (X104-Ok).
- ~~Textura nas paredes fica para depois.~~ (chegou na PES-55) As texturas estão acima, em "Texturas". ~~A planta fica para a PES-37.~~ (decidida nas rodadas 57 a 60) A planta fica no 03, em "Mapa da Referência Digital".
- **Dois passos** (D11-A): primeiro as paredes, as portas, o vidro e as cores, sem móveis; depois os móveis, o letreiro e o logo (X100-A). O uso do letreiro e do logo está autorizado (X102-A). O segundo passo também sai em dois PRs (D12-A): primeiro os móveis em blocos e o letreiro; depois os objetos com física, os modelos da Meshy e o logo.
- **Móveis de cada sala** (W28-A): no salão, a mesa comprida com 12 lugares de duas telas, a grade de luz com 16 spots e as luminárias do teto; nos escritórios, as mesas de vidro, os balcões curvos e os frigobares; na passagem, o mapa-múndi preto com a luz verde por trás, no tijolinho; na copa, a bancada curva, a mesinha redonda, o extintor e o canto de estúdio, com o pano branco e os rolos preto e verde.
- **O logo** aparece em quatro lugares, como no escritório (W33-A, X106-A): grande no meio da parede de tijolinho do salão (4 m), na parede cinza acima da bancada da copa (~~2,3 m~~ 3 m, X129-Ok), e pequeno e verde (0,9 m) nas costas dos dois balcões dos escritórios. O do escritório 1 é visto do escritório 2, pela divisória de vidro (W37-A), e o do escritório 2, da copa. É um redesenho em vetor, em duas versões: `assets/logo/logo_white.svg` e `assets/logo/logo_green.svg`. Se o arquivo oficial chegar, é só trocar. Os logos têm um leve relevo, como os de verdade (X127-Ok): 3 cm de espessura nas paredes e 1,5 cm nos balcões, com as laterais brancas.
- **Cores do escritório:** tijolinho cinza na parede leste, inclusive em volta e em cima do nicho da copa (X128-A, X130-A), parede verde no fundo do salão, nicho verde na copa, molduras pretas em volta do vidro, parede preta para o letreiro, piso cinza-claro, inclusive na copa, que tem duas paredes cinza (W30-A), ~~cimento queimado cinza-escuro na varanda~~ (mudou na PES-55) o mesmo piso cinza-claro na varanda (X126-A), degraus pretos. A varanda é fechada por uma chapa cinza-escura com furos redondos, em postes pretos (W27-Ok), e a escada para a rua tem paredes brancas e corrimão preto (W26-Ok).
- ~~**Luz:** um "sol" sem sombras, que entra pelo lado da varanda, e uma luz ambiente clara. O teto tem um brilho próprio, para não ficar cinza. Nada disso pesa nos PCs fracos (RNF-01).~~ (mudou na PES-53, com a noite) **Luz:**
  - a **lua** entra pela varanda e desenha as janelas no chão;
  - as **duas lâmpadas** fracas do salão (X116-A): a fixa fica perto da porta do corredor, e a que falha, do lado da varanda, perto do meio. A falha vem a cada 6 a 14 s e dura cerca de 2 s;
  - os **monitores** brilham em azul-esverdeado e iluminam um pouco a mesa do salão;
  - a **luz vermelha de emergência** fica em cima da porta do banheiro, no salão;
  - o **verde do mapa-múndi** ilumina a passagem, bem fraco (X120-A);
  - a **caixa misteriosa** tem uma fresta dourada acesa na tampa, com um brilho fraco em volta, para aparecer na copa escura (X120-A). Em cima dela há um facho dourado no céu (W112-A), de 12 a 160 m de altura e 10 m de largura contando o halo (proposto);
  - os spots da grade, as outras luminárias e o letreiro ficam apagados. Nos escritórios, na passagem e na copa não há lâmpada acesa, e ali a arma na mão quase some no escuro (X119-B).
- **Com a internet de volta** (N284-A), as luminárias do salão e o letreiro acendem, e o salão, as salas e a copa ganham uma luz clara e quente, que cresce em 1,5 s, sem piscar. A luz vermelha de emergência se apaga. O armário de rede é preto, com equipamentos, cabos coloridos e a placa "INTERNET", feito de blocos no próprio Godot. Os sons são os que já existiam: o da arma pronta, mais agudo a cada tecla certa, e o do erro dos puzzles (tudo (proposto)).

## Sons e música (PES-60)

- **Origem** (X146-B): o [Freesound](https://freesound.org), um site de sons gravados por pessoas e compartilhados com licença livre. Revê o RNF-05 só para os sons; a ideia anterior, de comparar duas ferramentas de IA (ElevenLabs e Stable Audio, X138-A), ficou de lado.
- **Licenças aceitas** (X147-C): CC0 (domínio público), CC BY (pede crédito) e CC BY-NC (pede crédito e proíbe uso comercial). O jogo não é vendido nem divulgado para uso comercial. **Se um dia for, os sons CC BY-NC precisam ser trocados.**
- **Créditos:** cada som entra na seção "Créditos" do README e nas notas da release, com o nome, o autor, a licença e o link.
- **Como um som entra no jogo** (X148-A, X151-A):
  1. o agente busca no Freesound e traz até 3 candidatos por som (ou o usuário manda os links);
  2. o agente baixa a prévia pública de cada um (o MP3 "hq" da página, sem precisar de conta) para `assets/sounds/test/`, com o nome do som e o número do Freesound;
  3. o usuário escolhe ouvindo no jogo, com um script temporário que toca cada candidato por uma tecla (X143-B);
  4. o agente converte o escolhido para `.ogg` com o `ffmpeg`, em mono e com o mesmo pico (−1 dB), em `assets/sounds/` (as músicas em `assets/music/`).
- **Peso** (X141-A): efeitos até 300 KB cada e músicas até 3 MB, em `.ogg`.

### A voz do Deploy (PES-30)

- **A equipe grava a própria imitação do grito** (X204-A). O áudio original do meme não entra no jogo, porque não tem uma licença aberta.
- **Dois arquivos**, com efeito de megafone (X208-A), cortados de uma gravação só (X285-A, X290-2): `deploy_word.ogg` ("Caraca...", 1 s), que toca sempre na carga (X289-Ok), e `deploy_scream.ogg` ("...Craudeeeee", 2 s). Não há versão com palavrão.
- **Quem grava precisa saber** que o repositório e o jogo são públicos: a voz fica disponível para qualquer pessoa.
- **Crédito** (X213-A): "Voz do Megafone: equipe da Referência Digital", no README e nas notas da release, sem o nome de quem gravou.

### Sons em uso

| Som | Arquivo | Freesound | Autor | Licença |
|---|---|---|---|---|
| Tiro do Grampeador | `stapler_shot.ogg` | [759397 · Stapler 12](https://freesound.org/s/759397/) (só a batida principal, de 0,65 a 0,86 s do original: o arquivo inteiro deixava o tiro ~0,6 s atrasado, X160-B) | Geoff-Bremner-Audio | CC BY-NC 4.0 |
| Tiro da Daily | `daily_shot.ogg` | [585257 · swoosh-1.mp3](https://freesound.org/s/585257/) | lesaucisson | CC0 |
| Tiro da Sprint | `sprint_shot.ogg` | [536764 · Toss.ogg](https://freesound.org/s/536764/) | egomassive | CC BY 4.0 |
| Tiros do Trovão, do Marimbondo, do Sertão e do Coice | `revolver_shot.ogg`, `smg_shot.ogg`, `rifle_shot.ogg`, `double_shot.ogg` | Do OpenGameArt: [The Free Firearm Sound Library](https://opengameart.org/content/the-free-firearm-sound-library) (os do Trovão e do Coice, mais graves) | Ben Jaszczak e equipe (Still North Media) | CC0 |
| Recarga do Trovão | `revolver_reload.ogg` | [177863 · Clean Revolver Reload](https://freesound.org/s/177863/) | Dredile | CC0 |
| Recarga do Marimbondo | `smg_reload.ogg` | [677160 · Uzi submachine gun being reloaded while empty. Full sequence](https://freesound.org/s/677160/) | serøutōnin--deprivəd | CC0 |
| Recarga do Sertão | `rifle_reload.ogg` | [674742 · AK-47 Assault Rifle being unloaded and reloaded](https://freesound.org/s/674742/) | serøutōnin--deprivəd | CC0 |
| Recarga do Coice | `double_reload.ogg` | [722902 · Revolver Reload Break 2](https://freesound.org/s/722902/) | tkane0512 | CC0 |
| Tiro do Gavião | `sniper_shot.ogg` | [The Free Firearm Sound Library](https://opengameart.org/content/the-free-firearm-sound-library), do OpenGameArt, com o ferrolho de [267895 · Mosin Nagant Bolt (fast).wav](https://freesound.org/s/267895/) | Ben Jaszczak e equipe; rammbostein | CC0 |
| Tiro da Britadeira | `heavy_shot.ogg` | Do OpenGameArt: [The Free Firearm Sound Library](https://opengameart.org/content/the-free-firearm-sound-library) (mais grave) | Ben Jaszczak e equipe (Still North Media) | CC0 |
| Tiro do Ferrão | `crossbow_shot.ogg` | [384919 · Crossbow Firing and Hitting Target](https://freesound.org/s/384919/) (só o disparo) | Ali_6868 | CC0 |
| Tiro do Rojão | `launcher_shot.ogg` | [163458 · Grenade Launcher](https://freesound.org/s/163458/) | LeMudCrab | CC0 |
| Explosão do Rojão | `grenade_blast.ogg` | [516914 · Explosion, Medium Blast](https://freesound.org/s/516914/) | Kinoton | CC0 |
| Recarga do Gavião | `sniper_reload.ogg` | [263459 · Mosin Nagant Bolt.wav](https://freesound.org/s/263459/) | rammbostein | CC0 |
| Recarga da Britadeira | `heavy_reload.ogg` | [881369 · An M60 machine gun being fully reloaded with the chain being replaced and top clamped shut // one take](https://freesound.org/s/881369/) (acelerado) | serøutōnin--deprivəd | CC0 |
| Recarga do Ferrão | `crossbow_reload.ogg` | [660765 · Loading a Ballista](https://freesound.org/s/660765/) | MadPanCake | CC0 |
| Recarga do Rojão | `launcher_reload.ogg` | [882671 · A SPAS 12 shotgun being loaded with 3 shells and cocked](https://freesound.org/s/882671/) | serøutōnin--deprivəd | CC0 |
| Régua no ar | `ruler_swing.ogg` | [422513 · Swinging staff whoosh (strong) 04](https://freesound.org/s/422513/) | Nightflame | CC0 |
| Régua no zumbi | `ruler_hit.ogg` | [131359 · Rolled paper,slapping 8](https://freesound.org/s/131359/) | nahmandub | CC0 |
| Recarga | `reload.ogg` | [699821 · Stapler.wav](https://freesound.org/s/699821/) | 8bitmyketison | CC0 |
| Clique sem munição | `dry_fire.ogg` | [448989 · Weapon, Dryfire](https://freesound.org/s/448989/) | LilMati | CC0 |
| Gemido do zumbi 1 | `zombie_moan_1.ogg` | [541633 · Zombie_014.wav](https://freesound.org/s/541633/) | Dreadwolf910 | CC BY-NC 4.0 |
| Gemido do zumbi 2 | `zombie_moan_2.ogg` | [557611 · zombie groans.mp3](https://freesound.org/s/557611/) | damnsatinist | CC BY 4.0 |
| Rosnado do zumbi 1 | `zombie_growl_1.ogg` | [204821 · Zombie Growl 01](https://freesound.org/s/204821/) | Ezcah | CC0 |
| Rosnado do zumbi 2 | `zombie_growl_2.ogg` | [315846 · Zombie Roar](https://freesound.org/s/315846/) | gneube | CC BY 4.0 |
| Rosnado do zumbi 3 | `zombie_growl_3.ogg` | [555417 · Zombie Growl 5.wav](https://freesound.org/s/555417/) | tonsil5 | CC0 |
| Morte do zumbi | `zombie_death.ogg` | [555412 · Zombie Death 1.wav](https://freesound.org/s/555412/) | tonsil5 | CC0 |
| Explosão do Estufado | `burst.ogg` | [237928 · Messy Splat 3a](https://freesound.org/s/237928/) e [191697 · Muffled Boom](https://freesound.org/s/191697/) (os dois misturados, X195) | FoolBoyMedia; UnderlinedDesigns | CC BY 4.0; CC0 |
| Bipe da Deadline | `deadline_beep.ogg` | [883510 · Barcode Scanner Beep](https://freesound.org/s/883510/) (X222) | Qvantor | CC0 |
| Estouro da Deadline | `deadline_blast.ogg` | [264167 · paper explosion.wav](https://freesound.org/s/264167/) e [45825 · paper_debris.wav](https://freesound.org/s/45825/) (os dois misturados, X223) | Reitanna; themfish | CC0; CC BY 4.0 |
| Pancada no jogador | `player_hit.ogg` | [276600 · body_hit.wav](https://freesound.org/s/276600/) | insanity54 | CC0 |
| Jogador caindo | `player_fall.ogg` | [683472 · Light Limp Body Fall SFX.wav](https://freesound.org/s/683472/) | Twigy233 | CC BY 4.0 |
| Jogador reanimado | `player_revive.ogg` | [682871 · Clothes_1.wav](https://freesound.org/s/682871/) | drewsimko | CC0 |
| Raio de cura | `heal_beam.ogg` | [560254 · Priest Healing Aura Loop](https://freesound.org/s/560254/) (os 7 primeiros segundos, mais alto) | EminYILDIRIM | CC BY 4.0 |
| Coração | `heartbeat.ogg` | [506909 · Heartbeat loop](https://freesound.org/s/506909/) | StarNinjas37 | CC0 |
| Passo | `footstep.ogg` | [874028 · Sneakers wood](https://freesound.org/s/874028/) | heyheytheree | CC BY 4.0 |
| Suspense antes da onda | `wave_suspense.ogg` | [506843 · Creepy Tension Rise Build Up 1](https://freesound.org/s/506843/) (cortado para o ápice cair nos 8 s, X242-Ok, X243) | miksmusic | CC BY-NC 3.0 |
| Fim da onda | `assets/music/wave_end.ogg` | [638397 · Horror Stinger 14_Cruel Fate.wav](https://freesound.org/s/638397/) | Ulrich_Wehner | CC BY 4.0 |
| Abate | `kill.ogg` | [822568 · User Interface Elegant Wooden Confirmation Sound](https://freesound.org/s/822568/) (no lugar do carimbo, X171) | qubodup | CC0 |
| Compra | `purchase.ogg` | [184438 · Cash Register Fake.wav](https://freesound.org/s/184438/) | CapsLok | CC0 |
| Porta | `door_open.ogg` | [346882 · Open/Close Sliding Door1](https://freesound.org/s/346882/) | TheBuilder15 | CC0 |
| Roleta da caixa | `box_roll.ogg` | [482663 · Roulette Wheel Spin Loop 1_1](https://freesound.org/s/482663/) (em loop) | Joao_Janz | CC0 |
| Power-up | `power_up.ogg` | [220173 · Spacey 1up/Power up](https://freesound.org/s/220173/) | GameAudio | CC0 |
| Fotografia | `photo.ogg` | [232130 · Vintage Camera Flash Powder and Shutter](https://freesound.org/s/232130/) | Werra | CC0 |
| Café | `coffee.ogg` | [482887 · coffeedrinking.aif](https://freesound.org/s/482887/) | ssalo | CC0 |
| Impressora trabalhando | `upgrade_work.ogg` | [258148 · 3D Printer](https://freesound.org/s/258148/) (3 s do original) | reynoldsconor | CC0 |
| Arma pronta | `upgrade_ready.ogg` | [11587 · microwave ding.WAV](https://freesound.org/s/11587/) | samplecat | CC0 |
| Tábua arrancada 1 | `board_tear_1.ogg` | [183451 · Wood Crack 4](https://freesound.org/s/183451/) | utsuru | CC0 |
| Tábua arrancada 2 | `board_tear_2.ogg` | [501302 · Cracking wood](https://freesound.org/s/501302/) | JappeHallunken | CC0 |
| Última tábua | `board_break.ogg` | [723974 · Wooden Door breaks](https://freesound.org/s/723974/) | Saladsounds | CC0 |
| Tábua pregada | `board_nail.ogg` | [707864 · Hammer on Wood](https://freesound.org/s/707864/) (sem os 0,24 s quase mudos do começo) | L.i.Z.e.L.l.E_+ | CC0 |
| Buzina do ônibus | `bus_horn.ogg` | [451697 · school bus truck int horn honk.flac](https://freesound.org/s/451697/) (os 2 primeiros toques, X245-Ok) | kyles | CC0 |
| Corneta do grito de guerra | `war_horn.ogg` | [392180 · Battle_horn_1.wav](https://freesound.org/s/392180/) (os 2,2 s do começo, com o volume nivelado; provisória, X296-A) | kirmm | CC0 |
| Uivo do lobisomem | `werewolf_howl.ogg` | [784596 · werewolf_howl_01](https://freesound.org/s/784596/) (os 7,5 s do começo, com o volume nivelado; X297-A, X298-1) | superEGsonic | CC0 |
| Latido do cachorro zumbi 1 | `hound_bark_1.ogg` | [260777 · ANGRY DOG BARK SNARL with Reverb.wav](https://freesound.org/s/260777/) (cortado, com o volume nivelado; X300-A, X301-Ok) | deleted_user_3424813 | CC BY 3.0 |
| Latido do cachorro zumbi 2 | `hound_bark_2.ogg` | [625501 · Animal Dog Bark And Growl 01.wav](https://freesound.org/s/625501/) (cortado, com o volume nivelado; X300-A, X301-Ok) | abhisheky948 | CC0 |
| Motor do ônibus | `bus_engine.ogg` | [450808 · school bus old rattly idle various diesel truck semi dump.wav](https://freesound.org/s/450808/) (um trecho de 10 s, em loop; andando, toca mais alto e mais agudo, X264-A, X266-A) | kyles | CC0 |
| Sinal dos avisos do ônibus | `bus_chime.ogg` | [419491 · Subway Station Chime](https://freesound.org/s/419491/) (X265-A, X267-A) | plasterbrain | CC0 |
| Batida no ônibus | `bus_bang.ogg` | [414848 · metal bang.mp3](https://freesound.org/s/414848/) (X234) | Link-Boy | CC0 |
| Farfalhar do milho | `corn_rustle.ogg` | [613567 · VEGEMisc_Walking Through Corn Field_FC_KOKORIN_8040.ORTF.wav](https://freesound.org/s/613567/) (um trecho de uns 10 s, em loop) | zazz.sound.design | CC0 |
| Zumbido da torre | `tower_hum.ogg` | [649260 · electric transformer.wav](https://freesound.org/s/649260/) (um trecho de 10 s, em loop, X248) | Fedor_Ogon | CC0 |
| Chuva na varanda e nos telhados | `rain.ogg` | [509113 · Gentle rain on metal roof](https://freesound.org/s/509113/) (em loop) | wlabarron | CC0 |
| Chuva na rua | `rain_open.ogg` | [860133 · RAIN_Heavy Rain Outdoor 01_KVV_FREE](https://freesound.org/s/860133/) (um trecho de 20 s, em loop) | KVV_Audio | CC BY 4.0 |
| Trovões 1, 2 e 3 | `thunder_1.ogg`, `thunder_2.ogg` e `thunder_3.ogg` | [681517 · Thunder Claps, Distant, Boomy, Cracking Strikes, Storm](https://freesound.org/s/681517/) (três trechos: de 97,6 a 106,6 s, de 122,6 a 130,6 s e de 173,6 a 181 s, sumindo aos poucos no fim, X174-A) | PNMCarrieRailfan | CC BY-NC 4.0 |
| Fogo no posto | `fire.ogg` | [563138 · Foley_Object_Flame_Thrower_Loop_Stereo](https://freesound.org/s/563138/) (em loop) | Nox_Sound | CC0 |
| Gás na Central de Dados | `gas.ogg` | O alarme: [832414 · Factory Warning Buzzer](https://freesound.org/s/832414/). O chiado: [861613 · Compressed Air Pressure Release Valve Loop (Synthetic)](https://freesound.org/s/861613/). Juntos num arquivo só, de 15 s, sem loop (X259-A) | qubodup e kkenny101 | CC0 |
| Música do palco, no centro comercial | `mall_music.ogg` | [464924 · (Bossa Nova Loop) Thank You for Shopping!](https://freesound.org/s/464924/) (15 s, com menos graves e agudos, para parecer caixa de som de loja, X262-A) | plasterbrain | CC0 |
| Gerador ligando e roncando | `generator_start.ogg` e `generator.ogg` | [169940 · Generator StartUp, Run, Shutdown.wav](https://freesound.org/s/169940/) (a partida, de 6 s, e um trecho de 10 s em loop, X270-A) | JeffWojo | CC0 |
| Combustível caindo no gerador | `fuel_pour.ogg` | [585516 · Pouring Water Into Metal Pot or Kettle](https://freesound.org/s/585516/) (X270-A) | ahriik | CC0 |
| Erro na sequência de luzes | `puzzle_wrong.ogg` | [832414 · Factory Warning Buzzer](https://freesound.org/s/832414/) (um trecho de 0,7 s, X271-A), também na senha errada do cofre | qubodup | CC0 |
| Tons da sequência de luzes | `upgrade_ready.ogg` | O mesmo da arma pronta, mais grave ou mais agudo para cada símbolo (X271-A) | samplecat | CC0 |
| Cofre abrindo | `safe_open.ogg` | [445100 · vault](https://freesound.org/s/445100/) (um trecho de 0,9 s; X272-Ok). As teclas usam o clique dos menus | lezaarth | CC0 |
| Miado do gato guia | `cat_meow.ogg` | [110011 · cat meow](https://freesound.org/s/110011/) (X276-1) | tuberatanka | CC0 |
| Fantasma do Fabiano aparecendo | `ghost.ogg` | [670841 · Horror Sting (Eyes in the dark) 2](https://freesound.org/s/670841/) (os 6,2 s do começo, sumindo no fim; X307-1) | SilverIllusionist | CC BY 4.0 |
| Objeto do Fabiano achado | `keepsake_pick.ogg` | [630035 · Spooky Ring](https://freesound.org/s/630035/) (X309-1) | el_boss | CC0 |
| Objeto guardado na caixa | `keepsake_put.ogg` | [881277 · Short Circuit](https://freesound.org/s/881277/) (X310-1) | Qvantor | CC0 |
| Começo do cerco na torre | `siege_start.ogg` | [522069 · Broken Siren](https://freesound.org/s/522069/) (provisório, X311) | DRFX | CC0 |
| Cerca elétrica do cerco | `electric_fence.ogg` | [883854 · Force Field Hum Loop](https://freesound.org/s/883854/) (em loop; provisório, X312) | Qvantor | CC0 |
| Fabiano surgindo e no fim de cada fase | `fabiano_rise.ogg` | [207745 · Deep Monster Roar.wav](https://freesound.org/s/207745/) (provisório, X313) | MisterSegev | CC BY 4.0 |
| Fabiano preparando a corrida | `fabiano_charge.ogg` | [676482 · Beast 9](https://freesound.org/s/676482/) (proposto) | NearTheAtmoshphere | CC0 |
| Fabiano batendo na torre ou na cerca | `fabiano_crash.ogg` | [879268 · Heavy Slam Impact](https://freesound.org/s/879268/) (proposto) | Qvantor | CC0 |
| Tapa e arremesso do Fabiano | `fabiano_swing.ogg` | [475135 · FX - Swoosh - Low Pitch](https://freesound.org/s/475135/) (proposto) | bolkmar | CC0 |
| Pedra do Fabiano caindo | `fabiano_rock.ogg` | [522099 · Concrete SMASH 2](https://freesound.org/s/522099/) (proposto) | magnuswaker | CC0 |
| Choque do Fabiano | `fabiano_shock.ogg` | [881273 · Electric Shock Buzz](https://freesound.org/s/881273/) (proposto) | Qvantor | CC0 |
| Escudo do Fabiano caindo | `shield_down.ogg` | [886834 · Big Switch Off with Hum](https://freesound.org/s/886834/) (proposto) | Qvantor | CC0 |
| Escudo do Fabiano voltando | `shield_up.ogg` | [886823 · Force Field Power Up](https://freesound.org/s/886823/) (proposto) | Qvantor | CC0 |
| Caixa de energia quebrando | `power_box_break.ogg` | [427258 · 22) Electric explosion](https://freesound.org/s/427258/) (proposto) | GET_Accel | CC BY 3.0 |
| Fabiano derrotado | `fabiano_death.ogg` | [734841 · dyingBeast](https://freesound.org/s/734841/) (provisório, X314) | QuantumFellow | CC0 |
| Tela de vitória | `assets/music/victory.ogg` | [750922 · Light at the End of the Tunnel](https://freesound.org/s/750922/) (provisório, X315) | qubodup | CC BY 4.0 |
| Clique da lanterna | `flashlight.ogg` | [502506 · Small_Flashlight_Click_on_Fast.wav](https://freesound.org/s/502506/) | Rudmer_Rotteveel | CC0 |
| Clique dos menus | `menu_click.ogg` | [878237 · UI Click Soft Tap](https://freesound.org/s/878237/) | Qvantor | CC0 |
| Música do menu | `assets/music/menu.ogg` | [155139 · Action music loop with dark ambient drones](https://freesound.org/s/155139/) (em loop) | burning-mir | CC0 |
