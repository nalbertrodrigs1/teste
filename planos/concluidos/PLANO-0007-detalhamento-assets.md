# PLANO-0007 — Detalhamento dos assets da fase 1

**Status:** concluído · 2026-12-13
**Agentes:** arte
**Branch:** `feat/plano-0007-detalhamento` → `main`
**Objetivo:** elevar o nível de detalhe dos 35 assets (textura, luz/sombra, props e acabamento) mantendo dimensões, âncoras e o contrato do PLANO-0003.

## Contexto

- A revisão visual do PLANO-0003 pediu **mais detalhe**: os assets estão legíveis, mas chapados.
- A fonte continua sendo `forge_2d.gd`; manifesto + `tools/sync_assets.ps1` já garantem o transporte para o jogo.
- Nada de novo asset/tamanho: é uma passada de acabamento nos 35 existentes.

## Escopo

- Telhados com fiadas de telhas, cumeeira e beiral.
- Paredes com tábuas, vigas, fiadas de pedra/tijolo e rodapé.
- Janelas e portas com moldura, travessa, dobradiças e soleira.
- Props: barris, caixotes, sacos, ferramentas, cordas, vegetação, pedras e poças.
- Unidades com rosto, cinto, alças, placas de armadura e armas mais legíveis.
- Ícones com textura interna, brilho e contorno consistente.

## Fora de escopo

- Novos assets, novos tamanhos, atlas, UI e regras de gameplay.
- Mudar âncoras, categorias ou schema do manifesto.

## Passos

- [x] **1. Helpers:** telhado com telhas, fiadas de alvenaria, janela/porta, barril, caixote, tufos de grama e detritos.
- [x] **2. Tiles:** grama, fértil, floresta, água, 4 estradas e 4 estágios de trigo.
- [x] **3. Edifícios base:** poço, lenheiro, fazenda (2), moinho (2), padaria, depósito, mercado e quartel.
- [x] **4. Estados:** construção 0/1 e dano 0/1.
- [x] **5. Unidades e ícones:** 4 unidades e 5 ícones.
- [x] **6. Revisão visual** em contact sheet 1x e zoom; nada de ruído que quebre a leitura a 1x.
- [x] **7. Determinismo:** duas gerações com hashes idênticos; manifesto atualizado (generator_version 3).
- [x] **8. Sincronizar** com o jogo, importar, validar (`ALL_ASSETS_OK`) e rodar `test_simulation.gd`.
- [x] **9. Fechar** docs, commit, merge e push.

## Critério de pronto

- [x] Os 35 assets continuam com dimensão/âncora corretas e importam no Godot.
- [x] Detalhe visível em zoom sem poluir a leitura a 1x.
- [x] `sync_assets.ps1 -CheckOnly` e `validate_assets.gd` passam.
- [x] `ALL_TESTS_PASSED`.
- [x] Geração determinística e `manifest.json` regravado.

## Registro

- 2026-12-13 · plano criado a partir do pedido de revisão do PLANO-0003 ("mais detalhe nos assets").
- 2026-12-13 · Forge2D commitado e pushado (`019ca86`, generator_version 3); determinismo OK (36 arquivos idênticos entre runs).
- 2026-12-13 · Jogo sincronizado, importado e validado: `ALL_ASSETS_OK (35)`, `ALL_TESTS_PASSED`; commit `ed42e3a` na branch `feat/plano-0007-detalhamento`.
