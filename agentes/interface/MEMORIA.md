# MEMORIA — interface

> Conhecimento durável. Só acrescentar, com data.

## Decisões

- 2026-12-13 · HUD é procedural (`_draw` de polígonos), sem `.tscn` nem Control nodes. — motivo: estilo tático próprio e ausência de dependência de tema. Não migrar para tema sem plano.
- 2026-12-13 · Comunicação HUD → jogo só por sinais; HUD não chama `iso_world` direto.
- 2026-12-13 · UI da fase 1 será **kit de texturas** gerado em `NoctAssetsForge2D/forge_ui.gd`; o Godot não desenha mais crome com polígonos. — motivo: pedido do humano + performance. Plano: PLANO-0004.
- 2026-12-13 · `forge_ui.gd` é arquivo **novo**, separado do `forge_2d.gd` (dono: PLANO-0003). — motivo: permitir os dois chats em paralelo.
- 2026-12-13 · O novo HUD mantém `class_name ProceduralHud` e o node `ProceduralHud` em `main.tscn`, para que `main.gd` (@onready var hud: ProceduralHud = $ProceduralHud) não precise ser alterado. — motivo: preservar o contrato com o PLANO-0002 sem editar main.gd.
- 2026-12-13 · Contrato de 13 sinais com `main.gd` deve ser preservado; `main.gd` não é editado pelo 0004.
- 2026-12-13 · Minimapa: fundo estático pré-renderizado + atualização por mudança/10 Hz; nunca 60 Hz. Implementado em scripts/ui/minimap.gd (ProceduralMinimap) com Image pré-renderizada para o terreno e _tick controlado por TICK_INTERVAL (0.1s).
- 2026-12-13 · Layout minimalista do HUD (scripts/ui/hud.gd): topo com badges ouro/onda + rótulos dinâmicos e velocidade; dock inferior com 9 slots de ferramenta (textura preenchida/vazia do kit); inspetor esquerdo com título, barra HP, barra ciclo, estoque e botões de ação; toast; sem elementos decorativos nem desenho procedural.
- 2026-12-13 · Código morto removido no passo 7 do PLANO-0004: scripts/procedural_hud.gd e scripts/procedural_minimap.gd apagados. O novo HUD mantém class_name ProceduralHud, então main.gd (@onready var hud: ProceduralHud = $ProceduralHud) não precisa mudar.
- 2026-12-13 · PLANO-0004 mergeado na `main` (commit d8146ae). Resolvido conflito em scenes/main.tscn: manteve AnimatedRoutes (PLANO-0005) + novo nó ProceduralHud (instância de scenes/ui/hud.tscn). main.gd inalterado, 13 sinais preservados.

## Contrato HUD → main.gd (2026-12-13)

`tool_selected`, `speed_requested`, `wave_call_requested`, `center_camera_requested`, `minimap_pan_requested`, `hire_carrier_requested`, `start_link_requested`, `clear_links_requested`, `toggle_pause_requested`, `demolish_building_requested`.

## Aprendizados técnicos

- 2026-12-13 · `procedural_hud.gd` é o maior arquivo do projeto; mudanças de layout exigem teste visual em 1280×720 e em janela maior (o stretch é `expand`).
- 2026-12-13 · Minimapa vive em arquivo separado, mas é instanciado/posicionado pelo HUD — mexer em um afeta o outro.
- 2026-12-13 · HUD faz `refresh_all()` a cada 0,12 s (~8 Hz) e o minimapa redesenha todo frame; os dois são o maior custo de UI.

## Não repetir

- (vazio)

## Referências

- `scripts/procedural_hud.gd` (linhas ~522–556 mostram as zonas do layout).
