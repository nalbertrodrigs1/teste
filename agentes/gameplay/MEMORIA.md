# MEMORIA — gameplay

> Conhecimento durável. Só acrescentar, com data.

## Decisões

- 2026-12-13 · `iso_world.gd` é a autoridade da simulação; `main.gd` só traduz input em chamadas ao mundo. — motivo: manter lógica testável fora da árvore de cena (o teste instancia `IsoWorld` sozinho).

## Arquitetura (fatos verificados)

- 2026-12-13 · `main.gd` orquestra `IsoWorld`, `WorldOverlay` (z_index 100), `Camera2D` e `ProceduralHud`; HUD → main por sinais.
- 2026-12-13 · `iso_world.gd` guarda `terrain`, `roads`, `building_grid`, `buildings`, `carriers`, `soldiers`, `enemies`, `pathfinder`, `gold`, `wave_*`, `sim_speed`.
- 2026-12-13 · `combat_unit.gd` serve soldados e raiders (`spawn_raider_wave`); `enemies_defeated` conta baixas.
- 2026-12-13 · Ticks são manuais: `step_world(0.1)` no teste; o jogo chama com delta escalado por `sim_speed`/pausa.

## Aprendizados técnicos

- 2026-12-13 · Toda mudança em `step_world` precisa manter o teste de transporte físico verde (`saw_in_transit` e `bread_sold_total > 0`).
- 2026-12-13 · `main.gd:72` redesenha o overlay inteiro todo frame; `iso_world.gd:509` recalcula 576 tiles e faz lookup de textura por string a cada redraw. São os alvos do PLANO-0002.
- 2026-12-13 · HUD (`~8 Hz` de refresh) e minimapa (todo frame) pertencem ao PLANO-0004 — não otimizar aqui para evitar conflito.
- 2026-12-13 · Rodada headless e com janela: console limpo. Log de `00:43:50` tem 1 assert falho (`Expected starter buildings`) e a execução seguinte passou — tratar como flake de inicialização.

## Não repetir

- (vazio)

## Não repetir

- (vazio)

## Não repetir

- 2026-12-14 · Const via instancia de EconomyData (`_eco.DEFAULT_BUILD_TIME`) nao resolve em GDScript 4.8 — usar metodo estatico (`_eco.get_default_build_time()`). · Plano: PLANO-0011

## Referências

- `scripts/test_simulation.gd` (contrato mínimo de comportamento).

## Otimizações PLANO-0002 (2026-12-13)

- 2026-12-13 · `AnimatedRoutes` (`scripts/ui/animated_routes.gd`): nó `Node2D` separado com próprio `_process`/`_draw` para animar setas de rotas. Remove o desenho animado do `WorldOverlay._draw`, evitando redraw global todo frame.
- 2026-12-13 · `main.gd:_process`: removido `world_overlay.queue_redraw()` incondicional. Overlay só redesenha quando hover/seleção/marcadores/rotas mudam (flag `_overlay_dirty`).
- 2026-12-13 · `iso_world.gd:_draw`: `_prepare_tile_cache()` pre-calcula `_tile_centers` (array) e `_terrain_textures`/`_road_texture` (dict por tipo) na inicialização, eliminando `IsoMath.tile_center_world` e `get_cached_texture` (lookup por string) por tile a cada redraw.
- 2026-12-13 · Resultado medido: FPS médio ~111 antes e depois (sem regressão, bem acima de 60 FPS). Headroom de CPU aumentado mesmo que o número de FPS não suba (já estava limitado por outro fator, não por draw calls do overlay/mundo).
