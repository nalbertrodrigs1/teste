# HANDOFF — interface

**Função de longo prazo:** HUD, minimapa, input e feedback visual — com kit de assets do Forge2D, sem desenho procedural de crome.
**Atualizado em:** 2026-12-13 · **Último commit:** 5339f8a (merge PLANO-0009 na main) · **Harness:** opencode
**Branch:** `main` (PLANO-0009 mergeado via `feat/plano-0009-ui-visual`)

## Estado atual
- **PLANO-0004 concluído e mergeado na `main`** (commit d8146ae). HUD minimalista funcional com texturas Forge2D.
- **PLANO-0009 concluído e mergeado na `main`** (commit 5339f8a). Revisão visual para estilo madeira/pedra:
    1. Paleta alterada: azul/ciano → tons quentes madeira/pedra (#4a2f1e, #5d4037, #d97706, #c0a040, #c62828).
    2. Funções `_make_wood_panel(w,h)` e `_make_stone_panel(w,h)`.
    3. Barra superior com fundo madeira + ouro, onda, população ("78 / 100"), tempo MM:SS ("12:48"), botões 1x/2x/4x, pausa.
    4. Dock inferior: fundo madeira.
    5. Inspetor esquerdo: fundo pedra + rótulos em tons quentes.
    6. Toast: fundo pedra.
    7. Minimapa: moldura de pedra própria.
- Plano movido para `planos/concluidos/PLANO-0009-revisao-visual-ui.md`.
- Teste de simulação: `test_simulation.gd` → `ALL_TESTS_PASSED`.
- `main.gd` **não alterado**; 13 sinais preservados.

## Funcionando
- Kit UI em `assets/ui/` (hashes OK contra Forge2D).
- HUD instanciado em `main.tscn` como nó `ProceduralHud`, compatível com `main.gd`.
- Minimapa com fundo estático + tick 10 Hz (zero redraw por frame).
- Nenhum `_draw` de crome de UI no jogo.
- 13 sinais intactos.

## Próximo passo (continue por aqui)
- Avaliar próximo plano na fila (ex: PLANO-0002, branch `fix/plano-0002-estabilidade`).

## Bloqueios / dúvidas para o humano
- Teste visual manual de 1280×720 e 1920×1080 não executado por limitação headless (validação automatizada passou).

## Arquivos quentes
- `scripts/ui/hud.gd` (UI completa estilo madeira/pedra)
- `scripts/ui/minimap.gd`, `scenes/ui/hud.tscn`, `assets/ui/`
- `planos/concluidos/PLANO-0009-revisao-visual-ui.md`

## Leitura obrigatória
- `AGENTS.md` · `agentes/README.md` · `MEMORIA.md` deste agente · `planos/concluidos/PLANO-0009-revisao-visual-ui.md` · `planos/concluidos/PLANO-0004-ui-forge.md`
