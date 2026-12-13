# Agentes

Um agente só tem pasta aqui se tiver **função de longo prazo** (um domínio do jogo ou da produção).
Tarefa pontual / subagente **não** ganha pasta: o resultado fica no histórico do agente pai.

## Time atual

| Agente | Domínio | Código principal |
|---|---|---|
| `orquestrador` | Coordenação, roadmap, planos, handoffs, git | `AGENTS.md`, `planos/` |
| `gameplay` | Unidades, ordens, combate, pathfinding, câmera, ondas | `main.gd`, `iso_world.gd`, `carrier.gd`, `combat_unit.gd`, `pathfinder.gd`, `iso_math.gd` |
| `economia` | Cadeias produtivas, custos, preços, logística, balanceamento | `economy_data.gd`, `building.gd` |
| `interface` | HUD, minimapa, input, feedback | `procedural_hud.gd`, `procedural_minimap.gd`, parte de `main.gd` |
| `arte` | Sprites isométricos, tiles, ícones, paleta | `assets/`, `planos/em-desenvolvimento/artes/` |

## Anatomia de um agente

```text
agentes/<nome>/
├── HANDOFF.md    # onde paramos + próximo passo (reescrever a cada sessão)
├── MEMORIA.md    # decisões e aprendizados duráveis (só acrescentar)
└── HISTORICO.md  # diário do que foi feito (só acrescentar)
```

- **HANDOFF** é curto (até ~30 linhas) e sempre atual. É o que outro harness lê primeiro.
- **MEMORIA** é conhecimento que não muda: arquitetura, decisões, “não repetir”.
- **HISTORICO** é cronológico: data, o que foi feito, commit.

## Criar um agente novo

1. Copie `agentes/_modelo/` para `agentes/<nome>/`.
2. Declare a função de longo prazo no `HANDOFF.md` e crie a primeira entrada no `HISTORICO.md`.
3. Adicione na tabela acima e no organograma do `AGENTS.md`.
4. Commit: `docs(agentes): cria agente <nome>`.

## Aposentar um agente

Não apague a pasta. No `HANDOFF.md`, escreva “encerrado em AAAA-MM-DD; trabalho transferido para `<agente>`”, marque na tabela e commit.

## Regras

- Um agente não edita o `MEMORIA.md`/`HANDOFF.md` de outro.
- Subagente herda o contexto do pai por leitura; não cria documento novo sem o pai pedir.
- Se dois agentes precisam da mesma informação, ela vai para o domínio mais estável (ex.: números de economia → `economia`).
