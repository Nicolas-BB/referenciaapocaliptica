# 04 · Arquitetura

## Ferramentas

| O quê | Escolha | Decisão |
|---|---|---|
| Engine | Godot 4.8 (versão padrão, sem .NET) | Visão |
| Linguagem | GDScript | E5-A |
| Renderizador | **Compatibility**: roda em PCs sem placa de vídeo dedicada | T1-B |
| Plataforma | Windows (`.exe`) | E3-A |
| Testes | GUT, só para as regras de cálculo | I3-B |
| Formatação e lint | gdtoolkit (`gdformat` e `gdlint`), rodando com Python local e no CI | T2-A |

## Rede

O jogo usa a rede do próprio Godot (ENet, com a API de multijogador de alto nível).

- **O servidor manda.** Ele é o único que decide o que acontece de verdade: posição e vida dos zumbis, dinheiro, portas abertas, quem acertou quem. Os jogadores enviam o que querem fazer ("atirei daqui para lá") e recebem o resultado. É como um jogo de tabuleiro com um mestre.
- **Exceção: o movimento do próprio jogador** (L1-A). Cada PC calcula onde o seu jogador está e avisa o servidor ("estou aqui"), que repassa para os outros. Assim o movimento não tem nenhum atraso, mesmo para quem não é o anfitrião. O preço é que dá para trapacear editando o jogo, o que não importa numa brincadeira interna.
- **O tiro é decidido pelo servidor** (L10-A), como um juiz que olha o lance e marca o gol. O PC de quem atirou avisa "atirei daqui, nesta direção", e o servidor traça a linha nos zumbis dele e aplica o dano. O efeito do tiro aparece na hora em quem atirou, sem esperar a resposta. Na rede local, a diferença de tempo é de milésimos. Os zumbis também são do servidor: ele decide para onde andam, quem atacam e quando morrem.
- **A rede existe desde o primeiro dia** (E6-A). Toda mecânica nasce sincronizada, e jogar sozinho é só hospedar sem ninguém conectado. Assim, nada precisa ser reescrito para o coop.
- **Dois modos de servidor** (E7-A):
  - **Hospedar e jogar** (*listen server*): o anfitrião também tem um jogador.
  - **Servidor dedicado** (U2-C): um botão no menu transforma a janela num **painel do servidor**, com o IP, a porta e quem está conectado. O painel não desenha o mapa, então fica leve. O mesmo `.exe` também roda **sem janela nenhuma**, pela linha de comando (`--headless`).
- **Conexão pelo IP** do anfitrião na rede local, com até 4 jogadores (E8-B). Quem hospeda vê o próprio IP na tela, para passar aos outros (L3-A). Uma lista automática das partidas abertas está nas ideias sem data do [07-afazeres.md](07-afazeres.md) (PES-15).
- **Porta 7777** (L2-Ok): o "número do apartamento" do jogo dentro do PC. É a mesma no servidor e nos jogadores, e é ela que o Firewall do Windows pede para liberar.
- **Mesma versão** (L4-Ok, L6-A): a versão é conferida na **autenticação** do Godot, uma etapa que acontece logo depois de conectar e **antes** de entrar na partida, como um segurança que confere o ingresso na porta. Os dois lados mandam a sua versão (a que a release grava, V1-A). Se forem diferentes, quem está entrando desiste e mostra as duas versões no menu; o servidor nunca deixa a pessoa entrar, e o Godot a desconecta depois de alguns segundos. Nenhuma Bia chega a aparecer.
- **Desconexões** (L5-Ok): se um jogador sai, o servidor o remove para todos. Se o servidor fecha, os jogadores voltam ao menu com um aviso.
- **Voltar ao menu recarrega a partida inteira** (L8-A): fecha a conexão e abre a cena `main` do zero, como se o jogo acabasse de abrir. Assim nada da partida anterior sobra. A mensagem para o menu (ex.: "A conexão com o servidor caiu") fica guardada no `Network`, que sobrevive à recarga.

### Como a partida é montada (G2-Ok, F1-A, F6-A, Z1-Ok, F7-A)

```
game/main.tscn              a partida, com o menu por cima
  ├─ World                  o mapa do escritório (game/world/office_map.tscn), com o mapa de caminhos e as entradas dos zumbis
  ├─ MenuBackdrop           o passeio da câmera atrás do menu, só neste PC, que para quando a partida começa (game/ui/menu_backdrop.tscn)
  ├─ Players                onde as Bias aparecem
  ├─ PlayerSpawner          "fábrica" que cria a Bia de cada jogador em todos os PCs
  ├─ Zombies                onde os zumbis aparecem
  ├─ ZombieSpawner          "fábrica" que cria cada zumbi em todos os PCs
  ├─ Drops                  onde ficam as armas do chão: o arremesso e a limpeza, no servidor (game/world/drops.gd)
  ├─ DropSpawner            "fábrica" que cria cada arma do chão em todos os PCs
  ├─ Papers                 os papéis dos tiros (post-its da Sprint e bolinhas da Daily), que cada PC desenha sozinho (game/world/papers.gd)
  ├─ Bullets                os riscos e as faíscas das armas de bala, que cada PC desenha sozinho (game/world/bullets.gd)
  ├─ Horde                  o "diretor" dos zumbis e das ondas, que decide no servidor (game/zombie/horde.gd)
  ├─ WaveHud                "ONDA 3" na tela, grande quando a onda começa (game/ui/wave_hud.tscn)
  ├─ GameOver               o fim de jogo: confere no servidor se todos caíram e mostra a tela (game/ui/game_over.tscn)
  ├─ HostAddress            "Seu IP: ... · porta 7777", só para quem hospeda
  ├─ EscMenu                o menu do Esc (game/ui/esc_menu.tscn)
  ├─ ServerPanel            o painel do servidor dedicado (game/ui/server_panel.tscn)
  └─ MainMenu               o menu (game/ui/main_menu.tscn)
game/player/player.tscn     a Bia: corpo (cápsula), câmera (e a do espectador), nome e envio da posição, do agachado e do "segurando E"
game/player/gun.tscn        as armas da Bia (a pistola e a comprada), presas à câmera: botões, troca, munição, compra, modelos 3D e a mira na tela
game/player/megaphone.gd    o Deploy (nó Megaphone da gun.tscn): a carga, o grito, a voz e o dano no cone, no servidor
game/player/scream_waves.gd as ondas laranja do grito (nó Waves do modelo do Deploy)
game/player/charge_ring.gd  o anel da carga em volta da mira
game/player/scanner.gd      a Deadline (nó Scanner da gun.tscn): em qual zumbi o laser está grudado, a munição e os bipes
game/player/laser_beam.gd   o laser vermelho e o vidro aceso (nó Beam do modelo da Deadline)
game/player/models/         uma cena para cada arma (pistola, Daily, Sprint, Deploy, Deadline e faca), com o modelo de assets/weapons/ no tamanho e na direção certos e o nó Flash na ponta; usadas na mão, na parede, na caixa e no chão
game/player/held_gun.tscn   a arma que os colegas veem na mão do corpo 3D, com o braço levantado e o clarão
game/player/hand.tscn       o que a Bia tem na mão: valor do servidor, enviado quando muda, e o aviso de cada tiro
game/player/flashlight.tscn a lanterna: a tecla F, a luz, o clique e, nos outros PCs, para onde ela aponta
game/player/health.tscn     a vida e o estado da Bia (em pé, caída, espectador): valores do servidor, enviados quando mudam, e a tela
game/player/wallet.tscn     o dinheiro da Bia: valor do servidor, enviado quando muda, e a tela
game/player/player_sounds.gd os sons da Bia (nó Sounds da player.tscn): pancada, cair, reanimado, passos e coração
game/zombie/zombie.tscn     um zumbi: o modelo 3D animado, o corpo e a cabeça que levam tiro, guia de caminho, golpe, morte, sons e envio da posição, dos golpes e do "morto"
game/zombie/flinch.gd       o balanço da parte do zumbi que levou um tiro, por cima da animação
game/zombie/ragdoll.gd      o corpo mole do zumbi que morre, no lugar da animação de cair
game/zombie/climb_pose.gd   a pose do zumbi pendurado na janela do ônibus
game/zombie/zombie_eyes.gd  o brilho amarelo nos olhos dos zumbis
game/world/field.gd         o descampado: o chão, os caminhos e as áreas de onde os zumbis saem do chão
game/world/field_edge.gd    o limite do mapa: a cerca, o barranco e a parede invisível
game/world/wall_cover.gd    não deixa desenhar o que está atrás das paredes, em qualquer mapa
game/world/corn.gd          o milharal: onde cada planta fica, o balanço e o farfalhar
game/world/corn_plant.gd    as malhas do milho, uma para cada distância
game/world/corn.gdshader    o desenho do milho: o vento e as plantas que dobram perto de alguém
game/core/corn_rules.gd     onde o milho cresce, o quanto ele balança e o volume do farfalhar
game/world/power_tower.tscn a torre de energia (power_tower.gd): os ferros, a luz vermelha e o zumbido
game/world/wire_fence.gd    a cerca de arame quebrada em volta da torre; o desenho do arame fica em wire.gdshader
game/world/yard_fence.gd    a cerca de tela com arame farpado, para qualquer pátio: os trechos ficam no Inspetor
game/world/site_things.gd   a guarita, os aparelhos de ar, o gerador, a cancela e as câmeras da Central de Dados
game/world/antenna.gd       a antena alta, com a luz vermelha que pisca devagar
game/world/street_things.gd a banca, o orelhão, as lixeiras, os cavaletes, os cones e o que há no terreno baldio
game/world/lot_wall.gd      o muro baixo com pichações, para qualquer rua: os trechos e as frases ficam no Inspetor
game/world/spray.gd         as letras pichadas, feitas de riscos com tinta escorrida
game/world/parked_car.gd    os carros abandonados, em três tipos: o tipo e a cor ficam no Inspetor
game/world/trails.gd        a terra batida das trilhas e da clareira da torre
game/core/tower_rules.gd    onde ficam a torre, a clareira e as trilhas, e o ritmo da luz
game/world/road.gd          a estrada entre as paradas, de asfalto e de terra, com os postes, desenhada ao longo da rota do ônibus
game/core/road_rules.gd     onde a estrada é de terra, onde fica o túnel e quais postes falham
game/world/lamp_failure.gd  a lâmpada que falha ou está apagada, nos postes e no túnel
game/world/tunnel.tscn      o túnel: as paredes, o morro, as luzes e os carros abandonados
game/world/litter.gd        a sujeira da estrada e das paradas, com as latas (can.tscn) que rolam
game/world/fog.gd           a névoa na tela deste PC, conforme o lugar da câmera
game/core/fog_rules.gd      quanto se enxerga em cada ponto da cidade e onde o 404 caça
game/zombie/fog_pack.gd     só no servidor: manda os 404 atrás de quem está a pé na névoa
game/zombie/stalker.gd      só no servidor: o vaivém de cada 404
game/core/stalker_rules.gd  os números do vaivém do 404
game/world/bus_look.gd      a carroceria do ônibus, montada por código; a pintura fica em bus_paint.gdshader
game/world/bus_sign.gd      a placa do ônibus com o destino correndo; o desenho fica em bus_sign.gdshader
game/zombie/zombie_body.gd  o corpo de cada tipo de zumbi: o modelo, as animações e as formas que levam tiro
game/zombie/arm_area.gd     os ombros e os braços do Segurança, do Estufado e do lobisomem, e o tronco e as pernas do cachorro, só para os tiros
game/zombie/leaper.gd       o salto do lobisomem: onde ele cai e quem ele fere, no servidor, e o uivo em todos os PCs
game/core/leap_rules.gd     os números do salto do lobisomem
game/zombie/burster.gd      a explosão do Estufado: o pavio e o dano no servidor, a barriga que incha e o som em todos os PCs
game/zombie/burst_cloud.gd  a nuvem verde da explosão
game/zombie/overload.gd     a barra que a Deadline enche em cima do zumbi e a explosão, com o dano no servidor
game/zombie/paper_blast.gd  os papéis que voam na explosão da Deadline
game/world/wall_weapon.tscn uma arma na parede: a placa com o modelo da arma, colocada no mapa
game/world/door.tscn        uma porta paga: a placa, o texto para abrir, o som e o envio do "aberta" a todos
game/world/barricade.tscn   uma entrada dos zumbis: o pátio, a moldura, a barreira das Bias, as tábuas, o texto, os sons e o envio das tábuas
game/world/mystery_box.tscn a caixa misteriosa: a caixa, as armas que se alternam por cima, a roleta e o envio do estado do sorteio
game/world/upgrade_machine.tscn a impressora "Oficina", para qualquer mapa: a arma dentro dela, as luzes, os sons e o envio do estado
game/player/gun_shop.gd     o que o jogador faz com o E perto das coisas do mapa (nó Shop da gun.tscn): acha a mais perto, mostra o texto e compra na parede, usa a caixa ou pega do chão
game/player/upgrader.gd     o que o jogador faz na impressora (nó Upgrader da gun.tscn): o texto, o pedido de pagar e o de pegar
game/player/upgrade_glow.gd o brilho azul das armas melhoradas
game/player/gun_feel.gd     os sons, o volume e o coice de cada arma
game/dev/weapons/           o gerador dos modelos das armas de bala, fora do .exe
game/world/coffee_machine.tscn a máquina de café, para qualquer mapa: os três botões e a luz
game/world/trap.gd          uma armadilha paga, para qualquer mapa: o painel, o estado e o relógio; cada tipo estende este arquivo
game/world/fire_trap.tscn   a armadilha de fogo do posto, com as labaredas do flames.gdshader
game/world/gas_trap.tscn    a armadilha de gás do data center, com as nuvens do mist.gdshader
game/world/lure_trap.tscn   a armadilha de som do centro comercial, com os anéis no chão do sound_rings.gdshader
game/core/trap_rules.gd     os números das armadilhas: preço, tempos, distância, dano do fogo, lentidão do gás, alcance do som e os textos
game/world/region_puzzle.gd um puzzle que conserta uma parte da internet, para qualquer mapa: resolvido ou não, e o prêmio
game/world/fuel_generator.tscn o puzzle do posto: o gerador e os galões (fuel_can.tscn)
game/core/fuel_rules.gd     os números do puzzle do posto: o sorteio dos lugares, as distâncias e o tempo de despejar
game/world/light_sequence.tscn o puzzle da Central de Dados: a sequência de luzes e os painéis (sequence_panel.tscn)
game/core/sequence_rules.gd as regras da sequência: o sorteio, os tempos, o acerto e o erro
game/world/code_safe.tscn   o puzzle do centro comercial: o cofre e as etiquetas nas lojas (code_tag.tscn)
game/core/safe_rules.gd     as regras do cofre: o sorteio da senha e dos lugares, e os números digitados
game/world/internet_rack.tscn o armário de rede que religa a internet, com as teclas do QTE
game/world/internet_lights.gd as luzes de um mapa que acendem quando a internet volta
game/core/internet_rules.gd as regras de religar a internet: as teclas, os tempos, o erro e o prêmio
game/world/guide_cat.tscn   o gato que guia até a próxima pista, com o corpo (guide_cat_body.gd)
game/core/guide_rules.gd    as regras do gato: a região, quando aparece, espera ou some, e o caminho
game/world/fabiano_ghost.tscn o fantasma do Fabiano, com o corpo (fabiano_body.gd) e o sombreador (fabiano_ghost.gdshader)
game/core/haunt_rules.gd    as regras do fantasma: de quanto em quanto tempo aparece, onde, e quando some
game/world/keepsake_box.tscn o puzzle secreto: a caixa no pé da torre, os 3 objetos (keepsake.tscn) e os ícones deles
game/world/keepsake_place.gd um lugar onde um objeto pode estar, com os pontos e o desenho da pista
game/world/clue_screen.tscn a tela de um monitor que mostra uma pista
game/core/keepsake_rules.gd as regras dos objetos: o sorteio, o alcance, os nomes e os textos
game/world/siege.tscn       o cerco na torre: a parede da cerca, o tempo na tela e o fim, com os raios (tower_bolt.gd)
game/world/electric_ring.gd a eletricidade na cerca, com o sombreador (electric_ring.gdshader)
game/core/siege_rules.gd    as regras do cerco: quem precisa estar dentro, os tempos, os raios e onde os eliminados voltam
game/world/boss_fight.tscn  a luta contra o Fabiano: a vida, as fases, o escudo, as 3 caixas (power_box.tscn), o prêmio e a barra na tela
game/world/fabiano.gd       o Fabiano em forma física: por onde anda, os golpes e quem eles ferem; o corpo, com o modelo e as animações, é o fabiano_flesh.gd
game/world/danger_spot.gd   o círculo no chão que avisa onde um golpe vai ferir, com o sombreador (danger_spot.gdshader)
game/world/shot_target.gd   o que as armas ferem e não é zumbi: o Fabiano e as caixas de energia
game/core/fabiano_rules.gd  as regras da luta: vida, golpes, tempos, danos e lugares das caixas
game/world/power_box_model.gd o desenho da caixa de energia, com a porta que abre quando ela quebra
game/world/escape.tscn      a fuga: chama o ônibus depois da luta, leva-o até a torre e para fora da cidade, e avisa a vitória
game/core/escape_rules.gd   as regras da fuga: as etapas, os tempos, os caminhos e os textos
game/core/turned_way.gd     um caminho de retas e curvas, com começo e fim
game/core/tally.gd          os números de cada jogador na partida, para a tela de vitória
game/ui/victory.tscn        a tela de vitória, dentro da tela de fim de jogo
game/world/shop.tscn        uma loja do centro comercial, montada por código; o nome, as cores, os andares, o que ela vende e se dá para entrar ficam no Inspetor
game/world/shop_goods.gd    o que cada tipo de loja vende, em caixas, bolas e cilindros desenhados em 3 vezes
game/world/shop_side.tscn   o que cobre a parede lisa de uma loja: porta de enrolar, cartazes e pichação, escolhidos no Inspetor
game/world/bunting.tscn     as bandeirinhas de um lado ao outro da rua
game/world/street_things.gd os objetos de rua feitos por código, cada um numa cena: lixeira, orelhão, banca, mesa de lanchonete, carrinho de pipoca...
game/world/eiffel_tower.tscn a réplica da Torre Eiffel de Ivaiporã, com os ferros montados por código
game/world/fountain.tscn    o chafariz da praça; os canteiros são o flower_bed.tscn, e os postes, o globe_post.tscn
game/world/city_gate.tscn   o portal "Bem-vindos a Ivaiporã", sobre a estrada
game/world/roadside.gd      põe os lugares da beira da estrada onde a regra manda, cada um num gramado
game/core/road_edge_rules.gd onde ficam as árvores, os postes de madeira e as placas da estrada
game/core/roadside_rules.gd em que ponto da estrada fica cada lugar, o tamanho da clareira e a névoa mais fina
game/world/torii.tscn       o torii vermelho, com as lanternas de pedra e a cerejeira
game/world/lake.tscn        o lago com o deque; os pedalinhos de cisne são o swan_boat.gd
game/world/araucaria.tscn   a araucária e a placa da cidade
game/world/church.tscn      a igreja de tijolo, com o telhado em curva
game/world/stage.tscn       o palco da pracinha do centro comercial, com a torre de caixas de som
game/world/block_art.gd     muitas caixas coloridas desenhadas de uma vez só, para as vitrines, o palco e os cabos do teto
game/world/rack.gdshader    a frente dos armários do data center, com as luzinhas; o rack_lights.gd obedece à opção "Luz piscando"
game/world/ceiling_lines.gd os cabos e os canos do teto do data center, desenhados de uma vez só
game/world/products.gd      os produtos de uma prateleira ou geladeira, desenhados de uma vez só
game/world/materials/       os materiais que servem a mais de uma cena
game/player/coffees.tscn    o que a Bia bebeu: os níveis, valores do servidor enviados quando mudam, a compra e a xícara na frente da câmera
game/world/medkit_cabinet.tscn o armário de primeiros socorros, para qualquer mapa: só o lugar e o desenho
game/player/medkits.tscn    o kit médico que a Bia leva: valor do servidor, a compra, o uso com o H, a maleta na frente da câmera e o ícone
game/core/medkit_rules.gd   os números do kit médico: preço, tempo, distância e os textos
game/player/healer.tscn     o raio de cura do Suporte: valor do servidor, o Q, o aparelho na frente da câmera, o som e o brilho
game/core/heal_rules.gd     os números do raio de cura: alcance, cura, duração, espera e quem está na mira
game/player/builder.tscn    a barreira da Infra e a torreta do Dev: o Q, a prévia, o pedido ao servidor e a espera
game/world/turret.tscn      a torreta no chão: alvo, tiros, tempo, som e aparência
game/world/ghost_look.gd    a prévia transparente, verde ou vermelha
game/core/turret_rules.gd   os números da torreta, a ordem dos alvos e a conta da mira
game/player/rally.tscn      o grito de guerra do Comercial e o bônus de quem o recebe: o Q, a onda, o som e o símbolo
game/core/rally_rules.gd    os números do grito de guerra e a conta do dano com o bônus
game/world/barrier.tscn     a barreira no chão: vida, tempo, colisão, caminho dos zumbis, som e aparência
game/core/barrier_rules.gd  os números da barreira e a conta de quem passa por ela
game/ui/skill_icon.tscn     o quadradinho da habilidade, igual para todas as classes
game/ui/ally_marks.gd       o que só a Bia vê: a vida dos colegas, a marca em quem o Q cura e quanto curou
game/ui/coffee_cups.gd      as xícaras com pontinhos ao lado da vida
game/core/class_rules.gd    as classes dos jogadores: nomes, vantagens e números
game/core/coffee_rules.gd   os números da máquina de café: preços, efeitos, qual botão se olha e os textos
game/zombie/wave_sounds.gd  os sons das ondas (nó WaveSounds da main.tscn): o suspense no fim da pausa e a música do fim da onda
game/world/dropped_weapon.tscn uma arma no chão: o modelo deitado, o arco do arremesso, o piscar e o tempo no servidor
game/world/office_lights.tscn as luzes da noite no escritório: a lua, as duas lâmpadas, o brilho dos monitores, a luz de emergência e o verde do mapa-múndi
game/world/hall_lamp.tscn   uma lâmpada de teto que ainda acende; com "faulty" marcado, ela falha de vez em quando
game/world/storm.tscn       a tempestade: o servidor sorteia a hora do relâmpago e o trovão, e todos os PCs mostram o clarão e tocam o trovão juntos
game/world/photo_look.gd    o preto e branco da Fotografia e a volta da cor (nó PhotoLook da main.tscn)
game/world/rain.gd          o som da chuva (nó Rain do mapa), em três pontos da varanda
game/world/rainfall.gd      a chuva da rua (nó Rainfall da city.tscn): as gotas em volta da câmera e o som
game/network/network.gd     autoload Network: hospedar, servidor dedicado, entrar, versão e a lista de jogadores
game/ui/window_mode.gd      autoload WindowMode: tela cheia e Alt+Enter em todas as telas
game/ui/fps_counter.tscn    autoload FpsCounter: o contador de FPS do F3, em todas as telas
game/ui/options.gd          autoload Options: as opções deste PC (sensibilidade, campo de visão, volumes, sombras, luz piscando, balanço da câmera, palavrão do Deploy e teclas)
game/ui/click_sounds.tscn   autoload ClickSounds: o clique de todos os botões e chaves das telas
game/ui/options_menu.tscn   a tela de opções, usada pelo menu principal e pelo menu do Esc
game/ui/keys_menu.tscn      a tela de teclas, aberta pela tela de opções
game/ui/performance_menu.tscn  a tela de desempenho, aberta pela tela de opções
game/ui/menu_theme.tres     o tema das telas de menu: a letra, as cores e o desenho dos botões
game/core/                  regras puras com testes: movimento, balanço da câmera, nome e vaga, IP de rede local, versão, zumbis, armas, vida, cair e reanimar, ondas, dinheiro, portas, entradas, caixa misteriosa, armas no chão, sons
```

