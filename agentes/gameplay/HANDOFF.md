# HANDOFF — gameplay

**Função de longo prazo:** sistemas de RTS — unidades, ordens, combate, pathfinding, câmera, ondas — mantendo a simulação determinística e testável.
**Atualizado em:** 2026-12-13 · **Último commit:** passo 6 do plano-0002 (re-medição) · **Harness:** opencode

## Estado atual
- Dono do **PLANO-0002** (console limpo + render leve), passos 1–6 concluídos na branch `fix/plano-0002-estabilidade`.
- Console limpo: não reproduzido (headless e editor).
- Teste determinístico: 20/20 `ALL_TESTS_PASSED`.
- Baseline (antes): FPS médio ~111, min ~107 (após warm-up), max ~145, 30 unidades, headless Godot 4.8 console.
- Após otimizações (passos 4-5): FPS médio ~111, min ~107, max ~145 — sem regressão vs baseline.
- Overlay: `queue_redraw()` todo frame removido de `main.gd:_process`; `AnimatedRoutes` (`scripts/ui/animated_routes.gd`) desenha rotas em nó separado; overlay redraw só quando estado muda.
- Mundo: `iso_world.gd:_draw` usa centros de tiles pre-calculados (`_tile_centers`) e texturas pre-resolvidas (`_terrain_textures`, `_road_texture`), eliminando lookup por string e `IsoMath.tile_center_world` por tile.
- Próximo: passo 7 — fechar handoff/histórico, commit e merge na `main`.

## Funcionando
- Teste de simulação cobre 50 s de economia, transporte físico, venda e onda.
- `ALL_TESTS_PASSED` com o Godot local.

## Próximo passo (comece por aqui)
1. Revisar o `Registro` do `PLANO-0002` (tabela antes/depois preenchida).
2. Atualizar `HANDOFF.md` e `HISTORICO.md` deste agente (este arquivo).
3. Commit com `Plano: PLANO-0002` e `Agente: gameplay`.
4. Mover `PLANO-0002` de `planos/em-execucao/` para `planos/concluidos/`.
5. Merge da branch `fix/plano-0002-estabilidade` na `main` e push.

## Bloqueios / dúvidas para o humano
- Os “erros de console” vistos no editor: pedir print/texto exato se não reproduzirem.

## Arquivos quentes
- `scripts/main.gd`, `scripts/iso_world.gd`, `scripts/test_simulation.gd`

## Leitura obrigatória
- `AGENTS.md` · `agentes/README.md` · `MEMORIA.md` deste agente · `planos/em-execucao/PLANO-0002-console-e-render.md`
