# HANDOFF — economia

**Função de longo prazo:** cadeias produtivas, custos, preços, logística e balanceamento numérico — dono de `economy_data.gd`.
**Atualizado em:** 2026-12-13 · **Último commit:** inicial · **Harness:** opencode

## Estado atual
- 8 edifícios: poço, lenheiro, fazenda, moinho, padaria, depósito, mercado, quartel.
- Cadeia completa funcionando: água + trigo → farinha → pão → ouro no mercado.
- Estoque **local por edifício**; não existe estoque global. Início com 450 de ouro.

## Funcionando
- Cadeia validada pelo teste de simulação (pão produzido, transportado e vendido em 50 s).
- Todos os números vivem em `economy_data.gd` (`ITEMS`, `BUILDINGS`).

## Próximo passo (comece por aqui)
1. Extrair as curvas atuais (renda/min, consumo/min, tempo de retorno) e registrar na MEMORIA.
2. Identificar o gargalo real: produção, capacidade de saída (`output_cap`) ou nº de carregadores.
3. Aguardar metas de duração de partida antes de propor mudanças de número.

## Bloqueios / dúvidas para o humano
- Sem meta de duração de partida nem de dificuldade, balanceamento é chute.

## Arquivos quentes
- `scripts/economy_data.gd`, `scripts/building.gd`, `scripts/iso_world.gd` (parte de ouro/venda)

## Leitura obrigatória
- `AGENTS.md` · `agentes/README.md` · `MEMORIA.md` deste agente
