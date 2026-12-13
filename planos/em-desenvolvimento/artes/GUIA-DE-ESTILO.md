# Guia de estilo — UI minimalista (PLANO-0004)

**Status:** spec (rascunho aprovado pelo humano para início do kit)  
**Autor:** agente `interface` (apoio: `arte`)  
**Data:** 2026-12-13  
**Plano:** PLANO-0004 — UI minimalista com assets do Forge2D  
**Branch:** `feat/plano-0004-ui`

---

## Objetivo

Substituir o HUD procedural (`procedural_hud.gd` + `procedural_minimap.gd`, desenho com `_draw` de polígonos a 60 Hz) por um HUD montado com **texturas do kit Forge2D** (`NoctAssetsForge2D/forge_ui.gd`), sem desenho procedural de crome em tempo real. Tema: **medieval genérico**, sem ornamento excessivo.

O contrato de 13 sinais com `main.gd` é preservado; `main.gd` não muda.

---

## Grade e contorno

- **Grade base: 4 px.** Todos os tamanhos, margens, padding e espaçamentos são múltiplos de 4 px.
- **Contorno: 1 px** nas peças do kit (painéis, botões, barras, moldura do minimapa).
- Raio/chamfer de cantos: 8 px (múltiplo de 4).
- Tamanho base do ícone: 24×24 px (reaproveitar `assets/procedural/icon_*`).

---

## Paleta canônica

| Função | Cor | Uso |
|---|---|---|
| Fundo base (painéis) | `#0f172a` (azul escuro) | painéis, dock, inspetor |
| Fundo escuro (variação) | `#1e293b` | painéis secundários, tooltip |
| Contorno | `#161822` | borda de 1 px de todas as peças |
| Ciano (seleção / destaque) | `#38bdf8` | seleção, barras ativas, borda de foco |
| Âmbar (ouro) | `#f97316` | badge de ouro, valor de ouro |
| Texto primário | `#f8fafc` | títulos, valores principais |
| Texto secundário | `#cbd5e1` | rótulos, subtítulos, badges |
| Texto suave / desabilitado | `#94a3b8` | itens desabilitados, placeholders |
| Sombra baked | `rgba(4, 6, 17, 0.40)` | sombra de painéis e botões |

Não usar cores fora desta paleta no crome da UI.

---

## Tipografia

- Fonte: `ThemeDB.fallback_font` (mesma do HUD atual), sem fonte nova.
- Título de painel: 12 px, cor primária.
- Valor/rótulo: 10 px, cor secundária.
- Badge (ouro/onda): 11 px, negrito se houver, cor âmbar/ciano.
- Espaçamento de linha: múltiplo de 4 px.

---

## Zonas do HUD

| Zona | Localização | Conteúdo |
|---|---|---|
| Topo-esquerda | faixa superior esquerda | badges de recurso (ouro, trigo, trânsito) + onda + botão chamar onda |
| Topo-direita | faixa superior direita | minimapa com moldura do kit + botão centrar câmera + badge exército |
| Dock inferior | barra inferior | botões de ferramenta (ícones 24×24) + tooltip contextual |
| Inspetor esquerdo | painel esquerdo, só quando há seleção | título, barra de HP, barra de ciclo/produção, barras de estoque, botões de ação, linhas de info |
| Toast | canto inferior direito, sobreposto | mensagens temporárias, fade automático |

Sem elementos decorativos: sem gradientes, sem listras diagonais, sem brilhos animados. Tudo plano e legível a 1280×720.

---

## Estados dos componentes

- **Botões:** `normal`, `hover`, `pressionado`, `desabilitado`. Mudança apenas de preenchimento/contorno (ciano para seleção/ativo), sem troca de textura inteira.
- **Badges (ouro, onda, exército):** fundo escuro + valor em âmbar/ciano; pulso suave só quando há alerta (não animação contínua).
- **Barras (HP, ciclo, estoque):** fundo escuro + preenchimento ciano/âmbar; contorno 1 px.
- **Tooltip:** fundo escuro, contorno 1 px, texto secundário, aparece ao hover em botão do dock.

---

## Minimapa

- Moldura do kit (painel com contorno 1 px).
- Conteúdo: **fundo estático pré-renderizado** (terreno fixo), nunca redesenhado todo frame.
- Atualização: **por mudança / 10 Hz** (máximo), nunca 60 Hz. Marcadores de edifícios/unidades são nodes leves reposicionados, não redraw de polígonos.
- Botão "centrar câmera" ao lado do minimapa.

---

## Contrato de sinais (preservado, 13 sinais)

`tool_selected`, `speed_requested`, `wave_call_requested`, `center_camera_requested`, `minimap_pan_requested`, `hire_carrier_requested`, `start_link_requested`, `clear_links_requested`, `toggle_pause_requested`, `demolish_building_requested`, `select_all_soldiers_requested`, `stop_soldiers_requested`, `clear_selection_requested`.

---

## Entregáveis do kit (Forge2D)

Gerados por `NoctAssetsForge2D/forge_ui.gd` → `exports/ui/` + `exports/ui/ui_manifest.json`:

- Painéis 9-slice (normal / escuro).
- Botões (normal / hover / pressionado / desabilitado).
- Slots, barras de progresso/HP, badges de ouro e onda, tooltip, cursor, moldura do minimapa.
- Ícones de ferramenta reaproveitando `assets/procedural/icon_*`.
- `ui_manifest.json` com tamanho, margens 9-slice e uso de cada peça.

---

## Critério de aprovação do spec

- [ ] Todas as zonas do HUD atual mapeadas para peças do kit.
- [ ] Paleta e grade 4 px definidas e aplicáveis no `forge_ui.gd`.
- [ ] Contrato de 13 sinais listado e intacto.
- [ ] Minimapa com fundo estático + atualização ≤10 Hz.