- Um **autoload** é uma peça que o Godot carrega ao abrir o jogo e que fica viva o tempo todo, por cima das telas (F1-A).
- **As opções** (PES-56) são de cada PC e não passam pela rede. O `Options` avisa quem usa cada valor pelo sinal `changed`, e por isso a mudança vale na hora (Y13-A). Ele guarda tudo no `settings.cfg`, o mesmo arquivo do nome e do último IP: quem salva carrega o arquivo antes, para não apagar a parte do outro. Os limites e os padrões ficam em `game/core/options_rules.gd`.
- **Os canais de som** (PES-60, F29-B): o `default_bus_layout.tres`, na raiz do projeto, cria dois canais ("buses") ligados ao principal, `Effects` e `Music`. Todo som toca num deles. O `Options` põe neles os volumes "Efeitos" e "Música" das opções, convertidos de % para decibéis (`OptionsRules.volume_db`). Assim, um controle abaixa todos os sons daquele canal de uma vez.
- **O tema dos menus** (`game/ui/menu_theme.tres`, X117-B) é ligado só na raiz de cada tela de menu (menu principal, Esc, fim de jogo e servidor dedicado), e as telas de dentro herdam dele. Ele não é o tema do projeto inteiro, porque a HUD tem o seu. Títulos, subtítulos, dicas e painéis usam variações do tema (`TitleLabel`, `SubtitleLabel`, `HintLabel`, `MenuPanel`, `SideMenuPanel`), em vez de cores e tamanhos soltos em cada cena.
- **O tema da HUD** (`game/ui/hud_theme.tres`, PES-57) segue a mesma ideia: é ligado no primeiro nó de tela de cada parte da HUD (vida, dinheiro, munição, onda, power-ups, FPS e IP). Todo texto ganha um contorno preto, para ser lido por cima do 3D. As variações são `HudNumber`, `HudBigNumber`, `HudWaveNumber`, `HudCaption`, `HudGain`, `HudSmall`, `HudReserve`, `HudReserveEmpty`, `KeyCap`, `KeyLabel` e `HealthBarLow`; as duas últimas cores (reserva zerada e vida baixa) são trocadas pelo código mudando a variação.
- **Os avisos com tecla** (H28-A) usam a cena `game/ui/key_prompt.tscn`: a tecla num quadrado vermelho e o texto ao lado. As regras de cada aviso (`DoorRules.prompt`, `BarricadeRules.prompt`, `WeaponRules.buy_prompt`, `BoxRules.prompt` e `DropRules.prompt`) devolvem o par `[tecla, texto]`, com a tecla vazia quando não há o que apertar ("Munição cheia").
- **As teclas** (K21-A) do padrão continuam no `project.godot`. Ao abrir, o `Options` põe por cima as que o jogador trocou, e o resto do jogo só pergunta pela ação ("interagir"), nunca pela tecla. O arquivo guarda **só as trocadas**, então quem nunca mexeu acompanha uma mudança futura do padrão. Cada tecla é um número: o lugar dela no teclado, ou um número negativo para os botões do mouse. A troca e os nomes ficam em `game/core/key_rules.gd`. Uma ação nova precisa de uma linha lá, e todo aviso que cita uma tecla usa `Options.key_name(...)` (K24-Ok).
- **O menu é uma camada por cima da partida** (F6-A). O jogo abre com o mapa já carregado atrás do menu, e Hospedar ou Entrar só esconde o menu quando a conexão dá certo. Assim a "fábrica" sempre existe quando o servidor manda as Bias. Com duas telas separadas, o servidor poderia mandar as Bias antes de a partida do colega carregar, e elas nunca apareceriam para ele.
- Cada PC da partida tem um **número**; o servidor é sempre o **1**.
- A **"fábrica"** é o `MultiplayerSpawner` do Godot. Para criar uma Bia, o servidor manda a todos os PCs um pacotinho com número, nome e vaga, e cada PC monta a Bia a partir dele. Quem entra depois recebe os pacotinhos das Bias que já estão lá. Quando o servidor apaga uma Bia, a fábrica apaga em todos.
- O **nome do nó da Bia é o número do PC dono dela** (ex.: `1`). Com isso, cada Bia sabe de quem é: só o PC dono mexe nela e usa a câmera dela (L1-A).
- O `MultiplayerSynchronizer` da Bia manda **posição e rotação** do dono para os outros a cada quadro, sem suavização (F2-A). Desde a PES-49, elas vão como `place` e `turn`, porque dentro do ônibus são medidas em relação a ele (veja "Ônibus"). O servidor repassa para os demais.
- O "agachado" vai pelo mesmo `MultiplayerSynchronizer`, mas só **quando muda** (Q7-Ok). Quem entra com a partida rolando já recebe o estado atual. O slide em si não é enviado: os outros veem a Bia baixa se movendo rápido, porque a posição já chega a cada quadro.
- A **lanterna** também é do dono e vai pelo mesmo `MultiplayerSynchronizer`: `pitch` (o quanto ele olha para cima ou para baixo) a cada quadro, e `on` (ligada ou desligada) só quando muda (N93-A). Ela só ilumina, sem efeito nas regras do jogo, então o servidor não precisa decidir nada. Só a própria faz sombra, porque cada luz com sombra obriga o PC a desenhar o mapa mais uma vez (RNF-01).
- O **balanço da câmera** (RF-59, PES-66) não passa pela rede: só o dono usa a câmera. As contas ficam em `game/core/camera_sway.gd` (`CameraSway`), com testes. O ritmo vem do `PlayerSounds.stride()`, o mesmo contador que toca os passos, então o ponto mais baixo cai junto com o som. O balanço só desloca a câmera, e a inclinação do slide gira em volta da mira: nenhum dos dois muda para onde ela aponta.
- Antes de hospedar ou entrar, o jogo fica no **modo offline** do Godot (G1-A), que não abre porta nenhuma.
- **Servidor dedicado** (A2-A): o mapa fica carregado, mas o Godot desliga o desenho 3D da janela (`disable_3d`), e o painel aparece no lugar. Ao voltar ao menu, o desenho é religado. Rodando com `--headless`, a partida abre o servidor dedicado sozinha (B1-A); os scripts de teste (`-s`) ficam de fora dessa regra.
- **Menu do Esc** (U6-Ok): enquanto ele está aberto, a chave `Player.controls_enabled` fica desligada, e a própria Bia ignora teclado e mouse.

### Zumbis (M2)

- **Os zumbis são do servidor** (L10-A). O "diretor" (`Horde`) só decide no servidor: ele conduz as ondas (desde o M3), escolhe o ponto de surgimento e, a cada 0,5 s, o alvo de cada um. As contas ficam em `game/core/zombie_rules.gd` (Z3-Ok). Os outros PCs só mostram os zumbis.
- A **fábrica dos zumbis** (`ZombieSpawner`) funciona como a das Bias: o servidor manda um pacotinho com o ponto de surgimento, a vida da onda (desde o M3) e a entrada por onde ele vem (desde a PES-28), e cada PC monta o zumbi. Quem entra depois recebe os zumbis que já estão lá.
- O `MultiplayerSynchronizer` do zumbi manda **posição e rotação** do servidor para os outros a cada quadro, sem suavização, como o das Bias (L11-A). A rotação é para onde o zumbi está virado (Z14-A): no M4, ela gira o modelo 3D (X9-A). O servidor a muda aos poucos, a cada quadro de física (`ZombieRules.turned`, N110-A), então o giro já chega suave aos outros PCs, sem nada novo na rede. Só ao nascer ela é posta de uma vez, para o zumbi já aparecer de frente para a entrada.
- **Mapa de caminhos** (*navmesh*, Z4-A): um "mapa do chão andável", como um GPS que sabe onde dá para pisar. O servidor o calcula a partir das formas do mapa quando a partida abre (~7 ms), no nó `World/Navigation`. As formas entram pelo grupo `navigation_mesh_source_group` do nó `Geometry`. Cada zumbi tem um **guia de caminho** (`NavigationAgent3D`) que pede a esse mapa a rota até o alvo.
- **Medidas do mapa de caminhos** (Z13-A): as alturas são medidas de **0,05 em 0,05 m**, nas duas pontas: no mapa de caminhos (`cell_height`) e no padrão do projeto (`navigation/3d/default_cell_height` no `project.godot`), que precisam ser iguais. O degrau máximo é de 0,1 m (o que a cápsula consegue subir), e o caminho fica a 0,5 m das paredes. Com o padrão do Godot (0,25 m), o arredondamento fazia o zumbi tentar subir na lateral da ladeira e empacar.
- **Curvas do zumbi** (Z20-A): o guia de caminho passa para o próximo ponto da rota quando o zumbi chega a **0,3 m** dele (`path_desired_distance` no `zombie.tscn`; o padrão do Godot é 1 m). Com 1 m, o zumbi cortava a curva perto da lateral da ladeira, encostava num degrau de ~0,12 m e empacava (PES-22). Baixar o degrau máximo para 0,05 m (Z19-A) também resolvia, mas quebrava o caminho pela rampa até a plataforma.
- Ao calcular, o Godot avisa que ler as formas do mapa pelo desenho é lento. Num mapa deste tamanho leva poucos milésimos, e só uma vez por partida, então o aviso fica.
- **Só com jogadores** (A5-A): o diretor começa quando entra o primeiro jogador e apaga todos os zumbis quando o último sai; a contagem volta à onda 1.
- **Vida** (G3-B): fica só no servidor, no próprio zumbi. ~~Com a vida zerada, o servidor apaga o zumbi, e a fábrica o apaga em todos os PCs (Z15-A).~~ (revisto na PES-34, N57-B) Com a vida zerada, o servidor marca o zumbi como morto (`dead`), para de movê-lo e o apaga 3 s depois (`ZombieRules.DEATH_TIME`); a fábrica o apaga em todos os PCs. O diretor só conta como vivo quem tem vida (`is_alive`), então um morto no chão não segura a onda.
- **Golpe** (Z16-A, Z17-A): também só no servidor. A cada quadro de física, o zumbi confere se o alvo está ao alcance (`HealthRules.can_reach`); se está, conta o tempo até o golpe e chama `take_damage` na peça `Health` do alvo.
- ~~**Inclinação do golpe** (X11-A): o zumbi conta os golpes que deu (attacks), e o MultiplayerSynchronizer dele manda esse número **só quando muda**. Em cada PC, a mudança faz o corpo inclinar e voltar. O corpo fica num nó Pivot nos pés, para inclinar a partir do chão; a forma de colisão não inclina.~~ (substituído na PES-34; veja "Zumbi animado")

### Vida da Bia (M2)

- **A vida é uma peça da Bia** (F9-A): `game/player/health.tscn`, no nó `Health`. As contas ficam em `game/core/health_rules.gd` (Z3-Ok).
- **Essa peça é do servidor, não do dono** (L13-A). A Bia inteira pertence ao PC dono (L1-A), mas a peça `Health` devolve a si mesma ao servidor (`set_multiplayer_authority(1)`) ao entrar na cena. Isso funciona porque o Godot roda a entrada da Bia antes da entrada das peças dela, então a peça tem a palavra final.
- A peça tem o **próprio `MultiplayerSynchronizer`**, que manda a vida do servidor para todos **só quando muda**. Quem entra com a partida rolando já recebe o valor atual.
- O servidor guarda a vida com casas decimais, porque a recuperação soma frações a cada quadro, e envia só o número inteiro.
- A barra, o aviso de dano e a linha de estado ("Você caiu!...", "[E] Segure para reanimar...") só aparecem para o dono, numa camada de desenho abaixo dos menus, como a mira.

### Cair, reanimar e fim de jogo (M2)

- **O estado fica na peça `Health`** (L14-A): "em pé", "caída" ou "espectador" (`DownRules.State`), mais os segundos que faltam no chão, o progresso da reanimação e quem está reanimando. Tudo é decidido pelo servidor e vai a todos pelo carteiro da peça, só quando muda. As contas ficam em `game/core/down_rules.gd` (F10-A).
- **"Segurando E"** (`reviving`) vai pelo carteiro da própria Bia, do dono para todos, só quando muda, como o "agachado". A cada quadro de física, o servidor olha, para cada caída, se algum colega em pé está segurando E a até 2 m e avança o progresso.
- **Cada PC aplica o estado na Bia** quando ele muda (sinal `state_changed`):
  - caída: cápsula deitada (com modelo 3D, o clipe da caída, desde a PES-35), nome vermelho e colisão só com o mapa (e, desde a PES-28, com as barreiras das entradas);
  - espectador: cápsula escondida e sem colisão.
  - O PC do dono também trava o movimento da caída e, no espectador, solta a câmera da cabeça (`top_level`) para seguir um colega. Desde a PES-37, uma linha invisível das costas do colega até a câmera procura uma parede (camadas 1 e 4); se há uma, a câmera para 20 cm antes dela (`DownRules.spectator_back`, W23-A).
- **Os zumbis só veem quem está em pé:** o diretor escolhe os alvos entre os em pé, e o golpe confere o estado do alvo antes de bater (Z18-A).
- **Fim de jogo** (`GameOver`, F10-A): a cada quadro, o servidor confere se há jogadores e nenhum em pé. Quando há, ele:
  1. pega a onda alcançada (`Horde.reached_wave`, desde o M3) e para o diretor dos zumbis (`Horde.halt`), que apaga todos;
  2. congela as peças `Health` (o relógio do chão para);
  3. mostra a tela em todos os PCs por um recado (RPC), que leva a onda alcançada;
  4. 5 s depois, devolve a vida e o estado "em pé" a todos e pede a cada dono "volte para a sua vaga" (`Player.respawn`, uma RPC), porque a posição é do dono (L1-A);
  5. religa o diretor (`Horde.resume`), que recomeça da pausa antes da onda 1.
- No servidor dedicado, a tela de fim não aparece: o painel continua como está.

### Pistola e tiro (M2)

- **Motor de física** (D66-A): o **Jolt**, que já vem no Godot, escolhido no `project.godot` (`physics/3d/physics_engine`). É a parte que calcula o que esbarra em quê. O padrão do Godot gastava, por zumbi, umas dez vezes mais para andar no cenário: com 20 zumbis perto do jogador, o PC de desenvolvimento fazia 6 FPS, e com o Jolt faz 69.
- **Camadas de física** (F8-A): são "andares" que separam o que colide com o quê, com nomes no `project.godot`: **1 `world`** (o mapa), **2 `players`** (as Bias) e **3 `zombies`**. As Bias esbarram em tudo, e os zumbis, em tudo menos nos outros zumbis (N314-Ok; a conta que os abre para os lados é a `ZombieRules.spread`, só no servidor). Já o tiro só "vê" as camadas 1 e 3. Por isso ele atravessa os colegas (N8-A). Desde a PES-34, a cabeça do zumbi também fica na camada 3, como uma área (veja "Zumbi animado"). Desde a PES-28, a camada **4 `player_blockers`** guarda as barreiras das entradas: só as Bias (em pé ou caídas) esbarram nela, então os zumbis e os tiros passam (F16-A). E a camada **5 `barricades`** guarda as tábuas: só os zumbis esbarram nela, então as Bias e os tiros não a veem (N33-A). Desde a PES-37, a camada **6 `props`** guarda os objetos que se mexem, que não bloqueiam ninguém (veja "Os objetos que se mexem").
- **Como sai um tiro** (L10-A, L12-A):
  1. O PC do dono confere munição, cadência e recarga (`WeaponRules`) e sorteia a direção dentro do cone da precisão.
  2. Na hora, ele traça a linha nos zumbis que vê e mostra o recuo, o clarão e o "x" de acerto. Esse "x" sai da conta do próprio PC.
  3. Ele avisa o servidor: "atirei daqui, nesta direção" (`_report_shot`, uma RPC, que é um "recado" de um PC para outro). No anfitrião, que já é o servidor, não há recado.
  4. O servidor só confere se o recado veio do dono da Bia, traça a mesma linha nos zumbis dele e aplica o dano. Munição e cadência ficam por conta do PC de quem atira, como no movimento (L1-A); trapacear não importa numa brincadeira interna.
