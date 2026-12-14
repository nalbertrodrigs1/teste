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
- 2026-12-13 · Forge2D agora é repositório git local (`main`) com `.gitattributes` LF, README e exports versionados. — motivo: fonte oficial precisa de histórico; sem remoto por enquanto. Plano: PLANO-0003.
- 2026-12-13 · Manifesto de assets = schema 1 (`exports/manifest.json`), sem timestamp, ordenado por arquivo, com categoria/dimensão/âncora/uso/SHA-256. — motivo: determinismo e sync verificável. Plano: PLANO-0003.
- 2026-12-13 · O jogo só recebe asset via `tools/sync_assets.ps1`; não copiar PNG à mão. — motivo: hash e manifesto são a garantia de que jogo e Forge2D estão iguais. Plano: PLANO-0003.
- 2026-12-13 · Dano é **overlay genérico** (`bldg_damage_0/1`) sobre qualquer edifício, não variante por prédio; construção também é asset próprio (`bldg_construction_0/1`). — motivo: menos combinações e funciona com prédios destruídos/removidos. Plano: PLANO-0003.
- 2026-12-13 · Set da fase 1 fechado em **35 assets**; as 14 chaves novas já estão em `ASSET_PATHS`, mas o gameplay só as usa no PLANO-0005. — motivo: assets prontos antes das regras. Plano: PLANO-0003.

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
- 2026-12-13 · **Correção:** não substituir PNG à mão. Mudar `forge_2d.gd`, rodar headless e sincronizar com `tools/sync_assets.ps1`. — motivo: o hash do manifesto precisa bater. Plano: PLANO-0003.
- 2026-12-13 · Ícones aparecem pequenos no HUD; testar legibilidade antes de aprovar.
- 2026-12-13 · 21 assets no Forge2D: tiles 64×32, edifícios 64×64, unidades 32×32, ícones 24×24. Hash de `bldg_well.png` é igual nos dois lados.
- 2026-12-13 · Gerador é um único `forge_2d.gd` de 988 linhas (`SceneTree`), roda headless e escreve em `exports/`.
- 2026-12-13 · Detalhamento PLANO-0007 aplicado somente por código no `forge_2d.gd` (sem editar PNG à mão): telhados, paredes, janelas, props, unidades e ícones. Âncoras/dimensões intactas; `generator_version` = 3.
- 2026-12-13 · Spritesheets são PNGs largos com frames lado a lado; metadados de animacao (`frames`, `frame_width`, `frame_height`, `fps`) ficam no campo `animation` do manifesto (schema 1, `generator_version` 4). O jogo consome apenas `ASSET_PATHS`; a animacao em si fica para o PLANO-0005/gameplay.

## Não repetir

- 2026-12-13 · `ResourceImporterTexture` so pode ser instanciado no editor, nao headless. Para importar PNGs novos sem .import, usar Image.load + ImageTexture.create_from_image + ResourceSaver.save como .tres e reescrever o .import manualmente.

## Referências

- `assets/procedural/`, `scripts/economy_data.gd` (`ITEMS`, `BUILDINGS` → `color`/`accent`).
