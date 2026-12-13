# MEMORIA — orquestrador

> Conhecimento durável. Só acrescentar, com data.

## Decisões

- 2026-12-13 · Memória do projeto em **arquivos versionados**, não em conversa: `HANDOFF` (estado), `MEMORIA` (conhecimento), `HISTORICO` (cronologia). — motivo: permitir trocar de harness sem perder contexto. Plano: PLANO-0001.
- 2026-12-13 · Agentes organizados por **domínio de longo prazo**, não por tarefa; subagente não ganha pasta. — motivo: evitar dezenas de pastas mortas.
- 2026-12-13 · Documento raiz é `AGENTS.md` (lido por vários harnesses); `CLAUDE.md` e `GEMINI.md` são pontes de 3 linhas. — motivo: uma fonte única de verdade.
- 2026-12-13 · Planos têm numeração sequencial e 3 estados em pastas separadas (`em-desenvolvimento` → `em-execucao` → `concluidos`). — motivo: visão instantânea do que está vivo.

## Aprendizados técnicos

- 2026-12-13 · O projeto não é um esqueleto: já existe jogo jogável com economia, combate e HUD. Antes de planejar algo “novo”, verificar `scripts/iso_world.gd` e `economy_data.gd`.
- 2026-12-13 · `main.gd` (~27 KB) e `procedural_hud.gd` (~47 KB) são os arquivos de maior risco de conflito entre agentes. Trabalho neles deve ser fatiado por plano.

## Não repetir

- 2026-12-13 · Criar pasta de agente para tarefa pontual — em vez disso: registrar no `HISTORICO.md` do agente pai.

## Referências

- `AGENTS.md` (constituição), `planos/README.md` (fluxo de planos).