- A **pistola é uma peça da Bia**, presa à câmera (`Camera3D/Gun`, a peça `Gun`, que no M3 passa a cuidar de todas as armas, F14-A). Ela existe em todos os PCs, porque o recado precisa chegar ao mesmo nó no servidor, mas o modelo 3D e a mira só aparecem para o dono (X8-A).
- A mira na tela (cruz, "x" e munição) fica numa camada de desenho (`CanvasLayer`) **abaixo dos menus**, para o menu do Esc ficar por cima dela.
- Chegando muito perto de uma parede, a ponta da pistola pode atravessá-la. No M2, isso fica assim (X10-A).

### Ondas, dinheiro e compras (M3)

- **O servidor decide** (L15-A): as ondas, o dinheiro de cada jogador, as compras, as portas e as barricadas. O PC de quem compra só pede ("quero comprar esta arma"); o servidor confere o dinheiro, aplica a compra e avisa todos.
- **O servidor guarda quais armas cada jogador tem**, porque o dano do tiro depende da arma. ~~Ao receber o recado do tiro, ele usa o dano da arma que aquele jogador tem na mão.~~ (ajustado na PES-26) O recado do tiro diz com qual arma ela atirou, e o servidor confere se ela tem essa arma antes de usar o dano dela (veja "Armas").
- **Munição e ritmo de tiro continuam no PC de quem atira**, como na pistola (L12-A).
- **As contas ficam em `game/core/`** (F11-A), com testes no GUT, como no M2 (Z3-Ok): por exemplo, `wave_rules.gd` para as ondas e `money_rules.gd` para o dinheiro.
- Os nós, os carteiros (`MultiplayerSynchronizer`) e os recados (RPCs) de cada parte entram nesta seção junto com a issue dela (PES-24 a PES-28).

#### Ondas (PES-24, F12-A)

- **As ondas ficam no próprio diretor** (`Horde`), que já cria os zumbis. As contas (total da onda, limite de vivos, vida, pontos livres) ficam em `game/core/wave_rules.gd`, com testes.
- **Os tipos de zumbi** (PES-41): os valores de cada tipo e a fila da onda ficam em `game/core/zombie_kinds.gd` (`ZombieKinds`), com testes. No começo da onda, o diretor monta a fila inteira, já sorteada (`lineup`), e tira dela um zumbi por vez. O tipo vai no pacote que cria o zumbi em todos os PCs e nunca muda, então não há nada novo a cada quadro. A cena é a mesma para todos os tipos; só o corpo muda.
- **O corpo de cada tipo** (X183-A): `game/zombie/zombie_body.gd` (`ZombieBody`) monta o modelo do tipo quando o zumbi aparece. Os modelos têm o mesmo esqueleto, e só o arquivo do comum (`zombie.glb`) traz os clipes; os outros usam os dele. Como as pernas mudam de tamanho, o `motion_scale` do esqueleto ajusta a altura do quadril, para os pés não entrarem no chão. Os testes conferem, em cada corpo, os clipes e os ossos que o jogo usa. O Segurança e o Estufado têm um andar próprio (X246, X197-A), e o comum pega emprestado o do Estufado (`walk_of`), porque o dele é lento demais para o ritmo novo (N226-A). O valor `feet` de cada tipo diz a que velocidade vão os pés no clipe. Parado, o Estufado fica numa pose do próprio andar: a pose do comum afundava a cabeça dele no peito.
- **As formas que levam tiro** (N156-A, N157-A) também vêm do `ZombieBody`, por tipo. O Segurança anda de braços abertos, fora da cápsula, então ganha um `ArmArea` (`game/zombie/arm_area.gd`): uma `Area3D` com 6 cápsulas presas aos ossos dos ombros e dos braços, atualizadas junto com a cabeça. Só os tiros a enxergam, e ela vale como corpo. O Estufado também tem um, mais fino, para não tapar a cabeça.
- **A explosão do Estufado** (N148-A a N160-A) fica no `Burster` (`game/zombie/burster.gd`), uma peça que só esse tipo tem. O servidor acende o pavio, conta 1 s e aplica o dano; as contas ficam em `game/core/blast_rules.gd`, com testes. Uma linha entre a explosão e cada alvo, a 1 m do chão, procura paredes e portas fechadas no caminho. A explosão acontece na vez do próprio zumbi, e não no meio do tiro que o matou, para o tiro terminar de pagar primeiro. Dois recados avisam os outros PCs: "inchou" e "explodiu". A barriga cresce num shader (`belly.gdshader`), o programa que a placa de vídeo usa para desenhar o corpo.
- **O salto do lobisomem** (RF-78) fica no `Leaper` (`game/zombie/leaper.gd`), uma peça que só esse tipo tem. O servidor escolhe o lugar da queda e, antes de saltar, passa uma bola pelo caminho do arco, para não atravessar paredes, portas fechadas nem tábuas; as barreiras ficam de fora dessa busca. No ar, o servidor põe o corpo em cada ponto do arco, e a posição vai para os outros como sempre. Um recado a cada passo (agachou, saltou, caiu) diz a animação e o som.
- **As animações do lobisomem** são só dele: o esqueleto do arquivo é outro, com os braços caídos e dedos, e as do zumbi comum o entortariam. A corrida e o andar vêm da Meshy; parado, garras, uivo, agachado e salto são feitos por código, em `game/dev/werewolf/build_clips.gd`, que fica fora do `.exe` e grava `assets/zombie/werewolf_clips.res`. Para refazer: `godot --headless --path . -s res://game/dev/werewolf/build_clips.gd`.
- **A matilha** (RF-78) é uma sequência de cachorros na fila da onda, montada por `ZombieKinds.lineup`. Quando a vez dela chega, a `Horde` espera haver lugar para todos, escolhe um só jogador e um só lugar, e solta um a cada 0,1 s, para não pesar num quadro só.
- **O cachorro é baixo:** a altura dele em relação à dos outros fica em `ZombieKinds.tall()`. A torreta, o Leitor a Laser e o Megafone a usam para mirar mais baixo. A área dos tiros é a mesma `ArmArea` do Segurança, com a lista de ossos (`limbs`) do cachorro.
- **O modelo do cachorro** é todo feito por código, com esqueleto, textura e animações, em `game/dev/hound/build_hound.mjs`, que fica fora do `.exe` e não precisa instalar nada além do Node. Para refazer: `node game/dev/hound/build_hound.mjs cachorro.glb` e depois `npx @gltf-transform/cli webp cachorro.glb assets/zombie/hound.glb`.
- **A nuvem é preparada no menu:** a primeira vez que um PC desenha a nuvem trava o jogo por um instante, enquanto a placa de vídeo se prepara. Por isso o `MenuBackdrop` desenha uma minúscula com a tela ainda escura.
- **O ciclo:** pausa de 10 s → onda (dois zumbis por segundo, enquanto há vaga e faltam zumbis) → a onda acaba quando não falta nenhum e não há vivos → nova pausa, com a onda seguinte. O total é contado no fim da pausa, com o número de jogadores daquele momento; o limite de vivos usa o número atual a cada quadro.
- **No fim da onda**, o diretor devolve cada espectador: vida e estado "em pé" na peça `Health` (do servidor) e o recado "volte para a sua vaga" ao dono (`Player.respawn`), como no recomeço do fim de jogo.
- **O carteiro do diretor** (um `MultiplayerSynchronizer` filho dele, `Horde/Synchronizer`) manda a onda (`wave`) e os segundos da pausa (`pause_seconds`, inteiro) do servidor para todos, **só quando mudam**. Quem entra com a partida rolando já recebe os valores atuais.
- **A tela das ondas** (`WaveHud`) lê esses dois valores do diretor a cada quadro, numa camada de desenho abaixo dos menus, como a mira. No servidor dedicado, ela fica escondida, e o painel mostra a linha "Onda 3" pelo sinal `wave_changed` do diretor.
- **Ponto ocupado** (Z28-A): antes de sortear, o diretor tira os pontos com um zumbi a menos de 1 m (`WaveRules.free_points`). Sem ponto livre, tenta de novo no quadro seguinte.

#### Dinheiro (PES-25, F13-A)

- **O dinheiro é uma peça da Bia**, a "carteira": `game/player/wallet.tscn`, no nó `Wallet`. Como a `Health`, ela devolve a si mesma ao servidor ao entrar na cena (L13-A). O carteiro dela manda o valor (`money`) do servidor para todos, **só quando muda**. As contas ficam em `game/core/money_rules.gd`.
- **Quem paga é o tiro, no servidor:** ao traçar o tiro (`_apply_shot`, na peça `Gun`), o servidor aplica o dano. O `take_damage` do zumbi responde se aquele tiro matou, e o servidor paga o acerto ou o abate na carteira de quem atirou (`Wallet.earn`). Um zumbi que já morreu e só espera ser apagado (`Zombie.is_alive`) não paga nada.
- **No recomeço do fim de jogo**, o servidor devolve cada carteira ao dinheiro inicial (`Wallet.reset`), junto com a vida.
- **A tela do dinheiro** ("R$ 1.250" e o "+50") fica dentro da peça, só para o dono, numa camada de desenho abaixo dos menus, como a barra de vida. O "+50" é calculado no PC do dono, quando o valor sobe.
- As compras tiram dinheiro dessa mesma carteira (`Wallet.spend`, desde a PES-26), que recusa um valor maior que o saldo. As portas da PES-27 usam a mesma função.

#### Armas (PES-26, F14-A)

- **Uma peça cuida de todas as armas:** a `Gun` (`Camera3D/Gun`), que antes era só a pistola. Ela guarda as vagas (`slots`, até 2), a vaga da mão (`hand`) e, no PC do dono, o pente e a reserva de cada vaga. Os valores de cada arma ficam num dicionário em `game/core/weapon_rules.gd` (`WeaponRules.STATS`), com testes.
- **As compras ficam numa peça ao lado** (D54-A): a `GunShop` (nó `Shop` da `gun.tscn`) acha a coisa mais perto, mostra o texto, lê o E e fala com o servidor. A `Gun` só entrega a arma (`Gun.give`). A impressora (`Upgrader`) e o café (`Coffees`) usam a mesma busca (`GunShop.closest`) e o mesmo toque (`GunShop.taps`), para um aperto no E nunca comprar duas coisas.
- **Os modelos 3D** ficam em `game/player/models/`, uma cena por arma. A `Gun` mostra o da mão; a placa da parede usa a mesma cena.
- **O tiro diz a arma:** o recado `_report_shot` leva a origem, as direções de cada bolinha e a arma. O servidor confere se o recado veio do dono, se ela tem essa arma (a lista `owned`, que só o servidor guarda) e se o número de bolinhas não passa do da arma. Depois soma o dano de cada zumbi e paga uma vez por zumbi (N29-A).
- **Trocar de arma** é só no PC do dono: o servidor não precisa saber qual está na mão, porque o tiro já diz.
- **A arma na parede** (`game/world/wall_weapon.tscn`, a classe `WallWeapon`) fica no grupo `wall_weapons` e diz qual arma vende. Não tem script de rede: existe igual em todos os PCs, porque faz parte do mapa.
- **Como sai uma compra** (L15-A):
  1. O PC do dono procura a placa mais perto a até 1,5 m (`WeaponRules.can_buy`), mostra o texto e, com um toque no E, pede ao servidor: "quero esta arma; a da minha mão está nesta vaga" (`_request_buy`, uma RPC). No anfitrião, não há recado.
  2. O servidor confere se o pedido veio do dono, se ela está em pé, a distância (com 0,5 m de folga, porque a posição chega do dono a cada quadro) e o dinheiro (`Wallet.spend`).
  3. Ele atualiza a lista `owned` e pede ao dono "pegue esta arma nesta vaga" (`_take_from_server`) ou "encha a munição desta arma" (`_fill_from_server`).
- **No recomeço do fim de jogo**, o servidor devolve cada jogador só à pistola (`Gun.reset`, com o recado `_reset_from_server`), antes do recado "volte para a sua vaga". Esse recado enche toda a munição de todas as vagas (`Gun.refill`), no fim de jogo e na volta do espectador.
- **Teclas novas** no `project.godot`: `weapon_1` (1), `weapon_2` (2) e `switch_weapon` (roda do mouse para cima e para baixo). A troca é lida em `_unhandled_input`, porque a roda manda só um "apertou e soltou" no mesmo quadro, que a leitura por quadro pode perder.

#### Deploy (PES-30)

- **Na caixa desde a v0.5.28** (G49-A), com a voz da equipe (veja o [05-arte-e-som.md](05-arte-e-som.md)).
- **O grito é uma peça à parte**, o `Megaphone` (`game/player/megaphone.gd`), dentro da `Gun`. A `Gun` diz a cada quadro se o botão está apertado (`advance`) e o interrompe (`stop`) na troca, na recarga, na régua e na queda. As contas (tempos, cone, golpes) ficam em `game/core/deploy_rules.gd` (`DeployRules`), com testes.
- **Como o grito causa dano:** ele é dividido em 8 golpes, um a cada 0,25 s.
  1. O PC do dono manda ao servidor, em cada golpe, de onde e para onde está gritando e o número do golpe (`_report_hurt`). É por isso que o cone segue a mira.
  2. O servidor confere se o recado veio do dono e se ela tem o Deploy, e procura os zumbis no cone. Para cada um, uma linha até o corpo procura paredes e portas fechadas no caminho.
  3. Cada zumbi alcançado leva 50 de dano, balança e paga pelo mesmo caminho do tiro (`Gun.hit`). O servidor guarda quem já pagou o acerto naquele grito (`_paid`), para pagar só uma vez.
- **A voz vai pela rede num recado próprio** (L27-A), no `Hand`: "começou a carregar", "começou a gritar" ou "parou". O fim natural do grito não manda nada, porque o áudio acaba sozinho. Nos outros PCs, a `HeldGun` toca a voz em 3D e mostra as ondas. A mão do dono e a dos colegas tocam pelo mesmo caminho, o `Megaphone.play_voice`.
- **As ondas** (`ScreamWaves`) são 5 anéis que crescem e somem, feitos no próprio jogo.

#### Deadline (PES-30)

- **Duas peças:** o `Scanner` (`game/player/scanner.gd`), dentro da `Gun`, sabe em qual zumbi o laser está grudado; o `Overload` (`game/zombie/overload.gd`), dentro de cada zumbi, cuida da barra e da explosão. As contas ficam em `game/core/deadline_rules.gd` (`DeadlineRules`), com testes.
- **A barra não passa pela rede enquanto enche:**
  1. O PC do dono escolhe o zumbi e manda um recado ao servidor só quando algo muda: "meu laser está ligado e grudado neste zumbi" (`_report`).
  2. O servidor confere se o recado veio do dono, se ela tem a Deadline e se o zumbi está ao alcance, e avisa os outros (`_see`).
  3. Sabendo quem está grudado em quem, cada PC enche a barra sozinho, no mesmo ritmo.
- **Só o servidor explode o zumbi.** Quando a barra dele enche, ele avisa a todos (`_burst`), que mostram os papéis e tocam o estouro, e aplica o dano e o dinheiro pelo mesmo caminho do tiro (`Gun.hit`). Ele também guarda quanto cada laser encheu, para pagar a quem encheu mais.
- **Quem entra no meio da partida** não vê as barras que já estavam enchendo; vê as que começarem depois.
- **Os papéis** (`PaperBlast`) são 36 folhas desenhadas de uma vez só (`MultiMesh`), para não pesar nos PCs fracos. O menu prepara os papéis e a barra antes, junto com a nuvem do Estufado, porque a primeira explosão congelava o jogo por cerca de 0,6 s.

#### Portas (PES-27, F15-A)

- **A porta cuida de si:** `game/world/door.tscn`, a classe `Door`, no grupo `doors`. A origem fica no chão, no meio da passagem. O preço (`price`) e ~~o ponto de surgimento~~ (desde a PES-28) as entradas da sala de trás (`entries`, desde a PES-47; antes `entry` e `spawn_point`) são valores de cada porta no mapa. As contas (distância e texto) ficam em `game/core/door_rules.gd`, com testes.
- **A passagem na parede** é um bloco de **subtração** do CSG (`DoorwayRoom1` e `DoorwayRoom2` no `Geometry`): uma "forma que recorta" as paredes, como um molde de biscoito. A porta é uma peça à parte (corpo, forma de colisão e caixa marrom), que fecha esse buraco.
- **No PC de cada jogador**, a porta acha a Bia local pelo grupo `players` (desde a PES-27, toda Bia entra nele), mostra o texto quando ela está perto e, com o E, pede ao servidor: "quero abrir esta porta" (`_request_open`, uma RPC). No anfitrião, não há recado.
- **No servidor**, ela confere se o pedido veio de uma Bia em pé, a distância (com 0,5 m de folga, como nas armas) e o dinheiro (`Wallet.spend`), e marca `opened`.
- **O carteiro da porta** (`Door/Synchronizer`) manda `opened` do servidor para todos, **só quando muda**. Quem entra com a partida rolando já recebe o valor atual.
- **Ao mudar `opened`, cada PC aplica na porta:** desliga a colisão na hora, tira a porta do grupo do mapa de caminhos (`navigation_mesh_source_group`) e move a porta em 0,5 s até a altura de aberta (`open_height`, um valor de cada porta no mapa): para cima, por dentro da parede, ou para baixo, por dentro do chão, como a P2 do escritório (W42-A). Fechar volta tudo na hora, sem animação. No PC que acabou de entrar (até 1 s depois de conectar), a porta já aberta aparece no lugar, sem se mover.
- **O diretor dos zumbis** (`Horde`) ouve o sinal `opened_changed` de cada porta e refaz o mapa de caminhos, só no servidor. Ao sortear o surgimento, ele ignora a entrada de uma sala com a porta fechada. No começo de cada partida (o primeiro jogador entrou ou a tela de fim acabou), ele fecha todas as portas (`Door.close`).
- **As portas ficam longe das armas na parede** (mais de 4 m), para os dois textos nunca disputarem o mesmo E. No mapa do escritório, a Sprint fica a menos de 4 m da P1, mas do lado de dentro: só se chega a ela com a P1 já aberta.

#### Andar de baixo e rua (PES-47)

