# HANDOFF — arte

**Função de longo prazo:** identidade visual isométrica — sprites de edifícios/unidades, tiles, ícones, kit de UI e paleta.
**Atualizado em:** 2026-12-13 · **Último commit:** PLANO-0007 detalhamento (jogo `ed42e3a`, Forge2D `019ca86`) · **Harness:** opencode

## Estado atual
- **PLANO-0007 concluído.** Detalhamento dos 35 assets aplicado no Forge2D e sincronizado com o jogo: telhados com telhas/fiadas, paredes com tábuas/pedra, janelas com moldura, props (barris, caixotes, sacos, vegetação), unidades com rosto/cinto/armadura/armas, ícones com textura/brilho/contorno. Dimensões, âncoras e contrato do PLANO-0003 mantidos. `generator_version` subido para 3.
- Forge2D commitado e pushado (`019ca86` em `main`, remoto `https://github.com/nalbertrodrigs1/NoctAssetsForge2D.git`). Determinismo OK: 2 runs, 36 arquivos com hashes idênticos.
- O jogo recebeu os 35 PNGs + `manifest.json` em `assets/procedural/` (PNGs + `.import` + `manifest.json`), sincronizado via `tools/sync_assets.ps1`.
- Validação final: `sync_assets.ps1 -CheckOnly` → `CHECK_OK`, `validate_assets.gd` → `ALL_ASSETS_OK (35)`, `test_simulation.gd` → `ALL_TESTS_PASSED`.
- Commit do jogo `ed42e3a` na branch `feat/plano-0007-detalhamento` (36 arquivos). **Ainda não mergeado na `main` nem pushado.** Próximo passo: merge + push.
- Novos estados (trigo 0–3, estradas 1–3, construção 0/1, dano 0/1, fazenda/moinho ativos, carregador carregado) estão em `ASSET_PATHS`, mas **o gameplay ainda não os usa** — ficam para o PLANO-0005.

## Funcionando
- Gerar assets headless: `forge_2d.gd`.
- Sincronizar com hash: `tools/sync_assets.ps1`.
- Validar import: `tools/validate_assets.gd`.
- Suíte de simulação sem regressão.

## Próximo passo (comece por aqui)
1. **Merge da branch `feat/plano-0007-detalhamento` na `main` e push** do jogo (commit `ed42e3a` já feito).
2. **PLANO-0004:** kit de UI em `forge_ui.gd` novo, sem tocar em `forge_2d.gd`.
3. **PLANO-0005:** ligar estágios de trigo, construção/dano e carga do carregador nas regras.

## Bloqueios / dúvidas para o humano
- Forge2D já tem remoto e está publicado (`019ca86` pushado). Sem bloqueios.

## Arquivos quentes
- `NoctAssetsForge2D/forge_2d.gd`, `exports/`, `CONTRATO.md`
- `assets/procedural/`, `tools/sync_assets.ps1`, `tools/validate_assets.gd`
- `scripts/economy_data.gd` (somente `ASSET_PATHS`)

## Leitura obrigatória
- `AGENTS.md` · `agentes/README.md` · `MEMORIA.md` deste agente · `planos/concluidos/PLANO-0003-assets-forge.md`
