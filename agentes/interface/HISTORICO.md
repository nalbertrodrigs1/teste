# HISTORICO — interface

> Diário append-only. Data · o que foi feito · commit.

- 2026-12-13 · Agente criado; zonas do HUD e sinais mapeados · commit inicial
- 2026-12-13 · Designado dono do PLANO-0004 (UI minimalista com kit do Forge2D) · docs da fase 1
- 2026-12-13 · PLANO-0004 passos 1–4: spec visual (GUIA-DE-ESTILO.md), forge_ui.gd + kit gerado (20 PNGs), import para assets/ui/ com hash OK, scenes/ui/hud.tscn + scripts/ui/hud.gd, main.tscn refeito, main.gd inalterado · commits ce80cba (jogo) e 2b90560 (Forge2D)
- 2026-12-13 · PLANO-0004 passo 5: scripts/ui/minimap.gd (ProceduralMinimap) com moldura do kit, fundo estático pré-renderizado, tick a 10 Hz, sinal pan_requested preservado; integrado ao HUD como nó Minimap · scripts/ui/hud.gd atualizado para usar o minimapa · main.gd inalterado
- 2026-12-13 · PLANO-0004 passo 6: layout minimalista — dock com 9 slots de ferramenta (slots preenchidos/vazios), topo com badges ouro/onda/velocidade com rótulos dinâmicos, inspetor esquerdo com título, barra HP, barra ciclo/produção, estoque e botões de ação (selecionar todos/parar/demolir), toast — sem elementos decorativos · main.gd inalterado
- 2026-12-13 · PLANO-0004 passo 7: removido código morto scripts/procedural_hud.gd (~47 KB, _draw de polígonos) e scripts/procedural_minimap.gd (redesenho a 60 Hz). O HUD ativo é agora exclusivamente scripts/ui/hud.gd + scripts/ui/minimap.gd com texturas do kit Forge2D. main.gd e scenes/main.tscn inalterados (usam class_name ProceduralHud / node ProceduralHud).
- 2026-12-13 · PLANO-0004 passo 8: validação ALL_TESTS_PASSED em test_simulation.gd. Teste visual manual de 1280×720/1920×1080 não executado por limitação headless do ambiente. PLANO-0004 concluído (passos 1–8). Commits: 989b519 (layout), 0b13624 (remoção procedural).
- 2026-12-13 · PLANO-0004 mergeado na `main` (commit d8146ae). Resolvido conflito em scenes/main.tscn (mantido AnimatedRoutes do PLANO-0005 + novo HUD). Validação ALL_TESTS_PASSED na main.
- 2026-12-13 · Encerramento de sessão: PLANO-0004 e PLANO-0009 concluídos e mergeados na `main`. HUD minimalista ativo com texturas Forge2D, código procedural removido, 13 sinais preservados. test_simulation: ALL_TESTS_PASSED.
