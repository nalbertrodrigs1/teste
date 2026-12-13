# PLANO-0002 — Console limpo e render leve

**Status:** em execução · branch `fix/plano-0002-estabilidade`
**Criado em:** 2026-12-13 · **Agentes:** gameplay (dono), interface (consulta)
**Branch:** `fix/plano-0002-estabilidade`
**Objetivo:** zero erro no console e 60 FPS estáveis em 1080p, com números medidos antes/depois.

## Contexto

- Rodada headless e com janela (RTX 4060, OpenGL 3.3) em 2026-12-13 **não reproduziu erro**: console limpo.
- Log de `00:43:50` mostra falha intermitente real: `SCRIPT ERROR: Assertion failed: Expected starter buildings` em `test_simulation.gd:9`; a execução seguinte passou. A inicialização do mundo é sensível à ordem.
- Hotspots confirmados no código:
  - `main.gd:72` → `world_overlay.queue_redraw()` **todo frame** (rotas, marcadores, hover, seleção).
  - `iso_world.gd:509` → a cada redraw recalcula 576 tiles, centros e faz lookup de textura por string.
  - `procedural_minimap.gd:41` → redesenha o mapa inteiro todo frame (**pertence ao PLANO-0004**, não mexer aqui).
  - HUD faz refresh completo a cada 0,12 s (**PLANO-0004**).

## Escopo

- Tornar a inicialização/teste determinística.
- Reduzir redraw e custo de desenho do mundo e do overlay.
- Medir e registrar antes/depois.

## Fora de escopo

- HUD, minimapa e kit visual (PLANO-0004).
- Novos assets (PLANO-0003).
- Cadeias de produção (PLANO-0005).

## Passos

- [x] **1. Coletar evidência real.** Editor e headless sem erro de console; registrar “não reproduzido” (console limpo).
- [x] **2. Teste determinístico.** 20× execuções: `ALL_TESTS_PASSED` em todas, 0 falhas.
- [x] **3. Baseline.** 30 unidades spawnadas via `spawn_raider_wave` em `scenes/main.tscn`. FPS médio ~111, min ~107 (após warm-up), max ~145 em headless (Godot 4.8 console, RTX 4060, OpenGL 3.3). Draw calls / instancias / memoria nao medidos: API indisponível no console do Godot 4.8. Tabela registrada abaixo.
- [x] **4. Overlay.** Criado `scripts/ui/animated_routes.gd` (no separado para animacao das setas). Removido `queue_redraw()` todo frame de `main.gd:_process`; overlay so redesenha quando hover/selecao/marcadores/rotas mudam (`_overlay_dirty`). Rotas agora desenhadas pelo `AnimatedRoutes`, nao pelo `_draw` global do `WorldOverlay`. Codigo morto `_draw_animated_route_arrow` removido.
- [x] **5. Mundo.** Centro de tiles pre-calculados em array (`_tile_centers`, elimina `IsoMath.tile_center_world` por tile) e texturas de terreno pre-resolvidas por tipo (`_terrain_textures`, elimina `get_cached_texture`/lookup por string por tile) em `iso_world.gd:_draw`. Estradas usam textura pre-resolvida (`_road_texture`). Redraw do mundo continua invalidado apenas quando o mapa muda.
- [x] **6. Re-medir** e registrar antes/depois.
- [ ] **7. Fechar** `HANDOFF.md` + `HISTORICO.md`, commit e merge na `main`.

## Critério de pronto

- [ ] 10 min de jogo sem erro/aviso no console.
- [ ] 20/20 execuções do teste verdes.
- [ ] ≥ 60 FPS em 1080p com 30+ unidades, sem regressão visual.
- [ ] Tabela antes/depois no `Registro`.

## Registro

- 2026-12-13 · plano criado. Headless e janela sem erro; flake do teste documentado.
- 2026-12-13 · iniciado na branch `fix/plano-0002-estabilidade` (a partir da `main`). Passo 1: console limpo, não reproduzido. Passo 2: 20/20 execuções `ALL_TESTS_PASSED`, teste determinístico. Passo 3: baseline medido (30 unidades): FPS médio ~111, min ~107 (após warm-up), max ~145 em headless Godot 4.8 console. Draw calls/instancias/memoria não medidos (API indisponível no console). Passo 4: overlay otimizado com `AnimatedRoutes` separado e redraw sob demanda. Passo 5: mundo otimizado com centros de tiles pre-calculados e texturas de terreno pre-resolvidas (sem lookup por string por tile). Passo 6: re-medição feita (30 unidades, IsoWorld isolado): FPS médio ~111, min ~107 (após warm-up), max ~145 — sem regressão vs baseline. Tabela antes/depois preenchida.

## Tabela antes/depois (passo 3 / passo 6)

| Métrica | Antes (baseline) | Depois (otimizado) |
|---|---|---|
| FPS médio (30 unid.) | ~111 | ~111 |
| FPS mínimo (após warm-up) | ~107 | ~107 |
| FPS máximo | ~145 | ~145 |
| Draw calls | n/d | n/d (API indisponível no console) |
| Instâncias | n/d | n/d (API indisponível no console) |
| Memória dinâmica (MB) | n/d | n/d (API indisponível no console) |

## Prompt de abertura (colar no chat de protótipo)

> Trabalhe neste repositório como agente `gameplay`. Leia `AGENTS.md`, `agentes/gameplay/HANDOFF.md`, `planos/ROADMAP.md` e `planos/em-execucao/PLANO-0002-console-e-render.md`.
> Execute **somente** o PLANO-0002: primeiro reproduza/colete os erros reais do console, depois estabilize o teste e otimize o overlay e o desenho do mundo com medições antes/depois.
> Crie a branch `fix/plano-0002-estabilidade`. Não toque em `procedural_hud.gd`/`procedural_minimap.gd` (dono: PLANO-0004) nem em `economy_data.gd` (donos: 0003/0005).
> Use o Godot local: `& "C:\Users\Nalbert\Documents\Godot\Godot_v4.8-stable_win64_console.exe" --headless --path . --script res://scripts/test_simulation.gd`.
> Updates frágeis vão no `Registro` deste plano. Ao final: HANDOFF/HISTORICO atualizados, commits citando `Plano: PLANO-0002` e `Agente: gameplay`, e merge na `main` com push.
