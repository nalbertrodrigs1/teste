# HANDOFF — gameplay

**Função de longo prazo:** sistemas de RTS — unidades, ordens, combate, pathfinding, câmera, ondas — mantendo a simulação determinística e testável.
**Atualizado em:** 2026-12-14 · **Último commit:** PLANO-0011 testes/asserts (ALL_TESTS_PASSED) · **Harness:** opencode

## Estado atual

- Dono do **PLANO-0002** (console limpo + render leve), concluído e pendente de merge na `main`.
- Dono do **PLANO-0011** (ligar estágios de trigo, construção/dano e carga do carregador nas regras de gameplay), concluído na branch `feat/plano-0011-gameplay-regras`.
- Console limpo: não reproduzido (headless e editor).
- Teste determinístico: 20/20 `ALL_TESTS_PASSED`.
- Teste de simulação cobre 120 s de cadeia completa (água → trigo → farinha → pão → ouro) + construção de edifício, dano suspendendo produção/entrega, recusa de entrega a edifício danificado, e onda de combate.
- Overlay: `queue_redraw()` todo frame removido de `main.gd:_process`; `AnimatedRoutes` desenha rotas em nó separado; overlay redraw só quando estado muda.
- Mundo: `iso_world.gd:_draw` usa centros de tiles pre-calculados (`_tile_centers`) e texturas pre-resolvidas (`_terrain_textures`, `_road_texture`).

## PLANO-0011 entregado (branch feat/plano-0011-gameplay-regras)

- `building.gd`: edifício nasce em construção (`build_progress`/`build_time`); só produz e aceita entregas quando concluído (`is_constructed`/`can_produce`/`can_accept_input`). Dano abaixo do limiar `HP_DAMAGE_THRESHOLD` suspende produção e entrada de input. Texturas `bldg_construction_*` / `bldg_damage_*` selecionadas por estado no `_draw`.
- `economy_data.gd`: `DEFAULT_BUILD_TIME` (6.0 s) e `HP_DAMAGE_THRESHOLD` (0.3) via métodos estáticos `get_default_build_time()` / `get_hp_damage_threshold()` (const via instância não resolve em GDScript 4.8).
- `carrier.gd`: `_start_job` recusa iniciar entrega se origem ou destino não estiverem operantes (`can_produce()` / `can_accept_input()`).
- `test_simulation.gd`: asserts de construção, dano grave e recusa de entrega; `ALL_TESTS_PASSED`.

## Próximo passo (comece por aqui)

1. Atualizar `Registro` do `planos/em-execucao/PLANO-0011-...` com critério de pronto atingido.
2. Mover `PLANO-0011` de `planos/em-execucao/` para `planos/concluidos/`.
3. Commit com `Plano: PLANO-0011` e `Agente: gameplay`.
4. Fazer merge da branch `feat/plano-0011-gameplay-regras` na `main` e push.
5. Pendente: merge do PLANO-0002 (`fix/plano-0002-estabilidade`) na `main`.

## Bloqueios / dúvidas para o humano

- Os “erros de console” vistos no editor: pedir print/texto exato se não reproduzirem.

## Arquivos quentes

- `scripts/main.gd`, `scripts/iso_world.gd`, `scripts/building.gd`, `scripts/carrier.gd`, `scripts/economy_data.gd`, `scripts/test_simulation.gd`

## Leitura obrigatória

- `AGENTS.md` · `agentes/README.md` · `MEMORIA.md` deste agente · `planos/em-execucao/PLANO-0011-ligar-estagios-construcao-dano-carga.md`
