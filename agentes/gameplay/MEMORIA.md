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

## Não repetir

- (vazio)

## Referências

- `scripts/test_simulation.gd` (contrato mínimo de comportamento).