- **Cenas soltas** (W50-Ok): `reception.tscn` (a escada e a recepção), `office_street.tscn` (a rua) e `parked_car.tscn` (um carro parado). O mapa do escritório só diz onde elas ficam.
- **A porta agora tem uma lista de entradas:** `Door.entries`, no lugar de `entry`. A P3 tranca as 2 janelas da recepção, que ficam em outra cena. Aberta, a porta some depois do movimento, para a P2 não ficar pendurada no teto da recepção.
- **Lugar a céu aberto:** `OpenArea` (`game/world/open_area.gd`), no grupo `open_areas`, é um retângulo no chão. Qualquer mapa pode ter um ou mais. O diretor dos zumbis o acha pelo grupo e pede um lugar livre perto do jogador; o mapa de caminhos diz o que é chão livre e o que é carro.
- **O zumbi que sai do chão** não tem `entry` no pacote que o cria. Cada PC vê isso e mostra a subida sozinho (`Zombie.rise_left`), sem gastar rede. O corpo que leva o tiro sobe junto com o desenho, e o servidor só o faz andar no fim.
- **A escada no mapa de caminhos:** cada lance é uma rampa invisível, mais íngreme que a do corredor, então o `agent_max_climb` do `NavigationMesh` passou de 0,1 para 0,2. Com 0,1, os zumbis não achavam o caminho entre os andares.
- **Comprar na parede:** com duas placas da mesma arma no mapa, o servidor usa a mais perto de quem compra (`Gun._wall_of`).
- **Desempenho:** a rua só é desenhada quando a câmera está no andar de baixo (`FloorView`, `game/world/floor_view.gd`). As colisões, os zumbis e os sons continuam. Os prédios não fazem sombra, para a lua ainda chegar à varanda.

#### Mapa do escritório (PES-37)

- **A cena** `game/world/office_map.tscn` tem os mesmos nós do mapa cinza (`SpawnPoints`, `Navigation`, `Barricades`, `WallWeapons`, `MysteryBox` e `Doors`), porque a partida os procura pelo nome. Para abrir o jogo no mapa cinza num teste, basta trocar a cena do nó `World` na `main.tscn`.
- **As peças novas:**
  - `Geometry`: paredes, chão e teto, com colisão. Cada abertura é um bloco de subtração dentro da própria parede;
  - `Glass`: o vidro fixo, com colisão na camada 1 e no grupo do mapa de caminhos. Para o código, é uma parede como as outras (G35-A);
  - `Glass/Office2WestBroken`: o vidro quebrado da varanda (W41-A), um desenho em zigue-zague com colisão. O buraco deixa livre a abertura inteira da entrada (1,6 × 2,2 m). Ao mudar o desenho, mude também o `Mullions/Office2WestCracks`, que são as bordas claras e as rachaduras, só visuais;
  - `Mullions`: as divisões pretas do vidro, só visuais;
  - `Steps` e `StepsRamp`: os degraus, só visuais, e a rampa invisível que segura quem anda (W22-A);
  - `Outside`: a varanda e o banheiro, só visuais. Quem segura os zumbis lá fora é o pátio de cada entrada. A escada saiu daqui na PES-47;
  - `Reception` e `Street`: o andar de baixo (PES-47), em duas cenas próprias; veja "Andar de baixo e rua";
  - `BalconyScreen`: a chapa furada que fecha a varanda, com os postes, só visual (W27-Ok);
  - `Furniture`: os móveis, numa cena própria, `game/world/office_furniture.tscn`;
  - `Lights`: as luzes da noite (PES-53), numa cena própria, `game/world/office_lights.tscn`;
  - `Storm`: a tempestade (PES-54), numa cena própria, `game/world/storm.tscn`;
  - `Edges`: as bordas escuras da tela (X113-B), uma imagem em degradê por baixo de toda a interface (camada -2; a HUD fica na -1).
- **A noite** (PES-53):
  - **Quem faz sombra:** a lua, as duas lâmpadas do salão e a própria lanterna (X111-A). O brilho dos monitores, a luz de emergência, o verde do mapa-múndi e o brilho da caixa misteriosa não fazem. O Godot aceita até 8 luzes redondas e 8 fachos em cada objeto, e todas as paredes contam como um objeto só: o mapa usa 5 redondas e 2 fachos, mais 1 facho por lanterna.
  - **Com as sombras desligadas nas opções** (X131-A), a lua e as lâmpadas (`game/world/shadow_light.gd`) e a lanterna continuam acesas, só que sem sombra. Cada zumbi mostra uma mancha escura no chão (`game/zombie/floor_stain.gd`). Como a luz sem sombra atravessa as paredes, o relâmpago fica mais fraco nesse modo (força 0,5, em vez de 1,6), para não clarear as salas de dentro.
  - **A chapa da varanda não faz sombra**, porque os furos são pintados: sem isso, a luz da lua não entraria.
  - **A lâmpada que falha** (X115-A) é sorteada em cada PC, sem passar pela rede: é só visual, e nada na partida depende dela. As contas ficam em `game/core/lamp_rules.gd`, e um teste confere que ela nunca passa de 3 clarões por segundo, o limite seguro para quem tem epilepsia fotossensível.
  - **O halo e as cores mais fortes** ficam no `WorldEnvironment` do mapa. As imagens de sombra das lâmpadas e da lanterna têm 2048 px (no `project.godot`), metade do padrão: o visual é o mesmo, e pesa menos.
- **A tempestade** (PES-54) é uma peça separada do escritório, para a rua do M6 usar a mesma (W48-Ok). Ela só precisa saber quem é a lua e quem mostra o céu.
  - **O relâmpago é o mesmo para todos** (N98-A): o servidor sorteia a hora e manda um aviso, e cada PC mostra o clarão. Por menos de 1 s, a luz da lua fica mais forte e mais branca, e o céu atrás da chapa clareia. Não há luz nova, então não pesa mais.
  - **As contas** ficam em `game/core/storm_rules.gd`. O clarão sobe uma vez só, e um teste confere que ele e a lâmpada que falha, juntos, não passam de 3 clarões por segundo.
  - **A chuva do escritório é pintada na chapa da varanda** (X122-A), no mesmo *shader* dos furos: riscos caindo em duas distâncias, vistos pelos furos.
  - **A `Horde` sorteia a chuva de cada onda** (W67-A) e avisa a `Storm`, achada pelo grupo. O valor `raining` passa pela rede, e quem entra no meio da partida o recebe. O `amount`, de 0 a 1, cada PC calcula: ele sobe e desce em 5 s, e a chapa, os sons, as gotas e a `Fog` o seguem.
  - **As gotas da rua** (RF-57) são a peça `Rainfall`, em volta da câmera, com a queda calculada na placa de vídeo. Para não chover embaixo de teto, ela mede a altura do mapa em volta com até 12 raios por quadro de física, um por metro quadrado, e guarda tudo numa imagem pequena que o shader consulta. O ônibus se move, então fica de fora pela caixa dele.
- **Os móveis em blocos** (X101-B) se dividem em dois grupos: `HallTable` e `Solid` têm colisão e bloqueiam (W29-A); `Decor`, `TrackLights`, `CeilingLights`, o letreiro (`Sign`), os logos (`LogoHall`, `LogoKitchen`, `LogoCounter`, `LogoCounter2`) e o mapa-múndi (`WorldMap`) são só visuais. A luz verde atrás do mapa-múndi (`WorldMapGlow`) é uma imagem na parede; quem ilumina a passagem é a `WorldMapLight`, na cena das luzes (X120-A). As peças que se repetem têm cena própria: `workstation.tscn` (duas telas, teclado e mouse), `monitor.tscn` e `spotlight.tscn`.
- **A mesa do salão no mapa de caminhos:** o zumbi costuma andar a 0,5 m dos móveis, e o golpe alcança 1,5 m. Com 2 m de largura, quem subisse no meio da mesa ficaria fora do alcance. Por isso, dois nós `NavigationObstacle3D` (recortes no mapa de caminhos) marcam a mesa com uma folga menor nas laterais (0,25 m). Na frente a folga continua em 0,5 m, porque com menos o zumbi travava nas quinas.
- **Os objetos que se mexem** (N85-B) são a classe `Prop` (`game/world/prop.gd`), no grupo `props`, um corpo com física (`RigidBody3D`). Cada um tem a sua cena: `office_chair.tscn`, `kitchen_chair.tscn`, `fern.tscn` e `extinguisher.tscn`. As contas ficam em `game/core/prop_rules.gd`, com testes.
  - **Camada de física 6** (`props`): eles colidem com o mapa, com as barreiras das entradas e entre si. Jogadores, zumbis e tiros não os procuram, então nada fica bloqueado. Eles também ficam fora do mapa de caminhos.
  - **O empurrão** é calculado pelo servidor, pela proximidade: quanto mais o corpo entra no objeto, mais rápido o objeto sai do caminho, até 2,5 m/s. Uma batida direta da física jogaria longe um objeto preso entre o jogador e a parede.
  - **O tiro:** no servidor, depois de achar onde o tiro para, o `Gun` empurra todos os objetos que estão na linha até esse ponto.
  - **A rede:** só o servidor simula. O `Synchronizer` de cada objeto envia a posição e o giro quando mudam, no máximo 20 vezes por segundo, e os outros PCs acompanham com suavidade. Um objeto parado não gasta rede, e quem entra depois recebe o estado atual.
  - **O recomeço:** a `Horde` chama `restore()` em cada objeto, junto com as portas e as barricadas.
- **As texturas do tijolinho, do piso e do cimento** (PES-55) são desenhadas por *shaders*, sem arquivo de imagem: `brick.gdshader`, `floor_tile.gdshader` e `cement.gdshader`, em `game/world/`, com a parte comum em `surface.gdshaderinc`.
  - **O desenho segue a posição no mundo**, em metros, e não o bloco. Assim os tijolos continuam de um bloco para o outro e têm o mesmo tamanho em todas as paredes, mesmo quando uma parede muda.
  - **O relevo do rejunte** (X124-A) é só na luz: a parede continua reta, e o *shader* inclina a luz nas bordas de cada tijolo. De longe, onde um rejunte é mais fino que um ponto da tela, o desenho vira uma cor só, para não tremer.
  - **As manchas** vêm de uma imagem só, gerada pelo Godot quando o mapa abre e usada pelos três.
- **O relevo dos logos** (X127-Ok): a classe `ReliefPicture` (`game/world/relief_picture.gd`) segue a borda da figura e monta as laterais, da frente até a parede. O contorno sai de `game/core/relief_rules.gd`, com testes. Trocar o arquivo do logo refaz o relevo sozinho. As laterais são montadas uma vez, quando o mapa abre (cerca de 0,2 s no PC de desenvolvimento); o servidor dedicado pula essa parte.
- **A chapa furada** é um retângulo só, com um *shader* (um programinha que a placa de vídeo roda para pintar cada ponto), o `game/world/balcony_screen.gdshader`. Os furos são pintados, e não transparentes: cada um recebe a cor do que estaria lá fora naquela direção (céu, árvores ou a rua, 3,6 m abaixo do chão do salão). Assim ela pesa pouco nos PCs fracos (RNF-01), e a vista muda conforme o jogador anda.
- **A rampa tem 20°.** Com 24°, o mapa de caminhos a recusava e os zumbis não passavam: ele mede o chão em quadrados de 25 cm e aceita subir até 10 cm de um para o outro.
- **As portas têm 2 m de largura** neste mapa, porque a passagem tem 2,5 m: a cena do mapa troca a placa e a forma de colisão da porta, sem mudar a `door.tscn`.
- **Cuidado com o E através das paredes:** as armas, a caixa e as portas medem só a distância, sem conferir se há parede no meio. Por isso a caixa fica na parede oeste da copa: encostada na do escritório 2, dava para usá-la de lá, sem pagar a P2.
- **Espaço para os zumbis nos escritórios** (PES-44): cada escritório tem uma saída só, e o mapa de caminhos precisa de 0,5 m livre de cada lado do zumbi. Com um móvel perto demais da porta, o caminho se fecha sem nenhum aviso, e os zumbis que entram pela varanda ficam presos no escritório 2. Por isso o balcão dele fica encostado na parede da varanda. Ao mudar um móvel de lugar, confira se os zumbis ainda chegam à passagem.

#### Modo de pings (PES-45, K18-A)

Uma ferramenta para marcar lugares do mapa e escrever o que mudar neles. O usuário marca, e o agente lê e muda os arquivos. Ela só existe rodando o projeto pelo Godot: a pasta `game/dev/` fica fora do `.exe`, e o `main.gd` só a carrega quando o jogo roda pelo projeto (F25-A).

**Como usar:** hospede uma partida sozinho e aperte **F2**. Os zumbis somem, e a câmera passa a voar, atravessando as paredes.

| Tecla | O que faz |
|---|---|
| F2 | Abre e fecha o modo |
| WASD, E ou Espaço, Q | Voar; subir; descer. Com Shift, mais rápido |
| Clique | Põe um ping no ponto da mira e abre a caixa de texto. Num ping, abre o texto dele |
| Enter | Salva o texto |
| Esc | Cancela o texto; um ping novo some |
| Delete | Apaga o ping da mira |

- **Onde ficam** (W39-A): em `%APPDATA%\Godot\app_userdata\Referência Apocalíptica\pings`, fora do projeto, porque o repositório é público. O `pings.json` guarda a lista, e cada ping tem uma foto (`ping_001.png`).
- **O que cada ping guarda** (W38-A): o número, o texto, o caminho da peça nos arquivos do mapa (ex.: `Geometry/WallOffices`), a posição dela, a posição da câmera e a foto. A foto mostra só o mapa e a bolinha, sem o IP do PC nem os textos da tela.
- **Depois de mudar o mapa,** o agente tira do `pings.json` os pings resolvidos e apaga as fotos deles. O jogo lê o arquivo de novo a cada F2. Se o arquivo estiver com erro, o modo não abre, para não gravar por cima.
- **A peça da mira:** a física só conhece o grupo inteiro de blocos (`Geometry`, `Solid`), então o `map_aim.gd` procura o menor bloco naquele ponto. As peças sem colisão, como o logo, são achadas pela caixa em volta delas. Por isso, perto de uma peça de forma irregular o nome pode sair errado: a foto tira a dúvida.
- **A rede:** o modo só abre sem ninguém conectado, e o anfitrião recusa conexões enquanto ele está aberto. Ao fechar, as ondas recomeçam da 1.
- **As partes:** `ping_mode.gd` (o modo), `ping_rules.gd` (as contas e o texto do arquivo, com testes em `tests/dev/`), `ping_store.gd` (salvar e ler), `map_aim.gd` (a peça da mira), `ping_marker.gd` (a bolinha) e `ping_hud.gd` (a tela).

#### Entradas e barricadas (PES-28, F16-A)

- **A entrada cuida de si:** `game/world/barricade.tscn`, a classe `Barricade`, no grupo `barricades`. A origem fica no chão, no meio da abertura, na face de dentro da parede, e o +Z local aponta para dentro. O tipo (`kind`: janela, buraco ou vidro quebrado) é um valor de cada entrada no mapa e escolhe a largura da barreira e das tábuas, e se a moldura aparece. As medidas e os pontos do caminho ficam em `game/core/barricade_rules.gd`, com testes.
- **A abertura na parede** é um bloco de subtração do CSG, como a passagem das portas (`Opening...` no `Geometry`). Por ela, o mapa de caminhos não muda: ele só cobre o chão de dentro.
- **As peças da entrada:**
  - `Yard`: o pátio de fora, um bloco escuro na camada 1. Ele tem 5 m de fundo, e o primeiro metro fica embaixo da parede, para o zumbi não cair no vão sem chão da abertura;
  - `Blocker`: a barreira invisível, na camada 4, do tamanho da abertura;
  - `Frame`: a moldura, só visual, que só aparece na janela;
  - `Boards`: as 5 tábuas, só visuais, perto da face de fora da parede;
  - `BoardsBody`: o corpo das tábuas, na camada 5, do tamanho da abertura. Fica ligado enquanto sobra uma tábua;
  - `Hud/Prompt`: o aviso "[E] Segure para reconstruir", como o das portas.
- **Onde o zumbi surge:** o diretor (`Horde`) sorteia entre as entradas livres (sem a de uma sala fechada) e manda no pacotinho da fábrica o ponto do pátio e o caminho da entrada (`entry`). No servidor, o zumbi guarda essa entrada.
- **Como ele entra** (Z30-A): enquanto tem uma entrada, o zumbi (só no servidor) anda em linha reta, sem o mapa de caminhos, até a frente da abertura (`outside_position`) e depois até 1 m para dentro (`inside_position`). Lá, ele esquece a entrada, e o diretor passa a dar o alvo dele na próxima escolha. Enquanto ele está lá fora, o diretor não dá alvo.
- **As tábuas são do servidor** (L15-A): o número (`boards`) vai do servidor para todos pelo carteiro da entrada (`Barricade/Synchronizer`), **só quando muda**. Quem entra com a partida rolando já recebe o valor atual. Cada PC mostra as tábuas que restam e liga ou desliga o corpo delas.
- **Arrancar** (Z30-A, Z31-A): lá fora, o zumbi anda até a frente da abertura e, a até 1,5 m dela, conta o próprio tempo e chama `Barricade.tear_off` a cada 1,5 s. Sem tábua, ele passa, como antes. Lá fora, ele não tem alvo, então não golpeia.
- **Reconstruir** (K8-A): sem recado novo. A cada quadro de física, o servidor olha cada Bia: se está em pé, segurando E (`reviving`, que já vai do dono para todos), do lado de dentro, a até 1,5 m, e sem colega caída ao alcance, o tempo dela naquela entrada sobe; a cada 1 s entra uma tábua. Antes, ele confere se há um zumbi na abertura, com uma consulta de física na forma do corpo das tábuas; se há, espera ele sair.
- **O texto** é calculado no PC de cada jogador, com as mesmas regras (`BarricadeRules.can_rebuild`), como nas portas.
- **O dinheiro** (G18-A): a entrada avisa o diretor com o sinal `rebuilt(player)`, e o diretor paga pela `Wallet`. Ele guarda quanto cada jogador já ganhou reconstruindo na onda e zera essa conta quando a onda muda (`BarricadeRules.pay`).
- **Nova partida** (N34-A): no começo de cada partida, o diretor devolve as tábuas de todas as entradas (`Barricade.restore`), junto com o fechar das portas.

### Caixa, power-ups e modelos 3D (M4)

- **O servidor decide** (L16-Ok): o sorteio da caixa misteriosa, a queda de cada power-up e quem pega cada um, como nas compras do M3 (L15-A). O PC do jogador só pede.
- **A arma da mão vai pela rede** (X21-A): para os colegas verem o modelo certo, a arma que cada jogador tem na mão passa a ir a todos, só quando muda. Até o M3, só o PC do dono sabia qual estava na mão.
- **Animações sem rede nova** (L16-Ok): cada PC escolhe a animação de cada personagem e de cada zumbi a partir do que já chega: a posição (andando ou parado), o agachado, os golpes (`attacks`) e o estado (em pé, caída). O zumbi ganhou um único valor novo, o "morto" (L21-Ok; veja "Zumbi animado").
- **O personagem escolhido no menu** (X23-B, L22-A) viaja junto com o nome: o menu passa os dois a `Network.host` ou `Network.join`, o PC que entra os manda ao servidor no recado `_register`, e o servidor os põe no pacote de criação do jogador (`peer_id`, `player_name`, `slot` e `character`), que o `MultiplayerSpawner` entrega a todos, inclusive a quem entra depois. O personagem é o número dele na lista `PlayerRules.CHARACTERS` (0 = Bia). Não muda no meio da partida, então não precisa de carteiro. O servidor limpa o que chega (`PlayerRules.clean_character`): fora da lista, vira a Bia (L23-A).
- **Os modelos 3D** ficam em `assets/`, em `.glb`, com até 5 MB cada, direto no git (X17-A). O usuário gera cada modelo no site da ferramenta (X16), com o prompt escrito pelo agente, e o agente importa no Godot.
- Os nós, os carteiros (`MultiplayerSynchronizer`) e os recados (RPCs) de cada parte entram nesta seção junto com a issue dela (PES-32 a PES-37).

#### Caixa misteriosa (PES-32, F17-Ok)

