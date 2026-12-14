# PLANO-0009 — Revisão visual da UI: estilo madeira/pedra (revisão do PLANO-0004)

**Status:** concluído em 2026-12-13  
**Criado em:** 2026-12-13 · **Agente:** interface (dono)  
**Branch:** `feat/plano-0009-ui-visual`  
**Objetivo:** Substituir o estilo visual minimalista (azul escuro/ciano) do PLANO-0004 pelo estilo da imagem de referência: painéis de madeira e pedra, tons quentes, barra superior com recursos/tempo/população/velocidade.

## Contexto

O PLANO-0004 entregou um HUD funcional com texturas do Forge2D, mas com estilo azul escuro (`#0f172a`, ciano `#38bdf8`, âmbar `#f97316`). O humano quis adaptar a UI para o estilo da imagem compartilhada: cabeçalho de madeira, barras de recurso em madeira/pedra, fundo neutro, botões de velocidade (1x/2x/4x), população e tempo.

O contrato de 13 sinais com `main.gd` foi preservado; `main.gd` não mudou.

## Escopo

- Barra superior: painel de madeira, recursos (ouro, madeira, pedra, trigo), tempo (12:48), população (78/100), velocidade (1x/2x/4x), botões pausa/menu.
- Mantém os mesmos sinais e métodos (`setup`, `refresh_all`, etc.) — apenas muda o visual.
- Estilo: madeira/pedra, tons quentes, bordas de pedra, fontes medievais.

## Fora de escopo

- Novos sinais ou métodos (contrato preservado).
- Mudança em `main.gd`, `iso_world.gd`, `forge_2d.gd`.

## Passos

- [x] **1. Criar plano PLANO-0009** e branch `feat/plano-0009-ui-visual`.
- [x] **2. Definir paleta e estilo madeira/pedra**.
- [x] **3. Reescrever barra superior** em `scripts/ui/hud.gd` com painel madeira, recursos, tempo, população, velocidade.
- [x] **4. Aplicar estilo madeira/pedra a dock, inspetor, toast**.
- [x] **5. Revisar cores dos rótulos do inspetor**.
- [x] **6. Testar** `test_simulation.gd` → `ALL_TESTS_PASSED`.
- [ ] **7. Commit + push + merge na main** (pendente).

## Critério de pronto

- [x] Barra superior com estilo madeira/pedra conforme imagem de referência.
- [x] Recursos, tempo, população e velocidade exibidos na barra superior.
- [x] Contrato de 13 sinais intacto (main.gd não muda).
- [x] `test_simulation.gd` → `ALL_TESTS_PASSED`.

## Registro

- 2026-12-13 · plano criado; pedido do usuário para substituir UI do PLANO-0004 por estilo madeira/pedra, prioridade na barra superior.
- 2026-12-13 · PLANO-0009 concluído: todos os elementos visuais atualizados para estilo madeira/pedra, commit 9c714b6, pushado em feat/plano-0009-ui-visual. Pendente merge na main.
