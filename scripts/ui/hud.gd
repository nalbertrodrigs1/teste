class_name ProceduralHud
extends CanvasLayer

## HUD minimalista construído com texturas do kit Forge2D (sem _draw de crome).
## Mantém exatamente os mesmos sinais e métodos que main.gd já usa, para que
## main.gd não precise ser alterado.

signal tool_selected(tool_id: String)
signal speed_requested(speed: float)
signal wave_call_requested()
signal center_camera_requested()
signal minimap_pan_requested(world_pos: Vector2)
signal hire_carrier_requested(building: Object)
signal start_link_requested(building: Object)
signal clear_links_requested(building: Object)
signal toggle_pause_requested(building: Object)
signal demolish_building_requested(building: Object)
signal select_all_soldiers_requested()
signal stop_soldiers_requested()
signal clear_selection_requested()

# Caminhos das texturas do kit (gerados por NoctAssetsForge2D/forge_ui.gd).
const KIT_PATH := "res://assets/ui/"

var _world: Node2D = null
var _camera: Camera2D = null

var _selected_building: Object = null
var _selected_soldiers: Array = []
var _active_tool := "select"

# Nodes da UI (instanciados em _build_ui).
var _top_panel: Control = null
var _dock_panel: Control = null
var _inspector_panel: Control = null
var _minimap: Node = null
var _toast: Control = null

# Topo: badges com rótulo de valor (ouro / onda / velocidade).
var _badge_gold: TextureRect = null
var _badge_wave: TextureRect = null
var _badge_army: TextureRect = null
var _lbl_gold: Label = null
var _lbl_wave: Label = null
var _lbl_speed: Label = null

# Dock inferior: slots de ferramenta (ícones 24×24).
var _dock_slots: Array[TextureRect] = []

# Inspetor esquerdo: barra HP, barra ciclo/produção, estoque, botões, info.
var _inspector_title: Label = null
var _inspector_subtitle: Label = null
var _inspector_hp_bar: TextureRect = null
var _inspector_cycle_bar: TextureRect = null
var _inspector_stock_bars: Array[Dictionary] = []
var _inspector_action_buttons: Array[Button] = []

var _refresh_accum := 0.0

func _ready() -> void:
	layer = 10
	_build_ui()
	get_viewport().size_changed.connect(_layout_ui)
	_layout_ui()

func setup(world: Node2D, camera: Camera2D) -> void:
	_world = world
	_camera = camera
	if _world != null:
		if _world.has_signal("economy_changed"):
			_world.economy_changed.connect(_on_world_changed)
		if _world.has_signal("toast_requested"):
			_world.toast_requested.connect(show_toast)
		if _world.has_signal("building_destroyed"):
			_world.building_destroyed.connect(_on_building_destroyed)
	if _minimap != null:
		_minimap.setup(world, camera)
	refresh_all()


func _tex(name: String) -> Texture2D:
	return load(KIT_PATH + name)


