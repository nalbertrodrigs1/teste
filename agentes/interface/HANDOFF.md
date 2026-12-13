# HANDOFF — interface

**Função de longo prazo:** HUD, minimapa, input e feedback visual — agora com kit de assets do Forge2D, sem desenho procedural de crome.
**Atualizado em:** 2026-12-13 · **Último commit:** docs da fase 1 · **Harness:** opencode

## Estado atual
- Designado dono do **PLANO-0004** (UI minimalista).
- HUD atual: `procedural_hud.gd` (~47 KB, `_draw` de polígonos, refresh 8×/s) + minimapa redesenhado a 60 Hz.
- Contrato de 13 sinais com `main.gd` mapeado no plano — **deve ser preservado**.
- Kit será gerado em `NoctAssetsForge2D/forge_ui.gd` (arquivo novo), sem tocar no `forge_2d.gd`.

## Funcionando
- Layout em 1280×720 com stretch `canvas_items`/`expand`; ferramentas e painéis operacionais.
- Sinais do HUD chegam corretamente ao `main.gd`.

## Próximo passo (comece por aqui)
1. Escrever o spec visual (zonas, grade 4 px, paleta, estados) em `planos/em-desenvolvimento/artes/GUIA-DE-ESTILO.md`.
2. Criar `forge_ui.gd` + `ui_manifest.json` e gerar o kit.
3. Migrar para `scenes/ui/hud.tscn` e só então remover o HUD procedural.

## Bloqueios / dúvidas para o humano
- Nenhum para o spec; a integração final depende dos assets do kit.

## Arquivos quentes
- `scripts/procedural_hud.gd`, `scripts/procedural_minimap.gd`, `assets/ui/` (novo), `scenes/ui/` (novo)

## Leitura obrigatória
- `AGENTS.md` · `agentes/README.md` · `MEMORIA.md` deste agente · `planos/em-execucao/PLANO-0004-ui-forge.md`
