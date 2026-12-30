# Referência Apocalíptica — instruções para agentes

FPS cooperativo de sobrevivência por ondas, em 3D com modelos leves (X9-A), para o desafio interno da equipe da Referência Digital. Godot 4.8, GDScript, renderizador Compatibility, só Windows, até 4 jogadores na rede local.
Repo: `Nicolas-BB/referenciaapocaliptica` (público; remote `git@github-mine:Nicolas-BB/referenciaapocaliptica.git`) · Os códigos `PES-xx` são das issues antigas do Linear, que não é mais usado.

## Fontes da verdade
- **Conteúdo:** `docs/`. Leia `docs/README.md` primeiro. Escopo em `docs/02-escopo.md`: **nada fora dele é implementado**.
- **Planejamento:** `docs/07-afazeres.md` (D46-Ok, 2026-12-23). Não criar nem atualizar issues no Linear: a lista muda no mesmo PR do código. É uma exceção à regra global do Linear e vale só aqui.
- Os Linear Docs não são mais espelhos: `docs/` fica só no repositório (D48-A, 2026-12-23). Também é uma exceção à regra global e vale só aqui.

## Fase atual
**Agora: jogo entregue** (v1.0.0, 2026-12-30, D84-A). Não há fase em andamento: o que ficou sem data está em `docs/07-afazeres.md`, e uma fase nova começa por uma rodada de perguntas.

**M8 · Fabiano e fuga** (v1.0.0), nas rodadas 147 a 149 e 168 a 172. As peças saíram uma por versão até a v0.7.11, e a v0.7.12 junta tudo o que faltava para a entrega: sons do Fabiano, caixas de energia, fuga no ônibus, tela de vitória, centro comercial e texturas (D82-Ok, 2026-12-30). O jogo cinemático (RF-75) saiu do plano.

**M7 · Puzzles e internet** (v0.7.0, publicada em 2026-12-29), nas rodadas 143 a 146 e 164: cada região conserta uma parte da internet, que volta num armário de rede no escritório, com um gato que guia até a próxima pista. As peças saíram uma por versão (D73-A), da v0.6.1 à v0.7.0, e os modelos dos objetos, na v0.7.1. Não há mais teste em grupo no plano: nenhuma versão espera por ele (D73-A). O andamento fica em `docs/07-afazeres.md`.

**M6 · Ônibus** (v0.6.0, publicada em 2026-12-29), nas rodadas 119 a 126: o ônibus liga a rua do escritório ao posto de gasolina, ao data center e ao shopping, na mesma partida (E19-A, W53-Ok). Tudo nasce em blocos cinza, nesta ordem (D45-A): andar de baixo e rua (PES-47) → ônibus com 4 paradas (PES-48) → zumbis no ônibus (PES-67) → névoa (PES-68) → arte de cada região. Em 2026-12-23, o usuário pediu também um mapa mais livre, ritmo de FPS frenético, chuva aleatória (rodada 125), classes e melhoria do próprio jogador (rodada 126); a ordem é ritmo e tela limpa → mapa, torre e ambientação → névoa e 404 → chuva → melhorias → classes (D49-A), e o andamento fica em `docs/07-afazeres.md`. As versões pequenas são v0.5.1, v0.5.2...

**M5 · Variedade** (v0.5.0, publicada em 2026-12-22): direção artística, lanterna, mais inimigos e armas, máquina de melhorar a arma, HUD final e sons. A primeira parte já saiu (D20-A): docs → lanterna → noite → tempestade → texturas → menus com a tela de opções → HUD (até a v0.4.11). O resto foi planejado na rodada 87 (D25-A) e na 95 (D30-A): sons e música (PES-60) → zumbi mais vivo (PES-65) → balanço da câmera (PES-66) → tipos de zumbi, rápido, tanque e explosivo (PES-41, E18) → as armas Deadline e Deploy (PES-30; o Deploy fica fora da caixa até a equipe gravar a voz, D42-A) → power-ups Fotografia e Café (PES-61) → máquina de melhorar a arma (PES-62) → teste em grupo e release v0.5.0 (PES-63). O M5 fecha sem esperar o modelo 3D da impressora (PES-62) nem a voz do Deploy (PES-30), que entram depois em versões pequenas, e as perguntas do M6 já começam (D44-A). Cada PR que muda o jogo ganha uma release pequena, para o usuário testar nos PCs fracos (R10-Ok). Depois do M5 vêm o M6 · Ônibus, com as regiões da cidade e a névoa (v0.6.0), o M7 · Puzzles e internet, com o gato guia (v0.7.0, E17-B) e o M8 · Fabiano e fuga (v1.0.0), as partes principais do jogo, que devem ser as mais polidas (E9-A, E12-A). O M4 · Referência Digital foi concluído em 2026-12-16 (release v0.4.0, testada em grupo), o M3 · Ondas e dinheiro em 2026-12-12 (release v0.3.0, testada em grupo), o M2 · Combate em 2026-12-11 (release v0.2.0, testada em grupo), o M1 · Movimento e rede também (release v0.1.0, testada na rede do escritório), e o M0 · Base também em 2026-12-11.

Ferramentas: Godot 4.8 (o executável `_console.exe` roda testes e importação sem janela), GUT 9.7.1 em `addons/gut/`, gdtoolkit 4.5.0 (`requirements-dev.txt`). Comandos em `docs/04-arquitetura.md`. O `gdformat` pode reformatar arquivos (só forma), como o Prettier.

## Como trabalhar com o usuário
- Siga a skill **`modo-de-trabalho`** e as regras globais do usuário.
- **Quem decide o quê** (D43-A, 2026-12-22): o usuário decide as ideias, as regras do jogo e os valores principais (dano, preço, duração): proponha e pergunte antes de escrever. Os detalhes pequenos, o agente decide e lista nos "Pontos para revisar" do PR, que continua esperando o OK do usuário. É uma exceção à regra global "nenhuma decisão sozinho, nem as pequenas" e vale só aqui. Na dúvida se é detalhe, pergunte.

## Regras inegociáveis
- **A rede vem primeiro:** toda mecânica nasce sincronizada, com o servidor decidindo o que acontece (`docs/04-arquitetura.md`). A única exceção é a posição do próprio jogador, que cada PC calcula (L1-A). Jogar sozinho é hospedar sem ninguém conectado.
- **Nada centralizado no escritório** (W50-Ok): haverá outros mapas e o ônibus. Toda mecânica nova é uma cena independente, achada pelo grupo, que qualquer mapa pode receber; só o lugar dela fica no arquivo do mapa.
- **PCs fracos:** nada que exija placa de vídeo dedicada (renderizador Compatibility).
- **Nada do Call of Duty:** mecânicas do gênero, sim; nomes, arte, músicas e sons, não.
- Commits e **títulos de PR** em Conventional Commits, pt-BR, sem ID do Linear (D46-Ok).
- Versões só saem de **releases**. Neste projeto, o agente cria a release (e a tag), sempre **depois do OK do usuário** (R5-Ok, 2026-12-11). É uma exceção à regra global "releases só pelo usuário" e vale só aqui. Nas releases pequenas (v0.4.1, v0.4.2...), uma por PR que muda o jogo, o OK no PR já vale para a release; a de fim de fase (v0.5.0) precisa de um OK separado (R11-A, R12-A).
- Requisitos (RF, RNF) e códigos de decisão nunca são renumerados.