func _build_ui() -> void:
	var vp := get_viewport_rect().size
	var w := vp.x
	var h := vp.y

	# --- Topo: painel base ------------------------------------------------
	_top_panel = Control.new()
	_top_panel.name = "TopPanel"
	add_child(_top_panel)

	# Badge ouro (topo-esquerda).
	_badge_gold = _make_badge("ui_badge_gold.png", "999")
	_badge_gold.name = "BadgeGold"
	_top_panel.add_child(_badge_gold)

	# Badge onda.
	_badge_wave = _make_badge("ui_badge_wave.png", "3")
	_badge_wave.name = "BadgeWave"
	_top_panel.add_child(_badge_wave)

	_lbl_speed = _make_label("1x", 11, Color("38bdf8"))
	_lbl_speed.name = "LblSpeed"
	_top_panel.add_child(_lbl_speed)

	_lbl_gold = _make_label("0", 11, Color("f97316"))
	_lbl_gold.name = "LblGold"
	_top_panel.add_child(_lbl_gold)

	_lbl_wave = _make_label("0", 11, Color("38bdf8"))
	_lbl_wave.name = "LblWave"
	_top_panel.add_child(_lbl_wave)

	# Botão chamar onda.
	var btn_wave := _make_button("Chamar onda", "wave")
	btn_wave.name = "BtnWave"
	btn_wave.pressed.connect(func(): wave_call_requested.emit())
	_top_panel.add_child(btn_wave)

	# Minimapa com moldura do kit (topo-direita).
	_minimap = ProceduralMinimap.new()
	_minimap.name = "Minimap"
	_minimap.pan_requested.connect(func(wpos: Vector2): minimap_pan_requested.emit(wpos))
	_top_panel.add_child(_minimap)

	var btn_center := _make_button("Câmera", "center")
	btn_center.name = "BtnCenterCam"
	btn_center.pressed.connect(func(): center_camera_requested.emit())
	_top_panel.add_child(btn_center)

	_badge_army = _make_badge("ui_badge_army.png", "0")
	_badge_army.name = "BadgeArmy"
	_top_panel.add_child(_badge_army)

	# --- Dock inferior: slots de ferramenta -------------------------------
	_dock_panel = Control.new()
	_dock_panel.name = "DockPanel"
	add_child(_dock_panel)
	var tools := [
		{"id": "select", "label": "Selecionar"},
		{"id": "build_well", "label": "Poço"},
		{"id": "build_farm", "label": "Fazenda"},
		{"id": "build_windmill", "label": "Moinho"},
		{"id": "build_bakery", "label": "Padaria"},
		{"id": "build_warehouse", "label": "Depósito"},
		{"id": "build_barracks", "label": "Quartel"},
		{"id": "build_road", "label": "Estrada"},
		{"id": "hire_carrier", "label": "Carregador"},
	]
	var sx := 12.0
	var sy := (64.0 - 36.0) * 0.5
	for t in tools:
		var slot := _make_slot(t["id"])
		slot.position = Vector2(sx, sy)
		_dock_panel.add_child(slot)
		_dock_slots.append(slot)
		sx += 36.0 + 8.0

	# --- Inspetor esquerdo (só visível com seleção) -----------------------
	_inspector_panel = Control.new()
	_inspector_panel.name = "InspectorPanel"
	_inspector_panel.visible = false
	add_child(_inspector_panel)

	var ix := 8.0
	var iy := 8.0

	_inspector_title = _make_label("Edifício", 12, Color("f8fafc"))
	_inspector_title.position = Vector2(ix, iy)
	_inspector_panel.add_child(_inspector_title)
	iy += 18.0

	_inspector_subtitle = _make_label("", 10, Color("94a3b8"))
	_inspector_subtitle.position = Vector2(ix, iy)
	_inspector_panel.add_child(_inspector_subtitle)
	iy += 16.0

	# Barra de HP.
	var hp := _make_inspector_bar("ui_bar_bg.png", "ui_bar_hp.png")
	hp["bg"].position = Vector2(ix, iy)
	hp["bar"].position = Vector2(ix, iy)
	_inspector_panel.add_child(hp["bg"])
	_inspector_panel.add_child(hp["bar"])
	_inspector_hp_bar = hp["bar"]
	iy += 14.0

	# Barra de ciclo/produção.
	var cy := _make_inspector_bar("ui_bar_bg.png", "ui_bar_progress.png")
	cy["bg"].position = Vector2(ix, iy)
	cy["bar"].position = Vector2(ix, iy)
	_inspector_panel.add_child(cy["bg"])
	_inspector_panel.add_child(cy["bar"])
	_inspector_cycle_bar = cy["bar"]
	iy += 14.0
	iy += 8.0

	# Botões de ação.
	var btn_select_all := _make_button("Selecionar todos", "select_all")
	btn_select_all.name = "BtnSelectAll"
	btn_select_all.position = Vector2(ix, iy)
	btn_select_all.pressed.connect(func(): select_all_soldiers_requested.emit())
	_inspector_panel.add_child(btn_select_all)
	_inspector_action_buttons.append(btn_select_all)
	iy += 36.0 + 8.0

	var btn_stop := _make_button("Parar soldados", "stop")
	btn_stop.name = "BtnStop"
	btn_stop.position = Vector2(ix, iy)
	btn_stop.pressed.connect(func(): stop_soldiers_requested.emit())
	_inspector_panel.add_child(btn_stop)
	_inspector_action_buttons.append(btn_stop)
	iy += 36.0 + 8.0

	var btn_demolish := _make_button("Demolir", "demolish")
	btn_demolish.name = "BtnDemolish"
	btn_demolish.position = Vector2(ix, iy)
	btn_demolish.pressed.connect(func():
		if _selected_building != null:
			demolish_building_requested.emit(_selected_building))
	_inspector_panel.add_child(btn_demolish)
	_inspector_action_buttons.append(btn_demolish)

	# --- Toast ------------------------------------------------------------
	_toast = Control.new()
	_toast.name = "Toast"
	_toast.visible = false
	add_child(_toast)


