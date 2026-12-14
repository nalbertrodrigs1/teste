# ROADMAP — Fase 1

**Meta:** sair do protótipo para um RTS apresentável e leve, com cadeias de produção detalhadas, assets finalizados no Forge2D e UI minimalista.
**Tema visual:** medieval genérico (definido em 2026-12-13).
**Atualizado em:** 2026-12-13

## Frentes paralelas

| Plano | Frente | Dono | Chat | Branch | Estado |
|---|---|---|---|---|---|
| PLANO-0002 | Console limpo + render leve | gameplay | protótipo/Godot | `fix/plano-0002-estabilidade` | concluído: console limpo, render otimizado, FPS ~111, teste 20/20 |
| PLANO-0003 | Assets Forge2D → Godot | arte | importar assets | `feat/plano-0003-assets` | concluído: 35 assets + sync com hash |
| PLANO-0004 | UI minimalista (Forge2D) | interface | finalizar UI | `feat/plano-0004-ui` | concluído: HUD kit Forge2D, sem desenho procedural, mergeado na main |
| PLANO-0008 | Correção da integração do HUD | interface | protótipo/Godot | `fix/plano-0008-correcao-ui` | concluído: main.tscn carrega sem erros de console |
| PLANO-0005 | Cadeias detalhadas | economia | protótipo (2ª rodada) | `feat/plano-0005-cadeias` | concluído: cadeia trigo→farinha→pão com estados visíveis, transporte físico e teste 120s ALL_TESTS_PASSED |
| PLANO-0006 | Papel do Forge3D/BB | orquestrador | — | — | concluído: só referência |
| PLANO-0007 | Detalhamento dos assets | arte | detalhamento | `feat/plano-0007-detalhamento` | concluído: 35 assets detalhados, generator_version 3 |

## Dono de cada arquivo (evita conflito entre chats)

| Caminho | Dono | Quem não mexe |
|---|---|---|
| `scripts/main.gd`, `iso_world.gd`, `test_simulation.gd` | 0002 | 0003, 0004 |
| `assets/procedural/`, `economy_data.gd` (só `ASSET_PATHS`) | 0003 | 0004 |
| `scripts/procedural_hud.gd`, `procedural_minimap.gd`, `scenes/ui/`, `assets/ui/` | 0004 | 0002, 0003 |
| `building.gd`, `economy_data.gd` (receitas/colheita) | 0005 | 0002, 0003, 0004 |
| `NoctAssetsForge2D/forge_2d.gd` | 0003 | 0004 (usa `forge_ui.gd`) |
| `NoctAssetsForge2D/forge_ui.gd` (novo) | 0004 | 0003 |

> `economy_data.gd` tem dois donos em trechos diferentes: `ASSET_PATHS` (0003) e receitas/colheita (0005). Mudanças cirúrgicas, nunca reformatar o arquivo inteiro.
>
> O PLANO-0005 só começa **depois** do merge do 0002; a partir daí ele pode mexer em `iso_world.gd`/`building.gd` sem conflito.

## Ordem de integração na `main`

1. **0002** → base estável e medida. *(concluído, branch `fix/plano-0002-estabilidade`, pendente merge)*
2. **0003** → assets reais no lugar dos placeholders. *(concluído)*
3. **0007** → detalhamento dos 35 assets (fiadas, props, unidades, ícones). *(concluído, generator_version 3)*
4. **0004** → UI consome o kit e elimina o desenho procedural. *(mergeado na main, mas `main.tscn` não carrega — ver 0008)*
5. **0008** → corrigir integração do HUD e restaurar carga do jogo. *(em andamento, prioridade)*
6. **0005** → gameplay novo em cima de base estável (após o 0008).

## Pronto quando (fim da fase 1)

- [ ] Console limpo no editor e em runtime (10 min de jogo).
- [x] Teste de simulação determinístico (20/20 execuções).
- [x] 60 FPS em 1080p com 30+ unidades, com antes/depois medidos.
- [ ] Nenhum asset placeholder; pipeline do Forge2D reproduzível.
- [x] HUD sem desenho de polígonos em tempo real; kit vindo do Forge2D. (PLANO-0004)
- [x] Cadeia trigo → farinha → pão com estados visíveis e transporte físico. (PLANO-0005)
- [x] `main` integrada e enviada para o GitHub. (PLANO-0005 mergeado)
