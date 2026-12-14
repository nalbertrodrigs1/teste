# PLANO-0008 — Correção da integração do HUD minimalista

**Status:** concluído em 2026-12-13
**Criado em:** 2026-12-13 · **Agentes:** interface (dono), gameplay (consulta de main.gd/main.tscn)
**Branch:** `fix/plano-0008-correcao-ui`
**Objetivo:** restaurar a cena principal carregável (`main.tscn`) sem erros de console, mantendo o HUD minimalista do PLANO-0004.

## Contexto

O PLANO-0004 substituiu o HUD procedural por `scenes/ui/hud.tscn` + `scripts/ui/hud.gd`, mas a integração com `main.gd`/`main.tscn` não foi concluída. Como resultado, **o jogo não abre mais**.

Erros confirmados ao rodar `Godot_v4.8-stable_win64_console.exe --path . --quit-after 300`:

1. `Could not parse global class "ProceduralHud" from "res://scripts/procedural_hud.gd"` — `main.gd:15` ainda referencia `ProceduralHud`.
2. `Class "ProceduralHud" hides a global script class` em `hud.gd:1` — `class_name ProceduralHud` conflita.
3. `get_viewport_rect() not found in base self` (`hud.gd:86`) — API incorreta; correto é `get_viewport().get_rect()`.
4. `Could not find script for class "ProceduralMinimap"` (`hud.gd:124`) — minimap antigo foi deletado.
5. `slice() not found in base StringName` (`hud.gd:387`) — método inexistente; correto é `split("_")`.
6. Várias variáveis inferidas como `Variant` (`hud.gd:86-88, 298-300, 336, 397-405, 417`) — warning tratado como erro.
7. `main.tscn`: nó `Camera2D` não especifica `parent="."`.

**O que não está quebrado:** o teste de simulação passa (`ALL_TESTS_PASSED`) e os 35 assets validam (`ALL_ASSETS_OK`), porque nem um nem outro carregam `main.tscn`.

## Escopo

- Tornar `main.tscn` carregável e o jogo abrir sem erros de console.
- Manter o HUD minimalista (kit Forge2D) como interface do jogo.
- Garantir que os sinais entre HUD e `main.gd` continuem funcionando.

## Fora de escopo

- Redesenho visual do HUD (já feito no 0004).
- Novos assets (0003 já cobriu).
- Cadeias de produção (0005).

## Passos

- [ ] 1. Reproduzir o erro: rodar o jogo com janela e copiar o log completo de console.
- [ ] 2. Decidir o nome da classe do novo HUD: manter `ProceduralHud` (compatível com `main.gd`) ou renomear para `Hud` e ajustar `main.gd`/`main.tscn`.
- [ ] 3. Corrigir `scripts/ui/hud.gd`:
  - `class_name` correto e sem conflito.
  - `get_viewport().get_rect().size` no lugar de `get_viewport_rect().size`.
  - Criar ou importar `ProceduralMinimap` (ou substituir pelo minimap do novo kit).
  - Substituir `slice()` por `split("_")` em `String`.
  - Adicionar tipos explícitos a todas as variáveis (`vp`, `w`, `h`, `cx`, etc.).
  - Corrigir referências a nós do kit (`ui_slot_filled.png`, etc.).
- [ ] 4. Corrigir `scenes/main.tscn`:
  - Adicionar `parent="."` ao nó `Camera2D`.
  - Ajustar caminho/nome do nó HUD se necessário.
- [ ] 5. Corrigir `scripts/main.gd` se a referência ao HUD mudar.
- [ ] 6. Rodar o jogo com janela (1280×720) e confirmar: sem erros de console, cena carrega, HUD aparece.
- [ ] 7. Rodar o teste de simulação: `ALL_TESTS_PASSED`.
- [ ] 8. Commit e push na branch `fix/plano-0008-correcao-ui`, depois merge na `main`.

## Critério de pronto

- [ ] `main.tscn` carrega sem erros no console (headless e com janela).
- [ ] Jogo abre em 1280×720 e exibe o HUD minimalista.
- [ ] Zero erros de GDScript no console após 300 frames.
- [ ] `ALL_TESTS_PASSED` continua verde.
- [ ] Handoff/Historico atualizados, commit citando `Plano: PLANO-0008`.

## Registro

- 2026-12-13 · plano criado após detectar regressão na integração do PLANO-0004.

## Prompt de abertura (colar no chat de interface)

> Trabalhe como agente `interface`. Leia `AGENTS.md`, `agentes/interface/HANDOFF.md`, `planos/ROADMAP.md` e `planos/em-desenvolvimento/PLANO-0008-correcao-integracao-ui.md`.
> Execute **somente** o PLANO-0008: restaurar a carga de `main.tscn` sem erros de console, mantendo o HUD minimalista do PLANO-0004.
> Erros conhecidos: `main.gd` referencia `ProceduralHud` deletado; `hud.gd` tem `get_viewport_rect()`, `ProceduralMinimap` ausente, `slice()` inexistente e variáveis sem tipo; `main.tscn` tem `Camera2D` sem `parent`.
> Não mexe em `scripts/test_simulation.gd` nem em `assets/` (donos: gameplay/arte).
> Branch `fix/plano-0008-correcao-ui`. Commits com `Plano: PLANO-0008` e `Agente: interface`. Ao final, HANDOFF/HISTORICO, commit e push.
