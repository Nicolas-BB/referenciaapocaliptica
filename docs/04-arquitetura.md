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

A definir na issue do projeto Godot base (M0).

## CI e releases

| Workflow | Quando roda | O que faz | Decisão |
|---|---|---|---|
| `ci.yml` | PR e push na `main` | Formatação → lint → testes (GUT) → exportação de teste do `.exe` | I3-B |
| `pr-title.yml` | PR aberto ou editado | Confere o título em Conventional Commits, com o ID do Linear | Modo de trabalho |
| `codeql.yml` | PR, push na `main` e semanal | Análise de segurança dos próprios workflows (o CodeQL não lê GDScript) | T3-A |
| `release.yml` | Release publicada pelo usuário | Confere a tag e o CI → gera o `.exe` → anexa na release | I4-A |

O **Dependabot** mantém as actions dos workflows atualizadas (T3-A).