- **A caixa cuida do estado:** `game/world/mystery_box.tscn`, a classe `MysteryBox`, no grupo `mystery_boxes`. A origem fica no chão, encostada na parede, e a caixa fica virada para +Z. As contas (preço, sorteio, tempos, a vez de cada arma na animação e os textos) ficam em `game/core/box_rules.gd`, com testes.
- **Três estados** (`BoxRules.State`): livre (`IDLE`), sorteando (`ROLLING`) e esperando quem pegue (`READY`). Só o servidor muda o estado e conta o tempo: 3 s de sorteio, depois 8 s de espera, e a caixa volta a ficar livre se ninguém pegar.
- **O carteiro da caixa** (`MysteryBox/Synchronizer`) manda do servidor para todos, **só quando muda**: a arma sorteada (`prize`), quem pagou (`buyer`) e o estado (`state`), nessa ordem, para a arma já ter chegado quando o estado muda. Quem entra com a partida rolando já recebe os valores atuais.
- **A animação é de cada PC** (L16-Ok): quando o estado muda, cada PC zera o próprio relógio e mostra, a cada quadro, a arma da vez (`BoxRules.shown_weapon`). As viradas ficam cada vez mais devagar e param na arma sorteada um pouco antes do fim. Na espera, a arma pisca nos últimos 2 s (`BoxRules.shows_waiting_gun`). Sem recado novo para a animação.
- **A compra e o pegar ficam na `Gun`** (F17-Ok), que já guarda as armas de cada jogador:
  1. O PC do dono procura a caixa mais perto a até 1,5 m (`BoxRules.can_use`), sem uma placa de arma mais perto, e mostra o texto no mesmo lugar do texto da parede.
  2. Com a caixa livre, um toque no E pede ao servidor: "quero sortear" (`_request_box_buy`). O servidor confere se o pedido veio do dono, se ela está em pé, a distância (com 0,5 m de folga), se a caixa está livre e o dinheiro (`Wallet.spend`). Depois sorteia (`BoxRules.pick`, com a chance de cada arma em `BoxRules.CHANCES`) e começa o sorteio (`MysteryBox.start`).
  3. Com a arma esperando, um toque no E pede: "quero pegar; a arma da minha mão está nesta vaga" (`_request_box_take`). O servidor confere a mesma coisa, libera a caixa (`MysteryBox.clear`) e entrega a arma, ou enche a munição dela, pelo mesmo caminho da parede (`_give`, com `_take_from_server` ou `_fill_from_server`).
  4. No anfitrião, não há recado. Se dois jogadores pedem ao mesmo tempo, o primeiro pedido que chega ao servidor leva, e o outro não faz nada.
- **O corpo da caixa** (`Body`) fica na camada 1, como o mapa: segura as Bias, os zumbis e os tiros. Ele está no grupo do mapa de caminhos (`navigation_mesh_source_group`), então os zumbis o contornam. As armas por cima ficam fora desse grupo.
- **Vazia e de mudança** (RF-76): um quarto estado, `EMPTY`. No começo do sorteio, o servidor já decide se vem vazia (`BoxRules.is_empty`, e `prize` vira `BoxRules.NOTHING`). No fim, devolve o valor pago (`Wallet.give_back`), espera e troca o `home`, o lugar da caixa, que o carteiro manda **antes** do estado. Cada PC anima sozinho o afundar e o subir (`_stand`).
- **Os lugares** são os `Marker3D` do grupo `box_spots`, um em cada cena do mapa. Para dar um lugar novo à caixa, basta pôr um marcador, encostado na parede e virado para +Z. Quando ela se muda, o servidor refaz o mapa de caminhos só em volta do lugar antigo e do novo.
- **O facho** (`BoxBeam` e `box_beam.gdshader`): uma tira que vira para a câmera, sem luz de verdade, então não pesa nos PCs fracos. De longe, usa o mesmo truque da torre de energia (`TowerRules.nearer`).
- **Nova partida:** o diretor (`Horde`) chama `MysteryBox.restart`, que libera a caixa num lugar sorteado, junto com o fechar das portas e as tábuas de volta.

#### Armas no chão (PES-39, F18-Ok, L17-Ok)

- **A fábrica das armas do chão:** o nó `Drops` (`game/world/drops.gd`, no grupo `drops`) e o `DropSpawner`, na partida, funcionam como a fábrica dos zumbis. O servidor manda a todos os PCs um pacotinho com a arma, o pente, a reserva, o ponto de saída (o peito) e o ponto de queda. Cada PC monta a arma (`game/world/dropped_weapon.tscn`, a classe `DroppedWeapon`, no grupo `dropped_weapons`). Quem entra com a partida rolando recebe as armas que já estão no chão. Quando o servidor apaga uma arma, a fábrica a apaga em todos.
- **A munição vem do dono** (N43-A): o servidor só sabe quais armas cada um tem; o pente e a reserva ficam no PC do dono (L12-A). Por isso os pedidos de compra na parede (`_request_buy`), de pegar da caixa (`_request_box_take`) e de pegar do chão (`_request_pick`) levam também a munição da arma da mão. O servidor confere se ela cabe na arma (`DropRules.clean_ammo`), como confia no tiro.
- **Onde a arma cai** (W15-A, W16-Ok): o servidor usa a posição e a rotação da Bia, que já chegam do dono. Ele traça duas linhas invisíveis para a frente, uma no peito (1,2 m) e outra a 0,5 m do chão, nas camadas 1 (mapa, portas, caixa) e 4 (barreiras das entradas). A arma para 0,3 m antes do primeiro obstáculo. Depois, uma linha para baixo acha o chão, inclusive numa rampa ou fora de uma plataforma.
- **O arco e o piscar são de cada PC:** o nó fica no ponto de queda, e o modelo (`Spinner`) faz o arco de 0,4 s a partir do peito (`DropRules.arc_position`), gira e pisca nos últimos 3 s com o relógio do próprio PC. O tempo de 30 s é contado só no servidor, que apaga a arma no fim.
- **Pegar** (K13-Ok): o PC do dono acha a placa, a caixa ou a arma caída mais perto ao alcance e mostra o texto dela. Com o E, pede ao servidor "quero esta arma do chão" pelo nome do nó, que é o mesmo em todos os PCs. O servidor confere se o pedido veio do dono, se ela está em pé, a distância (com 0,5 m de folga), se a arma ainda está lá e se ela não tem essa arma. Então apaga a arma do chão e a entrega com a munição dela. Se dois pedem ao mesmo tempo, o primeiro leva.
- **Entregar uma arma** (`Gun.give`, no servidor): com as duas vagas cheias, a arma da vaga da mão vai para o `Drops.drop`, com a munição informada. O recado ao dono (`_take_from_server`) passa a levar o pente e a reserva da arma nova: cheios da parede e da caixa, como estavam do chão.
- **Nova partida** (N42-A): o diretor (`Horde`) limpa o chão (`Drops.clear`), junto com a caixa, as portas e as tábuas.

#### Faca e golpe corpo a corpo (PES-40, F19-A, F20-A, L18-A)

- **A faca fica na `Gun`** (F20-A), que já cuida da mão, da troca, do modelo e do contador. As contas (dano, alcance, cone, ritmo, qual zumbi está ao alcance, a ordem da roda e a estocada) ficam em `game/core/knife_rules.gd` (`KnifeRules`), com testes. O modelo fica em `game/player/models/knife_model.tscn`, no nó `Gun/Knife`, fora do `Model` das armas, para a faca subir enquanto a arma desce no golpe rápido.
- **A mão ganha um terceiro valor** (N49-A): `hand` vale 0 ou 1 para as vagas de arma e `KnifeRules.HAND` (2) para a faca. As vagas (`slots`) continuam só com armas, até 2, e o servidor (`owned`) nem sabe da faca. A `Gun` guarda a última vaga de arma na mão (`gun_hand`): é ela que vai nos pedidos de compra, da caixa e do chão, para a arma nova trocar a última arma segurada (N47-A).
- **O golpe vai pela rede como o tiro** (L18-A): o PC do dono manda ao servidor "golpeei daqui (os pés), nesta direção" (`_report_strike`). O servidor confere se o recado veio do dono, se ela está em pé e se os números são válidos, e refaz a conta (`_apply_strike`): o zumbi mais perto ao alcance leva 150 de dano, e a carteira recebe o acerto ou o abate (`Wallet.earn`). Como no tiro, o servidor não confere o ritmo de 0,6 s. No anfitrião, não há recado. A marca de acerto aparece na hora, por uma conta feita no próprio PC.
- **Como o zumbi é achado** (`_knife_target`): uma esfera invisível de 1,5 m, a 1 m dos pés, lista os zumbis por perto (camada 3). Para cada um, uma linha a 1 m do chão, só na camada 1 (o mapa), confere se há parede no caminho; as barricadas ficam em outra camada e não bloqueiam (G24-A). Entre os que sobram, `KnifeRules.pick` escolhe o mais perto, a até 1,5 m e no cone, no plano do chão (G22-A, G23-A).
- **Teclas novas** no `project.godot`: `weapon_3` (3) e `melee` (V). O 3 e a roda são lidos em `_unhandled_input`, como o 1 e o 2. O V e o clique com a faca são lidos a cada quadro, como o tiro.
- **Caída** (N51-A): se a caída está com a faca na mão, a `Gun` volta sozinha para a última arma; o servidor também recusa o golpe de quem não está em pé.

#### Máquina de melhorar armas (PES-62)

- **Uma peça para qualquer mapa** (W50-Ok): `game/world/upgrade_machine.tscn`, a classe `UpgradeMachine`, no grupo `upgrade_machines`. A origem fica no chão, encostada na parede, e a frente é o +Z, como na caixa. Ela não conhece o mapa: para usar, basta pôr a cena nele, quantas vezes quiser. Quem procura a máquina (o jogador e o diretor) usa o grupo.
- **Uma arma melhorada tem outro número:** o da arma comum mais 100 (`WeaponRules.UPGRADED`; era 10, até as armas passarem de 10). Como tudo que guarda ou manda uma arma usa esse número (as vagas, a mão, o chão e os recados), a melhoria viaja junto sem nada novo na rede (N198-A). `WeaponRules.base` devolve a arma comum, para achar o modelo, o som e os papéis. O dano, o pente e a reserva maiores saem das mesmas funções de antes.
- **O estado** (`UpgradeRules.State`): livre (`IDLE`), trabalhando (`WORKING`) e pronta (`READY`). Só o servidor muda o estado e conta o tempo. O `Synchronizer` manda a arma, quem pagou e o estado, nessa ordem, só quando mudam. A cabeça que vai e volta e os sons são de cada PC.
- **Pagar e pegar** (`Upgrader`, L15-A): o PC do dono pede (`_request_pay`, `_request_take`), e o servidor confere quem pediu, se está em pé, a distância (com 0,5 m de folga), o estado da máquina, a arma e o dinheiro. Ao pagar, ele tira a arma da lista da pessoa e avisa o PC dela (`_lose_from_server`). Ao pegar, a arma volta pelo caminho das compras (`Gun.give_full`).
- **Ninguém prende a máquina:** se quem pagou não volta em 30 s, ou saiu da partida, o servidor solta a arma na frente dela pelo `Drops`.
- **O brilho** (`UpgradeGlow`) é uma camada desenhada por cima do material do modelo (`material_overlay`), sem luz de verdade, para não pesar nos PCs fracos. O menu a prepara junto com os outros efeitos, para o jogo não travar na primeira vez.
- **Nova partida:** o diretor (`Horde`) libera as máquinas (`UpgradeMachine.clear`).

#### Classes (RF-69)

- **A classe é o personagem:** `Player.character` já chega a todos os PCs no pacotinho que cria o jogador (L22-A), então nada novo passa pela rede. As contas ficam em `game/core/class_rules.gd` (`ClassRules`), com testes, e nenhum outro arquivo pergunta "é a Bia?": todos pedem o valor pronto.
- **O dinheiro passa pela carteira** (`Wallet`): `earn` aplica o ganho a mais, e `cost`, `can_pay` e `spend` aplicam o desconto. Quem vende algo passa sempre o preço cheio, e por isso uma coisa nova à venda já nasce com o desconto.
- **Quem usa o resto:** no servidor, a `Health` (vida máxima e reanimação), a `Barricade` (tábuas) e a `Gun` ao entregar uma arma; no PC do dono, a `Gun` (recarga e reserva).

#### Máquina de café (RF-70)

- **Uma peça para qualquer mapa** (W50-Ok): `game/world/coffee_machine.tscn`, a classe `CoffeeMachine`, no grupo `coffee_machines`, com a origem no chão, encostada na parede, e a frente no +Z. Ela não guarda nada nem fala com a rede: só diz onde estão os botões e acende, neste PC, o que o jogador olha.
- **Os níveis são do jogador** (nó `Coffees` da `player.tscn`): ele pertence ao servidor, como a carteira. Os três níveis vão juntos numa lista, que é sempre trocada inteira, porque o `Synchronizer` só percebe a mudança assim. Quem entra no meio da partida recebe a lista.
- **Comprar** (L15-A): o PC do dono escolhe o botão pela direção da câmera e pede (`_request_buy`). O servidor confere quem pediu, se está em pé, a distância (com 0,5 m de folga), se já está bebendo, o nível e o dinheiro. Para onde a pessoa olha ele não confere, porque só muda qual bebida ela paga.
- **O gole é um aviso à parte** (`_start_drink`), e não uma dedução de "o nível subiu": quem entra no meio recebe os níveis de uma vez, e pareceria que todos estão bebendo.
- **Quem usa os níveis:** o servidor, na vida máxima (`Health.full`), e o PC do dono, na velocidade (`Player._walk`, L1-A) e na recarga (`Gun._update_reload`).
- **Perder e recomeçar:** `Health` tira um nível de cada quando o jogador vira espectador, e `GameOver` zera tudo antes de encher a vida da partida nova.

#### Kit médico (RF-74)

- **O armário** (`MedkitCabinet`, no grupo `medkit_cabinets`) não guarda nada nem fala com a rede: qualquer mapa pode receber um (W50-Ok). Ele precisa ficar a uns 3,5 m das portas pagas e das entradas com tábuas, porque elas também leem o E, e um toque valeria para as duas coisas.
- **O kit é do jogador** (nó `Medkits` da `player.tscn`), que pertence ao servidor, como o café: o PC do dono pede para comprar e para usar, e o servidor confere quem pediu, a distância, o dinheiro, a vida e se a pessoa está livre.
- **O uso é um aviso** (`_start_use`) a todos os PCs, e cada um conta os 2 s. Só o servidor gasta o kit e enche a vida, no fim.
- **As mãos ocupadas** (`Player.has_hands_busy`): beber café, usar o kit ou curar com o raio impede correr, atirar e começar o outro. Uma coisa nova desse tipo entra ali.

#### Raio de cura (RF-80)

- **O nó `Healer`** da `player.tscn` pertence ao servidor, como o kit médico. Todo jogador tem um, mas ele só trabalha para o Suporte.
- **O caminho pela rede:** o PC do dono escolhe quem está na mira e pede. O servidor confere quem pediu, a classe, a espera, a distância (com 1 m de folga) e a parede, e guarda em `target_id` o número do PC de quem é curado. O `Synchronizer` manda esse valor a todos, e quem entra no meio já vê o raio. No fim, o recado `_rest` diz quanto tempo falta esperar, e cada PC conta o seu.
- **Só o servidor dá vida** (`Health.mend`), a cada passo da física.
- **O feixe** (`game/player/heal_beam.gd`, a classe `HealBeam`) é uma fita desenhada de novo a cada quadro, sempre virada para a câmera, que encurta a curva quando há uma parede na frente. Ele fica dentro do modelo do aparelho: um na frente da câmera do dono e outro na mão do corpo (`HeldGun`), para os colegas.
- **O quadradinho** (`game/ui/skill_icon.tscn`) recebe só quanto está escuro e se está em uso. As próximas classes colocam nele o seu desenho.
- **As marcas sobre os colegas** (`game/ui/ally_marks.gd`, a classe `AllyMarks`) são desenhadas na tela, e não no mundo: por isso aparecem através das paredes e continuam legíveis de longe. A vida já chegava a todos os PCs; só o `points` do `Healer`, quanto o raio curou, é novo na rede.
- **O nome sobre a cabeça** ignora o corte do que está escondido (`ignore_occlusion_culling`); sem isso, ele some atrás das paredes.

#### Barreira (RF-80)

- **O nó `Builder`** da `player.tscn` pertence ao servidor, como o `Healer`, e traz dentro dele a única `Barrier` daquele jogador, escondida até ser colocada. Por isso, não é preciso criar nem apagar nada pela rede, e qualquer mapa a recebe sem mudança.
- **O caminho pela rede:** o PC do dono mostra a prévia e pede um lugar. O servidor confere de novo tudo (quem pediu, a classe, a espera, a distância e se cabe) e guarda o lugar, a vida e o aviso de fim, que o `Synchronizer` manda a todos. Quem entra depois já a vê, e rachada.
- **O caminho dos zumbis:** o corpo dela entra no mapa de navegação, e só o pedaço (`WalkMap`) onde ela está é refeito, em segundo plano. Três ligações (`NavigationLink3D`) deixam um caminho caro através dela: a busca só o escolhe quando a volta é longa demais. O preço vai no `travel_cost`, por metro, porque o `enter_cost` não teve efeito no Godot 4.8.
- **O golpe** (`Zombie._barrier_ahead`): o zumbi bate na barreira que estiver a até 1 m no caminho que ele segue agora. É uma conta de geometria (`BarrierRules.crosses`), sem consulta à física.

#### Torreta (RF-80)

- **O mesmo nó `Builder`** cuida das duas habilidades que põem algo no chão: a classe do jogador diz se é a barreira ou a torreta. A prévia (`GhostLook`), o pedido ao servidor e a conferência do lugar (`Barrier.fits`, com o tamanho de cada uma) são os mesmos.
- **O servidor escolhe o alvo e atira:** a cada 0,2 s, procura o zumbi mais perto que uma bala alcança, com a mesma linha dos tiros dos jogadores (`ShotLine`). O dano passa pelo `Gun.hit` do Jobis, que já cuida do dinheiro e dos power-ups.
- **O que vai pela rede:** o `Synchronizer` manda o lugar, a mira (até 16 vezes por segundo), o aviso de fim e se ela está de pé. Cada tiro é uma mensagem que pode se perder sem problema: só mostra o clarão, a bala e o som.
- **Ela não tem corpo:** ninguém esbarra nela, então ela não fecha passagens nem muda o caminho dos zumbis.

#### Grito de guerra (RF-80)

- **O nó `Rally`** da `player.tscn` pertence ao servidor e existe em todos os jogadores, porque qualquer um pode receber o bônus; só o do Comercial responde ao Q.
- **O servidor decide quem recebe**, marca o `boosted` de cada um e o desliga no fim. O `Synchronizer` manda essa marca a todos, e uma mensagem recomeça a contagem dos 8 s em cada PC, que só serve para o símbolo.
- **O dano:** tudo o que um jogador faz a um zumbi passa pelo `Gun.hit`, e o bônus entra só ali. A exceção é a barra do Leitor a Laser, que cada PC enche por conta própria (`Overload`) e consulta a mesma marca.
- **O brilho dourado** é o mesmo shader do brilho azul das armas melhoradas (`UpgradeGlow`), com outra cor.

#### Nomes no código (X257)

Os nomes que o jogador vê mudaram na rodada 139, mas os do código continuam os primeiros (`Weapon.DAILY`, `DeployRules`, `Kind.NOT_FOUND`...), porque trocá-los mexeria em dezenas de arquivos sem mudar o jogo. A lista do que virou o quê está no começo do [03-mecanicas.md](03-mecanicas.md).

