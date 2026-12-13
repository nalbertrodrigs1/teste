# Planos

Comece pelo **`ROADMAP.md`** — frentes da fase atual, donos e ordem de integração.

Três pastas, três estados. Um plano existe em **apenas uma** delas.

| Pasta | Significado | Quem move |
|---|---|---|
| `em-desenvolvimento/` | Ideia, rascunho, pesquisa — sem compromisso. Artes WIP ficam em `artes/`. | Qualquer agente |
| `em-execucao/` | Aprovado pelo humano e em andamento. | Orquestrador, ao aprovar |
| `concluidos/` | Entregue (ou abandonado) — virou histórico. | Orquestrador, ao encerrar |

## Regras

- 1 plano = 1 arquivo `PLANO-####-nome-curto.md`. Numeração crescente, **nunca reutilizada**.
- O número é dado já na criação, para que commits possam citar `Plano: PLANO-0007`.
- Plano em execução tem **um dono** (agente) e checklist vivo.
- Plano concluído recebe no topo `Status: concluído em AAAA-MM-DD` + resumo do que foi entregue no `Registro`.
- Não reabra plano concluído: crie o próximo número citando o anterior.
- Plano abandonado vai para `concluidos/` com status `abandonado` e o motivo. **Nada é apagado.**
- Modelo: `em-desenvolvimento/_MODELO.md`.

## Fluxo típico

```text
ideia → em-desenvolvimento/PLANO-0007-...
     → humano aprova
     → em-execucao/PLANO-0007-...   (agente trabalha, commits citam o número)
     → entrega + handoff
     → concluidos/PLANO-0007-...
```