func _make_badge(texture_name: String, label: String) -> TextureRect:
	var bb := TextureRect.new()
	var tex := _tex(texture_name)
	bb.texture = tex
	bb.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	bb.custom_minimum_size = Vector2(tex.get_width(), tex.get_height())
	bb.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bb.set_anchors_and_margins_preset(Control.PRESET_TOP_LEFT)
	return bb


func _make_button(label: String, tool_id: String) -> Button:
	var btn := Button.new()
	btn.text = label
	btn.set_anchors_and_margins_preset(Control.PRESET_TOP_LEFT)
	btn.focus_mode = Control.FOCUS_NONE
	btn.pressed.connect(func(): tool_selected.emit(tool_id))
	return btn


func _make_label(text: String, size: int = 10, color: Color = Color("cbd5e1")) -> Label:
	var lbl := Label.new()
	lbl.text = text
	lbl.custom_minimum_size = Vector2(0, size + 4)
	lbl.add_theme_font_size_override("font_size", size)
	lbl.add_theme_color_override("font_color", color)
	lbl.set_anchors_and_margins_preset(Control.PRESET_TOP_LEFT)
	return lbl


func _make_slot(tool_id: String) -> TextureRect:
	var tex := _tex("ui_slot_empty.png")
	var slot := TextureRect.new()
	slot.texture = tex
	slot.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	slot.custom_minimum_size = Vector2(tex.get_width(), tex.get_height())
	slot.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	slot.name = "Slot_" + tool_id
	slot.set_anchors_and_margins_preset(Control.PRESET_TOP_LEFT)
	return slot


func _make_inspector_bar(bg_tex_name: String, bar_tex_name: String) -> Dictionary:
	var bg := TextureRect.new()
	bg.texture = _tex(bg_tex_name)
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	bg.custom_minimum_size = Vector2(bg.texture.get_width(), bg.texture.get_height())
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.set_anchors_and_margins_preset(Control.PRESET_TOP_LEFT)

	var bar := TextureRect.new()
	bar.texture = _tex(bar_tex_name)
	bar.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	bar.custom_minimum_size = Vector2(0, bar.texture.get_height())
	bar.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bar.set_anchors_and_margins_preset(Control.PRESET_TOP_LEFT)

	return {
		"bg": bg,
		"bar": bar,
		"bar_width": float(bar.texture.get_width()),
	}


func _layout_ui() -> void:
	var vp := get_viewport_rect().size
	var w := vp.x
	var h := vp.y
	var pad := 12.0

	# Topo-esquerda: badges ouro/onda com rótulo de valor.
	var x := pad
	var y := pad
	_badge_gold.position = Vector2(x, y)
	x += _badge_gold.custom_minimum_size.x + 4.0
	if _lbl_gold != null:
		_lbl_gold.position = Vector2(x, y + 2.0)
		x += 34.0 + 8.0
	_badge_wave.position = Vector2(x, y)
	x += _badge_wave.custom_minimum_size.x + 4.0
	if _lbl_wave != null:
		_lbl_wave.position = Vector2(x, y + 2.0)
		x += 26.0 + 12.0
	# Botão onda fica depois da badge onda.
	for child in _top_panel.get_children():
		if child.name == "BtnWave":
			child.position = Vector2(x, y + 4.0)
			break
	# Rótulo de velocidade no final do topo-esquerda.
	if _lbl_speed != null:
		for child in _top_panel.get_children():
			if child.name == "BtnWave":
				x = child.position.x + 96.0 + 8.0
				break
		_lbl_speed.position = Vector2(x, y + 2.0)

	# Topo-direita: minimapa + center cam + army badge (alinhado à direita).
	var mm_w := 160.0
	var mm_h := 120.0
	if _minimap != null:
		mm_w = _minimap.custom_minimum_size.x
		mm_h = _minimap.custom_minimum_size.y
		_minimap.position = Vector2(w - mm_w - pad, pad)
	var cx := w - mm_w - pad - 96.0 - 8.0
	for child in _top_panel.get_children():
		if child.name == "BtnCenterCam":
			child.position = Vector2(cx, pad + 8.0)
		if child.name == "BadgeArmy":
			child.position = Vector2(w - child.custom_minimum_size.x - pad, pad)
			break

	# Top panel cobre a largura.
	_top_panel.size = Vector2(w, 64.0)

	# Dock inferior.
	_dock_panel.position = Vector2(0.0, h - 64.0)
	_dock_panel.size = Vector2(w, 64.0)

	# Inspetor esquerdo.
	_inspector_panel.position = Vector2(pad, 80.0)
	_inspector_panel.size = Vector2(240.0, h - 80.0 - 64.0)

	# Toast canto inferior direito.
	_toast.position = Vector2(w - 240.0 - pad, h - 40.0 - pad)
	_toast.size = Vector2(240.0, 32.0)