#### Armadilhas das regiões (RF-50)

- **Uma peça para qualquer mapa** (W50-Ok): a classe `Trap` (`game/world/trap.gd`), no grupo `traps`, com a origem no chão, embaixo do painel, e a frente no +Z. O nó `Area` diz onde ela age, e `area_size`, o tamanho desse lugar. Ela não conhece o posto.
- **Cada tipo estende a `Trap`** e só escreve duas coisas: `_work`, o que acontece com os zumbis (no servidor), e `_show_work`, o que se vê e ouve (em todos os PCs). A `FireTrap` é a primeira.
- **O estado** (livre, ligada ou recarregando) é um valor só, do servidor, que o `Synchronizer` envia quando muda e a quem entra no meio. O relógio fica só no servidor.
- **Comprar** (L15-A): o PC do dono pede (`_request_buy`), e o servidor confere quem pediu, se está em pé, a distância (com 0,5 m de folga), o estado e o dinheiro.
- **O dano do fogo** usa `Zombie.full_health`, a vida com que o zumbi nasceu, e chama `take_damage` direto: sem um jogador por trás, ninguém ganha dinheiro.
- **As labaredas** são cartões presos ao chão, desenhados de uma vez só, com a forma calculada pelo `flames.gdshader`. A luz varia devagar, sem piscar. O menu prepara o efeito antes, para o jogo não engasgar no primeiro fogo.
- **A lentidão do gás** (N267-A a N270-A): a cada quadro da física, a `GasTrap` chama `slow_down` em cada zumbi dentro da área, só no servidor. O zumbi que passa um quadro sem essa chamada volta ao normal sozinho: não há nada para desfazer quando ele sai, morre ou o gás acaba.
- **O som que atrai** (N271-A a N274-A) segue a mesma ideia: a cada quadro da física, a `LureTrap` chama `lure` em cada zumbi da área, só no servidor. Enquanto é chamado, o zumbi troca o alvo dado pela `Horde` por quem estiver a até 2 m ou, sem ninguém, pelo som. Sem as chamadas, vale de novo o alvo da `Horde`, que escolhe a cada 0,5 s.
- **A névoa branca** é de cada PC: a `Fog` pergunta à `GasTrap` quanto gás há na câmera (`gas_at`) e encurta a visão. De fora, o que se vê são nuvens no mesmo desenho da névoa rasteira. Num mapa sem o nó `Fog`, o gás funciona, mas só com as nuvens.
- **Partida nova:** a `Horde` chama `clear` em todas.

#### Puzzles das regiões (RF-51)

- **Uma peça para qualquer mapa** (W50-Ok): a classe `RegionPuzzle` (`game/world/region_puzzle.gd`), no grupo `region_puzzles`, guarda só se está resolvido e paga o prêmio. Cada puzzle a estende e chama `_solve`, no servidor. O número em `stop` liga o puzzle à luz da `BusStop`.
- **O gerador** (`FuelGenerator`) guarda, no servidor, duas listas com um item por galão: quem o carrega (`holders`) e onde ele está no chão (`places`). O `Synchronizer` as envia quando mudam e a quem entra no meio. Cada mudança cria uma lista nova: mexer na mesma lista não seria notado.
- **O galão nas mãos** é desenhado por cada PC, preso à câmera de quem carrega ou ao corpo dos outros. Nada disso passa pela rede.
- **Mãos ocupadas:** `Player.is_carrying` pergunta aos geradores do mapa se o jogador está na lista; o resto usa o mesmo caminho do café e do kit (`has_hands_busy`).
- **Pegar e soltar** são pedidos ao servidor, que confere quem pediu, se está em pé e a distância, com 0,5 m de folga. **Despejar** não tem pedido: o servidor já sabe quem está segurando o E (`reviving`, o mesmo de reanimar e reconstruir).
- **Os lugares dos galões** são nós comuns na cena da região, indicados em `spots`.
- **A sequência de luzes** (`LightSequence`) só existe no servidor: os outros PCs recebem a fase, a luz acesa agora e quantos acertos já foram, nunca a resposta. Apertar um painel é um pedido, e o servidor confere quem pediu, a distância e a fase. O piscar de cada aperto vai por um aviso a todos (`_show_press`).
- **Os painéis** (`SequencePanel`) são nós comuns na cena da região, indicados em `panels`, um de cada símbolo.
- **O cofre** (`CodeSafe`) guarda, no servidor, a senha, os lugares das etiquetas e os números digitados. A senha vai a todos os PCs, porque cada um desenha as etiquetas. Cada número é um pedido ao servidor, que confere quem pediu e a distância, e só ele compara com a senha.
- **As teclas de número** chegam ao cofre antes da arma (`_input` vem antes de `_unhandled_input`), e só enquanto o jogador está digitando.
- **O armário de rede** (`InternetRack`) também é um `RegionPuzzle`, com outro prêmio (`_reward`). Ele acha os outros puzzles pelo grupo e só funciona com todos resolvidos; num mapa sem nenhum, funciona logo. O nome ao lado de cada luz vem de `part`, no puzzle.
- **As teclas do QTE** são sorteadas no servidor, que manda a tecla e o número da vez (`turn`). O PC de quem aperta responde com esse número, então uma resposta atrasada não conta para a tecla seguinte. O servidor espera 0,25 s a mais que o 1,5 s mostrado, por causa do caminho pela rede.
- **O gato guia** (`GuideCat`) é um só, na cena principal, e não conhece o mapa. Cada `RegionPuzzle` responde três perguntas: onde estão as próximas pistas (`clues`), quanto já andou (`steps`) e quanto tempo o gato fica em cada pista (`clue_time`). Um puzzle novo só precisa responder a elas.
- **O caminho do gato** sai do mapa de caminhos dos zumbis, que só existe no servidor, e é refeito a cada segundo, porque uma porta pode abrir. Os outros PCs recebem o lugar, o giro e o que ele está fazendo, só quando mudam, até 20 vezes por segundo, e cada um suaviza o movimento.
- **A aparência do gato** (`GuideCatBody`, com o `cat_soul.gdshader`) brilha sem nenhuma luz na cena, por causa do limite de 8 luzes por peça.
- **O fantasma do Fabiano** (`FabianoGhost`) também é um só, na cena principal, e não conhece o mapa. O servidor sorteia um jogador e até 40 lugares à frente dele, e fica com o primeiro que tem chão, está no mesmo andar e à vista. Os outros PCs só recebem o lugar e se ele está lá; aparecer, sumir, o som e o olhar são feitos em cada PC. A pose é feita por código (`FabianoBody`), e nada nele tem colisão.
- **O puzzle secreto** (`KeepsakeBox`) também não conhece o mapa: acha pelos grupos o armário de rede, os lugares (`KeepsakePlace`) e as telas (`ClueScreen`). Um mapa novo só precisa de 3 ou mais lugares, cada um com um número diferente. Não é um `RegionPuzzle`: não acende luz de parada, não paga prêmio e o gato não o segue.
- **O que vai pela rede no puzzle secreto** são três listas, uma posição para cada objeto: o lugar sorteado, onde ele está no chão e quem o tem. Vazias, a internet ainda não voltou. Telas, ícones, luzes e sons saem delas em cada PC, por isso quem entra no meio da partida vê tudo certo.
- **O cerco** (`Siege`) também não conhece o mapa: só precisa da caixa e do raio da cerca. O servidor decide a fase e os segundos, que são tudo o que vai pela rede, além de um aviso para cada raio. A `Horde` escuta três sinais dele (começou, venceu, abriu), guarda a fila da onda e, enquanto isso, sorteia lugares só dentro do círculo.
- **A parede do cerco** fica fora do mapa de caminhos dos zumbis: quem está dentro nunca precisa dar a volta nela, e as trilhas continuam abertas para eles depois.
- **A luta contra o Fabiano** (`BossFight`) é outra cena, que o cerco recebe em `fight`. Sem ela, o cerco só abre a cerca no fim. O servidor decide tudo: por onde ele anda, os golpes e o dano. Pela rede vão a vida, a fase, o escudo, as caixas, o lugar, o giro e o que ele está fazendo; cada golpe com aviso no chão manda também uma mensagem, e o círculo é desenhado em cada PC.
- **A fuga** (`Escape`) começa quando a luta avisa que o Fabiano caiu (`fell`). Enquanto ela dirige, o ônibus (`Bus.charter`) segue o lugar que ela diz, no lugar da volta pelas paradas. Como na viagem comum, cada PC move o ônibus sozinho, e o servidor manda só a etapa, a parada de onde ele saiu e o relógio, 4 vezes por segundo. Quem entra no meio vê tudo no lugar certo, também o milho amassado.
- **Os números da vitória** (`Tally`) são contados no servidor, em cada jogador, e só vão pela rede uma vez, com a tela de vitória. O `GameOver` mostra as duas telas: o fim de jogo e a vitória.
- **O que as armas acertam** é um `Zombie` ou um `ShotTarget`. O segundo só avisa quanto levou, e quem é dono dele decide o resto. Um alvo novo não precisa mexer nas armas.
- **O milho não é uma parede:** `Corn.hides` diz se há plantas entre dois pontos, para o fantasma não aparecer atrás delas.
- **As luzes que voltam** (`InternetLights`) são do mapa, não do armário. As paredes do escritório são uma peça só, e o renderizador Compatibility põe até 8 luzes em cada peça: por isso as luzes fracas se apagam quando as novas acendem.
- **As lojas** são indicadas em `shops`, que vem antes do cofre no mapa; os lugares das etiquetas de cada uma vêm de `Shop.tag_place`. Cada loja sorteia os preços comuns pelo seu número, então são iguais em todos os PCs sem passar pela rede.
- **Cada loja esconde o que está atrás dela** (`OccluderInstance3D`), e os preços só são desenhados a até 22 m. O telhado fica abaixo de `OpenArea.ROOF_HEIGHT`, para nenhum zumbi nascer dentro.
- **O tamanho da clareira** de cada parada vem de `CornRules.clearing`: a do centro comercial tem 5 m a mais de cada lado e no fundo. A névoa e a neblina seguem a mesma conta.

#### Power-ups (PES-33, F21-A, L19-A, L20-A)

- **A fábrica dos power-ups:** o nó `PowerUps` (`game/world/power_ups.gd`, no grupo `power_ups`) e o `PowerUpSpawner`, na partida, funcionam como a fábrica das armas do chão. O servidor manda a todos os PCs um pacotinho com o tipo e o lugar, e cada PC monta o cubo (`game/world/power_up.tscn`, a classe `PowerUp`, no grupo `power_ups_on_floor`). O giro e o piscar são de cada PC. O tempo de 30 s é contado só no servidor, que apaga o cubo no fim. As contas (chance, limite por onda, sorteio, distância, pagamento, dano, piscar e textos) ficam em `game/core/power_up_rules.gd` (`PowerUpRules`), com testes.
- **Quando cai:** quem mata um zumbi com tiro ou faca é a `Gun`, no servidor (`_hit`). Depois de um abate, ela avisa o `PowerUps.on_kill`, que sorteia se cai e qual. Um zumbi que ainda tem entrada (`Zombie.entry`) está no pátio e não deixa nada (W17-A). O `PowerUps` conta quantos caíram na onda e zera a conta quando o diretor avisa que a onda mudou (`Horde.wave_changed`).
- **Pegar** (K16-A): a cada quadro, o servidor confere se algum jogador em pé está a até 1 m de um cubo, pela posição que já chega do dono. O PC não pede nada. O primeiro que o servidor encontrar leva.
- **Os efeitos** são aplicados pelo servidor:
  - **Formatar:** dá aos zumbis vivos um dano igual à vida deles. Esse dano não passa pela `Gun`, então não paga abate nem deixa power-up.
  - **Hotfix:** usa o `Barricade.restore` de cada barricada.
  - **Backup:** a `Gun` de cada jogador manda ao dono o recado "encha as armas" (`fill_up`, com `_refill_from_server`), porque a munição fica no PC do dono (L12-A).
  - **PLR em Dobro e Overclock:** o servidor guarda quanto falta de cada um. A `Gun` pergunta antes de cada acerto (`PowerUps.doubled` e `PowerUps.overclock`), e o diretor pergunta antes de pagar uma tábua.
  - **Fotografia** (PES-61): todos os PCs sabem que ela está valendo (`PowerUps.photo_on`). No servidor, o zumbi para de andar, de atacar e de queimar o pavio, e o diretor não cria zumbis; em cada PC, a animação do zumbi para no quadro em que está (`Zombie.is_still`). O `PhotoLook` baixa a saturação do ambiente do mapa, um ajuste de cor que já estava ligado, então não pesa nos PCs fracos.
  - **Café** (PES-61): as armas são contadas no PC do dono, então cada PC pergunta `PowerUps.coffee_on` e acelera o tempo entre os tiros, a recarga, a carga do Deploy e a barra da Deadline.
- **O carteiro dos contadores** (`PowerUps/Synchronizer`, L20-A) manda do servidor para todos, só quando mudam, os segundos inteiros que faltam (`double_seconds`, `overclock_seconds`, `photo_seconds` e `coffee_seconds`). Na Fotografia, cada PC conta entre um segundo e outro (`photo_left`), para a cor voltar sem degraus. Quem entra no meio da partida já recebe os valores.
- **O aviso:** quando alguém pega, o servidor manda a todos o recado `_announce` com o nome de quem pegou e o tipo, que também toca o som do power-up. A tela dos power-ups (`game/ui/power_up_hud.tscn`) mostra o ícone de cada um, com os segundos, e o piscar branco do Formatar (H53-A). Ela fica abaixo dos menus e não aparece no servidor dedicado.
- **Nova partida** (N56-Ok): o diretor (`Horde`) limpa os power-ups (`PowerUps.clear`), junto com a caixa, as portas, as tábuas e as armas do chão.

#### Zumbi animado (PES-34, X16-Ok, L21-Ok)

- **O arquivo** (X17-A, X35-Ok, X40-A): `assets/zombie/zombie.glb`, gerado na Meshy e reduzido pelo agente (texturas de 1024 px em WebP, 1,6 MB). O Godot extrai as texturas ao importar (`zombie_Image_*.webp`); os `.import` vão junto no git. Em `assets/zombie/meshy/`, fora do git (`.gitignore`), fica só o original do zumbi, com as texturas de 4096 px, para reduzir de novo se preciso (X58-B); um arquivo vazio `.gdignore` faz o Godot não importar a pasta (X58b-A).
- **A cena** (`game/zombie/zombie.tscn`): o modelo (`Model`, desde a PES-41 montado pelo `ZombieBody`) entra no lugar da cápsula verde, virado 180° (o arquivo vem olhando para +Z, e a frente de um nó do Godot é −Z) e na escala de 1,8 m (X42-A). O nó `Pivot` da inclinação antiga saiu.
- **A animação é de cada PC** (L21-Ok): a cada quadro, o zumbi calcula a velocidade que vê (`ZombieRules.average_speed`) e pergunta qual clipe mostrar (`ZombieRules.clip`): morto, golpe (por 1 s depois de `attacks` mudar), correr (acima do `run_from` do tipo), andar ou parado. O andar e o correr tocam mais rápido ou mais devagar, de 0,5× a 2,5×, para acompanhar o passo (`ZombieRules.play_speed`). A velocidade vem da onda e só o servidor a usa (`Zombie.speed`): os outros PCs veem o movimento. Só troca o clipe quando a resposta muda, com mistura de 0,25 s (N109-A). O golpe repetido também mistura: o `seek` depois do `play_section` só o recomeça. O andar repete só o trecho de 0,23 a 1,80 s (`play_section`), em que o fim bate com o começo (X49); o golpe, só de 0 a 1 s (X45-B). As regras têm testes.
- **Andar no lugar** (X59-A): o clipe de andar leva o quadril 19 cm para frente no trecho (*root motion*), e cada repetição voltava o corpo de uma vez. Ao montar o zumbi, o código desconta esse avanço das chaves de posição do quadril, aos poucos ao longo do trecho (`ZombieRules.walk_drift`), só no sentido do chão: o sobe e desce do passo fica. O clipe é o mesmo para todos os zumbis; o primeiro o corrige, e os seguintes não acham mais avanço para tirar.
- **Arrancar tábua conta como golpe** (N58-A): a cada tábua, o zumbi soma 1 em `attacks`, e todos os PCs mostram o golpe.
- **O "morto" na rede** (N57-B, L21-Ok): o carteiro do zumbi manda `dead` **só quando muda**, como os golpes. Em cada PC, o morto desliga as formas do corpo e da cabeça (nada esbarra nele e nenhum tiro o vê) e solta o corpo mole.
- **O corpo mole** (*ragdoll*, X239-Ok): o `Ragdoll` (`game/zombie/ragdoll.gd`) é outro `SkeletonModifier3D`. Ele parte da pose em que o zumbi estava e move 15 pontos do corpo, ligados por hastes que não esticam, com a gravidade, o chão e as paredes; os ossos seguem os pontos. As contas ficam em `game/core/limp_body.gd` (`LimpBody`), com testes. São nossas, e não os corpos físicos do Godot, para ficarem leves nos PCs fracos: cerca de 0,15 ms por corpo a cada passo da física, no PC de desenvolvimento. Com mais de 8 corpos caindo ao mesmo tempo, cada um faz menos contas. O corpo para de calcular quando fica parado por 0,3 s ou depois de 2,5 s.
- **O corpo mole é de cada PC:** nada dele passa pela rede, então o mesmo zumbi pode cair um pouco diferente em cada tela. Não muda o jogo, porque o morto não esbarra em nada.
- **Os olhos** (X240-Ok): o `ZombieEyes` põe dois brilhos pequenos no rosto, numa malha só por tipo de zumbi, sem luz de verdade, que pesaria nos PCs fracos. Eles apagam na morte.
- **A cabeça que leva tiro** (X52-A, X53-A): um nó `Head` (uma `Area3D`, uma "área" que não empurra nada) com uma esfera de 15 cm, na camada 3 (zumbis). A cada quadro, cada PC a põe no meio da cabeça da animação, entre os ossos `Head` e `head_end`. O tiro passa a enxergar áreas (`collide_with_areas`): acertar a área vale cabeça, acertar o corpo vale corpo (`Zombie.hit_by` e `Zombie.is_head`). O servidor decide com a animação dele; a do PC de quem atira só desenha o "x". A decisão falava num `BoneAttachment3D` (um nó preso ao osso), mas o esqueleto do arquivo tem escala de 0,01, e uma forma de colisão dentro dele encolheria junto; por isso o código copia a posição do osso. Desde a PES-65, ele a copia no sinal `skeleton_updated`, para a área acompanhar também o balanço de um tiro (N132-A).
- **A reação ao tiro** (RF-58, PES-65) é um `Flinch` (`game/zombie/flinch.gd`), um `SkeletonModifier3D`: uma peça que o Godot chama depois da animação e antes de desenhar, para mexer nos ossos por cima dela. O zumbi a põe no esqueleto ao ser montado, e ela só trabalha enquanto algo balança.
  - **O servidor decide a parte** (N111-A): na esfera da cabeça, é a cabeça. No corpo, é o membro mais perto da linha do tiro (`FlinchRules.closest_limb`), porque a cápsula que leva tiro é mais larga que o corpo, e o ponto do acerto não diz qual foi.
  - **O recado** é o `flinch` do zumbi: um por tiro e por zumbi, com a lista das partes e a direção. Quem atira também espera por ele (L26-A).
  - **O giro** acontece no osso de cima da parte: `Spine` (tronco), `Neck` (cabeça), `UpperArm` ou `UpperLeg`; o que está pendurado nele vai junto. O tronco e a cabeça sempre tombam para trás, porque o zumbi anda curvado, e pela linha do pescoço o tiro abaixaria a cabeça.
  - **As contas** ficam em `game/core/flinch_rules.gd`, com testes.
  - Os ossos só têm o balanço durante o sinal `skeleton_updated`; fora dele, o Godot devolve a pose da animação.
