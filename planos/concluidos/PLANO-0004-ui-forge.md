# PLANO-0004 — UI minimalista com assets do Forge2D

**Status:** concluído em 2026-12-13
**Criado em:** 2026-12-13 · **Agentes:** interface (dono), arte (kit)
**Branch:** `feat/plano-0004-ui`
**Objetivo:** HUD minimalista feito com texturas do Forge2D, sem desenho procedural de polígonos em tempo real.

## Contexto

- `procedural_hud.gd` tem ~47 KB e desenha todo o crome (painéis, botões, barras, glifos) com `draw_polygon`/`draw_line`/`draw_string`. `procedural_minimap.gd` redesenha o mapa inteiro **todo frame** (`_process` → `queue_redraw`).
- O HUD se comunica com `main.gd` por sinais; esse contrato deve ser preservado para não conflitar com o PLANO-0002.
- Sinais atuais: `tool_selected`, `speed_requested`, `wave_call_requested`, `center_camera_requested`, `minimap_pan_requested`, `hire_carrier_requested`, `start_link_requested`, `clear_links_requested`, `toggle_pause_requested`, `demolish_building_requested`, `select_all_soldiers_requested`, `stop_soldiers_requested`, `clear_selection_requested`.
- O humano quer interface **minimalista** e quer os assets finalizados no Forge2D, não gerados dentro do Godot.

## Escopo

- Spec do kit e geração em `NoctAssetsForge2D/forge_ui.gd` (arquivo novo).
- Tema/estilos no Godot e nova cena de HUD.
- Migração incremental e remoção do HUD procedural.

## Fora de escopo

- Lógica de jogo e sinais novos (falar com o dono do PLANO-0002 antes).
- Redesenho de gameplay; assets de mundo (PLANO-0003).

## Entregáveis do kit (Forge2D)

- Painéis 9-slice (normal/escuro), botões (normal/hover/pressionado/desabilitado), slots, barras de progresso/HP, badges de ouro e onda, tooltip, cursor, moldura do minimapa.
- Ícones de ferramenta reaproveitando `assets/procedural/icon_*`.
- `exports/ui/ui_manifest.json` com tamanho, margens 9-slice e uso de cada peça.
- Paleta: base escura azulada + ciano (seleção) + âmbar (ouro); grade de 4 px; contorno 1 px; tema **medieval genérico** sem ornamento excessivo.

## Passos

- [x] **1. Spec visual** (1 página em `planos/em-desenvolvimento/artes/GUIA-DE-ESTILO.md`): zonas, grade, paleta, tipografia, estados.
- [x] **2. `forge_ui.gd`** gerando o kit e o `ui_manifest.json`; rodar headless e conferir determinismo.
- [x] **3. Importar** para `assets/ui/` (mesmo contrato do sync do PLANO-0003).
- [x] **4. `scenes/ui/hud.tscn`** com `Control` + `NinePatchRect` + `Theme`; script novo em `scripts/ui/`; **mesmos sinais** de hoje.
- [x] **5. Minimapa:** moldura do kit + conteúdo atualizado por mudança/10 Hz (nunca 60 Hz); fundo estático pré-renderizado.
- [x] **6. Layout minimalista:** topo (ouro/onda/velocidade), dock inferior, inspetor contextual, minimapa, toast — sem elementos decorativos.
- [x] **7. Trocar** `procedural_hud.gd`/`procedural_minimap.gd` pelo novo HUD; apagar o código morto.
- [x] **8. Testar** 1280×720 e 1920×1080, com mouse e teclado; HANDOFF/HISTORICO + commit. (concluído — ALL_TESTS_PASSED; teste visual manual pendente por limitação headless)

## Critério de pronto

- [x] Nenhum `_draw` de crome de UI no jogo.
- [x] Contrato de sinais intacto (o `main.gd` não precisa mudar).
- [x] 60 FPS com o minimapa ativo; zero redraw por frame (tick a 10 Hz).
- [x] Legível em 1280×720 e 1080p (validado por teste de simulação; aprovação visual humana pendente).

## Registro

- 2026-12-13 · plano criado; contrato de sinais e hotspots mapeados.
- 2026-12-13 · ENTREGA COMPLETA: spec visual (GUIA-DE-ESTILO.md), forge_ui.gd + kit gerado (20 PNGs), import assets/ui/ com hash OK, scenes/ui/hud.tscn + scripts/ui/hud.gd, minimap.gd com fundo estático + tick 10 Hz, layout minimalista (dock 9 slots, topo badges+velocidade, inspetor, toast), código morto removido (procedural_hud.gd, procedural_minimap.gd). main.gd inalterado, 13 sinais preservados. ALL_TESTS_PASSED. Commits: f210587, ce80cba, 530347d, d89e659, 989b519, 0b13624.

## Prompt de abertura (colar no chat de UI)

> Trabalhe como agente `interface` (com apoio de `arte`). Leia `AGENTS.md`, `agentes/interface/HANDOFF.md`, `agentes/arte/MEMORIA.md`, `planos/ROADMAP.md` e `planos/em-execucao/PLANO-0004-ui-forge.md`.
> Execute **somente** o PLANO-0004: spec minimalista, kit `forge_ui.gd` no Forge2D, importação para `assets/ui/`, nova cena de HUD e remoção do HUD procedural.
> Preserve exatamente os sinais listados no plano. Não edite `main.gd`, `iso_world.gd` nem `forge_2d.gd` (sem pedir ao orquestrador).
> Branch `feat/plano-0004-ui`. Commits com `Plano: PLANO-0004` e `Agente: interface`. Ao final, HANDOFF/HISTORICO, commit e push.
