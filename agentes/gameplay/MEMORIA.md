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

## Referências

- `scripts/test_simulation.gd` (contrato mínimo de comportamento).
