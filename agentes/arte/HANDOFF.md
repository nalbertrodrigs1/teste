# HANDOFF — arte

**Função de longo prazo:** identidade visual isométrica — sprites de edifícios/unidades, tiles, ícones, kit de UI e paleta.
**Atualizado em:** 2026-12-13 · **Último commit:** PLANO-0007 detalhamento · **Harness:** opencode

## Estado atual
- **PLANO-0007 concluído.** Detalhamento dos 35 assets aplicado no Forge2D e sincronizado com o jogo: telhados com telhas/fiadas, paredes com tábuas/pedra, janelas com moldura, props (barris, caixotes, sacos, vegetação), unidades com rosto/cinto/armadura/armas, ícones com textura/brilho/contorno. Dimensões, âncoras e contrato do PLANO-0003 mantidos. `generator_version` subido para 3.
- Forge2D commitado e pushado (`019ca86` em `main`, remoto `https://github.com/nalbertrodrigs1/NoctAssetsForge2D.git`). Determinismo OK: 2 runs, 36 arquivos com hashes idênticos.
- O jogo recebeu os 35 PNGs + `manifest.json` em `assets/procedural/` (PNGs + `.import` + `manifest.json`), sincronizado via `tools/sync_assets.ps1`.
- Validação final: `sync_assets.ps1 -CheckOnly` → `CHECK_OK`, `validate_assets.gd` → `ALL_ASSETS_OK (35)`, `test_simulation.gd` → `ALL_TESTS_PASSED`.
- Commit do jogo `ed42e3a` na branch `feat/plano-0007-detalhamento` (36 arquivos). **Merge na `main` e push feitos** (`8922426`).
- **Observação:** o HEAD do jogo avançou para `bd92a06` e o Forge2D para `2b90560` — outra sessão concluiu e mergeou PLANO-0004 (kit de UI) e PLANO-0009 (revisão visual UI) na `main`. O HANDOFF estava defasado; este registro reflete o estado observado em `git status`/`git log`.
- Novos estados (trigo 0–3, estradas 1–3, construção 0/1, dano 0/1, fazenda/moinho ativos, carregador carregado) estão em `ASSET_PATHS`, mas **o gameplay ainda não os usa** — ficam para o PLANO-0005.

## PLANO-0010 em andamento (melhoria de assets)
- **Branch:** `feat/plano-0010-melhoria-assets` (criada, no jogo e no Forge2D).
- `forge_2d.gd` modificado: `GENERATOR_VERSION` 3→4, adicionados `_make_spritesheet()`, 3 spritesheets (carrier_walk 4 frames, windmill_spin 8 frames, water_flow 4 frames), metadados `animation` no manifesto.
- `economy_data.gd` modificado: adicionadas chaves `tile_water_flow`, `bldg_windmill_spin`, `unit_carrier_walk` em `ASSET_PATHS`.
- Forge2D gerado com 38 assets (35 originais + 3 novos). Determinismo OK: hashes dos 35 originais idênticos entre runs.
- `sync_assets.ps1` rodado: SYNC_OK com 38 assets.
- **.import files criados manualmente** para os 3 novos spritesheets (Godot headless não auto-importa PNGs novos).
- `tools/import_new_assets.gd` criado para forçar import via `ResourceImporterTexture` — aguardando execução.
- Pendente: `validate_assets.gd` → `ALL_ASSETS_OK`, `test_simulation.gd` → `ALL_TESTS_PASSED`, commit e push.

## Funcionando
- Gerar assets headless: `forge_2d.gd`.
- Sincronizar com hash: `tools/sync_assets.ps1`.
- Validar import: `tools/validate_assets.gd`.
- Suíte de simulação sem regressão.

## Próximo passo (comece por aqui)
1. Aguardar/conferir `tools/import_new_assets.gd` (import dos 3 spritesheets via ResourceImporterTexture).
2. Rodar `validate_assets.gd` → `ALL_ASSETS_OK (38)`.
3. Rodar `test_simulation.gd` → `ALL_TESTS_PASSED`.
4. Rodar `sync_assets.ps1 -CheckOnly` → `CHECK_OK`.
5. Commit e push na branch `feat/plano-0010-melhoria-assets`, depois merge na `main`.
6. Atualizar HANDOFF/HISTORICO e MEMORIA (se houver decisão durável).

## Bloqueios / dúvidas para o humano
- Sem bloqueios. Forge2D já tem remoto e está publicado.

## Arquivos quentes
- `NoctAssetsForge2D/forge_2d.gd`, `exports/`, `CONTRATO.md`
- `assets/procedural/`, `tools/sync_assets.ps1`, `tools/validate_assets.gd`, `tools/import_new_assets.gd`
- `scripts/economy_data.gd` (somente `ASSET_PATHS`)

## Leitura obrigatória
- `AGENTS.md` · `agentes/README.md` · `MEMORIA.md` deste agente · `planos/concluidos/PLANO-0003-assets-forge.md` · `planos/concluidos/PLANO-0007-detalhamento-assets.md` · `planos/em-desenvolvimento/PLANO-0010-melhoria-assets.md`
