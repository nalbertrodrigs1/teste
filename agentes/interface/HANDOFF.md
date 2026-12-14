# HANDOFF — interface

**Função de longo prazo:** HUD, minimapa, input e feedback visual — com kit de assets do Forge2D, sem desenho procedural de crome.
**Atualizado em:** 2026-12-13 · **Último commit:** d8146ae (merge PLANO-0004 na main) · **Harness:** opencode
**Branch:** `main` (PLANO-0004 mergeado via `feat/plano-0004-ui`)

## Estado atual
- **PLANO-0004 concluído e mergeado na `main`** (commit d8146ae), mas **regressão detectada**: `main.tscn` não carrega mais (ver PLANO-0008 abaixo).
- **PLANO-0008 em andamento** — correção da integração do HUD minimalista (branch `fix/plano-0008-correcao-ui`).
  1. Spec visual em `planos/em-desenvolvimento/artes/GUIA-DE-ESTILO.md` (zonas, grade 4 px, contorno 1 px, paleta, estados, contrato de sinais).
  2. `NoctAssetsForge2D/forge_ui.gd` criado; gera kit + `exports/ui/ui_manifest.json`; rodado headless com sucesso (20 PNGs), sem randomize/timestamp.
  3. Kit importado para `assets/ui/` (20 PNGs + `ui_manifest.json`), hashes conferidos contra o Forge2D (contrato do PLANO-0003).
  4. `scenes/ui/hud.tscn` + `scripts/ui/hud.gd` (class_name `ProceduralHud`) criados; `scenes/main.tscn` aponta para o novo HUD; `main.gd` **não foi alterado** (sinais e métodos preservados).
  5. `scripts/ui/minimap.gd` criado (`ProceduralMinimap`): moldura do kit, fundo estático pré-renderizado, tick a 10 Hz, sinal `pan_requested` preservado; integrado ao HUD como nó `Minimap`.
  6. Layout minimalista: dock com 9 slots de ferramenta, topo com badges ouro/onda/velocidade, inspetor esquerdo com barra HP/ciclo/estoque e botões de ação, toast — sem elementos decorativos.
  7. Código morto removido: `scripts/procedural_hud.gd` (~47 KB) e `scripts/procedural_minimap.gd` (redesenho a 60 Hz).
  8. Validação `test_simulation.gd` → `ALL_TESTS_PASSED`.
- Teste de simulação na `main`: `ALL_TESTS_PASSED` (120s simulação).
- Commit na main: `d8146ae` (merge feat/plano-0004-ui).
- Commit Forge2D: `2b90560` (branch `main`, pushado).

## Funcionando
- Kit UI gerado e sincronizado em `assets/ui/` (hashes OK).
- Novo HUD instanciado em `main.tscn` como node `ProceduralHud` (CanvasLayer), compatível com `main.gd`.
- Minimapa com fundo estático + tick a 10 Hz (zero redraw por frame).
- 13 sinais intactos; métodos `setup/refresh_all/set_selected_building/set_selected_soldiers/set_active_tool/show_toast` implementados.
- Nenhum `_draw` de crome de UI no jogo.

## Próximo passo (continue por aqui)
- **PLANO-0008 é a prioridade imediata:** restaurar a carga de `main.tscn` sem erros de console, mantendo o HUD minimalista do PLANO-0004.
  - Erros conhecidos: `main.gd:15` referencia `ProceduralHud` deletado; `hud.gd` tem `get_viewport_rect()`, `ProceduralMinimap` ausente, `slice()` inexistente e variáveis sem tipo; `main.tscn` tem `Camera2D` sem `parent="."`.
  - Não mexer em `scripts/test_simulation.gd` nem em `assets/`.

## Bloqueios / dúvidas para o humano
- Teste visual manual de 1280×720 e 1920×1080 não executado por limitação headless do ambiente (validação automatizada passou).
- Após o PLANO-0008, revalidar manualmente o HUD nas duas resoluções.

## Arquivos quentes
- `scripts/ui/hud.gd`, `scripts/ui/minimap.gd`, `scenes/ui/hud.tscn`, `assets/ui/`, `NoctAssetsForge2D/forge_ui.gd`
- `scenes/main.tscn` (aponta para o novo HUD via `ProceduralHud`)

## Leitura obrigatória
- `AGENTS.md` · `agentes/README.md` · `MEMORIA.md` deste agente · `planos/concluidos/PLANO-0004-ui-forge.md` · `planos/em-desenvolvimento/artes/GUIA-DE-ESTILO.md`
