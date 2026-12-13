# PLANO-0001 — Estrutura de memória multi-harness e repositório

**Status:** concluído em 2026-12-13
**Criado em:** 2026-12-13 · **Agentes:** orquestrador
**Objetivo:** permitir que qualquer harness retome o projeto sem perder contexto, com hierarquia de agentes, planos e git local.

## Contexto
Projeto Godot já jogável, mas todo o conhecimento estava na cabeça do humano / no chat. Trocar de harness (OpenCode ↔ Claude Code ↔ Codex) significava recomeçar do zero.

## Escopo
- `AGENTS.md` como fonte única de verdade (hierarquia, protocolo de sessão, git).
- `agentes/` com 5 agentes de domínio + `_modelo/`.
- `planos/` com três estados e modelo de plano.
- Git local + `.gitignore` Godot 4.
- Ponte para harnesses que usam nomes próprios (`CLAUDE.md`, `GEMINI.md`).

## Fora de escopo
- Alterar código do jogo.
- Definir roadmap/milestones.

## Entregue
- `AGENTS.md`, `CLAUDE.md`, `GEMINI.md`, `.gitignore`.
- `agentes/{orquestrador,gameplay,economia,interface,arte}/` cada um com HANDOFF/MEMORIA/HISTORICO preenchidos com fatos reais do código.
- `planos/{em-desenvolvimento,em-execucao,concluidos}/` + `README.md` + `_MODELO.md` + `artes/`.
- Primeiro commit do projeto.

## Critério de pronto
- [x] Um agente novo consegue descobrir “onde paramos” lendo 3 arquivos.
- [x] Planos têm ciclo de vida claro e numeração.
- [x] Regras de commit escritas e exemplificadas.
- [x] `git status` limpo após o commit inicial.

## Registro
- 2026-12-13 · estrutura criada e commitada.
