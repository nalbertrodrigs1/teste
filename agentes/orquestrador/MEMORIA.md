# MEMORIA — orquestrador

> Conhecimento durável. Só acrescentar, com data.

## Decisões

- 2026-12-13 · Memória do projeto em **arquivos versionados**, não em conversa: `HANDOFF` (estado), `MEMORIA` (conhecimento), `HISTORICO` (cronologia). — motivo: permitir trocar de harness sem perder contexto. Plano: PLANO-0001.
- 2026-12-13 · Agentes organizados por **domínio de longo prazo**, não por tarefa; subagente não ganha pasta. — motivo: evitar dezenas de pastas mortas.
- 2026-12-13 · Documento raiz é `AGENTS.md` (lido por vários harnesses); `CLAUDE.md` e `GEMINI.md` são pontes de 3 linhas. — motivo: uma fonte única de verdade.
- 2026-12-13 · Planos têm numeração sequencial e 3 estados em pastas separadas (`em-desenvolvimento` → `em-execucao` → `concluidos`). — motivo: visão instantânea do que está vivo.
- 2026-12-13 · Fase 1 dividida em 4 frentes + 1 spike, com **dono de arquivo** no `ROADMAP.md`. — motivo: 3 chats paralelos sem conflito.
- 2026-12-13 · `economy_data.gd` tem dono por bloco: `ASSET_PATHS` (0003) e receitas/colheita (0005). — motivo: dois planos precisam do mesmo arquivo.
- 2026-12-13 · UI vira kit de texturas do Forge2D; `forge_ui.gd` é arquivo novo para não conflitar com `forge_2d.gd`. — motivo: paralelismo 0003 × 0004.
- 2026-12-13 · `origin` = GitHub, `main` integrada, uma branch por plano, push ao fim de cada plano.
- 2026-12-13 · Forge3D/BB = **referências apenas** (proporção/luz), não entra no build; tema visual **medieval genérico**. — motivo: decisão do humano. Plano: PLANO-0006 (concluído).

## Aprendizados técnicos

- 2026-12-13 · O projeto não é um esqueleto: já existe jogo jogável com economia, combate e HUD. Antes de planejar algo “novo”, verificar `scripts/iso_world.gd` e `economy_data.gd`.
- 2026-12-13 · `main.gd` (~27 KB) e `procedural_hud.gd` (~47 KB) são os arquivos de maior risco de conflito entre agentes. Trabalho neles deve ser fatiado por plano.
- 2026-12-13 · Forge2D `exports/` é byte a byte igual a `assets/procedural/` (hash de `bldg_well.png`) — a cópia é manual hoje.
- 2026-12-13 · Forge2D e Forge3D/BB não são repositórios git; 3DBB está vazio.
- 2026-12-13 · Godot local em `C:\Users\Nalbert\Documents\Godot\` (fora do PATH); logs em `%APPDATA%\Godot\app_userdata\`.
- 2026-12-13 · Console limpo em headless e janela; o único erro observado é um flake antigo do teste (1 falha em 2 execuções seguidas).

## Não repetir

- 2026-12-13 · Criar pasta de agente para tarefa pontual — em vez disso: registrar no `HISTORICO.md` do agente pai.

## Referências

- `AGENTS.md` (constituição), `planos/README.md` (fluxo de planos).
