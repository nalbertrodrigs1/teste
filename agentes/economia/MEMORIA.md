# MEMORIA — economia

> Conhecimento durável. Só acrescentar, com data.

## Cadeias atuais (2026-12-13)

| Edifício | Entra | Sai | Ciclo | Observações |
|---|---|---|---|---|
| Poço | — | 2 água | 3,5 s | saída 10, 1 carregador |
| Lenheiro | — | 1 madeira | — | |
| Fazenda | 1 água | 2 trigo | — | +35% de velocidade em solo fértil |
| Moinho | 2 trigo | 2 farinha | — | |
| Padaria | 2 farinha + 1 madeira | 3 pão | — | |
| Depósito | — | — | — | buffer local + 2 carregadores extras |
| Mercado | 1 pão | — | — | +18 ouro por pão |
| Quartel | 2 pão + 1 madeira | soldado | — | máx. 4 soldados |

## Decisões

- 2026-12-13 · Estoque é **local por edifício** (`input_stock`/`output_stock`); nada de estoque global. — motivo: o jogo é sobre logística física, não sobre banco de recursos. Plano: design já presente no código.
- 2026-12-13 · Todo número de balanceamento fica em `economy_data.gd` (`ITEMS`, `BUILDINGS`), nunca em cena/HUD/script solto.
- 2026-12-13 · Preço de venda é fixo (+18/pão) por enquanto; preço dinâmico é hipótese, não decisão.
- 2026-12-13 · **Foco da fase 1:** cadeias detalhadas (plantar → colher → moer → assar), não coleta bruta. Proposta: campos com estágios, moinho/padaria com fila. Plano: PLANO-0005.
- 2026-12-13 · Transporte continua físico; estoque continua local por edifício.
- 2026-12-13 · `economy_data.gd` tem dono por bloco: `ASSET_PATHS` (0003), receitas/colheita (0005).
- 2026-12-13 · **PLANO-0005:** auto-replantio ligado, 4 campos/fazenda, estágios planted 3s + growing 6s, rendimentos mantidos (1 água→2 trigo; 2 trigo→2 farinha; 2 farinha+1 madeira→3 pão; +18 ouro/pão). Motivo: evitar microgestão e não alterar balanceamento da fase 1.

## Aprendizados técnicos

- 2026-12-13 · `output_cap` baixo (ex.: 10 no poço) para a produção quando entope — o gargalo pode ser logístico antes de ser numérico.
- 2026-12-13 · Cada edifício gera seus próprios carregadores (`initial_carriers`); contratar carregador extra tem custo via HUD.
- 2026-12-13 · Solo fértil altera velocidade da fazenda: mapa e economia estão acoplados.

## Não repetir

- 2026-12-13 · “Consertar” economia aumentando produção — em jogo de transporte, quase sempre o problema é distância/esteira, não taxa de produção.

## Referências

- `scripts/economy_data.gd` (fonte), `scripts/test_simulation.gd` (prova de que a cadeia fecha).
