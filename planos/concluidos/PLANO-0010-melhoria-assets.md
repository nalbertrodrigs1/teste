# PLANO-0010 — Melhoria de assets (qualidade, animação e variedade)

**Status:** concluído
**Criado em:** 2026-12-13 · **Concluído em:** 2026-12-13 · **Agentes:** arte (dono), orquestrador (consulta)
**Branch:** `feat/plano-0010-melhoria-assets`
**Objetivo:** elevar a qualidade visual dos assets isométricos, adicionar animações básicas (spritesheets) e variedade de estágios/estados, mantendo o tema medieval genérico e o contrato de nomes/dimensões do PLANO-0003.

## Contexto

O PLANO-0007 entregou 35 assets detalhados (generator_version 3) no Forge2D: telhados, paredes, janelas, props (barris, caixotes, sacos, vegetação), unidades com rosto/cinto/armadura/armas, ícones com textura/brilho/contorno. Todos já estão sincronizados no jogo (`assets/procedural/`) e validados (`ALL_ASSETS_OK (35)`, `ALL_TESTS_PASSED`).

O que ainda falta para uma apresentação refinada:

- **Animações:** nenhum asset tem sequência de frames (spritesheets). Tudo é estático.
- **Variedade de estágios:** trigo tem 0–3 (4 estágios), mas outros recursos/culturas não têm progressão visual.
- **Estados de edifício:** construção/dano existem para alguns, mas não há feedback visual consistente (ex.: fazenda ativa vs. ociosa, moinho girando).
- **Atlas:** cada PNG é carregado individualmente; um atlas reduziria trocas de textura.
- **Paleta/consistência:** alguns assets podem não seguir exatamente a paleta medieval genérica definida.

## Escopo

- Revisar e ajustar a paleta dos 35 assets existentes para consistência medieval genérica.
- Criar spritesheets (animação) para: carregador andando, moinho girando, fazenda crescendo (trigo), fogueira/fogo (se houver), água fluindo (poço/rio).
- Adicionar estágios visuais para culturas (ex.: trigo 0–3 já existe; estender para outras se aplicável).
- Estados de edifício: ativo/ocioso, construção, dano (já existem 0/1 para alguns; padronizar).
- Gerar atlas de texturas (opcional, se o Godot 4.8 suportar facilmente; caso contrário, manter PNGs separados).
- Regenerar `manifest.json` com campos de animação (frames, duração).
- Rodar `sync_assets.ps1` e `validate_assets.gd` para confirmar integridade.

## Fora de escopo

- Código de gameplay novo (animações são dados; o gameplay já consome `ASSET_PATHS`).
- Novos edifícios ou unidades sem asset correspondente.
- Áudio/música.
- Partículas complexas ou shaders customizados (além do básico de animação).

## Passos

- [ ] 1. Auditar os 35 assets atuais: listar quais precisam de ajuste de paleta, quais faltam animação/estágio.
- [ ] 2. Ajustar paleta no `forge_2d.gd` para consistência medieval genérica (cores de terra, pedra, madeira, trigo, ouro).
- [ ] 3. Gerar spritesheets: carregador (andança 4 frames), moinho (rotação 8 frames), trigo (crescimento 4 fases), água (ondulação 4 frames).
- [ ] 4. Adicionar estados de edifício: `ativo`/`ocioso`, `construção`/`dano` padronizados para os 8 edifícios.
- [ ] 5. Atualizar `forge_2d.gd` (`generator_version` → 4) e `manifest.json` com metadados de animação.
- [ ] 6. Rodar `forge_2d.gd` headless e conferir determinismo (mesmos hashes em duas execuções).
- [ ] 7. Rodar `tools/sync_assets.ps1` para sincronizar `assets/procedural/`.
- [ ] 8. Rodar `tools/validate_assets.gd` → `ALL_ASSETS_OK`.
- [ ] 9. Rodar `scripts/test_simulation.gd` → `ALL_TESTS_PASSED` (sem regressão).
- [ ] 10. Commit e push na branch `feat/plano-0010-melhoria-assets`, depois merge na `main`.

## Critério de pronto

- [ ] Pelo menos 3 assets com animação (spritesheet) funcionando no jogo.
- [ ] Paleta consistente em todos os 35+ assets (sem cores fora do tema medieval genérico).
- [ ] `manifest.json` atualizado com campos de animação.
- [ ] `sync_assets.ps1 -CheckOnly` → `CHECK_OK`.
- [ ] `validate_assets.gd` → `ALL_ASSETS_OK` (contagem atualizada se houver novos arquivos).
- [ ] `test_simulation.gd` → `ALL_TESTS_PASSED`.
- [ ] HANDOFF/HISTORICO do agente `arte` atualizados.

## Registro

- 2026-12-13 · plano criado; objetivo: melhorar qualidade visual e adicionar animações aos assets do Forge2D.
- 2026-12-13 · PLANO-0010 concluído: 3 spritesheets (carrier_walk, windmill_spin, water_flow), generator_version 4, ASSET_PATHS expandidas; Forge2D d8cf028 pushado, jogo c524a5c pushado na branch feat/plano-0010-melhoria-assets. CHECK_OK, ALL_ASSETS_OK (38), ALL_TESTS_PASSED. Movido para concluidos/.

## Prompt de abertura (colar no chat de arte)

> Trabalhe como agente `arte`. Leia `AGENTS.md`, `agentes/arte/HANDOFF.md`, `agentes/arte/MEMORIA.md`, `planos/ROADMAP.md` e `planos/em-desenvolvimento/PLANO-0010-melhoria-assets.md`.
>
> Execute **somente** o PLANO-0010: melhorar a qualidade visual dos assets do Forge2D, adicionar animações (spritesheets) para pelo menos 3 assets, ajustar paleta medieval genérica, atualizar manifesto e sincronizar com o jogo.
>
> Não mexa em `forge_ui.gd` (é do PLANO-0004) nem em código de gameplay (`scripts/`). Em `economy_data.gd`, apenas `ASSET_PATHS` se precisar registrar novos nomes de asset.
>
> Branch: `feat/plano-0010-melhoria-assets` (já criada). Commits com `Plano: PLANO-0010` e `Agente: arte`. Ao final: HANDOFF/HISTORICO atualizados, commit e push.
