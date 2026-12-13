# HANDOFF — orquestrador

**Função de longo prazo:** manter o projeto coerente entre sessões e harnesses — priorizar, distribuir trabalho, mover planos, revisar commits e resolver conflito entre domínios.
**Atualizado em:** 2026-12-13 · **Último commit:** inicial · **Harness:** opencode

## Estado atual
- Repositório git local criado; projeto Godot 4.8 rodando a partir de `scenes/main.tscn`.
- Jogo já tem: mundo isométrico 24×24, 8 tipos de edifício, transporte físico por carregadores, mercado/ouro, quartel, ondas automáticas e HUD procedural.
- Estrutura de memória (`AGENTS.md`, `agentes/`, `planos/`) criada no PLANO-0001.

## Funcionando
- Simulação validada por `godot --headless --script scripts/test_simulation.gd` (imprime `ALL_TESTS_PASSED`).
- Fluxo de planos e handoffs documentado.

## Próximo passo (comece por aqui)
1. Confirmar com o humano o **próximo milestone** (ex.: v0.2 de economia? combate? UI?).
2. Abrir `PLANO-0002` em `planos/em-desenvolvimento/` com objetivo, escopo e critério de pronto.
3. Ao aprovar, mover para `planos/em-execucao/` e avisar o agente de domínio responsável.

## Bloqueios / dúvidas para o humano
- Prioridade do próximo ciclo não definida.
- Metas de duração/ dificuldade de partida (afetam balanceamento) não definidas.

## Arquivos quentes
- `AGENTS.md`, `agentes/README.md`, `planos/README.md`

## Leitura obrigatória
- `AGENTS.md` · `agentes/README.md` · `MEMORIA.md` deste agente
