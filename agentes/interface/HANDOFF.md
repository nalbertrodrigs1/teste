# HANDOFF — interface

**Função de longo prazo:** HUD, minimapa, input e feedback visual — com kit de assets do Forge2D, sem desenho procedural de crome.
**Atualizado em:** 2026-12-13 · **Último commit:** 8be68c8 (main, após merge PLANO-0009) · **Harness:** opencode
**Branch:** `main` (PLANO-0004 mergeado via `feat/plano-0004-ui`)

## Estado atual
- **PLANO-0004 concluído e mergeado na `main`** (commit d8146ae). HUD minimalista funcional com texturas Forge2D.
  - Passo 1: Spec visual em `planos/em-desenvolvimento/artes/GUIA-DE-ESTILO.md`
  - Passo 2: `NoctAssetsForge2D/forge_ui.gd` criado; gera kit + `exports/ui/ui_manifest.json` (20 PNGs, determinístico)
  - Passo 3: Kit importado para `assets/ui/` (20 PNGs + `ui_manifest.json`, hashes OK)
  - Passo 4: `scenes/ui/hud.tscn` + `scripts/ui/hud.gd` (class_name `ProceduralHud`); `main.tscn` aponta para o novo HUD; `main.gd` não alterado
  - Passo 5: `scripts/ui/minimap.gd` (`ProceduralMinimap`): moldura do kit, fundo estático pré-renderizado, tick 10 Hz, sinal `pan_requested` preservado
  - Passo 6: Layout minimalista (dock 9 slots, topo badges+velocidade, inspetor, toast)
  - Passo 7: Código morto removido (`procedural_hud.gd`, `procedural_minimap.gd`)
  - Passo 8: `test_simulation.gd` → `ALL_TESTS_PASSED`
- **PLANO-0009 concluído e mergeado na `main`** (revisão visual estilo madeira/pedra).
- Teste de simulação: `test_simulation.gd` → `ALL_TESTS_PASSED`.
- `main.gd` não alterado; 13 sinais preservados.

## Funcionando
- Kit UI em `assets/ui/` (hashes OK contra Forge2D).
- HUD instanciado em `main.tscn` como nó `ProceduralHud` (CanvasLayer), compatível com `main.gd`.
- Minimapa com fundo estático + tick 10 Hz (zero redraw por frame).
- Nenhum `_draw` de crome de UI no jogo.
- 13 sinais intactos.

## Próximo passo (continue por aqui)
- PLANO-0004 e PLANO-0009 estão concluídos. Avaliar próximo plano na fila (ex: PLANO-0002, branch `fix/plano-0002-estabilidade`).

## Bloqueios / dúvidas para o humano
- Teste visual manual de 1280×720 e 1920×1080 não executado por limitação headless (validação automatizada passou).

## Arquivos quentes
- `scripts/ui/hud.gd`, `scripts/ui/minimap.gd`, `scenes/ui/hud.tscn`, `assets/ui/`
- `scenes/main.tscn` (aponta para o novo HUD via `ProceduralHud`)
- `NoctAssetsForge2D/forge_ui.gd`

## Leitura obrigatória
- `AGENTS.md` · `agentes/README.md` · `MEMORIA.md` deste agente · `planos/concluidos/PLANO-0004-ui-forge.md` · `planos/concluidos/PLANO-0009-revisao-visual-ui.md` · `planos/em-desenvolvimento/artes/GUIA-DE-ESTILO.md`