- **O corpo que leva tiro** (X56-A): a cápsula vai do chão até 1,45 m. É a mesma forma que esbarra nas paredes e nas Bias.
- A faca continua achando o zumbi pela cápsula do corpo, sem a cabeça (G19-B: sem bônus na cabeça).

#### Personagens 3D (PES-35, X16-Ok, L16-Ok)

- **Os arquivos** (X68-A): como o zumbi, cada personagem tem a cópia reduzida em `assets/characters/<nome>.glb` (texturas de 1024 px em WebP), no git, e o original em `assets/characters/meshy/`, fora do git e com `.gdignore`. Os 4 personagens têm modelo, cada um num PR pequeno (N64-A): o Jobis (`jobis.glb`, 4,6 MB), a Bia (`bia.glb`, 2,6 MB), o João (`joao.glb`, 2,5 MB, sem acento no nome do arquivo) e o Coronel (`coronel.glb`, 2,5 MB). Os três últimos têm só os clipes usados.
- **O corpo é um nó da Bia** (`Character`, a classe `CharacterModel` em `game/player/character_model.gd`). A lista `CharacterModel.MODELS` diz quais personagens já têm modelo, pelo número da lista `PlayerRules.CHARACTERS`, e guarda de cada um o arquivo, a altura do personagem (N67-A), a altura do modelo no arquivo e os nomes de clipe que mudam (o parado da Bia, do João e do Coronel se chama `Idle`). Quem tem modelo perde a cápsula; quem não tem fica com a cápsula da cor da vaga.
- **Só os outros veem o corpo** (X63-A): o PC do dono nem monta o modelo, e o dono continua vendo só a arma da câmera.
- **O modelo na cena:** virado 180° (o arquivo olha para +Z) e na escala da altura do personagem (X60-A, N67-A). A cápsula de colisão (1,8 m) e a câmera (1,6 m) são as mesmas para todos; a cabeça do Coronel (1,84 m) passa 4 cm da cápsula, o que não muda nada, porque os tiros não acertam jogadores.
- **A animação é de cada PC** (L16-Ok, N65-A), sem nada novo na rede: a cada quadro, o corpo calcula o movimento que vê pela posição, tira a média (`CharacterRules.average`: 0,2 s no chão, 0,05 s para cima e para baixo, senão o pulo nunca chegaria ao limite) e pergunta qual clipe mostrar (`CharacterRules.clip`). A ordem é: caída; pulo (subindo ou descendo a mais de 4 m/s, e até o clipe acabar); agachado, parado ou andando; parado; andar para trás; correr (para a frente, a mais de 6,5 m/s); andar. Andar para os lados usa o andar para a frente (X70b-A). As regras têm testes.
- **Os clipes do Jobis** (N61-Ok): parado `Idle_02`; andar `Walking`; andar para trás o mesmo `Walking`, tocado ao contrário (X72-A); correr `Running`; pulo `Jump_Over_Obstacle_2`; caída `SideLying_Reach_Help`, inteiro e repetindo; andar agachado `Cautious_Crouch_Walk_Forward`; agachado parado o primeiro quadro dele, congelado (N62-A). A troca de clipe mistura os dois por 0,15 s. A Bia, o João e o Coronel usam os mesmos clipes; só o parado se chama `Idle`.
- **Velocidade dos clipes** (N63-C): os clipes de andar, correr e andar agachado aceleram até o passo do jogo (`CharacterRules.play_speed`), entre 0,5× e 2,5×. Os passos foram medidos no Jobis e valem para todos: os da Bia são uns 4% menores, o que não aparece. Acima disso, os pés escorregam um pouco. O pulo toca inteiro no tempo de um pulo do chão (0,66 s).
- **Andar no lugar** (X59-A, como o zumbi): o andar agachado leva o quadril para frente no clipe, e o pulo o leva 3,1 m para frente e 0,4 m para cima. Ao montar o corpo, o código desconta esse avanço do quadril (`CharacterRules.clip_drift`) e, no pulo, também a subida (`CharacterRules.clip_rise`): o jogador já sobe sozinho, e só as pernas dobram.
- **A etiqueta sobre a cabeça** (N66-A, N68-A): na cor da vaga e vermelha na caída. Com modelo, mostra só o nome; com cápsula, "Nome · Personagem".

#### Arma na mão dos colegas (PES-36, X21-A, L24-B)

- **O nó `Hand`** (`game/player/hand.tscn`, a classe `Hand`) guarda o que cada jogador tem na mão (`held`): uma arma de `WeaponRules.Weapon` ou a faca (`KnifeRules.HELD`). Ele pertence ao servidor, como a vida e a carteira.
- **O caminho pela rede** (L24-B): a `Gun` do dono avisa o `Hand` a cada troca. O recado `_report_held` vai ao servidor só quando muda. O servidor confere se veio do dono e se ela tem essa arma (`KnifeRules.can_hold`), e o carteiro (`Hand/Synchronizer`) manda a todos. Quem entra com a partida rolando já recebe o valor atual. Numa partida nova, o servidor volta a mão para a pistola.
- **O clarão** (N70-A): ao receber um tiro, o servidor avisa os outros PCs (`_see_shot`), menos o de quem atirou, que já mostrou o seu. O recado não é reenviado se se perder (`unreliable`): perder um clarão não muda nada no jogo.
- **O braço levantado** (X81-C): a cena `game/player/held_gun.tscn` (a classe `HeldGun`) entra no corpo quando ele é montado. Um `TwoBoneIK3D` do Godot dobra o ombro e o cotovelo direitos para a mão alcançar um ponto à frente do peito, por cima de qualquer clipe. É a *cinemática inversa*: em vez de girar cada osso, diz-se onde a mão deve chegar. O ponto acompanha o peito do clipe, então o braço vai junto no agachado, no pulo e na caída, e muda de tamanho com a altura do personagem.
- **A arma acompanha o osso da mão** (`RightHand`), depois de o braço ser levantado (o sinal `skeleton_updated`), e aponta sempre para a frente do jogador. A inclinação da câmera não vai pela rede.

#### Papéis dos tiros (PES-36, N79-A, X94-A)

- **Cada PC desenha os seus:** o nó `Papers` (`game/world/papers.gd`, no grupo `papers`) cria os post-its da Sprint (`game/world/post_it.gd`, a classe `PostIt`) e as bolinhas da Daily (`game/world/paper_ball.gd`, a classe `PaperBall`). Eles não são enviados pela rede um a um. As contas ficam em `game/core/`, com testes: `paper_rules.gd` (o que os dois dividem: voo, sumiço e limite), `post_it_rules.gd` (cor e giro) e `paper_ball_rules.gd` (os quiques). O servidor dedicado não cria nenhum.
- **O caminho pela rede:** o dono solta os seus na hora do tiro. Ao receber o tiro, o servidor manda aos outros PCs a arma, a origem e as direções (`_see_lines`, no `Hand`), no lugar do recado do clarão e também sem reenvio. Com as mesmas linhas, cada PC chega aos mesmos pontos na parede. A cor e o ângulo do post-it e a direção do primeiro quique são calculados a partir da direção do tiro, então também saem iguais sem ir pela rede.
- **As bolinhas quicam sem a física do Godot** (N81-A): o código soma a gravidade e traça uma linha curta até o próximo passo; se ela bate no mapa, a bolinha quica mais devagar, até parar no chão. É mais leve que 200 corpos físicos. O lugar exato onde cada uma para pode variar um pouco entre os PCs. No zumbi, o ponto pode variar um pouco, porque cada PC vê o zumbi com um pequeno atraso.
- **O post-it gruda sem virar filho:** ele guarda o lugar dele em relação ao que acertou e se reposiciona a cada quadro. Assim ele se move junto com uma porta que abre, sem entrar no mapa de caminhos. Se o que ele acertou some, ele some também.
- **O post-it no zumbi** (N78-A): ele acompanha o osso mais próximo do ponto do tiro, a no máximo 15 cm dele. Seguindo só a posição do zumbi, ele ficaria flutuando quando o corpo cai. Ele lê o osso no sinal `skeleton_updated`, para acompanhar também o balanço de um tiro.

#### Armas de bala (RF-77, G46-A)

- **As balas seguem o caminho dos papéis:** o nó `Bullets` (`game/world/bullets.gd`, no grupo `bullets`) desenha o risco e a faísca em cada PC, com as linhas que o tiro já manda (`_see_lines`). Nada novo passa pela rede. As contas (que armas têm bala, onde o risco está, quanto dura) ficam em `game/core/bullet_rules.gd`, com testes.
- **Quem dá o dano continua sendo o servidor**, na hora do tiro. O risco, a 220 m/s, é só visual.
- **O jeito de cada arma** (o som do tiro e da recarga, o volume e o coice) fica em `game/player/gun_feel.gd` (`GunFeel`), usado na mão do dono e na dos colegas.
- **O clarão** (`game/player/models/muzzle_flash.tscn`) não tem luz própria: cada peça do mapa aceita só 8 luzes. O menu desenha o clarão, o risco e a faísca uma vez, para o primeiro tiro da partida não travar.
- **A linha do tiro** fica em `game/player/shot_line.gd` (`ShotLine`): o servidor segue a linha até a parede e devolve quem ela acertou. Quase toda arma para no primeiro zumbi; a flecha do Ferrão passa por até 3 (`WeaponRules.targets`).
- **A flecha** (`game/world/arrow.gd`, a classe `Arrow`) é só visual, como o risco da bala, e sai do mesmo nó `Bullets`.
- **A granada** é a única que não acerta na hora. O nó `Grenades` (`game/world/grenades.gd`, no grupo `grenades`) guarda as que estão no ar: o servidor segue a de verdade, passo a passo, e cada PC desenha a sua a partir do tiro. Quando ela bate, o servidor calcula o dano e avisa todos do lugar da explosão (`_explode`), que cada PC desenha (`game/world/explosion.gd`). As contas do arco e do dano ficam em `game/core/grenade_rules.gd`, com testes.
- **A luneta** é um desenho por cima da tela (`game/player/scope.gdshader`), e a aproximação muda só o campo de visão da câmera.
- **O aquecimento do menu** desenha também a granada e a explosão, sem som.
- **Os modelos são feitos por código:** `game/dev/weapons/build_weapons.gd` tem o desenho de cada arma, em milímetros, e `solid_builder.gd` transforma os desenhos em malhas. O resultado vai para `assets/weapons/*.res`, e o gerador fica fora do `.exe`. Para refazer: `godot --headless --path . -s res://game/dev/weapons/build_weapons.gd`.

### Sons (M5, PES-60)

- **Os arquivos** ficam em `assets/sounds/`, em `.ogg` (X141-A). As prévias do Freesound baixadas para os testes ficam em `assets/sounds/test/`, fora do git (`.gitignore`) e fora do Godot (um arquivo `.gdignore` vazio na pasta).
- **Os sons da própria arma** são nós `AudioStreamPlayer` (sem posição) dentro da `Gun` (`Gun/Sounds`): `Shot`, `Reload`, `DryFire`, `Swing` e `Hit`. Só o PC do dono os toca, junto com o tiro, a recarga e o golpe dele. O tiro troca de arquivo conforme a arma (`GunFeel.SHOTS`) e toca até 10 ao mesmo tempo, para a Sprint.
- **Os tiros dos colegas** usam um `AudioStreamPlayer3D` dentro da `HeldGun` (`ShotSound`), com alcance de 40 m (N101-A). Ele toca nos mesmos recados que já mostram o clarão e os papéis (`shot_seen` e `lines_seen`, do `Hand`), então nada novo passa pela rede (L25-A).
- **O clique sem munição** segue `WeaponRules.dry_fires`: pente e reserva vazios. Com reserva, o clique recarrega, como antes.
- **As regras dos sons dos zumbis e dos jogadores** ficam em `game/core/sound_rules.gd` (`SoundRules`), com testes: a espera entre gemidos, o limite de gemidos, os alcances, o que é um dano, uma queda e uma reanimação, quando o coração bate e quando há passos.
- **Os sons do zumbi** são dois `AudioStreamPlayer3D` na cabeça do zumbi: `Moan`, o gemido de tempos em tempos, e `Voice`, o rosnado e o gemido final (um corta o outro). Todo PC toca os seus: o gemido pelo relógio de cada zumbi, o rosnado quando `attacks` muda e o gemido final quando `dead` vira verdadeiro (L25-A). Para o limite de 6 gemidos (N103-A), os zumbis ficam no grupo `zombies`, e quem vai gemer conta quantos estão gemendo.
- **Os sons do jogador** ficam no nó `Sounds` da `player.tscn` (`game/player/player_sounds.gd`): `Hit`, `Fall`, `Revive` e `Step`, em 3D, e `Heartbeat`, sem posição, que só toca no PC do dono. No PC do dono, os 3D tocam sem lado (`panning_strength` 0). A pancada vem do sinal `hurt` da `Health`, que avisa quando a vida baixa; o cair e o reanimado vêm do `state_changed`. Os passos são contados como as animações dos colegas: pela distância andada sobre o chão (no ônibus, sobre o piso dele), em todo PC.
- **As regras dos sons do mundo e das ondas** ficam em `game/core/world_sound_rules.gd` (`WorldSoundRules`), com testes: o alcance de 25 m, quando o suspense começa, o que é o fim de uma onda, a velocidade da roleta e o som de cada mudança das tábuas.
- **As ondas** tocam no nó `WaveSounds` da `main.tscn` (`game/zombie/wave_sounds.gd`), sem posição: `Suspense`, no volume "Efeitos", quando os segundos da pausa chegam a 8 (o ápice do arquivo fica nos 8 s, junto com o começo da onda), e `WaveEnd`, no volume "Música", quando a onda sobe 1. Os dois vêm do que o carteiro da horda já manda (`wave` e `pause_seconds`). Uma partida nova (onda volta a 1) e um PC que acabou de entrar (a onda vem de 0) não contam como fim de onda.
- **A porta, a caixa e as tábuas** têm um `AudioStreamPlayer3D` cada (`Sound` na porta e na barricada, `Roll` na caixa), com alcance de 25 m. Todo PC toca a partir do valor que já chega: a porta quando `opened` vira verdadeiro com animação, a caixa enquanto `state` é o sorteio (a velocidade cai no último segundo), e a barricada quando `boards` muda de 1 em 1. Como na porta, a barricada fica muda no primeiro segundo depois de entrar, quando chega o estado da partida.
- **O power-up pegado** toca no nó `PowerUps/PickedSound` (a Fotografia e o Café, no `PhotoSound` e no `CoffeeSound`), no mesmo recado que já mostra o nome dele a todos (`_announce`).
- **O abate** é o único som com recado novo (X161-A): na `Gun`, quando um tiro ou golpe mata (`_hit`), o servidor chama `_kill_from_server` só no PC do dono, que toca `Gun/Sounds/Kill` e mostra a caveira (`_show_kill`, H33-A). Se o dono é o próprio servidor, faz isso direto. A marca de acerto (`Hud/HitMark`) é um `Control` no centro da tela com duas linhas (`ColorRect`) giradas 45° para cada lado; `_size_mark` muda o comprimento delas e as mantém centradas no meio da mira (H31-A). A caveira (`Hud/KillMark`) é um `TextureRect` com o ícone `assets/ui/skull.svg`, desenhado depois da cruz e da marca de acerto, para ficar por cima das duas (H38-B, H41-A). O SVG é importado com escala 0,125 (64 px, o maior tamanho em que ela aparece). As regras puras da animação ficam em `game/core/kill_mark_rules.gd` (`KillMarkRules`): o tamanho e a opacidade a cada momento, pelo tempo desde o abate (H40-B). O gemido final do zumbi toca 6 dB mais baixo (`SoundRules.DEATH_DB`, X172-A).
- **A compra** toca no PC de quem compra, na hora do E, se o dinheiro dá (N120-A): `Wallet.ring_up()`, chamado pela porta, pela arma da parede e pela caixa, que toca `Wallet/PurchaseSound`.
- **O trovão** toca no nó `Thunder` da `storm.tscn`, um `AudioStreamPlayer3D` do lado de fora da varanda, sem limite de distância. O servidor sorteia o atraso (`StormRules.thunder_delay`) e qual dos três trovões, e manda os dois no aviso do relâmpago que já existia (`_strike`). Cada PC conta o atraso e toca (N122-A, a segunda exceção à L25-A).
- **A chuva** (`Rain`, no `office_map.tscn`) são três `AudioStreamPlayer3D` ao longo da varanda, com o mesmo arquivo em loop. Cada um começa num momento diferente (`StormRules.rain_start`), para não soar como um só. O alcance é de 25 m, em `StormRules`. Cada PC toca a sua, sem nada na rede.
- **O clique da lanterna** toca no nó `Click` da `flashlight.tscn`, quando `on` muda; esse valor já chegava aos colegas. `FlashlightRules.clicks` deixa a lanterna dos colegas muda no primeiro segundo depois de entrar, quando chega o estado da partida. Para o dono, toca sem lado.
- **O clique dos menus** é o autoload `ClickSounds`: ele vê cada nó que entra no jogo e, se for um botão (`BaseButton`), toca quando ele é apertado. Assim, um botão novo já nasce com som. Por ficar fora das cenas, o clique não é cortado quando a partida fecha.
- **A música do menu** toca no nó `MenuMusic` da `main.tscn`, no canal `Music`. Quando a partida começa, a `main.gd` baixa o volume até zero em 1 s e para a música (N125-A). Voltar ao menu recarrega a cena, e a música começa de novo.
- **No servidor dedicado sem janela**, nada disso se ouve; no dedicado com janela, a música some do mesmo jeito.

### Ônibus e cidade (PES-48, PES-67)

