# PLANO-0006 — Papel do Forge3D/BB

**Status:** concluído em 2026-12-13 (decisão registrada)
**Criado em:** 2026-12-13 · **Agente:** orquestrador
**Objetivo:** definir se (e como) `C:\Users\Nalbert\Documents\NoctAssetForge3DBB` entra no pipeline de assets.

## Decisão

- O Forge3D/BB gera **apenas referências visuais** — proporção, volume, luz e composição — para os assets desenhados no Forge2D.
- **Não** gera sprites de runtime e **não** entra no build do jogo nesta fase.
- Tema visual do projeto: **medieval genérico**.

## Consequências

- A fonte oficial de asset continua sendo `NoctAssetsForge2D/forge_2d.gd`; o jogo nunca depende do 3DBB.
- Se uma referência 3D for usada, o asset 2D equivalente nasce no Forge2D com o mesmo nome/dimensão do contrato.
- Versionar o 3DBB em git continua recomendado (hoje está vazio e sem `.git`), mas **não bloqueia** a fase 1.

## Critério de pronto

- [x] Papel do Forge3D/BB definido e registrado.
- [x] Tema visual definido (`medieval genérico`).
- [x] Registrado na MEMORIA do agente `arte`.

## Registro

- 2026-12-13 · decisão do humano: referência apenas + tema medieval genérico.
