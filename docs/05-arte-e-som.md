# 05 · Arte e som

## Estilo: 2.5D

O mundo é **3D** (paredes, chão, salas), mas personagens, inimigos, armas, interface e detalhes do cenário são **imagens 2D**.

- Personagens, zumbis e objetos usam **sprites billboard**: imagens 2D colocadas no mundo 3D, de frente para a câmera, para não sumirem como uma folha de papel vista de lado. No Godot, é um `Sprite3D` (ou `AnimatedSprite3D`) com o modo *billboard* ligado.
- ~~Imagens que sempre ficam viradas para a câmera~~ (revisto em 2026-12-11, ver X5-A) **Zumbis e personagens, Bias incluídas, têm um desenho para cada lado** (X5-A, X6-A): **frente, esquerda, direita e costas**. O jogo escolhe o desenho pelo ângulo entre para onde o personagem está virado e onde a câmera está: vindo na sua direção, aparece de frente; andando de lado, de lado; indo embora, de costas. É o estilo do Doom original (os *sprites direcionais*).
- Se a lateral direita é a esquerda espelhada (3 desenhos) ou um desenho próprio (4) fica para a rodada de arte do M4. Espelhar dá menos arte para gerar; um desenho próprio é preciso quando o personagem não é simétrico (ex.: uma arma numa mão só).
- A **arma** é uma imagem 2D na parte de baixo da tela, com uma versão "mirando" (N3-B).
- HUD e menus em 2D.

## Geração por IA

A regra do desafio é **tudo gerado por IA**. O código é gerado pelo Claude, que não gera imagens nem áudio. Por isso, arte e som vão precisar de outra ferramenta de IA.

- **Qual ferramenta, o formato das imagens e como elas entram no projeto:** a decidir numa rodada antes do M4.
- **Até o M4**, o jogo usa blocos e formas simples, sem arte final (mapa cinza).