- **A cidade** é a cena `game/world/city.tscn`: o descampado (`field.gd`), a estrada (`road.gd`), as três regiões (`gas_station.tscn`, `data_center.tscn` e `mall.tscn`, todas sobre o mesmo chão, `region_ground.tscn`) e o ônibus. A primeira parada é do mapa que recebe a cidade: hoje, a rua do escritório. Tudo se acha por grupo (W50-Ok).
- **A rota é uma lista de cantos** (W72-A): a `BusRoute` (`game/core/bus_route.gd`) guarda os cantos do laço, o raio da curva em cada um e onde ficam as paradas. Para mudar o desenho, basta mudar essas três listas: a estrada e os postes se refazem sozinhos ao abrir o jogo. Só o lugar das regiões na `city.tscn` é escrito à mão, e um teste avisa se alguma sair da sua parada.
- **O descampado** (W63-A) é o `Field`, feito por código a partir de dois retângulos: o terreno e o vão da primeira parada. Ele cria o chão, o limite do mapa, os pedaços do mapa de caminhos e as áreas de onde os zumbis saem do chão. O desenho do chão fica 3 cm abaixo dos pisos das regiões, para as duas imagens não piscarem uma sobre a outra. A colisão é uma peça só, na altura certa. O limite do mapa é a `FieldEdge`: a cerca e o barranco são só desenho, e quem segura todo mundo é uma parede invisível de 6 m.
- **O milharal** (W76-A) é a peça `Corn`. A `CornRules` divide o terreno em quadrados de 1 m e diz em quais o milho cresce, com testes. O milho não tem colisão, por isso não atrasa ninguém nem segura tiros (N247-A, N248-A).
- **O milho é leve para PCs fracos:** todos os pedaços usam as mesmas malhas, desenhadas de uma vez só pela placa de vídeo. De perto são plantas inteiras, em pedaços de 6 m, para sobrar pouco fora da tela; de 20 a 52 m, tufos mais simples; daí até 150 m, só uma faixa. Com o jogador bem dentro do milharal, o milho distante nem é desenhado, porque não daria para vê-lo.
- **O balanço e o farfalhar não passam pela rede:** cada PC já sabe onde estão os jogadores e os zumbis, e calcula os seus. As plantas dobram perto de até 16 corpos, e até 5 deles farfalham ao mesmo tempo. As que ficam em cima de um corpo se amassam, para as folhas não taparem a câmera.
- **A torre** (W75-A) é a cena `power_tower.tscn`. A `TowerRules` diz onde ela fica e por onde passam as trilhas, e a `CornRules` usa essas contas para não plantar milho ali. Testes conferem que as trilhas não cruzam a estrada e que a cerca abre uma vez para cada uma.
- **A torre aparece de todo o mapa,** embora a câmera só enxergue até 150 m. De longe, a imagem dela é trazida para 130 m do jogador e encolhida na mesma medida: na tela, o tamanho é o mesmo. As colisões e o som não saem do lugar.
- **A cerca de arame** segura os jogadores, mas não os tiros (camada `player_blockers`), e os zumbis dão a volta por ela, porque ela entra no mapa de caminhos.
- **A luz e o som da torre não passam pela rede.** A luz pisca uma vez a cada 2 s e, com "Luz piscando" desligada nas opções, fica acesa direto.
- **A estrada de terra e o túnel** (W80-A, W81-A) têm o lugar na `RoadRules`, em metros ao longo da rota. A `Road` usa essas contas para trocar o asfalto por terra e pular os postes, e a `CornRules`, para não plantar milho no túnel. Um teste confere que o túnel da cidade está no lugar que a regra diz.
- **Os zumbis não nascem sob um teto** (N250-A): a `OpenArea` olha de baixo para cima e de cima para baixo. Só de baixo não basta, porque de dentro de um bloco maciço, como o morro do túnel, o raio não enxerga a face de fora.
- **Os lugares da beira da estrada** (W107-A) têm o ponto na `RoadsideRules`, e a `Roadside` os coloca lá ao abrir o mapa. A `CornRules` e a `FogRules` usam a mesma conta para tirar o milho e afinar a névoa. São só cenário: nada passa pela rede, e o balanço dos pedalinhos é de cada PC.
- **Nenhum zumbi nasce na água nem dentro da igreja:** o mapa de caminhos continua tendo chão embaixo de um bloco maciço. No lago, um `NavigationObstacle3D` tira esse chão. Na igreja, a parte maciça fica abaixo de `OpenArea.ROOF_HEIGHT`, para contar como teto.
- **A sujeira** (W83-A) cai nos mesmos lugares em todos os PCs, porque o sorteio usa sempre a mesma semente. O que é só visual vira uma malha por trecho de 30 m, desenhada de uma vez. As 24 latas são `Prop`, como as cadeiras: só o servidor as move, e os outros PCs recebem o lugar.
- **As lâmpadas que falham não passam pela rede** (W84-A): cada PC sorteia as suas. Elas seguem o mesmo limite de segurança da lâmpada do salão, ficam a mais de 60 m umas das outras e, com "Luz piscando" desligada nas opções, ficam acesas direto.
- **A névoa** (W66-A) é a peça `Fog`, achada pelo grupo; um mapa sem ela não tem névoa nem 404. A `FogRules` diz quantos metros se enxerga em cada ponto. Cada PC mostra a sua, pelo lugar da câmera, sem usar a rede. O servidor faz a mesma conta para saber onde o 404 pode caçar.
- **A névoa deixa o jogo mais leve na estrada:** o que ela cobre não é desenhado, porque a câmera passa a enxergar só até ali. Ela fica ligada o tempo todo, mesmo no salão, onde não aparece. Ligá-la no meio da partida travaria o jogo por um instante, enquanto a placa de vídeo prepara tudo de novo.
- **O 404** é um zumbi como os outros, na mesma lista e com a mesma sincronização, mas é "extra" (`ZombieKinds.is_extra`): a `Horde` não o conta na onda nem lhe dá alvo. Quem o cria é a `FogPack`, e quem diz aonde ele vai é a `Stalker`.
- **O que só soma luz não usa a névoa do Godot,** que pintaria o quadrado inteiro. Os olhos dos zumbis se apagam sozinhos com a distância (parâmetro global `fog_depth`), e o borrão da torre a ignora.
- **O céu** (RF-72) é uma imagem (`assets/sky/night.png`) desenhada pelo shader `night_sky.gdshader`. Ele olha a luz da lua do mapa: gira a imagem para a lua ficar do lado certo e clareia quando ela vira relâmpago, então a tempestade não precisa saber que ele existe. A `Fog` o cobre com a cor da névoa pelo parâmetro global `sky_cover`.
- **Os efeitos atmosféricos** (W86-A) são três peças soltas, só visuais, que cada PC desenha sem usar a rede. O movimento é todo calculado na placa de vídeo.
  - **`Breeze`:** as 240 folhas e grãos vivem numa caixa de 16 m em volta da câmera; o que sai por um lado volta pelo outro. Quatro vezes por segundo, ela pergunta à `OpenArea` se há um teto acima.
  - **`Mist`:** uns 20 tufos por parada, desenhados de uma vez. Ao abrir o mapa, ela descarta os que ficariam sob um teto.
  - **`Halo`:** um nó do poste. Na névoa, a câmera só enxerga uns 13 m, então o shader desenha o halo mais perto e menor, no mesmo lugar da tela.
- **A posição depende só da viagem.** A `BusTrip` (`game/core/bus_trip.gd`) guarda três valores: a parada de onde saiu, quantos trechos vai andar e o relógio, negativo enquanto espera para partir. Com eles, a `BusRules` (`game/core/bus_rules.gd`) diz quanto ele já andou, e a `BusRoute`, onde isso fica. Assim, cada PC move o seu ônibus sozinho, sem engasgos, e o servidor só manda os três valores juntos, 4 vezes por segundo (`server_trip`). Se o relógio de um PC se afasta, ele se acerta aos poucos; se passa de 0,5 s, pula para a hora certa. As três têm testes.
- **Partir e chamar:** o toque no E vira um pedido ao servidor, que confere se a pessoa está em pé e perto do painel (`Bus`) ou do botão da parada (`BusStop`). O pedido do painel diz o que a pessoa quer (partir ou cancelar), então dois toques juntos não se desfazem.
- **O mapa de caminhos em pedaços:** a peça `WalkMap` (`game/world/walk_map.gd`) monta o caminho dos zumbis só no seu retângulo, e o Godot liga os pedaços vizinhos pelas bordas. São um do escritório com a rua e uns 50, de até 56 × 56 m, do descampado. Ao abrir a partida, só o do escritório é montado na hora; os outros ficam prontos em segundo plano (`in_background`), antes de alguém chegar lá. Quando uma porta abre, ou o ônibus para ou sai, só os pedaços que ela toca são refeitos, em segundo plano. Com o ônibus parado, o caminho passa por dentro dele.
- **Só se desenha o que está perto:** a câmera do jogador enxerga até 150 m, e quem está no andar de cima do escritório não desenha nem a cidade nem o ônibus (`FloorView`).
- **Só se desenha o que se vê** (D50-Ok), o chamado *culling*. O que está atrás da câmera, o Godot já deixa de fora sozinho. O que está atrás de uma parede é com a `WallCover` (`game/world/wall_cover.gd`), uma por mapa: ela mostra ao Godot a forma das paredes, com os vãos das portas e janelas. Contam como parede os blocos CSG do grupo `wall_covers`. Prédio novo entra nesse grupo; vidro, nunca, porque o que está atrás dele sumiria.
- **O limite de 150 m de cada peça** também é posto pela `WallCover`. Sem ele, o Godot esconderia os prédios distantes só nos cantos da tela, e eles piscariam quando o jogador virasse.
- **Quem está dentro é levado junto** (K19-Ok): o `Bus` (`game/world/bus.gd`) se move antes dos jogadores e aplica o mesmo passo, com o giro, em quem está com os pés dentro dele (`riding`). O resto do movimento não muda: a velocidade do jogador passa a ser medida em relação ao chão do ônibus.
- **A posição na rede:** o dono manda três valores juntos, a cada quadro: se está no ônibus (`riding`), onde (`place`) e para onde olha (`turn`). Fora do ônibus, `place` é a posição no mapa, como antes. Dentro, é a posição **dentro do ônibus**, e cada PC põe o colega no seu próprio ônibus. Se fosse a do mapa, o atraso da rede, mesmo pequeno, faria o colega escorregar. As animações também usam o movimento em relação ao chão do ônibus; senão, o colega parado apareceria correndo.
- **Empurrar** (N90-A): as paredes do ônibus são corpos comuns da camada 1, e a própria física tira da frente quem está no caminho. No teste, ninguém atravessou a parede.
- **O teste da PES-49** (o comando `--onibus` e o mapa dele, F26-A) saiu do projeto quando o ônibus entrou no jogo.
- **Zumbis a bordo** (N218-A): o zumbi manda os mesmos três valores do jogador (`riding`, `place` e `turn`), mas quem decide é o servidor. Com o ônibus andando não há mapa de caminhos dentro dele, então o zumbi vai em linha reta até o alvo, que é sempre alguém a bordo.
- **Zumbis que sobem** (N214-A a N217-A, N224-Ok): a `BoardingRules` (`game/core/boarding_rules.gd`, com testes) diz quantos já deviam ter subido em cada segundo da viagem, por qual janela e o caminho até dentro. O `Horde` tira o zumbi da fila da onda e o cria com o número da abertura, uma por zumbi. Até entrar, o servidor o move por esse caminho, sem a física. Cada PC toca a batida sozinho, quando o zumbi aparece, e monta a pose de pendurado (`ClimbPose`) só pelo lugar do zumbi no ônibus, que já chegava pela rede. As contas dos braços ficam em `game/core/climb_rules.gd`, com testes.
- **O ônibus é desenhado por código** (X241-Ok): a `BusLook` monta a carroceria (cerca de 4,4 mil triângulos, um material só), e o `bus_paint.gdshader` pinta a ferrugem. As paredes que seguram o jogador são caixas simples, à parte (`Bus.BOXES`). As duas placas (`BusSign`), a de fora e a de dentro, e a luz do botão das paradas (`BusTrip.light`) leem a viagem, que todos os PCs já têm.
- **O que está no chão do ônibus** (N219-A): quando uma arma ou um power-up cai dentro dele, o servidor manda o lugar **no ônibus**, e o nó entra no grupo `bus_cargo`. O `Bus` de cada PC põe esses nós no lugar depois de se mover, sem mandar nada a mais pela rede.

### Ordem de entrada (F3-Ok, F5-Ok, F6-A, L6-A)

1. **Hospedar:** abre a porta 7777 (até 3 colegas), esconde o menu e o servidor cria a própria Bia. **Servidor dedicado:** abre a porta para até 4 colegas e mostra o painel, sem Bia própria (A3-Ok).
2. **Entrar:** conecta ao IP digitado. Se em 5 s não conectar, o menu mostra o erro.
3. Conectou: os dois lados trocam as versões (autenticação). Versão diferente: o menu mostra as duas, e a pessoa não entra.
4. Versões iguais: o menu some e o PC avisa o servidor "cheguei, meu nome é X".
5. O servidor limpa o nome (O1-Ok), dá a **menor vaga livre** (O2-Ok) e cria a Bia. Partida cheia: o servidor desconecta quem chegou.
6. Quem sai some para os outros (F4-A). Se o servidor fecha ou cai, os colegas voltam ao menu com "A conexão com o servidor caiu" (L5-Ok).

### Riscos conhecidos

- Redes de empresa às vezes **bloqueiam a conexão entre computadores** do mesmo Wi-Fi. Por isso o M1 tem um teste na rede real do escritório (RF-13). No teste de 2026-12-11, com a v0.1.0, a rede do escritório deixou os PCs se conectarem.
- O **Firewall do Windows** do anfitrião precisa liberar o jogo (porta 7777). Na primeira vez o Windows pergunta, e a permissão precisa valer para a rede em uso.

## Estrutura de pastas

Organizada **por assunto** (S1-A): a cena, o script e a arte de uma coisa ficam juntos. Cada pasta nasce quando recebe o primeiro arquivo.

```
project.godot
game/
  core/      regras de cálculo puras (ondas, preços): as que têm teste
  network/   hospedar, entrar, servidor dedicado
  player/    a Bia: movimento, câmera, pistola, vida, estado e dinheiro
  zombie/    os zumbis e o diretor deles
  world/     mapas (o do escritório e o cinza, só para testes) e as peças deles
  ui/        menus e HUD
  dev/       o modo de pings, só para desenvolver (fora do .exe)
assets/      arte gerada por IA (a partir do M4); o zumbi em assets/zombie/,
             os personagens em assets/characters/; a letra Barlow Condensed, com a
             licença, em assets/fonts/; os sons do Freesound em assets/sounds/;
             a caveira do abate (Font Awesome) em assets/ui/; as texturas de
             parede e chão em assets/textures/
tests/       testes do GUT (arquivos test_*.gd)
addons/gut/  o GUT 9.7.1, copiado do repositório oficial (S2-A)
```

A pasta `core/` é a separação que importa: as **regras puras** ficam fora das cenas, então dá para testá-las sem abrir o jogo.

## Comandos

| Para quê | Comando |
|---|---|
| Instalar o gdtoolkit (uma vez) | `py -m pip install -r requirements-dev.txt` |
| Formatar | `py -m gdtoolkit.formatter game tests` |
| Conferir a formatação sem mudar nada | `py -m gdtoolkit.formatter --check game tests` |
| Lint | `py -m gdtoolkit.linter game tests` |
| Testes (sem abrir o editor) | `<Godot>_console.exe --headless --path . -s res://addons/gut/gut_cmdln.gd` |
| Servidor dedicado sem janela, pelo código (B1-A) | `<Godot>_console.exe --headless --path .` |
| Servidor dedicado sem janela, pelo `.exe` da release | `ReferenciaApocaliptica.exe --headless` |

- O `addons/` fica fora da formatação e do lint, porque o código é de terceiros.
- Os testes também rodam pelo painel do GUT no editor. As pastas e o prefixo dos testes estão no `.gutconfig.json`.
- Todos os arquivos de texto usam fim de linha LF (`.gitattributes`, S4-A), igual no Windows e no CI.

## CI e releases

| Workflow | Quando roda | O que faz | Decisão |
|---|---|---|---|
| `ci.yml` | PR e push na `main` | Formatação → lint → testes (GUT) → exportação de teste do `.exe` | I3-B |
| `pr-title.yml` | PR aberto ou editado (gatilho `pull_request`) | Confere o título em Conventional Commits, sem exigir o ID do Linear desde 2026-12-23 | Modo de trabalho, R2-B, D46-Ok |
| `codeql.yml` | PR, push na `main` e semanal | Análise de segurança dos próprios workflows (o CodeQL não lê GDScript) | T3-A |
| `release.yml` | Release publicada pelo usuário | Confere a tag e o CI → gera o `.exe` → anexa na release | I4-A |

O **Dependabot** mantém as actions dos workflows atualizadas (T3-A).

### O Godot no CI (C1-A)

- A action local `.github/actions/setup-godot` baixa o Godot para Linux e as bases de exportação **do GitHub oficial do Godot**, confere as somas SHA-512 publicadas por ele e guarda no **cache** só o Godot e a base do Windows (~170 MB, em vez de 1,35 GB).
- A versão fica na variável `GODOT_VERSION` dos workflows. Para trocar a versão do Godot, mude ali e no `config/features` do `project.godot`. O cache novo é criado sozinho na primeira execução.

### Exportação (C2-A, C3-A)

- Preset **"Windows Desktop"** no `export_presets.cfg`.
- A cena principal é a `game/main.tscn`: a partida, no mapa do escritório desde a PES-37, com o menu por cima.
- Um arquivo só: `ReferenciaApocaliptica.exe`, com o jogo embutido (sem `.pck` ao lado).
- `tests/`, `addons/gut/` e `game/dev/` ficam fora do `.exe`.
- Sem `.exe` "de console" (que mostraria as mensagens do servidor num terminal): o painel do servidor dedicado já mostra o que importa (U2-C).

### Como sai uma versão (I4-A, V1-A)

1. **O agente publica a release, depois do OK do usuário** (R5-Ok), esperando o CI da `main` ficar verde no último commit: `gh release create vX.Y.Z --target main --generate-notes`. O usuário também pode publicar pelo site do GitHub.
2. O job **`verify`** do `release.yml` confere: tag no formato `vX.Y.Z`, commit da tag dentro da `main` e check `ci` verde nesse commit. Se o CI ainda estiver rodando, o `verify` falha. Espere o CI ficar verde e rode o workflow de novo ("Re-run all jobs"), sem recriar a release.
3. O job **`build`** grava a versão (ex.: `0.1.0`) só na cópia do CI: no `config/version` do `project.godot` e nas propriedades do `.exe` no Windows. Depois exporta o `ReferenciaApocaliptica.exe` e o anexa na release.
4. As notas da release ganham a seção **"Como jogar"** (`.github/release-como-jogar.md`, R3-A): onde baixar, como passar pelo aviso do Windows, a regra de todos jogarem com a mesma versão, os três jeitos de começar uma partida, o Firewall e os controles. Desde a v0.2.0, também uma seção curta "Sobreviver" (zumbis, pistola, cair e reanimar, fim de jogo) e os controles do combate (R6-B). Desde a v0.3.0, "Sobreviver" fala das ondas e das barricadas, uma seção "Ondas e dinheiro" explica o dinheiro, as compras na parede, as portas e a reconstrução (sem preços, que aparecem na tela), e os controles incluem trocar de arma, comprar e reconstruir (R7-A). Desde a v0.4.0, falam também dos personagens, da régua, da caixa misteriosa, dos power-ups e das armas no chão, com os créditos da Meshy no fim (R9-A). O servidor sem janela fica fora das notas, só nestes docs (R4-A). O workflow usa o arquivo do **commit da tag**: mudança nas notas precisa entrar na `main` antes de publicar a release.

**Versão:** ~~algum `feat` desde a última versão → sobe o número do meio (`0.1.0` → `0.2.0`); só `fix`, `perf` ou `security` → sobe o último (`0.1.0` → `0.1.1`)~~ (revisto em 2026-12-16, ver R11-A) o número do meio sobe no fim de cada fase (`0.4.0` → `0.5.0`), e o último, a cada release pequena (`0.4.0` → `0.4.1`); `1.0.0` no lançamento do M8.

**Releases pequenas** (R10-Ok, R12-A): cada PR que muda o jogo ganha uma, logo depois do merge, para o teste nos PCs fracos. O OK do usuário no PR já vale para ela; a release de fim de fase continua com um OK separado. Enquanto não der para desligar a luz piscando, as notas avisam que ela existe (R13-A).

### Proteção da `main`

| Configuração | Valor |
|---|---|
| PR obrigatório, sem push direto | Sim, inclusive para administradores |
| Checks obrigatórios | `ci`, `codeql`, `pr-title` |
| Branch em dia com a `main` | Sim |
| Histórico linear e conversas resolvidas | Sim |
| Force push e exclusão da `main` | Proibidos |
| Aprovações exigidas | 0 (a revisão acontece na conversa) |
| Tipo de merge | Só squash; título do commit = título do PR |
| Apagar a branch depois do merge | Sim |
