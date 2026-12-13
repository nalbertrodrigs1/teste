# PLANO-0003 — Pipeline de assets: Forge2D → Godot

**Status:** entregue · 2026-12-13
**Criado em:** 2026-12-13 · **Agentes:** arte (dono), economia (consulta de nomes)
**Branch:** `feat/plano-0003-assets` → `main`
**Objetivo:** assets finalizados no Forge2D chegando ao Godot por um pipeline reproduzível, com manifesto e zero placeholders.

## Contexto

- Fonte: `C:\Users\Nalbert\Documents\NoctAssetsForge2D` — projeto Godot próprio, gerador único `forge_2d.gd` (988 linhas, `SceneTree`) que escreve em `exports/`.
- Os 21 PNGs de `exports/` são **byte a byte idênticos** aos de `assets/procedural/` (hash conferido em `bldg_well.png`). A cópia hoje é manual.
- Formatos atuais: tiles 64×32, edifícios 64×64, unidades 32×32, ícones 24×24.
- O Forge2D **não é repositório git** e não tem README. O Forge3D/BB está vazio (PLANO-0006).
- O jogo carrega por `EconomyData.ASSET_PATHS` via `IsoWorld.get_cached_texture("bldg_<tipo>")`.
- **Tema visual:** medieval genérico. O Forge3D/BB serve só como referência de proporção/luz; a fonte final é o Forge2D.

## Escopo

- Versionar e documentar o Forge2D.
- Congelar contrato de nomes/dimensões/âncora.
- Manifesto + sincronização automática para o jogo.
- Completar o set da fase 1 com qualidade, incluindo estados visuais das cadeias.

## Fora de escopo

- Kit de UI (`forge_ui.gd` é do PLANO-0004).
- Alterar regras de economia.
- Atlas final (avaliar, mas só implementar se o PLANO-0002 pedir).

## Passos

- [x] **1. Versionar Forge2D:** `git init`, `.gitignore` (`.godot/`), README com o comando de geração, commit inicial — `3ed70e9`.
- [x] **2. Contrato:** nomes, dimensões e âncora/ponto de apoio documentados em `CONTRATO.md`.
- [x] **3. Manifesto:** `exports/manifest.json` (arquivo, categoria, w, h, âncora, uso, sha256) gerado ao fim do `forge_2d.gd`, sem timestamp.
- [x] **4. Sync:** `tools/sync_assets.ps1` copia `exports/*.png` → `assets/procedural/`, valida hash e falha se o manifesto divergir; `-CheckOnly` valida sem copiar.
- [x] **5. Qualidade:** 21 assets revisados (silhueta, contorno, alinhamento do diamante, paleta medieval genérica); nada de placeholder.
- [x] **6. Completar set:** trigo em 4 estágios, construção (2), dano (2), carregador com carga, fazenda/moinho ativos, 3 variações de estrada — total 35.
- [x] **7. Rodar duas vezes** e provar determinismo: 36 arquivos (35 PNGs + manifesto) com hashes idênticos entre runs.
- [x] **8. Fechar** HANDOFF/HISTORICO/MEMORIA do `arte`, commit e merge.

## Critério de pronto

- [x] `forge_2d.gd` roda headless e regenera os mesmos arquivos (determinístico).
- [x] Manifesto presente e validado pelo sync.
- [x] Nenhum placeholder; assets revisados em contact sheet (aprovação visual final do humano pendente).
- [x] Jogo abre com os novos assets sem mudar código além de `ASSET_PATHS`; `ALL_ASSETS_OK (35)` e `ALL_TESTS_PASSED`.

## Registro

- 2026-12-13 · plano criado; hash dos exports atuais confere com o jogo; Forge2D sem git/README.
- 2026-12-13 · Forge2D versionado (`3ed70e9`) e gerador estendido para 35 assets + manifesto; determinismo OK (36 arquivos idênticos entre runs); `CONTRATO.md` escrito; commit `4542c2a`.
- 2026-12-13 · Jogo: `sync_assets.ps1` + `validate_assets.gd`, assets sincronizados, `ASSET_PATHS` atualizado; imports Godot 4.8; `ALL_ASSETS_OK (35)`; `ALL_TESTS_PASSED`; commits `60bf582`, `0858c8b`, `82621e4`.
- 2026-12-13 · Aprovação visual final do humano pendente de conferência no jogo; ajustes, se houver, viram plano novo (0003 não reabre).

## Prompt de abertura (colar no chat de assets)

> Trabalhe como agente `arte`. Leia `AGENTS.md`, `agentes/arte/HANDOFF.md`, `planos/ROADMAP.md` e `planos/em-execucao/PLANO-0003-assets-forge.md`.
> Execute **somente** o PLANO-0003 no Forge2D (`C:\Users\Nalbert\Documents\NoctAssetsForge2D`) e no jogo (`C:\Users\Nalbert\Documents\teste`): versionar o gerador, criar manifesto, sync automático, revisar e completar os assets da fase 1.
> Não edite `forge_ui.gd` (PLANO-0004) nem `procedural_hud.gd`. Em `economy_data.gd`, só o bloco `ASSET_PATHS`.
> Branch `feat/plano-0003-assets`. Commits citando `Plano: PLANO-0003` e `Agente: arte`. Ao final, HANDOFF/HISTORICO e push.
