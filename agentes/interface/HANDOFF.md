# HANDOFF — interface

**Função de longo prazo:** HUD, minimapa, input e feedback visual — tudo desenhado por código, legível em 1280×720.
**Atualizado em:** 2026-12-13 · **Último commit:** inicial · **Harness:** opencode

## Estado atual
- `procedural_hud.gd` (~47 KB) desenha HUD não retangular 100% em `_draw()`: faixa superior esquerda, minimapa + botão central no topo direito, dock inferior, inspetor esquerdo, botões de soldado e toast.
- `procedural_minimap.gd` desenha o minimapa; clique pede centralização da câmera.
- HUD → `main.gd` apenas por sinais.

## Funcionando
- Ferramentas, velocidade, pausa, onda, contratar carregador, criar/limpar vínculo e demolição passam pelo HUD.
- Layout base 1280×720 com stretch `canvas_items` / `expand`.

## Próximo passo (comece por aqui)
1. Inventariar o HUD: cada painel, cada sinal, cada estado (hover, selecionado, desabilitado).
2. Registrar o inventário na MEMORIA e só então aceitar plano de redesign.

## Bloqueios / dúvidas para o humano
- Nenhum redesign de UI aprovado.

## Arquivos quentes
- `scripts/procedural_hud.gd`, `scripts/procedural_minimap.gd`, trechos de UI em `scripts/main.gd`

## Leitura obrigatória
- `AGENTS.md` · `agentes/README.md` · `MEMORIA.md` deste agente
