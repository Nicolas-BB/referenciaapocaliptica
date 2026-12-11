# 02 · Escopo

**Nada fora deste arquivo é implementado.** Os requisitos são numerados e nunca renumerados: o que sai fica riscado, com a data e o motivo.

- **RF** = requisito funcional (o que o jogo faz).
- **RNF** = requisito não funcional (como ele precisa ser: onde roda, limites, regras).

As fases M2 a M6 estão em alto nível. Cada uma ganha uma rodada de decisões antes de começar, e os requisitos dela são detalhados nessa hora.

## Requisitos gerais (valem para todas as fases)

| ID | Requisito | Origem |
|---|---|---|
| RNF-01 | O jogo roda nos PCs fracos da empresa, inclusive sem placa de vídeo dedicada | T1-B |
| RNF-02 | Só Windows (`.exe`) | E3-A |
| RNF-03 | Multijogador só na rede local, com até 4 jogadores | E2, E8-B |
| RNF-04 | Toda mecânica nasce sincronizada pela rede; jogar sozinho é hospedar sem ninguém conectado | E6-A |
| RNF-05 | Código, arte e som gerados por IA (regra do desafio) | Desafio |
| RNF-06 | Nenhum nome, personagem, arte, música ou som do Call of Duty | Visão |
| RNF-07 | Cada versão sai de uma release publicada pelo usuário, com o `.exe` gerado a partir da `main` | I4-A |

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
| RF-05 | Andar e correr com Shift; correr não gasta fôlego | N1-B |
| RF-06 | Pular e agachar | N2-B |
| RF-07 | Slide ao agachar enquanto corre | N2-B |
| RF-08 | Pular durante o slide mantém a velocidade do deslize | N2-B |
| RF-09 | Menu com **Hospedar e jogar**, **Entrar** (pelo IP do anfitrião) e **Servidor dedicado** | E7-A |
| RF-10 | Servidor dedicado roda sem tela (modo `--headless`) | E7-A |
| RF-11 | 2 a 4 jogadores no mesmo mapa, vendo uns aos outros se mexer | E8-B |
| RF-12 | Mapa cinza de teste (blocos sem textura) com obstáculos, rampas e corredores | Fases |
| RF-13 | Teste de conexão na rede real do escritório (usuário) | Fases |

## M2 · Combate (v0.2.0)

| ID | Requisito | Origem |
|---|---|---|
| RF-14 | Pistola com tiro instantâneo (hitscan) | N4-A |
| RF-15 | Mira com o botão direito: zoom leve, tiro mais preciso e imagem da arma "mirando" | N3-B |
| RF-16 | Um tipo de zumbi que persegue e ataca o jogador mais próximo | Fases |
| RF-17 | Vida dos jogadores e dos zumbis | Fases |
| RF-18 | Jogador sem vida fica **caído**, atirando com pistola, e um colega o reanima segurando o botão de interação | N6-A |
| RF-19 | Quem cai e não é reanimado a tempo vira espectador até a próxima onda. O jogo acaba quando todos caem; jogando sozinho, cair é fim de jogo | N6-A, N7 |

## M3 · Ondas e dinheiro (v0.3.0)

| ID | Requisito | Origem |
|---|---|---|
| RF-20 | Ondas infinitas, cada uma com mais zumbis e mais vida, com pausa curta entre elas | N5-A |
| RF-21 | Dinheiro por acerto e por abate | Fases |
| RF-22 | Armas compradas na parede | Fases |
| RF-23 | Portas pagas que abrem novas salas | Fases |
| RF-24 | Barricadas que os zumbis quebram e os jogadores reconstroem | Fases |

## M4 · Referência Digital (v0.4.0)

| ID | Requisito | Origem |
|---|---|---|
| RF-25 | Mapa da Referência Digital, com as salas abrindo conforme o grupo avança, e arte 2D | E1-A |
| RF-26 | Caixa misteriosa (arma aleatória por um preço) | E1-A |
| RF-27 | Power-ups que caem dos zumbis (ex.: explosão que mata todos, conserto das barricadas, munição cheia) | E1-A |

## M5 · Variedade (v0.5.0)

| ID | Requisito | Origem |
|---|---|---|
| RF-28 | Mais tipos de inimigos: os simples nas primeiras ondas, os mais complexos depois | E1-A |
| RF-29 | Mais armas e progressão de armas | E1-A |
| RF-30 | Alma de um gato que guia o jogador | E1-A |
| RF-31 | HUD final (vida, munição, dinheiro, onda) | Fases |
| RF-32 | Sons e música | Fases |

## M6 · Fabiano e fuga (v1.0.0)

| ID | Requisito | Origem |
|---|---|---|
| RF-33 | Fabiano aparece como fantasma | E1-A |
| RF-34 | Puzzle secreto que invoca o Fabiano em forma física | E1-A, N5-A |
| RF-35 | Luta contra o Fabiano | E1-A |
| RF-36 | Fuga da Referência Digital: o final do jogo | E1-A |

## Fora da v1.0

Ônibus, regiões da cidade, névoa, QTE da internet e puzzles por região. Estão em [01-visao.md](01-visao.md), em "Ideias para depois da v1.0".
