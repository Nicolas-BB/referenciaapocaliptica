# 06 · Decisões

Todas as decisões tomadas com o usuário, com o código de cada rodada. Os códigos nunca são reaproveitados. Uma decisão revista fica riscada (`~~texto~~`), com a data e a nova decisão ao lado.

## Contexto (2026-12-11)

- O jogo é uma **brincadeira interna** da equipe da Referência Digital, para um desafio de "quem faz o melhor jogo". As pessoas reais citadas sabem e toparam.
- **Regra do desafio:** tudo gerado por IA. **Prazo:** nenhum.

## Rodada 1 · Escopo (2026-12-11)

| Código | Decisão |
|---|---|
| E1-A | A v1.0 é só a Referência Digital, completa: ondas, salas, barricadas, armas, caixa misteriosa, power-ups, gato guia e o Fabiano no final. Ônibus e cidade ficam para depois |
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
| N3-B | Arma 2D na tela, com mira no botão direito (zoom + imagem "mirando") |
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
