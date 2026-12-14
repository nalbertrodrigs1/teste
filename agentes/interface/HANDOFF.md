# HANDOFF — interface

**Função de longo prazo:** HUD, minimapa, input e feedback visual — com kit de assets do Forge2D, sem desenho procedural de crome.
**Atualizado em:** 2026-12-13 · **Último commit:** a8e9601 (estilo madeira/pedra em dock, inspetor e toast) · **Harness:** opencode
**Branch:** `feat/plano-0009-ui-visual` (PLANO-0009 em andamento)

## Estado atual
- **PLANO-0004 concluído e mergeado na `main`** (commit d8146ae). HUD minimalista funcional com texturas Forge2D.
- **PLANO-0009 em andamento** — revisão visual da UI para estilo madeira/pedra (conforme imagem de referência compartilhada pelo humano).
  - Branch: `feat/plano-0009-ui-visual` (pushado para origin).
  - Concluído no PLANO-0009:
    1. Paleta alterada: azul/ciano → tons quentes madeira/pedra (#4a2f1e, #5d4037, #d97706, #c0a040, #c62828).
    2. Funções `_make_wood_panel(w,h)` e `_make_stone_panel(w,h)` adicionadas a `scripts/ui/hud.gd`.
    3. Barra superior com fundo de madeira procedural (STRETCH_TILE).
    4. Barra superior: rótulos ouro, onda, população ("78 / 100"), tempo MM:SS ("12:48"), botões velocidade 1x/2x/4x e pausa.
    5. Dock inferior: fundo de madeira procedural.
    6. Inspetor esquerdo: fundo de pedra procedural.
    7. Toast: fundo de pedra procedural.
    8. Minimapa: já tem moldura de pedra própria (_draw do ProceduralMinimap).
  - Em andamento: revisar cores dos rótulos do inspetor (atualizar para tons quentes).
- Teste de simulação: `test_simulation.gd` → `ALL_TESTS_PASSED` (após cada alteração).
- `main.gd` **não alterado**; 13 sinais preservados.

## Funcionando
- Kit UI em `assets/ui/` (hashes OK contra Forge2D).
- HUD instanciado em `main.tscn` como nó `ProceduralHud`, compatível com `main.gd`.
- Minimapa com fundo estático + tick 10 Hz (zero redraw por frame).
- Nenhum `_draw` de crome de UI no jogo.
- 13 sinais intactos.

## Próximo passo (continue por aqui)
- Revisar cores dos rótulos do inspetor (atualizar para tons quentes madeira/pedra).
- Commit + push + merge na main ao concluir PLANO-0009.

## Bloqueios / dúvidas para o humano
- Teste visual manual de 1280×720 e 1920×1080 não executado por limitação headless (validação automatizada passou).

## Arquivos quentes
- `scripts/ui/hud.gd` (barra superior madeira/pedra, _make_wood_panel, _make_stone_panel)
- `scripts/ui/minimap.gd`, `scenes/ui/hud.tscn`, `assets/ui/`
- `planos/em-execucao/PLANO-0009-revisao-visual-ui.md`

## Leitura obrigatória
- `AGENTS.md` · `agentes/README.md` · `MEMORIA.md` deste agente · `planos/em-execucao/PLANO-0009-revisao-visual-ui.md` · `planos/concluidos/PLANO-0004-ui-forge.md`
