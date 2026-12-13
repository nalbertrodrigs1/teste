# MEMORIA — arte

> Conhecimento durável. Só acrescentar, com data.

## Decisões

- 2026-12-13 · Arte WIP (concept, mockup, rascunho) vive em `planos/em-desenvolvimento/artes/`; asset aprovado vai para `assets/`. — motivo: não poluir a pasta que o Godot importa. Plano: PLANO-0001.
- 2026-12-13 · Paleta canônica de recursos fica em `economy_data.gd` e deve ser a mesma nos ícones e no HUD. — motivo: leitura imediata na interface.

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

## Não repetir

- (vazio)

## Referências

- `assets/procedural/`, `scripts/economy_data.gd` (`ITEMS`, `BUILDINGS` → `color`/`accent`).
