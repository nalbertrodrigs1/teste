# HANDOFF — interface

**Função de longo prazo:** HUD, minimapa, input e feedback visual — com kit de assets do Forge2D, sem desenho procedural de crome.
**Atualizado em:** 2026-12-13 · **Último commit:** a8e9601 (estilo madeira/pedra em dock, inspetor e toast) · **Harness:** opencode
**Branch:** `feat/plano-0009-ui-visual` (PLANO-0009 em andamento)

## Estado atual
- **PLANO-0004 concluído e mergeado na `main`** (commit d8146ae). HUD minimalista funcional com texturas Forge2D.
- **PLANO-0009 concluído e pushado em `feat/plano-0009-ui-visual`** (commit 9c714b6). Revisão visual completa para estilo madeira/pedra:
    1. Paleta alterada: azul/ciano → tons quentes madeira/pedra.
    2. Funções `_make_wood_panel(w,h)` e `_make_stone_panel(w,h)`.
    3. Barra superior com fundo madeira + ouro, onda, população, tempo, botões 1x/2x/4x, pausa.
    4. Dock inferior: fundo madeira.
    5. Inspetor esquerdo: fundo pedra + rótulos em tons quentes.
    6. Toast: fundo pedra.
    7. Minimapa: moldura de pedra própria.
- Teste de simulação: `test_simulation.gd` → `ALL_TESTS_PASSED`.
- `main.gd` **não alterado**; 13 sinais preservados.
- Pendente: merge na `main`.

## Funcionando
- Kit UI em `assets/ui/` (hashes OK contra Forge2D).
- HUD instanciado em `main.tscn` como nó `ProceduralHud`, compatível com `main.gd`.
- Minimapa com fundo estático + tick 10 Hz (zero redraw por frame).
- Nenhum `_draw` de crome de UI no jogo.
- 13 sinais intactos.

## Próximo passo (continue por aqui)
- Merge PLANO-0009 na `main` (via `feat/plano-0009-ui-visual`).
- Depois: avaliar próximo plano na fila.

## Bloqueios / dúvidas para o humano
- Teste visual manual de 1280×720 e 1920×1080 não executado por limitação headless (validação automatizada passou).

## Arquivos quentes
- `scripts/ui/hud.gd` (barra superior madeira/pedra, _make_wood_panel, _make_stone_panel)
- `scripts/ui/minimap.gd`, `scenes/ui/hud.tscn`, `assets/ui/`
- `planos/em-execucao/PLANO-0009-revisao-visual-ui.md`

## Leitura obrigatória
- `AGENTS.md` · `agentes/README.md` · `MEMORIA.md` deste agente · `planos/em-execucao/PLANO-0009-revisao-visual-ui.md` · `planos/concluidos/PLANO-0004-ui-forge.md`
