# 01 · Visão

## O que é

**Referência Apocalíptica** é um FPS (jogo de tiro em primeira pessoa) cooperativo de sobrevivência por ondas. Até 4 jogadores, na rede local, enfrentam ondas cada vez maiores de zumbis.

A protagonista é a **Bia**. O jogo começa na **Referência Digital**: a cada zumbi derrubado entra dinheiro, que abre novas salas, compra armas e reforça barricadas. O **Fabiano** aparece primeiro como um fantasma e, depois de um puzzle secreto, é enfrentado em forma física. Vencê-lo é o caminho para escapar.

~~O visual é **2.5D**: o mundo é 3D, mas personagens, inimigos, armas, interface e cenário usam imagens 2D.~~ (revisto em 2026-12-11, ver X9-A) O visual é **3D**: personagens, zumbis, armas, objetos e cenário são modelos 3D leves, e só a interface (menus e informações na tela) é 2D.

## Para quem

Para a **equipe interna da Referência Digital**. O jogo é uma brincadeira interna, feita para um desafio da empresa: ver quem faz o melhor jogo.

As pessoas reais que aparecem no jogo (Bia, Fabiano e, desde o M4, 3 colegas que viram personagens jogáveis) sabem e toparam (X24). As piadas internas, como os "zumbis lipedêmicos", são parte da brincadeira da equipe.

## O desafio

| Regra | Valor |
|---|---|
| O que vale | O melhor jogo da equipe |
| Geração do conteúdo | **Tudo gerado por IA**: código, arte e som |
| Prazo | Nenhum |

## Inspiração

O gênero dos modos de sobrevivência contra zumbis, como o modo Zombies do Call of Duty: Black Ops 2. Usamos as **mecânicas do gênero** (ondas, barricadas, caixa de armas aleatórias, power-ups), mas com **nomes, visual e sons próprios**. Nada de nomes, personagens, arte, músicas ou sons do Call of Duty.

## Princípios

1. **Movimento rápido:** correr, deslizar e pular com impulso é parte da diversão, e não só um jeito de ir de um lugar a outro.
2. **Feito para jogar junto:** as mecânicas pensam no grupo (reanimar quem caiu, dividir o mapa), mas o jogo também funciona sozinho.
3. **Roda nos PCs da empresa:** a maioria é fraca e só alguns têm placa de vídeo.
4. **Simples primeiro:** é um projeto para aprender. Na dúvida, escolhemos o caminho mais simples que funcione, e as melhorias vão para o Backlog.

## As partes principais

O **ônibus** e os **puzzles secretos para invocar o Fabiano** são as partes principais do jogo, e devem ser as mais bem feitas e polidas (pedido do usuário, 2026-12-16). As duas estão na v1.0: o ônibus é a fase M6 (E9-A), e o puzzle secreto é do M8 (RF-34, E12-A).

O ônibus circula pela cidade e leva o grupo. Para entrar, basta andar para dentro dele, e lá dentro o jogador se move junto com o ônibus (K19-Ok). A mecânica é inspirada no mapa TranZit, do modo Zombies, sempre com nome, visual e sons próprios.

## A cidade

~~Ideias para depois da v1.0 (decisão E1-A).~~ (revisto em 2026-12-16, ver E11-Ok) Estas mecânicas são a **ideia central do jogo** e entram na v1.0:

- O **ônibus** que leva o grupo pela cidade, para religar a internet.
- **Regiões da cidade** com eventos únicos e puzzles em cada parada.
- **Névoa** no caminho do ônibus, limitando o mapa.
- **QTE** (a sequência de "aperte o botão na hora certa") para religar a internet.

As regiões e a névoa chegam no M6, com o ônibus; os puzzles das regiões e a internet, no M7 (E12-A).

~~A dúvida em aberto: o Fabiano é invocado pelo puzzle secreto **ou** depois de religar a internet.~~ (decidido em 2026-12-16, ver E13-A) São as duas coisas, em sequência:

1. O grupo resolve os puzzles das regiões.
2. Isso permite religar a internet.
3. A internet de volta libera o puzzle secreto.
4. O puzzle secreto invoca o Fabiano.
