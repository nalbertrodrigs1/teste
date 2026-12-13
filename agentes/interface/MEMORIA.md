# MEMORIA — interface

> Conhecimento durável. Só acrescentar, com data.

## Decisões

- 2026-12-13 · HUD é procedural (`_draw` de polígonos), sem `.tscn` nem Control nodes. — motivo: estilo tático próprio e ausência de dependência de tema. Não migrar para tema sem plano.
- 2026-12-13 · Comunicação HUD → jogo só por sinais; HUD não chama `iso_world` direto.

## Contrato HUD → main.gd (2026-12-13)

`tool_selected`, `speed_requested`, `wave_call_requested`, `center_camera_requested`, `minimap_pan_requested`, `hire_carrier_requested`, `start_link_requested`, `clear_links_requested`, `toggle_pause_requested`, `demolish_building_requested`.

## Aprendizados técnicos

- 2026-12-13 · `procedural_hud.gd` é o maior arquivo do projeto; mudanças de layout exigem teste visual em 1280×720 e em janela maior (o stretch é `expand`).
- 2026-12-13 · Minimapa vive em arquivo separado, mas é instanciado/posicionado pelo HUD — mexer em um afeta o outro.

## Não repetir

- (vazio)

## Referências

- `scripts/procedural_hud.gd` (linhas ~522–556 mostram as zonas do layout).
