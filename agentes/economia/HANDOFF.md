# HANDOFF — economia

**Função de longo prazo:** cadeias produtivas, custos, preços, logística e balanceamento — dono das receitas em `economy_data.gd`.
**Atualizado em:** 2026-12-13 · **Último commit:** 915393d (teste cadeia 120s) · **Harness:** opencode · **Branch:** `feat/plano-0005-cadeias`

## Estado atual
- **PLANO-0005 concluído** (movido para `planos/concluidos/`).
- Cadeia completa funcionando: poço → fazenda (água → trigo) → moinho (trigo → farinha) → padaria (farinha + madeira → pão) → mercado (pão → ouro).
- Transporte físico mantido por carregadores e supply_targets; estoque local por edifício.
- Teste de fumaça: 120 s, `ALL_TESTS_PASSED`, 42 pães vendidos, ouro 450 → 1206.

## Funcionando
- Dados `CROPS["wheat"]` e `RECIPES` (mill, bakery) em `economy_data.gd`; nada hardcoded.
- Fazenda: 4 campos, estágios empty→planted→growing→ripe→harvested, auto-replantio ligado.
- Moinho/padaria: fila de lotes com progresso; pausa se falta insumo ou saída cheia.
- Visual: `bldg_farm_active` / `bldg_windmill_active` conforme estado (assets do 0003).
- HUD inspetor exibe status_text, cycle_progress e estoques (leitura simples; detalhado depende do PLANO-0004).

## Próximo passo (comece por aqui)
1. Fazer merge da branch `feat/plano-0005-cadeias` na `main` e push.
2. (Opcional) Avaliar se o inspetor detalhado de campos/fila aguarda o PLANO-0004 (UI).

## Bloqueios / dúvidas para o humano
- Nenhum.

## Arquivos quentes
- `scripts/economy_data.gd` (só bloco receitas/colheita — dono 0005; `ASSET_PATHS` é do 0003)
- `scripts/building.gd`
- `scripts/test_simulation.gd`

## Leitura obrigatória
- `AGENTS.md` · `agentes/README.md` · `MEMORIA.md` deste agente · `planos/concluidos/PLANO-0005-cadeias.md`
