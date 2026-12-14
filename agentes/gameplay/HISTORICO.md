# HISTORICO — gameplay

> Diário append-only. Data · o que foi feito · commit.

- 2026-12-13 · Agente criado; inventário inicial de `iso_world.gd`, `main.gd` e teste de simulação · commit inicial
- 2026-12-13 · Diagnóstico de console/render; designado dono do PLANO-0002 · docs da fase 1
- 2026-12-13 · PLANO-0002 passo 1-2: console limpo (não reproduzido) + 20/20 ALL_TESTS_PASSED · eb195c7
- 2026-12-13 · PLANO-0002 passo 3: baseline medido (FPS ~111, 30 unidades) · d34f842
- 2026-12-13 · PLANO-0002 passo 4: overlay com redraw sob demanda + AnimatedRoutes · 0d007bd
- 2026-12-13 · PLANO-0002 passo 5: mundo com centros de tiles pre-calculados e texturas pre-resolvidas · 14306e5
- 2026-12-13 · PLANO-0002 passo 6: re-medição antes/depois (sem regressão, ~111 FPS) · 41dc772
- 2026-12-14 · PLANO-0011: estado de construção em building.gd (build_progress/is_constructed), impacto de dano (can_produce/can_accept_input suspensos quando criticamente danificado), texturas construção/dano no _draw · a32f777 / cf3b2ff
- 2026-12-14 · PLANO-0011: economy_data.gd com DEFAULT_BUILD_TIME/HP_DAMAGE_THRESHOLD via metodos estáticos · 18ab1bb / 446bcaa
- 2026-12-14 · PLANO-0011: carrier recusa entrega a edificio inoperante (_start_job) · f8507c9
- 2026-12-14 · PLANO-0011: asserts de construcao/dano/entrega no test_simulation.gd (ALL_TESTS_PASSED) · 6e85ab8 / 5363682 / c74c486 / 3870039 / 5141003
