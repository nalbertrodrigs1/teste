# HANDOFF — economia

**Função de longo prazo:** cadeias produtivas, custos, preços, logística e balanceamento — dono das receitas em `economy_data.gd`.
**Atualizado em:** 2026-12-13 · **Último commit:** docs da fase 1 · **Harness:** opencode

## Estado atual
- Designado dono do **PLANO-0005** (cadeias detalhadas), que só começa depois do PLANO-0002.
- Proposta no plano: fazenda com campos em estágios, moinho e padaria com fila; transporte físico mantido.
- Cadeia atual: 1 água → 2 trigo → 2 farinha → 3 pão → +18 ouro; estoque local por edifício.

## Funcionando
- Cadeia fecha no teste de simulação; venda no mercado gera ouro.

## Próximo passo (comece por aqui)
1. Validar com o humano o modelo de estados, tempos e o que o jogador decide.
2. Só depois escrever `CROPS`/`RECIPES` e a lógica da fazenda.
3. Nunca mexer no bloco `ASSET_PATHS` (dono: PLANO-0003).

## Bloqueios / dúvidas para o humano
- Auto-replantio na fazenda ou plantio manual?
- Quantos campos por fazenda e quanto tempo por estágio?

## Arquivos quentes
- `scripts/economy_data.gd`, `scripts/building.gd`, `scripts/iso_world.gd` (step)

## Leitura obrigatória
- `AGENTS.md` · `agentes/README.md` · `MEMORIA.md` deste agente · `planos/em-execucao/PLANO-0005-cadeias.md`
