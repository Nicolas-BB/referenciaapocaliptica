# Documentação — Referência Apocalíptica

Porta de entrada da documentação. **A fonte da verdade é esta pasta.** Os Linear Docs do projeto eram espelhos dela até 2026-12-23 e não são mais atualizados (D48-A).

## Arquivos

| Arquivo | Conteúdo |
|---|---|
| [01-visao.md](01-visao.md) | O que é o jogo, para quem e as regras do desafio |
| [02-escopo.md](02-escopo.md) | Fases e requisitos numerados: o que entra em cada versão |
| [03-mecanicas.md](03-mecanicas.md) | Como o jogo funciona: movimento, armas, ondas, coop |
| [04-arquitetura.md](04-arquitetura.md) | Godot, rede, servidor dedicado, testes, CI e releases |
| [05-arte-e-som.md](05-arte-e-som.md) | Estilo 3D e como a arte e o som gerados por IA entram no jogo |
| [06-decisoes.md](06-decisoes.md) | Todas as decisões, com os códigos das rodadas |
| [07-afazeres.md](07-afazeres.md) | O que falta fazer, em ordem (no lugar das issues do Linear, D46-Ok) |

## Fases

| Fase | O que entrega | Versão | Situação |
|---|---|---|---|
| M0 · Base | Repositório, projeto Godot vazio, CI, docs e Linear | — | Concluída (2026-12-11) |
| M1 · Movimento e rede | Correr, slide e pulo; Hospedar / Entrar / Servidor dedicado; até 4 jogadores | v0.1.0 | Concluída (2026-12-11) |
| M2 · Combate | Pistola com mira, tiro instantâneo, zumbi, vida, cair e reanimar | v0.2.0 | Concluída (2026-12-11) |
| M3 · Ondas e dinheiro | Ondas infinitas, dinheiro, armas na parede, portas, barricadas | v0.3.0 | Concluída (2026-12-12) |
| M4 · Referência Digital | O mapa de verdade com modelos 3D, caixa misteriosa, power-ups | v0.4.0 | Concluída (2026-12-16) |
| M5 · Variedade | Noite com lanterna, menus e HUD finais, mais inimigos e armas, máquina de melhorar a arma, sons | v0.5.0 | Concluída (2026-12-22) |
| M6 · Ônibus | Andar de baixo, rua, o ônibus que circula pela cidade, as regiões e a névoa | v0.6.0 | Concluída (2026-12-29) |
| M7 · Puzzles e internet | Puzzles em cada região, o gato guia e religar a internet | v0.7.0 | Concluída (2026-12-29) |
| M8 · Fabiano e fuga | Puzzle secreto, Fabiano fantasma e chefe, final | v1.0.0 | Concluída (2026-12-30) |

O detalhe de cada fase está no [02-escopo.md](02-escopo.md).

## Regras desta documentação

- **Escopo manda:** nada fora do `02-escopo.md` é implementado. Ideia nova vai para "Ideias sem data", no [07-afazeres.md](07-afazeres.md), até ser promovida.
- Requisitos (RF, RNF) e decisões **nunca são renumerados**. O que sai fica riscado (`~~texto~~`), com a data e o motivo.
