# HANDOFF — gameplay

**Função de longo prazo:** sistemas de RTS — unidades, ordens, combate, pathfinding, câmera, ondas — mantendo a simulação determinística e testável.
**Atualizado em:** 2026-12-13 · **Último commit:** inicial · **Harness:** opencode

## Estado atual
- Mundo 24×24 isométrico (`iso_world.gd`) com `step_world(dt)`, ouro, ondas automáticas a cada 40 s e `spawn_raider_wave(n)`.
- `main.gd` controla câmera (pan/zoom/box-select), ferramentas `select/build/road/link/demolish`, pausa e velocidade.
- Carregadores (`carrier.gd`) fazem transporte físico; soldados e raiders compartilham `combat_unit.gd`; grid pathfinding em `pathfinder.gd`.

## Funcionando
- Teste de fumaça cobre economia de 50 s, transporte em trânsito, venda no mercado e onda de combate.
- `ALL_TESTS_PASSED` com `godot --headless --script scripts/test_simulation.gd`.

## Próximo passo (comece por aqui)
1. Ler `iso_world.gd` e `main.gd` inteiros e atualizar a seção “Arquitetura” da MEMORIA.
2. Aguardar `PLANO-0002` (prioridade do humano) antes de alterar sistemas.

## Bloqueios / dúvidas para o humano
- Nenhum plano de gameplay aprovado ainda.

## Arquivos quentes
- `scripts/iso_world.gd`, `scripts/main.gd`, `scripts/pathfinder.gd`, `scripts/combat_unit.gd`

## Leitura obrigatória
- `AGENTS.md` · `agentes/README.md` · `MEMORIA.md` deste agente
