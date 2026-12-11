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

- **O servidor manda.** Ele é o único que decide o que acontece de verdade: posição e vida dos zumbis, dinheiro, portas abertas, quem acertou quem. Os jogadores enviam o que querem fazer ("andei para cá", "atirei daqui para lá") e recebem o resultado. É como um jogo de tabuleiro com um mestre.
- **A rede existe desde o primeiro dia** (E6-A). Toda mecânica nasce sincronizada, e jogar sozinho é só hospedar sem ninguém conectado. Assim, nada precisa ser reescrito para o coop.
- **Dois modos de servidor** (E7-A):
  - **Hospedar e jogar** (*listen server*): o anfitrião também tem um jogador.
  - **Servidor dedicado:** o mesmo `.exe`, iniciado sem tela (`--headless`). Não desenha nada, só calcula, então qualquer PC aguenta.
- **Conexão pelo IP** do anfitrião na rede local, com até 4 jogadores (E8-B).

### Riscos conhecidos

- Redes de empresa às vezes **bloqueiam a conexão entre computadores** do mesmo Wi-Fi. Por isso o M1 tem um teste na rede real do escritório (RF-13).
- O **Firewall do Windows** do anfitrião precisa liberar o jogo. Na primeira vez o Windows pergunta, e a permissão precisa valer para a rede em uso.

## Estrutura de pastas

Organizada **por assunto** (S1-A): a cena, o script e as imagens de uma coisa ficam juntos. Cada pasta nasce quando recebe o primeiro arquivo.

```
project.godot
game/
  core/      regras de cálculo puras (ondas, preços): as que têm teste
  network/   hospedar, entrar, servidor dedicado
  player/    a Bia: movimento, câmera
  world/     mapas (começa com o mapa cinza)
  ui/        menus e HUD
assets/      arte e som gerados por IA (a partir do M4)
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

- O `addons/` fica fora da formatação e do lint, porque o código é de terceiros.
- Até a pasta `game/` existir (o primeiro arquivo dela chega no M1), use só `tests` nos comandos de formatação e lint.
- Os testes também rodam pelo painel do GUT no editor. As pastas e o prefixo dos testes estão no `.gutconfig.json`.
- Todos os arquivos de texto usam fim de linha LF (`.gitattributes`, S4-A), igual no Windows e no CI.

## CI e releases

| Workflow | Quando roda | O que faz | Decisão |
|---|---|---|---|
| `ci.yml` | PR e push na `main` | Formatação → lint → testes (GUT) → exportação de teste do `.exe` | I3-B |
| `pr-title.yml` | PR aberto ou editado | Confere o título em Conventional Commits, com o ID do Linear | Modo de trabalho |
| `codeql.yml` | PR, push na `main` e semanal | Análise de segurança dos próprios workflows (o CodeQL não lê GDScript) | T3-A |
| `release.yml` | Release publicada pelo usuário | Confere a tag e o CI → gera o `.exe` → anexa na release | I4-A |

O **Dependabot** mantém as actions dos workflows atualizadas (T3-A).
