# PLANO-0003 — Pipeline de assets: Forge2D → Godot

**Status:** aprovado · aguardando chat de assets
**Criado em:** 2026-12-13 · **Agentes:** arte (dono), economia (consulta de nomes)
**Branch:** `feat/plano-0003-assets`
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

- [ ] **1. Versionar Forge2D:** `git init`, `.gitignore` (`.godot/`), README com o comando de geração, commit inicial.
- [ ] **2. Contrato:** documentar nomes, dimensões e âncora/ponto de apoio de cada categoria (tile, edifício, unidade, ícone).
- [ ] **3. Manifesto:** gerar `exports/manifest.json` (arquivo, categoria, w, h, âncora, uso, sha256) ao fim do `forge_2d.gd`.
- [ ] **4. Sync:** script `tools/sync_assets.ps1` que copia `exports/*.png` → `assets/procedural/`, valida hash e falha se o manifesto divergir.
- [ ] **5. Qualidade:** revisar os 21 assets (silhueta, contorno, alinhamento do diamante, paleta medieval genérica); nada de placeholder.
- [ ] **6. Completar set:** trigo em 4 estágios, construção (2), dano (2), carregador com carga, moinho/farmácia com estado ativo, variações de estrada.
- [ ] **7. Rodar duas vezes** e provar que a geração é determinística (mesmos hashes).
- [ ] **8. Fechar** HANDOFF/HISTORICO do `arte`, commit e merge.

## Critério de pronto

- [ ] `forge_2d.gd` roda headless e regenera os mesmos arquivos (determinístico).
- [ ] Manifesto presente e validado pelo sync.
- [ ] Nenhum placeholder; aprovação visual do humano.
- [ ] Jogo abre com os novos assets sem mudar código além de `ASSET_PATHS`.

## Registro

- 2026-12-13 · plano criado; hash dos exports atuais confere com o jogo; Forge2D sem git/README.

## Prompt de abertura (colar no chat de assets)

> Trabalhe como agente `arte`. Leia `AGENTS.md`, `agentes/arte/HANDOFF.md`, `planos/ROADMAP.md` e `planos/em-execucao/PLANO-0003-assets-forge.md`.
> Execute **somente** o PLANO-0003 no Forge2D (`C:\Users\Nalbert\Documents\NoctAssetsForge2D`) e no jogo (`C:\Users\Nalbert\Documents\teste`): versionar o gerador, criar manifesto, sync automático, revisar e completar os assets da fase 1.
> Não edite `forge_ui.gd` (PLANO-0004) nem `procedural_hud.gd`. Em `economy_data.gd`, só o bloco `ASSET_PATHS`.
> Branch `feat/plano-0003-assets`. Commits citando `Plano: PLANO-0003` e `Agente: arte`. Ao final, HANDOFF/HISTORICO e push.
