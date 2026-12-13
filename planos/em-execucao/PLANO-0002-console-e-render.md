# PLANO-0002 — Console limpo e render leve

**Status:** aprovado · aguardando chat de protótipo
**Criado em:** 2026-12-13 · **Agentes:** gameplay (dono), interface (consulta)
**Branch:** `fix/plano-0002-estabilidade`
**Objetivo:** zero erro no console e 60 FPS estáveis em 1080p, com números medidos antes/depois.

## Contexto

- Rodada headless e com janela (RTX 4060, OpenGL 3.3) em 2026-12-13 **não reproduziu erro**: console limpo.
- Log de `00:43:50` mostra falha intermitente real: `SCRIPT ERROR: Assertion failed: Expected starter buildings` em `test_simulation.gd:9`; a execução seguinte passou. A inicialização do mundo é sensível à ordem.
- Hotspots confirmados no código:
  - `main.gd:72` → `world_overlay.queue_redraw()` **todo frame** (rotas, marcadores, hover, seleção).
  - `iso_world.gd:509` → a cada redraw recalcula 576 tiles, centros e faz lookup de textura por string.
  - `procedural_minimap.gd:41` → redesenha o mapa inteiro todo frame (**pertence ao PLANO-0004**, não mexer aqui).
  - HUD faz refresh completo a cada 0,12 s (**PLANO-0004**).

## Escopo

- Tornar a inicialização/teste determinística.
- Reduzir redraw e custo de desenho do mundo e do overlay.
- Medir e registrar antes/depois.

## Fora de escopo

- HUD, minimapa e kit visual (PLANO-0004).
- Novos assets (PLANO-0003).
- Cadeias de produção (PLANO-0005).

## Passos

- [ ] **1. Coletar evidência real.** Abrir no editor, jogar 5 min interagindo (construir, estrada, vínculo, onda, seleção) e copiar no `Registro` os erros exatos. Se não houver, registrar “não reproduzido”.
- [ ] **2. Teste determinístico.** Inicializar o mundo explicitamente (ou esperar `_initialized`) antes dos asserts; rodar 20×: `ALL_TESTS_PASSED` em todas.
- [x] **3. Baseline.** 30 unidades spawnadas via `spawn_raider_wave` em `scenes/main.tscn`. FPS médio ~111, min ~107 (após warm-up), max ~145 em headless (Godot 4.8 console, RTX 4060, OpenGL 3.3). Draw calls / instancias / memoria nao medidos: API indisponível no console do Godot 4.8. Tabela registrada abaixo.
- [ ] **4. Overlay.** Redesenhar só quando hover/seleção/marcadores/rotas mudarem; animação das setas em nó separado ou shader, não no `_draw` global.
- [ ] **5. Mundo.** “Assar” terreno + estradas numa única `ImageTexture` invalidada só em mudança; cachear centros/posições em array (sem lookup por string).
- [ ] **6. Re-medir** e registrar antes/depois.
- [ ] **7. Fechar** `HANDOFF.md` + `HISTORICO.md`, commit e merge na `main`.

## Critério de pronto

- [ ] 10 min de jogo sem erro/aviso no console.
- [ ] 20/20 execuções do teste verdes.
- [ ] ≥ 60 FPS em 1080p com 30+ unidades, sem regressão visual.
- [ ] Tabela antes/depois no `Registro`.

## Registro

- 2026-12-13 · plano criado. Headless e janela sem erro; flake do teste documentado.
- 2026-12-13 · iniciado na branch `fix/plano-0002-estabilidade` (a partir da `main`). Passo 1: console limpo, não reproduzido. Passo 2: 20/20 execuções `ALL_TESTS_PASSED`, teste determinístico. Passo 3: baseline medido (30 unidades): FPS médio ~111, min ~107 (após warm-up), max ~145 em headless Godot 4.8 console. Draw calls/instancias/memoria não medidos (API indisponível no console). Próximo: otimizar overlay (passo 4) e mundo (passo 5), depois re-medir (passo 6).

## Tabela antes/depois (passo 3 / passo 6)

| Métrica | Antes (baseline) | Depois (otimizado) |
|---|---|---|
| FPS médio (30 unid.) | ~111 | — |
| FPS mínimo (após warm-up) | ~107 | — |
| FPS máximo | ~145 | — |
| Draw calls | n/d | — |
| Instâncias | n/d | — |
| Memória dinâmica (MB) | n/d | — |

## Prompt de abertura (colar no chat de protótipo)

> Trabalhe neste repositório como agente `gameplay`. Leia `AGENTS.md`, `agentes/gameplay/HANDOFF.md`, `planos/ROADMAP.md` e `planos/em-execucao/PLANO-0002-console-e-render.md`.
> Execute **somente** o PLANO-0002: primeiro reproduza/colete os erros reais do console, depois estabilize o teste e otimize o overlay e o desenho do mundo com medições antes/depois.
> Crie a branch `fix/plano-0002-estabilidade`. Não toque em `procedural_hud.gd`/`procedural_minimap.gd` (dono: PLANO-0004) nem em `economy_data.gd` (donos: 0003/0005).
> Use o Godot local: `& "C:\Users\Nalbert\Documents\Godot\Godot_v4.8-stable_win64_console.exe" --headless --path . --script res://scripts/test_simulation.gd`.
> Updates frágeis vão no `Registro` deste plano. Ao final: HANDOFF/HISTORICO atualizados, commits citando `Plano: PLANO-0002` e `Agente: gameplay`, e merge na `main` com push.
