# HANDOFF — arte

**Função de longo prazo:** identidade visual isométrica — sprites de edifícios/unidades, tiles, ícones, kit de UI e paleta.
**Atualizado em:** 2026-12-13 · **Último commit:** PLANO-0010 spritesheets · **Harness:** opencode

## Estado atual
- **PLANO-0007 concluído.** Detalhamento dos 35 assets aplicado no Forge2D e sincronizado com o jogo: telhados com telhas/fiadas, paredes com tábuas/pedra, janelas com moldura, props (barris, caixotes, sacos, vegetação), unidades com rosto/cinto/armadura/armas, ícones com textura/brilho/contorno. Dimensões, âncoras e contrato do PLANO-0003 mantidos. `generator_version` subido para 3.
- Forge2D commitado e pushado (`019ca86` em `main`, remoto `https://github.com/nalbertrodrigs1/NoctAssetsForge2D.git`). Determinismo OK.
- **PLANO-0010 concluído (melhoria de assets):**
  - `forge_2d.gd`: `GENERATOR_VERSION` 3→4, adicionados `_make_spritesheet()`, 3 spritesheets (carrier_walk 4 frames, windmill_spin 8 frames, water_flow 4 frames), metadados `animation` no manifesto. Forge2D `d8cf028` pushado na `main`.
  - 38 assets no Forge2D (35 originais + 3 novos). Hashes dos 35 originais inalterados (determinismo OK).
  - `economy_data.gd`: adicionadas chaves `tile_water_flow`, `bldg_windmill_spin`, `unit_carrier_walk` em `ASSET_PATHS`. Jogo `c524a5c` pushado na branch `feat/plano-0010-melhoria-assets`.
  - Validação: `sync_assets.ps1 -CheckOnly` → `CHECK_OK (38)`, `validate_assets.gd` → `ALL_ASSETS_OK (38)`, `test_simulation.gd` → `ALL_TESTS_PASSED`.
- O jogo recebeu os 38 PNGs + `manifest.json` em `assets/procedural/` (PNGs + `.import` + `manifest.json`), sincronizado via `tools/sync_assets.ps1`.
- Commit do jogo `ed42e3a` na branch `feat/plano-0007-detalhamento` (36 arquivos). **Merge na `main` e push feitos** (`8922426`).
- **Observação:** o HEAD do jogo avançou para `bd92a06` e o Forge2D para `d8cf028` (PLANO-0010 mergeado na main do Forge2D). O HEAD do jogo está na branch `feat/plano-0010-melhoria-assets`, pendente de merge na `main`.
- Novos estados (trigo 0–3, estradas 1–3, construção 0/1, dano 0/1, fazenda/moinho ativos, carregador carregado) estão em `ASSET_PATHS`, mas **o gameplay ainda não os usa** — ficam para o PLANO-0005.

## Funcionando
- Gerar assets headless: `forge_2d.gd`.
- Sincronizar com hash: `tools/sync_assets.ps1`.
- Validar import: `tools/validate_assets.gd`.
- Suíte de simulação sem regressão.

## Próximo passo (comece por aqui)
1. Fazer merge da branch `feat/plano-0010-melhoria-assets` na `main` do jogo e push.
2. Atualizar o ROADMAP e mover PLANO-0010 para `concluidos/`.
3. Manter `forge_2d.gd` como fonte oficial dos assets; não editar PNG à mão.

## Bloqueios / dúvidas para o humano
- Sem bloqueios. Forge2D já tem remoto e está publicado.

## Arquivos quentes
- `NoctAssetsForge2D/forge_2d.gd`, `exports/`, `CONTRATO.md`
- `assets/procedural/`, `tools/sync_assets.ps1`, `tools/validate_assets.gd`
- `scripts/economy_data.gd` (somente `ASSET_PATHS`)

## Leitura obrigatória
- `AGENTS.md` · `agentes/README.md` · `MEMORIA.md` deste agente · `planos/concluidos/PLANO-0003-assets-forge.md` · `planos/concluidos/PLANO-0007-detalhamento-assets.md` · `planos/concluidos/PLANO-0010-melhoria-assets.md`
