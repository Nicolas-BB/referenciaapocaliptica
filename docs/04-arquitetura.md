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
- Os testes também rodam pelo painel do GUT no editor. As pastas e o prefixo dos testes estão no `.gutconfig.json`.
- Todos os arquivos de texto usam fim de linha LF (`.gitattributes`, S4-A), igual no Windows e no CI.

## CI e releases

| Workflow | Quando roda | O que faz | Decisão |
|---|---|---|---|
| `ci.yml` | PR e push na `main` | Formatação → lint → testes (GUT) → exportação de teste do `.exe` | I3-B |
| `pr-title.yml` | PR aberto ou editado (gatilho `pull_request`) | Confere o título em Conventional Commits, com o ID do Linear | Modo de trabalho, R2-B |
| `codeql.yml` | PR, push na `main` e semanal | Análise de segurança dos próprios workflows (o CodeQL não lê GDScript) | T3-A |
| `release.yml` | Release publicada pelo usuário | Confere a tag e o CI → gera o `.exe` → anexa na release | I4-A |

O **Dependabot** mantém as actions dos workflows atualizadas (T3-A).

### O Godot no CI (C1-A)

- A action local `.github/actions/setup-godot` baixa o Godot para Linux e as bases de exportação **do GitHub oficial do Godot**, confere as somas SHA-512 publicadas por ele e guarda no **cache** só o Godot e a base do Windows (~170 MB, em vez de 1,35 GB).
- A versão fica na variável `GODOT_VERSION` dos workflows. Para trocar a versão do Godot, mude ali e no `config/features` do `project.godot`. O cache novo é criado sozinho na primeira execução.

### Exportação (C2-A, C3-A)

- Preset **"Windows Desktop"** no `export_presets.cfg`.
- A cena principal é a `game/main.tscn`. Por enquanto ela está vazia, e o M1 a preenche com o menu e o mapa.
- Um arquivo só: `ReferenciaApocaliptica.exe`, com o jogo embutido (sem `.pck` ao lado).
- `tests/` e `addons/gut/` ficam fora do `.exe`.
- O `.exe` "de console" (que mostra as mensagens do servidor num terminal) fica para decidir no M1.

### Como sai uma versão (I4-A, V1-A)

1. **O usuário publica a release** (o agente nunca cria tags nem releases): `gh release create vX.Y.Z --target main --generate-notes`, ou pelo site do GitHub.
2. O job **`verify`** do `release.yml` confere: tag no formato `vX.Y.Z`, commit da tag dentro da `main` e check `ci` verde nesse commit. Se o CI ainda estiver rodando, o `verify` falha. Espere o CI ficar verde e rode o workflow de novo ("Re-run all jobs"), sem recriar a release.
3. O job **`build`** grava a versão (ex.: `0.1.0`) só na cópia do CI: no `config/version` do `project.godot` e nas propriedades do `.exe` no Windows. Depois exporta o `ReferenciaApocaliptica.exe` e o anexa na release.
4. As notas da release ganham a seção **"Como jogar"** (`.github/release-como-jogar.md`): onde baixar, como passar pelo aviso do Windows e a regra de todos jogarem com a mesma versão.

**Versão (SemVer):** algum `feat` desde a última versão → sobe o número do meio (`0.1.0` → `0.2.0`); só `fix`, `perf` ou `security` → sobe o último (`0.1.0` → `0.1.1`); `1.0.0` no lançamento do M6.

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
