# HANDOFF — gameplay

**Função de longo prazo:** sistemas de RTS — unidades, ordens, combate, pathfinding, câmera, ondas — mantendo a simulação determinística e testável.
**Atualizado em:** 2026-12-13 · **Último commit:** docs da fase 1 · **Harness:** opencode

## Estado atual
- Designado dono do **PLANO-0002** (console limpo + render leve).
- Rodada headless e com janela em 2026-12-13: **console limpo** (OpenGL 3.3, RTX 4060).
- Log de `00:43:50` registra flake: `Expected starter buildings` em `test_simulation.gd:9`; execuções seguintes passaram.
- Hotspots: overlay redesenhado todo frame (`main.gd:72`); `iso_world.gd:509` recalcula 576 tiles por redraw. HUD/minimapa são do PLANO-0004.

## Funcionando
- Teste de simulação cobre 50 s de economia, transporte físico, venda e onda.
- `ALL_TESTS_PASSED` com o Godot local.

## Próximo passo (comece por aqui)
1. Seguir o `PLANO-0002`: coletar erros reais (se houver), estabilizar o teste, medir baseline.
2. Otimizar overlay e desenho do mundo; medir depois.
3. Registrar no `Registro` do plano e fechar handoff.

## Bloqueios / dúvidas para o humano
- Os “erros de console” vistos no editor: pedir print/texto exato se não reproduzirem.

## Arquivos quentes
- `scripts/main.gd`, `scripts/iso_world.gd`, `scripts/test_simulation.gd`

## Leitura obrigatória
- `AGENTS.md` · `agentes/README.md` · `MEMORIA.md` deste agente · `planos/em-execucao/PLANO-0002-console-e-render.md`
