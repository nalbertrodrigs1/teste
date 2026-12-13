# HANDOFF — arte

**Função de longo prazo:** identidade visual isométrica — sprites de edifícios/unidades, tiles, ícones e paleta consistentes com a leitura do HUD.
**Atualizado em:** 2026-12-13 · **Último commit:** inicial · **Harness:** opencode

## Estado atual
- Todos os assets são PNGs em `assets/procedural/`: 5 tiles (grama, fértil, floresta, água, estrada), 8 edifícios, 3 unidades e 5 ícones de recurso.
- Não há arquivo-fonte (PSD/Aseprite) versionado — os PNGs são a fonte atual.
- Paleta por edifício definida em `economy_data.gd` (`color`/`accent`), usada também pelo HUD.

## Funcionando
- Assets importam corretamente no Godot (`.import` versionados).

## Próximo passo (comece por aqui)
1. Escrever o guia de estilo em `planos/em-desenvolvimento/artes/GUIA-DE-ESTILO.md`: projeção isométrica, escala de tile, direção de luz, contorno, sombra, paleta.
2. Catalogar assets atuais (nome → uso → tamanho em tiles).

## Bloqueios / dúvidas para o humano
- Tema/época da arte (medieval genérico? fantasia? histórico?) não definido.

## Arquivos quentes
- `assets/procedural/`, `planos/em-desenvolvimento/artes/`, paleta em `scripts/economy_data.gd`

## Leitura obrigatória
- `AGENTS.md` · `agentes/README.md` · `MEMORIA.md` deste agente
