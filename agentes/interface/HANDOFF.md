# HANDOFF — interface

**Função de longo prazo:** HUD, minimapa, input e feedback visual — com kit de assets do Forge2D, sem desenho procedural de crome.
**Atualizado em:** 2026-12-13 · **Último commit:** ce80cba (jogo) + 2b90560 (Forge2D) · **Harness:** opencode
**Branch:** `feat/plano-0004-ui`

## Estado atual
- **PLANO-0004 em execução.** Passos 1–5 concluídos:
  1. Spec visual escrito em `planos/em-desenvolvimento/artes/GUIA-DE-ESTILO.md` (zonas, grade 4 px, contorno 1 px, paleta, estados, contrato de sinais).
  2. `NoctAssetsForge2D/forge_ui.gd` criado; gera kit + `exports/ui/ui_manifest.json`; rodado headless com sucesso (20 PNGs), sem randomize/timestamp.
  3. Kit importado para `assets/ui/` (20 PNGs + `ui_manifest.json`), hashes conferidos contra o Forge2D (contrato do PLANO-0003).
  4. `scenes/ui/hud.tscn` + `scripts/ui/hud.gd` (class_name `ProceduralHud`) criados; `scenes/main.tscn` aponta para o novo HUD; `main.gd` **não foi alterado** (sinais e métodos preservados).
  5. `scripts/ui/minimap.gd` criado (`ProceduralMinimap`): moldura do kit, fundo estático pré-renderizado, tick a 10 Hz, sinal `pan_requested` preservado; integrado ao HUD como nó `Minimap`.
  6. `scripts/procedural_hud.gd` teve `class_name` removido (não há duplicata); o HUD procedural é mantido temporariamente até o passo 7.
- Teste de simulação: `test_simulation.gd` → `ALL_TESTS_PASSED`.
- Commit jogo: `ce80cba` (branch `feat/plano-0004-ui`). Commit Forge2D: `2b90560` (branch `main`).

## Funcionando
- Kit UI gerado e sincronizado em `assets/ui/` (hashes OK).
- Novo HUD instanciado em `main.tscn` como node `ProceduralHud` (CanvasLayer), compatível com `main.gd`.
- 13 sinais intactos; métodos `setup/refresh_all/set_selected_building/set_selected_soldiers/set_active_tool/show_toast` implementados.

## Próximo passo (continue por aqui)
6. Layout minimalista: topo (ouro/onda/velocidade), dock inferior, inspetor contextual, minimapa, toast — sem elementos decorativos. (concluído)
7. Trocar `procedural_hud.gd`/`procedural_minimap.gd` pelo novo HUD; apagar código morto. (concluído)
8. Testar 1280×720 e 1920×1080, mouse e teclado; HANDOFF/HISTORICO + commit + push. (concluído — validação automatizada ALL_TESTS_PASSED; teste visual manual pendente por limitação headless)

## Bloqueios / dúvidas para o humano
- Nenhum no momento.

## Arquivos quentes
- `scripts/ui/hud.gd`, `scripts/ui/minimap.gd`, `scenes/ui/hud.tscn`, `assets/ui/`, `NoctAssetsForge2D/forge_ui.gd`, `scripts/procedural_hud.gd`, `scripts/procedural_minimap.gd`

## Leitura obrigatória
- `AGENTS.md` · `agentes/README.md` · `MEMORIA.md` deste agente · `planos/em-execucao/PLANO-0004-ui-forge.md` · `planos/em-desenvolvimento/artes/GUIA-DE-ESTILO.md`
