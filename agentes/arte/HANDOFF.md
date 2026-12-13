# HANDOFF — arte

**Função de longo prazo:** identidade visual isométrica — sprites de edifícios/unidades, tiles, ícones, kit de UI e paleta.
**Atualizado em:** 2026-12-13 · **Último commit:** docs da fase 1 · **Harness:** opencode

## Estado atual
- Designado dono do **PLANO-0003** (pipeline Forge2D → Godot).
- Fonte: `C:\Users\Nalbert\Documents\NoctAssetsForge2D` — `forge_2d.gd` (988 linhas) gera 21 PNGs em `exports/`.
- Os exports são **byte a byte idênticos** aos assets do jogo; a cópia é manual.
- Forge2D **não é git** e não tem README. Forge3D/BB é **só referência** (proporção/luz) e não entra no build.
- **Tema visual:** medieval genérico (decidido em 2026-12-13).
- Formato: tiles 64×32, edifícios 64×64, unidades 32×32, ícones 24×24.

## Funcionando
- Geração headless do Forge2D; assets importam no jogo sem erro.

## Próximo passo (comece por aqui)
1. `git init` + README + `.gitignore` no Forge2D.
2. Manifesto + script de sync com hash.
3. Revisão de qualidade e set da fase 1 (estágios de trigo, construção, dano, carga, estados ativos).

## Bloqueios / dúvidas para o humano
- Nenhum: tema medieval genérico e papel do Forge3D/BB definidos em 2026-12-13.

## Arquivos quentes
- `NoctAssetsForge2D/forge_2d.gd`, `exports/`, `assets/procedural/`

## Leitura obrigatória
- `AGENTS.md` · `agentes/README.md` · `MEMORIA.md` deste agente · `planos/em-execucao/PLANO-0003-assets-forge.md`
