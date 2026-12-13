# PLANO-0006 — Definir o papel do Forge3D/BB

**Status:** aguardando definição do humano
**Criado em:** 2026-12-13 · **Agente:** orquestrador
**Objetivo:** decidir se (e como) `C:\Users\Nalbert\Documents\NoctAssetForge3DBB` entra no pipeline de assets.

## Contexto

- A pasta existe, está **vazia** e **não é repositório git**.
- Hipótese: “BB” = Blockbench/3D, usado para modelar em 3D e renderizar sprites isométricos para o jogo 2D paralaxe.
- Enquanto isso não for decidido, o pipeline oficial é o Forge2D.

## Questões para o humano

1. O 3DBB vai gerar sprites (render turntable/isométrico) ou só referência de proporção/luz?
2. Entra na fase 1 ou fica para depois?
3. Se entrar, quem é o dono: `arte`?

## Passos (se aprovado)

- [ ] Registrar a decisão na `MEMORIA` do `arte` e no `ROADMAP`.
- [ ] `git init` + README + `.gitignore` no 3DBB.
- [ ] Provar com **1 edifício** ponta a ponta: modelo 3D → render → sprite no jogo.
- [ ] Definir convenção de câmera/isometria e nomenclatura igual à do Forge2D.

## Critério de pronto

- [ ] Decisão registrada (entra / não entra e por quê).
- [ ] Se entrar: 1 asset 3D integrado e pipeline documentado.
