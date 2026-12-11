# Referência Apocalíptica — instruções para agentes

FPS cooperativo de sobrevivência por ondas, em 2.5D, para o desafio interno da equipe da Referência Digital. Godot 4.8, GDScript, renderizador Compatibility, só Windows, até 4 jogadores na rede local.
Repo: `Nicolas-BB/referenciaapocaliptica` (público; remote `git@github-mine:Nicolas-BB/referenciaapocaliptica.git`) · Linear: time "Pessoal" (chave `PES`), projeto "Referência Apocalíptica".

## Fontes da verdade
- **Conteúdo:** `docs/`. Leia `docs/README.md` primeiro. Escopo em `docs/02-escopo.md`: **nada fora dele é implementado**.
- **Planejamento:** Linear, time "Pessoal", projeto "Referência Apocalíptica". Toda tarefa de código tem issue; branches e commits citam o ID.
- Mudou `docs/`? Atualize o Linear Doc correspondente na mesma tarefa.

## Fase atual
**M0 · Base** (sem versão). Ordem decidida com o usuário em 2026-12-11: PES-5 (docs) → PES-6 (projeto Godot base) → PES-7 (CI e proteção da `main`) → PES-8 (workflow de release).

Ferramentas: Godot 4.8 (o executável `_console.exe` roda testes e importação sem janela), GUT 9.7.1 em `addons/gut/`, gdtoolkit 4.5.0 (`requirements-dev.txt`). Comandos em `docs/04-arquitetura.md`. O `gdformat` pode reformatar arquivos (só forma), como o Prettier.

## Como trabalhar com o usuário
- Siga a skill **`modo-de-trabalho`** e as regras globais do usuário.
- **Nenhuma decisão sozinho, nem as pequenas.** Valores de jogo (velocidades, danos, preços, tempos) também são decisões: proponha e pergunte antes de escrever.

## Regras inegociáveis
- **A rede vem primeiro:** toda mecânica nasce sincronizada, com o servidor decidindo o que acontece (`docs/04-arquitetura.md`). Jogar sozinho é hospedar sem ninguém conectado.
- **PCs fracos:** nada que exija placa de vídeo dedicada (renderizador Compatibility).
- **Nada do Call of Duty:** mecânicas do gênero, sim; nomes, arte, músicas e sons, não.
- Commits e **títulos de PR** em Conventional Commits, pt-BR, com o ID do Linear.
- Versões só saem de **releases criadas pelo usuário**. O agente nunca cria tags nem releases.
- Requisitos (RF, RNF) e códigos de decisão nunca são renumerados.
