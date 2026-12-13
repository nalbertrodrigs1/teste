# AGENTS.md — memória e coordenação do projeto

> **Este é o primeiro arquivo a ser lido por qualquer harness** (OpenCode, Claude Code, Codex, Cursor, Gemini CLI, ...).
> Se você é um agente: leia este arquivo inteiro, depois `agentes/README.md` e o `HANDOFF.md` do agente responsável.
> O estado do projeto vive **nestes arquivos**, não no histórico de conversa.

## 1. O projeto

**Cadeia & Logística** — RTS 2D isométrico em **Godot 4.8** (GL Compatibility), com **economia complexa e transporte físico de recursos** entre edifícios: poço → fazenda → moinho → padaria → mercado, além de lenheiro, depósito, quartel, estradas e carregadores.

- Cena principal: `scenes/main.tscn`
- Núcleo do jogo: `scripts/iso_world.gd` (mundo, simulação, ouro, ondas)
- Balanceamento/dados: `scripts/economy_data.gd`
- Controle/input/câmera: `scripts/main.gd`
- Teste de fumaça: `scripts/test_simulation.gd`

## 2. Hierarquia

```text
Humano (dono do projeto)
└── orquestrador            coordena, prioriza, mantém planos, docs e git
    ├── gameplay            unidades, ordens, combate, pathfinding, câmera, ondas
    ├── economia            cadeias produtivas, custos, preços, logística, balanceamento
    ├── interface           HUD, minimapa, input, feedback visual
    └── arte                sprites isométricos, tiles, ícones, paleta
        └── subagentes      tarefas curtas — SEM pasta própria
```

Regras de convivência:

- **Humano** define objetivo e prioridade. Agente não muda escopo sozinho.
- **Orquestrador** distribui trabalho, resolve conflito entre domínios, move planos de pasta e faz o handoff entre sessões/harnesses.
- **Agentes de domínio** são donos da sua pasta em `agentes/` e da sua área de código. Podem ler tudo, mas **não editam** `HANDOFF.md`/`MEMORIA.md` de outro agente — pedem ao dono.
- **Subagentes** são descartáveis: nascem para uma tarefa e desaparecem. O resultado fica no `HISTORICO.md` + `HANDOFF.md` do agente pai. Nunca ganham pasta.
- Agente novo só nasce com **função de longo prazo declarada** (um domínio real). Ver `agentes/README.md`.

## 3. Onde fica o quê

| Caminho | O que é | Regra |
|---|---|---|
| `AGENTS.md` | Constituição do projeto | Só orquestrador/humano edita |
| `agentes/<nome>/HANDOFF.md` | Onde paramos, próximo passo, bloqueios | **Reescrever no fim de cada sessão** |
| `agentes/<nome>/MEMORIA.md` | Decisões e aprendizados duráveis | **Só acrescentar**, com data |
| `agentes/<nome>/HISTORICO.md` | Diário do que foi feito | **Só acrescentar**, com data e commit |
| `planos/em-desenvolvimento/` | Ideias, rascunhos, artes WIP | Qualquer agente |
| `planos/em-execucao/` | Planos aprovados e em andamento | 1 plano = 1 `PLANO-####` |
| `planos/concluidos/` | Planos entregues | Não reabrir; criar plano novo |
| `assets/`, `scenes/`, `scripts/` | Jogo | Dono = agente de domínio |

**Regra de ouro:** contexto que só existe no chat **não existe**. Se importa, vai para um arquivo.

## 4. Protocolo de sessão (obrigatório)

### Início
1. Ler `AGENTS.md` → `agentes/README.md` → `HANDOFF.md` do seu agente.
2. Ler o `PLANO-####` em execução, se houver.
3. `git status` e `git log --oneline -10` para saber onde o projeto parou.
4. Se o `HANDOFF.md` divergir do código, **o código está certo**: anote a divergência no `HISTORICO.md` e siga.

### Fim (antes de encerrar)
1. Reescrever o `HANDOFF.md`: o que mudou, próximo passo concreto, bloqueios.
2. Acrescentar 1–5 linhas datadas no `HISTORICO.md`.
3. Decisão que vale para o futuro? 1 linha no `MEMORIA.md`.
4. Atualizar o plano (status/checklist) e movê-lo de pasta se necessário.
5. **Commit.** Sessão sem commit é sessão perdida.

### Troca de harness
O estado está nos arquivos, não no agente. Em outro harness: repita o "Início", trabalhe e repita o "Fim". Não dependa de memória de conversa.

## 5. Planos

- Nome: `PLANO-0001-descricao-curta.md` — número sequencial, **nunca reaproveitar**.
- Ciclo: `em-desenvolvimento` → (aprovado) → `em-execucao` → (entregue) → `concluidos`.
- Todo plano tem: objetivo, contexto, escopo, fora de escopo, passos, critério de pronto, registro.
- Modelo: `planos/em-desenvolvimento/_MODELO.md`.
- Trabalho grande = vários planos pequenos (1–3 dias cada).

## 6. Git (repositório local, obrigatório)

Todo agente commita o próprio trabalho, em commits pequenos e descritivos.

### Formato

```text
<tipo>(<escopo>): <resumo no imperativo, minúsculo, até 72 caracteres>

<corpo opcional: o que mudou e, principalmente, POR QUÊ.>

Plano: PLANO-0003
Agente: economia
```

- **Tipos:** `feat`, `fix`, `balance`, `art`, `refactor`, `test`, `docs`, `chore`
- **Escopos:** `economia`, `gameplay`, `interface`, `arte`, `mundo`, `agentes`, `planos`, `build`

Exemplos:

```text
feat(economia): adiciona fila de produção na padaria
balance(economia): reduz consumo de trigo do moinho para 2/min
art(arte): novos tiles de estrada com 4 variações
docs(agentes): registra handoff da sessão de 2026-12-13
```

### Regras

- 1 commit = 1 mudança coerente. Não misture refactor com feature.
- Commitar ao concluir cada tarefa, não só no fim do dia.
- Nunca commitar `.godot/`, builds ou `export_presets.cfg` (já no `.gitignore`).
- Nunca `--amend`/force-push em commit que outro agente possa ter puxado.
- Antes de commitar: `git status`, `git diff --staged` e validar o projeto (ver seção 7).
- Mensagem ruim = contexto perdido. Escreva para quem for ler em 3 meses.

## 7. Convenções técnicas

- GDScript + Godot 4.8, renderer GL Compatibility — não trocar sem plano.
- `scenes/main.tscn` e os `class_name` públicos não são renomeados/movidos sem plano aprovado.
- Todos os números de economia ficam em `economy_data.gd`; **nada de balanceamento hardcoded** em cena ou HUD.
- Estoque é **local por edifício** (`input_stock`/`output_stock`); não existe estoque global. Respeite esse modelo.
- HUD e minimapa são desenhados por código (`_draw`), sem `.tscn`.
- Validação rápida (com o Godot no `PATH`): `godot --headless --script scripts/test_simulation.gd` deve imprimir `ALL_TESTS_PASSED`.

## 8. Não faça

- Não criar agente/pasta sem necessidade real de longo prazo.
- Não duplicar informação: handoff aponta para memória, memória aponta para plano.
- Não apagar histórico — corrija com nova entrada datada.
- Não commitar código que não roda.
- Não sair da sessão sem handoff + commit.

---

Arquivos-ponte para harnesses específicos: `CLAUDE.md` e `GEMINI.md` (ambos apontam para cá). Fonte única de verdade: este arquivo.
