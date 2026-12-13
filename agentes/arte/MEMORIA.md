# MEMORIA — arte

> Conhecimento durável. Só acrescentar, com data.

## Decisões

- 2026-12-13 · Arte WIP (concept, mockup, rascunho) vive em `planos/em-desenvolvimento/artes/`; asset aprovado vai para `assets/`. — motivo: não poluir a pasta que o Godot importa. Plano: PLANO-0001.
- 2026-12-13 · Paleta canônica de recursos fica em `economy_data.gd` e deve ser a mesma nos ícones e no HUD. — motivo: leitura imediata na interface.
- 2026-12-13 · O Forge2D é a **fonte oficial** dos assets; o jogo só recebe cópia sincronizada com manifesto e hash. — motivo: exports atuais são idênticos aos do jogo, mas a cópia é manual. Plano: PLANO-0003.
- 2026-12-13 · `forge_2d.gd` pertence ao 0003; o kit de UI vai em `forge_ui.gd` novo (0004). — motivo: dois chats no mesmo projeto Forge2D sem conflito.
- 2026-12-13 · Forge2D e Forge3D/BB precisam ser versionados no git. — motivo: hoje não são repositórios.
- 2026-12-13 · Forge3D/BB fica fora da fase 1 até definição do humano (PLANO-0006).
- 2026-12-13 · **Tema visual: medieval genérico.** O Forge3D/BB gera apenas referências de proporção/luz; nunca sprite de runtime. — motivo: decisão do humano. Plano: PLANO-0006 (concluído).

## Paleta canônica (2026-12-13)

| Recurso | Cor |
|---|---|
| Água | `#38bdf8` |
| Madeira | `#92400e` |
| Trigo | `#eab308` |
| Farinha | `#f8fafc` |
| Pão | `#f97316` |

## Aprendizados técnicos

- 2026-12-13 · Assets atuais são gerados por código (pasta `procedural`) e não têm fonte editável. Melhorar um asset = substituir o PNG e commitar com `art(arte):`.
- 2026-12-13 · Ícones aparecem pequenos no HUD; testar legibilidade antes de aprovar.
- 2026-12-13 · 21 assets no Forge2D: tiles 64×32, edifícios 64×64, unidades 32×32, ícones 24×24. Hash de `bldg_well.png` é igual nos dois lados.
- 2026-12-13 · Gerador é um único `forge_2d.gd` de 988 linhas (`SceneTree`), roda headless e escreve em `exports/`.

## Não repetir

- (vazio)

## Referências

- `assets/procedural/`, `scripts/economy_data.gd` (`ITEMS`, `BUILDINGS` → `color`/`accent`).
