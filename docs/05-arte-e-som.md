# 05 · Arte e som

## Estilo: 2.5D

O mundo é **3D** (paredes, chão, salas), mas personagens, inimigos, armas, interface e detalhes do cenário são **imagens 2D**.

- Personagens, zumbis e objetos usam **sprites billboard**: imagens 2D colocadas no mundo 3D que sempre ficam viradas para a câmera. É o estilo do Doom original. No Godot, é um `Sprite3D` (ou `AnimatedSprite3D`) com o modo *billboard* ligado.
- A **arma** é uma imagem 2D na parte de baixo da tela, com uma versão "mirando" (N3-B).
- HUD e menus em 2D.

## Geração por IA

A regra do desafio é **tudo gerado por IA**. O código é gerado pelo Claude, que não gera imagens nem áudio. Por isso, arte e som vão precisar de outra ferramenta de IA.

- **Qual ferramenta, o formato das imagens e como elas entram no projeto:** a decidir numa rodada antes do M4.
- **Até o M4**, o jogo usa blocos e formas simples, sem arte final (mapa cinza).