func refresh_all() -> void:
	# Atualiza rótulos de valor no topo (ouro, onda, velocidade).
	if _world != null:
		var gold := 0
		if _world.has("gold"):
			gold = _world.get("gold")
		if typeof(gold) == TYPE_INT or typeof(gold) == TYPE_FLOAT:
			_lbl_gold.text = str(int(gold))
		var wave := 0
		if _world.has("wave"):
			wave = _world.get("wave")
		if typeof(wave) == TYPE_INT or typeof(wave) == TYPE_FLOAT:
			_lbl_wave.text = str(int(wave))
		var speed := 1.0
		if _world.has("time_scale"):
			speed = _world.get("time_scale")
		if typeof(speed) == TYPE_FLOAT or typeof(speed) == TYPE_INT:
			_lbl_speed.text = "%.1fx" % speed

	# Atualiza inspetor se houver edifício selecionado.
	if _selected_building != null and _inspector_panel.visible:
		_refresh_inspector()

	# Atualiza estado visual dos slots do dock (ferramenta ativa).
	var slot_size := 36.0
	for i in range(_dock_slots.size()):
		var slot := _dock_slots[i]
		var tool_id := slot.name.slice("_", 1)
		var active := (_active_tool == tool_id)
		slot.texture = _tex("ui_slot_filled.png") if active else _tex("ui_slot_empty.png")
		slot.custom_minimum_size = Vector2(slot_size, slot_size)


func _refresh_inspector() -> void:
	if _selected_building == null:
		return
	var b := _selected_building as Object
	var name := b.get("name") if b.has("name") else "Edifício"
	_inspector_title.text = name
	var hp := b.get("hp") if b.has("hp") else 1.0
	var hp_max := b.get("hp_max") if b.has("hp_max") else 1.0
	var hp_ratio := clampf(hp / hp_max, 0.0, 1.0) if hp_max > 0 else 0.0
	if _inspector_hp_bar != null:
		_inspector_hp_bar.custom_minimum_size = Vector2(_inspector_hp_bar.custom_minimum_size.x * hp_ratio, _inspector_hp_bar.custom_minimum_size.y)
	var cycle := b.get("cycle") if b.has("cycle") else 0.0
	var cycle_max := b.get("cycle_max") if b.has("cycle_max") else 1.0
	var cy_ratio := clampf(cycle / cycle_max, 0.0, 1.0) if cycle_max > 0 else 0.0
	if _inspector_cycle_bar != null:
		_inspector_cycle_bar.custom_minimum_size = Vector2(_inspector_cycle_bar.custom_minimum_size.x * cy_ratio, _inspector_cycle_bar.custom_minimum_size.y)

	# Barras de estoque (recriadas simplificadamente).
	for sb in _inspector_stock_bars:
		_inspector_panel.remove_child(sb["label"])
		_inspector_panel.remove_child(sb["bg"])
		_inspector_panel.remove_child(sb["bar"])
	_inspector_stock_bars.clear()
	var iy := 8.0 + 18.0 + 16.0 + 14.0 + 14.0 + 8.0 + 36.0 + 8.0 + 36.0 + 8.0 + 36.0 + 8.0
	var stock := b.get("input_stock") if b.has("input_stock") else {}
	if typeof(stock) == TYPE_DICTIONARY:
		for key in stock.keys():
			var lbl := _make_label(String(key) + ": " + str(stock[key]), 9, Color("cbd5e1"))
			lbl.position = Vector2(8.0, iy)
			_inspector_panel.add_child(lbl)
			iy += 14.0


func set_selected_building(building: Object) -> void:
	_selected_building = building
	_inspector_panel.visible = building != null


func set_selected_soldiers(soldiers: Array) -> void:
	_selected_soldiers = soldiers


func set_active_tool(tool_id: String) -> void:
	_active_tool = tool_id


func show_toast(text: String, color: Color = Color("f8fafc")) -> void:
	_toast.visible = true


func _on_world_changed() -> void:
	refresh_all()


func _on_building_destroyed() -> void:
	if _selected_building != null:
		set_selected_building(null)
