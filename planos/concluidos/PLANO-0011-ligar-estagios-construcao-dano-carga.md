# PLANO-0011 — Ligar estágios de trigo, construção/dano e carga do carregador nas regras de gameplay

**Status:** concluído em 2026-12-14
**Criado em:** 2026-12-13 · **Agentes:** gameplay (dono), economia (apoio)
**Branch:** feat/plano-0011-gameplay-regras (mergeado na main)
**Objetivo:** Conectar sistemas já existentes (campos de trigo com estágios, dano/destruição de edifícios, carga do carregador) em regras de gameplay coesas: edifícios nascem em construção, dano afeta produção/entrega e carregadores não atendem edifícios inoperantes.

## Contexto

PLANO-0005 (concluído) implementou cadeias de produção: campos de trigo com estágios (empty→planted→growing→ripe→harvested), moinho/padaria com fila, transporte físico por carregadores. building.gd já tem hp/max_hp/take_damage/destroyed e carrier.gd já tem carrying_item/amount e estados TO_PICKUP/TO_DELIVER.

Porém, esses sistemas não estão "ligados" nas regras de gameplay:
- Edifícios nascem prontos (hp = max_hp instantâneo); não há estado de construção nem progresso. Assets bldg_construction_0/1 existem em ASSET_PATHS mas não são usados.
- Dano não tem consequência de gameplay além da destruição: edifício danificado produz e recebe entregas em taxa plena. Assets bldg_damage_0/1 existem mas não são usados.
- Carregadores entregam/pickup independente do estado do edifício (podem entregar a um edifício em construção ou danificado).

## Escopo

- Estado de construção em Building: build_progress, estágio "construindo", não produz/recebe entrega enquanto inacabado; visual bldg_construction_*.
- Impacto de dano nas regras de gameplay: produção reduzida/pausada abaixo de um limiar de HP; recusa de entrega de input; visual bldg_damage_*.
- Regras do Carrier: não inicia job de entrega/pickup para edifício em construção ou com hp <= 0; cancela job se o alvo for destruído ou entrar em construção durante o trajeto.
- Todos os números (tempo de construção, limiar de HP) em economy_data.gd.
- Teste de simulação cobrindo: construção de edifício, dano reduzindo produção, entrega recusada a edifício inoperante; ALL_TESTS_PASSED.

## Fora de escopo

- Preço dinâmico, clima, novas culturas.
- Reparar edifícios (repair) — plano futuro.
- Combate contra edifícios por soldados (já existe via raiders; não muda).

## Passos

- [ ] Criar plano + branch + commit
- [ ] Dados: adicionar build_time e hp_damage_threshold a BUILDINGS em economy_data.gd
- [ ] Building: estado construção + progresso; visual construção/dano
- [ ] Building: produção e entrega condicionadas ao estado (construído + vivo)
- [ ] Carrier: restrições de job por estado do edifício
- [ ] Teste: simulação construção → dano → entrega; ALL_TESTS_PASSED
- [ ] HANDOFF/HISTORICO/MEMORIA, commit, merge main

## Critério de pronto

- [ ] Edifício novo inicia em construção e só produz/recebe entrega quando concluído
- [ ] Dano abaixo do limiar afeta produção/entrega (regra de gameplay, não só visual)
- [ ] Carregador não atende edifício inoperante
- [ ] Teste automatizado verde; ALL_TESTS_PASSED
- [ ] Nenhum número de balanceamento fora de economy_data.gd

## Registro

- 2026-12-13 · plano criado (escopo derivado de PLANO-0005, mas como gameplay, número novo PLANO-0011).
- 2026-12-14 · concluído: edifício inicia em construção, dano reduz produção/entrega, carregador não atende inoperante; ALL_TESTS_PASSED. Mergeado na main (8a4dbbf).
