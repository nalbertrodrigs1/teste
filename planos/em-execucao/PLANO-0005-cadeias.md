# PLANO-0005 — Cadeias de produção detalhadas

**Status:** aprovado · depende do PLANO-0002 (base estável)
**Criado em:** 2026-12-13 · **Agentes:** economia (dono), gameplay (apoio)
**Branch:** `feat/plano-0005-cadeias`
**Objetivo:** transformar ciclos automáticos em cadeias gerenciáveis e visíveis: plantar trigo → colher → moer farinha → assar pão → vender.

## Contexto

- Hoje o edifício produz em ciclo automático com estoque local (`input_stock`/`output_stock`) e carregadores fazem o transporte físico. A cadeia fecha, mas o jogador quase não decide nada.
- O foco declarado do jogo é **gerenciar cadeias detalhadas**, não coletar recurso bruto.
- Números atuais (referência, não sagrados): fazenda 1 água → 2 trigo; moinho 2 trigo → 2 farinha; padaria 2 farinha + 1 madeira → 3 pão; mercado +18 ouro/pão.

## Modelo proposto (validar antes de codar)

- **Fazenda:** N campos (slots) com estados `vazio → plantado → crescendo → maduro → colhido`; consome água por plantio; colheita gera trigo; auto-replantio opcional para não virar microgestão chata.
- **Moinho:** fila de lotes (2 trigo → 2 farinha) com buffer de entrada e progresso visível.
- **Padaria:** receita 2 farinha + 1 madeira → 3 pão, com fila/fornada e consumo de lenha.
- **Mercado:** venda de pão a preço fixo por enquanto.
- **Transporte:** continua físico, por carregadores e estradas.
- Tudo em dados (`CROPS`, `RECIPES`) dentro de `economy_data.gd`; nada hardcoded.

## Escopo

- Modelo de dados, estados e regras das cadeias.
- Visual de estados (depende dos assets do PLANO-0003).
- Inspetor mostrando estágio/fila/progresso (depende do PLANO-0004; até lá, leitura simples no HUD atual).
- Teste de simulação cobrindo a cadeia completa.

## Fora de escopo

- Outros grãos/culturas, clima, sazonalidade.
- Preço dinâmico de mercado.
- Mudanças de combate.

## Passos

- [ ] **1. Design (1 página):** validar com o humano os estados, tempos e o que o jogador decide.
- [ ] **2. Dados:** `CROPS`, `RECIPES`, estágios e rendimentos em `economy_data.gd`.
- [ ] **3. Fazenda:** campos com estágios, água no plantio, colheita e auto-replantio.
- [ ] **4. Moinho e padaria:** filas, buffers e progresso; produção pausa se faltar insumo.
- [ ] **5. Integração visual:** sprite/estado por estágio (assets do 0003).
- [ ] **6. Inspetor:** estágio do campo, fila e gargalo.
- [ ] **7. Teste:** simulação 120 s com plantio → venda e asserts de cada etapa.
- [ ] **8. Fechar** HANDOFF/HISTORICO, commit e merge.

## Critério de pronto

- [ ] Cadeia completa observável em jogo, com estados visíveis.
- [ ] Produção para quando falta insumo e retoma quando chega.
- [ ] Teste automatizado cobre cada etapa; `ALL_TESTS_PASSED`.
- [ ] Nenhum número de balanceamento fora de `economy_data.gd`.

## Registro

- 2026-12-13 · plano criado; modelo inicial proposto, aguardando validação.

## Prompt de abertura (colar no chat de gameplay/economia)

> Trabalhe como agente `economia` (apoio de `gameplay`). Leia `AGENTS.md`, `agentes/economia/HANDOFF.md`, `agentes/economia/MEMORIA.md`, `planos/ROADMAP.md` e `planos/em-execucao/PLANO-0005-cadeias.md`.
> O PLANO-0002 já deve estar concluído. Execute **somente** o PLANO-0005: valide o modelo comigo antes de codar, depois implemente fazenda com estágios, moinho e padaria com fila, e o teste da cadeia completa.
> Não mexa em `procedural_hud.gd`, `procedural_minimap.gd` (PLANO-0004) nem no pipeline de assets (PLANO-0003). Em `economy_data.gd`, só o bloco de receitas/colheita.
> Branch `feat/plano-0005-cadeias`. Commits com `Plano: PLANO-0005` e `Agente: economia`. Ao final, HANDOFF/HISTORICO e push.
