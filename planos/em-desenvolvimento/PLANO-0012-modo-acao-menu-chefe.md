# PLANO-0012 — Modo Ação: menu principal, chefe, bosque/masmorra, rolagem, progressão

**Status:** em desenvolvimento
**Criado em:** 2026-12-13 · **Agentes:** gameplay (dono), interface (apoio), arte (apoio)
**Branch:** `feat/plano-0012-modo-acao`
**Objetivo:** Adicionar um modo de ação/aventura ao projeto Godot existente: fluxo menu principal → bosque → masmorra → chefe, com movimento livre vs combate, rolagens (dodge), progressão (XP/nível) e UI específica para cada ambiente, usando assets Forge2D.

## Contexto

O projeto `teste` é um RTS 2D isométrico (Godot 4.8, GL Compatibility) com cadeia de produção, combate simples entre soldados/saqueadores, HUD e minimapa procedurais. Os assets Forge2D já estão em `assets/procedural/` e `assets/ui/`. Não há: menu principal, chefe, transição de ambientes, rolagem, progressão de personagem, nem modo de ação.

## Escopo

- Cena `scenes/main_menu.tscn` + `scripts/main_menu.gd` (Novo Jogo, Continuar, Opções, Sair).
- Modo exploração (bosque): movimento livre em 8 direções, câmera segue o jogador.
- Transição bosque ↔ masmorra (portal/porta).
- Modo combate (masmorra): movimento tático, alvos, ataques, barra de chefe.
- Rolagem (dodge roll): tecla dedicada, impulso curto, janela de invencibilidade.
- Chefão (boss): HP alto, ataque especial, fases de comportamento.
- Progressão: XP por inimigo derrotado, níveis que aumentam HP/ataque/velocidade.
- UI de ação: HUD de exploração (HP, XP, nível) e HUD de combate (barra do chefe, rolagem, dicas).
- Integração com assets Forge2D existentes (tiles floresta, unidades, ícones).

## Fora de escopo

- Redesenho do RTS existente (continua intacto em `main.tscn`).
- Novos assets PNG gerados pela Forge2D (reutilizar os 35 + 20 já existentes).
- Economia/cadeia de produção no modo ação.
- Salvamento persistente entre sessões (Continuar reinicia).

## Passos

- [ ] Criar branch `feat/plano-0012-modo-acao` a partir de `main`.
- [ ] Criar `scenes/main_menu.tscn` + `scripts/main_menu.gd`.
- [ ] Criar `scripts/player_action.gd` (jogador de ação: movimento, rolagem, ataque, progressão).
- [ ] Criar `scripts/boss.gd` (chefe com fases e ataque especial).
- [ ] Criar `scripts/environment_transition.gd` (transição bosque/masmorra).
- [ ] Criar `scripts/action_hud.gd` (UI de ação para ambos ambientes).
- [ ] Criar cena `scenes/action_world.tscn` que reúne mundo + jogador + chefão.
- [ ] Ajustar `project.godot` para `main_menu.tscn` como cena inicial.
- [ ] Validar execução do jogo sem erros de console.
- [ ] HANDOFF/HISTORICO/MEMORIA, commit, merge na `main`.

## Critério de pronto

- [ ] Jogo abre no menu principal e "Novo Jogo" inicia no bosque.
- [ ] Jogador se move livremente no bosque e entra na masmorra via transição.
- [ ] Na masmorra, modo combate ativa (movimento tático, ataque, barra do chefe).
- [ ] Rolagem funciona com invencibilidade curta.
- [ ] Derrotar chefão vence o modo ação; progressão (XP/nível) funciona.
- [ ] UI diferente e legível em bosque vs masmorra.
- [ ] Zero erros de GDScript no console.
- [ ] Commit citando `Plano: PLANO-0012`.

## Registro

- 2026-12-13 · plano criado.