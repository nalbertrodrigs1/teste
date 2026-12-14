# ROADMAP — Fase 1 (concluída) e Fase 2 (em planejamento)

**Meta Fase 1:** sair do protótipo para um RTS apresentável e leve, com cadeias de produção detalhadas, assets finalizados no Forge2D e UI minimalista. **Concluída em 2026-12-14.**
**Tema visual:** medieval genérico (definido em 2026-12-13).
**Atualizado em:** 2026-12-14

## Frases paralelas — Fase 1 (todas concluídas)

| Plano | Frente | Dono | Chat | Branch | Estado |
|---|---|---|---|---|---|
| PLANO-0002 | Console limpo + render leve | gameplay | protótipo/Godot | `fix/plano-0002-estabilidade` | concluído |
| PLANO-0003 | Assets Forge2D → Godot | arte | importar assets | `feat/plano-0003-assets` | concluído: 35 assets + sync com hash |
| PLANO-0004 | UI minimalista (Forge2D) | interface | finalizar UI | `feat/plano-0004-ui` | concluído: HUD kit Forge2D, mergeado |
| PLANO-0005 | Cadeias detalhadas | economia | protótipo | `feat/plano-0005-cadeias` | concluído: trigo→farinha→pão |
| PLANO-0006 | Papel do Forge3D/BB | orquestrador | — | — | concluído: só referência |
| PLANO-0007 | Detalhamento dos assets | arte | detalhamento | `feat/plano-0007-detalhamento` | concluído: 35 assets, generator_version 3 |
| PLANO-0008 | Correção da integração do HUD | interface | protótipo/Godot | `fix/plano-0008-correcao-ui` | concluído: main.tscn carrega sem erros |
| PLANO-0009 | Revisão visual da UI | interface | finalizar UI | `feat/plano-0009-ui-visual` | concluído: cores e inspetor atualizados |
| PLANO-0010 | Melhoria de assets | arte | — | `feat/plano-0010-melhoria-assets` | concluído: 3 spritesheets, generator_version 4 |
| PLANO-0011 | Ligar estágios, construção/dano e carga | gameplay | protótipo/Godot | `feat/plano-0011-gameplay-regras` | concluído: mergeado na main |

## Plano em desenvolvimento — Fase 2

| Plano | Frente | Dono | Chat | Branch | Estado |
|---|---|---|---|---|---|
| PLANO-0012 | Modo Ação: menu, chefe, bosque/masmorra, rolagem, progressão | gameplay | — | `feat/plano-0012-modo-acao` | rascunho (não iniciado) |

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

## Ordem de integração na `main` (Fase 1 — completa)

1. **0002** → base estável e medida. *(concluído, mergeado)*
2. **0003** → assets reais no lugar dos placeholders. *(concluído, mergeado)*
3. **0007** → detalhamento dos 35 assets. *(concluído, mergeado)*
4. **0004** → UI consome o kit e elimina o desenho procedural. *(mergeado)*
5. **0008** → corrigir integração do HUD e restaurar carga do jogo. *(mergeado)*
6. **0005** → cadeias de produção detalhadas. *(mergeado)*
7. **0009** → revisão visual da UI. *(mergeado)*
8. **0010** → melhoria de assets (spritesheets, generator_version 4). *(mergeado)*
9. **0011** → ligar estágios, construção/dano e carga. *(mergeado)*

## Pronto quando (Fim da Fase 1)

- [x] Console limpo no editor e em runtime (10 min de jogo).
- [x] Teste de simulação determinístico (ALL_TESTS_PASSED).
- [x] 60 FPS em 1080p com 30+ unidades.
- [x] Nenhum asset placeholder; pipeline do Forge2D reproduzível.
- [x] HUD sem desenho de polígonos em tempo real; kit vindo do Forge2D.
- [x] Cadeia trigo → farinha → pão com estados visíveis e transporte físico.
- [x] `main` integrada e enviada para o GitHub.
- [x] Edifícios iniciam em construção; dano afeta produção; carregador não atende inoperante.

## Próximo passo sugerido

A Fase 1 está completa. O **PLANO-0012** (Modo Ação) está como rascunho em `planos/em-desenvolvimento/`. Quando decidir iniciar a Fase 2, crie a branch `feat/plano-0012-modo-acao` a partir de `main` e comece pelos passos listados no plano.
