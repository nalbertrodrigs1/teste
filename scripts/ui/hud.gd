class_name ProceduralHud
extends CanvasLayer

## HUD minimalista construÃ­do com texturas do kit Forge2D (sem _draw de crome).
## MantÃ©m exatamente os mesmos sinais e mÃ©todos que main.gd jÃ¡ usa, para que
## main.gd nÃ£o precise ser alterado.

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
var _top_bg: TextureRect = null
var _dock_bg: TextureRect = null
var _inspector_bg: TextureRect = null
var _toast_bg: TextureRect = null

# Topo: badges com rÃ³tulo de valor (ouro / onda / velocidade).
var _badge_gold: TextureRect = null
var _badge_wave: TextureRect = null
var _badge_army: TextureRect = null
var _lbl_gold: Label = null
var _lbl_wave: Label = null
var _lbl_speed: Label = null
var _lbl_population: Label = null
var _lbl_time: Label = null

# Botões de velocidade (1x / 2x / 4x / pausa).
var _btn_speed_1x: Button = null
var _btn_speed_2x: Button = null
var _btn_speed_4x: Button = null
var _btn_pause: Button = null

# Dock inferior: slots de ferramenta (Ã­cones 24Ã—24).
var _dock_slots: Array[TextureRect] = []

# Inspetor esquerdo: barra HP, barra ciclo/produÃ§Ã£o, estoque, botÃµes, info.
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
	# Cria textura procedural 16x16 em vez de carregar PNG externo (o Godot
	# nÃ£o consegue importar PNGs da pasta assets/ui sem os arquivos .import
	# originais).
	var img := Image.create_empty(16, 16, false, Image.FORMAT_RGBA8)
	var col := Color("cbd5e1")
	match name:
		"ui_badge_gold.png": col = Color("f97316")
		"ui_badge_wave.png": col = Color("38bdf8")
		"ui_badge_army.png": col = Color("ef4444")
		"ui_panel_normal.png": col = Color("4a2f1e")
		"ui_panel_dark.png": col = Color("3a2318")
		"ui_panel_minimap.png": col = Color("4a2f1e")
		"ui_btn_normal.png": col = Color("5d4037")
		"ui_btn_hover.png": col = Color("795548")
		"ui_btn_active.png": col = Color("a1887f")
		"ui_btn_pressed.png": col = Color("bf9e8e")
		"ui_btn_disabled.png": col = Color("4e342e")
		"ui_bar_bg.png": col = Color("4e342e")
		"ui_bar_hp.png": col = Color("c62828")
		"ui_bar_progress.png": col = Color("c0a040")
		"ui_slot_empty.png": col = Color("5d4037")
		"ui_slot_filled.png": col = Color("a1887f")
		"ui_slot_hover.png": col = Color("795548")
		"ui_tooltip.png": col = Color("3a2318")
		"ui_cursor_default.png": col = Color("cbd5e1")
		"ui_cursor_select.png": col = Color("d97706")
	img.fill(col)
	return ImageTexture.create_from_image(img)


func _make_wood_panel(w: int, h: int) -> Texture2D:
	var img := Image.create_empty(w, h, false, Image.FORMAT_RGBA8)
	var base := Color("5d4037")
	var light := Color("8d6e63")
	var dark := Color("3e2723")
	for y in range(h):
		var t := float(y) / float(h)
		var row := base.lerp(light, t * 0.3).lerp(dark, (1.0 - t) * 0.2)
		for x in range(w):
			var noise := _hash2(x * 7 + y * 13, y * 5 + x * 3)
			var c := row.lightened((noise - 0.5) * 0.10)
			img.set_pixel(x, y, c)
	for x in range(w):
		img.set_pixel(x, 0, dark)
		img.set_pixel(x, h - 1, dark)
	for y in range(h):
		img.set_pixel(0, y, dark)
		img.set_pixel(w - 1, y, dark)
	return ImageTexture.create_from_image(img)


func _make_stone_panel(w: int, h: int) -> Texture2D:
	var img := Image.create_empty(w, h, false, Image.FORMAT_RGBA8)
	var base := Color("6d4c41")
	var light := Color("8d6e63")
	var dark := Color("4e342e")
	for y in range(h):
		for x in range(w):
			var noise := _hash2(x * 11 + y * 7, y * 13 + x * 5)
			var c := base.lerp(light, noise * 0.25).lerp(dark, (1.0 - noise) * 0.15)
			img.set_pixel(x, y, c)
	for x in range(w):
		img.set_pixel(x, 0, dark)
		img.set_pixel(x, h - 1, dark)
	for y in range(h):
		img.set_pixel(0, y, dark)
		img.set_pixel(w - 1, y, dark)
	return ImageTexture.create_from_image(img)


func _build_ui() -> void:
	var vp: Vector2 = get_viewport().get_visible_rect().size
	var w: float = vp.x
	var h: float = vp.y

	# --- Topo: painel base (estilo madeira) -------------------------------
	_top_panel = Control.new()
	_top_panel.name = "TopPanel"
	add_child(_top_panel)

	# Fundo de madeira do topo.
	var top_tex := _make_wood_panel(int(w), 64)
	_top_bg = TextureRect.new()
	_top_bg.texture = top_tex
	_top_bg.stretch_mode = TextureRect.STRETCH_TILE
	_top_bg.custom_minimum_size = Vector2(float(w), 64.0)
	_top_bg.set_anchors_preset(Control.PRESET_TOP_LEFT)
	_top_bg.offset_left = 0
	_top_bg.offset_top = 0
	_top_bg.offset_right = 0
	_top_bg.offset_bottom = 0
	_top_panel.add_child(_top_bg)

	# Badge ouro (topo-esquerda).
	_badge_gold = _make_badge("ui_badge_gold.png", "999")
	_badge_gold.name = "BadgeGold"
	_top_panel.add_child(_badge_gold)

	# Badge onda.
	_badge_wave = _make_badge("ui_badge_wave.png", "3")
	_badge_wave.name = "BadgeWave"
	_top_panel.add_child(_badge_wave)

	_lbl_speed = _make_label("1x", 11, Color("d97706"))
	_lbl_speed.name = "LblSpeed"
	_top_panel.add_child(_lbl_speed)

	_lbl_population = _make_label("78 / 100", 11, Color("f8fafc"))
	_lbl_population.name = "LblPopulation"
	_top_panel.add_child(_lbl_population)

	_lbl_time = _make_label("12:48", 11, Color("cbd5e1"))
	_lbl_time.name = "LblTime"
	_top_panel.add_child(_lbl_time)

	# Botões de velocidade.
	_btn_speed_1x = _make_button("1x", "speed_1x")
	_btn_speed_1x.name = "BtnSpeed1x"
	_btn_speed_1x.pressed.connect(func(): speed_requested.emit(1.0))
	_top_panel.add_child(_btn_speed_1x)

	_btn_speed_2x = _make_button("2x", "speed_2x")
	_btn_speed_2x.name = "BtnSpeed2x"
	_btn_speed_2x.pressed.connect(func(): speed_requested.emit(2.0))
	_top_panel.add_child(_btn_speed_2x)

	_btn_speed_4x = _make_button("4x", "speed_4x")
	_btn_speed_4x.name = "BtnSpeed4x"
	_btn_speed_4x.pressed.connect(func(): speed_requested.emit(4.0))
	_top_panel.add_child(_btn_speed_4x)

	_btn_pause = _make_button("||", "pause")
	_btn_pause.name = "BtnPause"
	_btn_pause.pressed.connect(func(): toggle_pause_requested.emit(null))
	_top_panel.add_child(_btn_pause)

	_lbl_gold = _make_label("0", 11, Color("f97316"))
	_lbl_gold.name = "LblGold"
	_top_panel.add_child(_lbl_gold)

	_lbl_wave = _make_label("0", 11, Color("fde68a"))
	_lbl_wave.name = "LblWave"
	_top_panel.add_child(_lbl_wave)

	# BotÃ£o chamar onda.
	var btn_wave := _make_button("Chamar onda", "wave")
	btn_wave.name = "BtnWave"
	btn_wave.pressed.connect(func(): wave_call_requested.emit())
	_top_panel.add_child(btn_wave)

	# Minimapa com moldura do kit (topo-direita).

	var btn_center := _make_button("CÃ¢mera", "center")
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

	# Fundo de madeira do dock.
	var dock_tex := _make_wood_panel(int(w), 64)
	_dock_bg = TextureRect.new()
	_dock_bg.texture = dock_tex
	_dock_bg.stretch_mode = TextureRect.STRETCH_TILE
	_dock_bg.custom_minimum_size = Vector2(float(w), 64.0)
	_dock_bg.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	_dock_bg.offset_left = 0
	_dock_bg.offset_top = 0
	_dock_bg.offset_right = 0
	_dock_bg.offset_bottom = 0
	_dock_panel.add_child(_dock_bg)

	var tools := [
		{"id": "select", "label": "Selecionar"},
		{"id": "build_well", "label": "PoÃ§o"},
		{"id": "build_farm", "label": "Fazenda"},
		{"id": "build_windmill", "label": "Moinho"},
		{"id": "build_bakery", "label": "Padaria"},
		{"id": "build_warehouse", "label": "DepÃ³sito"},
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

	# --- Inspetor esquerdo (sÃ³ visÃ­vel com seleÃ§Ã£o) -----------------------
	_inspector_panel = Control.new()
	_inspector_panel.name = "InspectorPanel"
	_inspector_panel.visible = false
	add_child(_inspector_panel)

	# Fundo de pedra do inspetor.
	var insp_tex := _make_stone_panel(240, h - 80 - 64)
	_inspector_bg = TextureRect.new()
	_inspector_bg.texture = insp_tex
	_inspector_bg.stretch_mode = TextureRect.STRETCH_TILE
	_inspector_bg.custom_minimum_size = Vector2(240.0, float(h - 80 - 64))
	_inspector_bg.set_anchors_preset(Control.PRESET_TOP_LEFT)
	_inspector_bg.offset_left = 0
	_inspector_bg.offset_top = 0
	_inspector_bg.offset_right = 0
	_inspector_bg.offset_bottom = 0
	_inspector_panel.add_child(_inspector_bg)

	var ix := 8.0
	var iy := 8.0

	_inspector_title = _make_label("EdifÃ­cio", 12, Color("f8fafc"))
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

	# Barra de ciclo/produÃ§Ã£o.
	var cy := _make_inspector_bar("ui_bar_bg.png", "ui_bar_progress.png")
	cy["bg"].position = Vector2(ix, iy)
	cy["bar"].position = Vector2(ix, iy)
	_inspector_panel.add_child(cy["bg"])
	_inspector_panel.add_child(cy["bar"])
	_inspector_cycle_bar = cy["bar"]
	iy += 14.0
	iy += 8.0

	# BotÃµes de aÃ§Ã£o.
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

	# Fundo de pedra do toast.
	var toast_tex := _make_stone_panel(240, 32)
	_toast_bg = TextureRect.new()
	_toast_bg.texture = toast_tex
	_toast_bg.stretch_mode = TextureRect.STRETCH_TILE
	_toast_bg.custom_minimum_size = Vector2(240.0, 32.0)
	_toast_bg.set_anchors_preset(Control.PRESET_TOP_LEFT)
	_toast_bg.offset_left = 0
	_toast_bg.offset_top = 0
	_toast_bg.offset_right = 0
	_toast_bg.offset_bottom = 0
	_toast.add_child(_toast_bg)


func _make_badge(texture_name: String, label: String) -> TextureRect:
	var bb := TextureRect.new()
	var tex := _tex(texture_name)
	bb.texture = tex
	bb.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	bb.custom_minimum_size = Vector2(tex.get_width(), tex.get_height())
	bb.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bb.set_anchors_preset(Control.PRESET_TOP_LEFT)
	bb.offset_left = 0
	bb.offset_top = 0
	bb.offset_right = 0
	bb.offset_bottom = 0
	return bb


func _make_button(label: String, tool_id: String) -> Button:
	var btn := Button.new()
	btn.text = label
	btn.set_anchors_preset(Control.PRESET_TOP_LEFT)
	btn.offset_left = 0
	btn.offset_top = 0
	btn.offset_right = 0
	btn.offset_bottom = 0
	btn.focus_mode = Control.FOCUS_NONE
	btn.pressed.connect(func(): tool_selected.emit(tool_id))
	return btn


func _make_label(text: String, size: int = 10, color: Color = Color("cbd5e1")) -> Label:
	var lbl := Label.new()
	lbl.text = text
	lbl.custom_minimum_size = Vector2(0, size + 4)
	lbl.add_theme_font_size_override("font_size", size)
	lbl.add_theme_color_override("font_color", color)
	lbl.set_anchors_preset(Control.PRESET_TOP_LEFT)
	lbl.offset_left = 0
	lbl.offset_top = 0
	lbl.offset_right = 0
	lbl.offset_bottom = 0
	return lbl


func _make_slot(tool_id: String) -> TextureRect:
	var tex := _tex("ui_slot_empty.png")
	var slot := TextureRect.new()
	slot.texture = tex
	slot.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	slot.custom_minimum_size = Vector2(tex.get_width(), tex.get_height())
	slot.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	slot.name = "Slot_" + tool_id
	slot.set_anchors_preset(Control.PRESET_TOP_LEFT)
	slot.offset_left = 0
	slot.offset_top = 0
	slot.offset_right = 0
	slot.offset_bottom = 0
	return slot


func _make_inspector_bar(bg_tex_name: String, bar_tex_name: String) -> Dictionary:
	var bg := TextureRect.new()
	bg.texture = _tex(bg_tex_name)
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	bg.custom_minimum_size = Vector2(bg.texture.get_width(), bg.texture.get_height())
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.set_anchors_preset(Control.PRESET_TOP_LEFT)
	bg.offset_left = 0
	bg.offset_top = 0
	bg.offset_right = 0
	bg.offset_bottom = 0

	var bar := TextureRect.new()
	bar.texture = _tex(bar_tex_name)
	bar.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	bar.custom_minimum_size = Vector2(0, bar.texture.get_height())
	bar.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bar.set_anchors_preset(Control.PRESET_TOP_LEFT)
	bar.offset_left = 0
	bar.offset_top = 0
	bar.offset_right = 0
	bar.offset_bottom = 0

	return {
		"bg": bg,
		"bar": bar,
		"bar_width": float(bar.texture.get_width()),
	}


func _layout_ui() -> void:
	var vp: Vector2 = get_viewport().get_visible_rect().size
	var w: float = vp.x
	var h: float = vp.y
	var pad: float = 12.0

	# Fundo de madeira do topo (cobre a largura).
	if _top_bg != null:
		_top_bg.position = Vector2(0.0, 0.0)
		_top_bg.size = Vector2(w, 64.0)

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

	# População e tempo.
	if _lbl_population != null:
		_lbl_population.position = Vector2(x, y + 2.0)
		x += 64.0 + 8.0
	if _lbl_time != null:
		_lbl_time.position = Vector2(x, y + 2.0)
		x += 48.0 + 8.0

	# Botões de velocidade (1x, 2x, 4x, pausa).
	var speed_btns := [_btn_speed_1x, _btn_speed_2x, _btn_speed_4x, _btn_pause]
	for btn in speed_btns:
		if btn != null:
			btn.position = Vector2(x, y + 4.0)
			x += btn.custom_minimum_size.x + 6.0

	# Botão onda fica depois dos botões de velocidade.
	for child in _top_panel.get_children():
		if child.name == "BtnWave":
			child.position = Vector2(x, y + 4.0)
			break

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
	if _dock_bg != null:
		_dock_bg.position = Vector2(0.0, 0.0)
		_dock_bg.size = Vector2(w, 64.0)

	# Inspetor esquerdo.
	_inspector_panel.position = Vector2(pad, 80.0)
	_inspector_panel.size = Vector2(240.0, h - 80.0 - 64.0)
	if _inspector_bg != null:
		_inspector_bg.position = Vector2(0.0, 0.0)
		_inspector_bg.size = Vector2(240.0, h - 80.0 - 64.0)

	# Toast canto inferior direito.
	_toast.position = Vector2(w - 240.0 - pad, h - 40.0 - pad)
	_toast.size = Vector2(240.0, 32.0)
	if _toast_bg != null:
		_toast_bg.position = Vector2(0.0, 0.0)
		_toast_bg.size = Vector2(240.0, 32.0)


func refresh_all() -> void:
	# Atualiza rÃ³tulos de valor no topo (ouro, onda, velocidade).
	if _world != null:
		var gold := 0
		if _world.get("gold") != null:
			gold = _world.get("gold")
		if typeof(gold) == TYPE_INT or typeof(gold) == TYPE_FLOAT:
			_lbl_gold.text = str(int(gold))
		var wave := 0
		if _world.get("wave") != null:
			wave = _world.get("wave")
		if typeof(wave) == TYPE_INT or typeof(wave) == TYPE_FLOAT:
			_lbl_wave.text = str(int(wave))
		var speed := 1.0
		if _world.get("time_scale") != null:
			speed = _world.get("time_scale")
		if typeof(speed) == TYPE_FLOAT or typeof(speed) == TYPE_INT:
			_lbl_speed.text = "%.1fx" % speed

		# População.
		var pop_current := 0
		var pop_max := 0
		if _world.get("population") != null:
			pop_current = _world.get("population")
		if _world.get("population_max") != null:
			pop_max = _world.get("population_max")
		if typeof(pop_current) == TYPE_INT or typeof(pop_current) == TYPE_FLOAT:
			if typeof(pop_max) == TYPE_INT or typeof(pop_max) == TYPE_FLOAT:
				_lbl_population.text = "%d / %d" % [int(pop_current), int(pop_max)]
			else:
				_lbl_population.text = "%d / --" % int(pop_current)

		# Tempo de jogo (formato MM:SS).
		var game_time := 0.0
		if _world.get("time") != null:
			game_time = _world.get("time")
		if typeof(game_time) == TYPE_FLOAT or typeof(game_time) == TYPE_INT:
			var minutes := int(game_time) / 60
			var seconds := int(game_time) % 60
			_lbl_time.text = "%02d:%02d" % [minutes, seconds]

	# Atualiza inspetor se houver edifÃ­cio selecionado.
	if _selected_building != null and _inspector_panel.visible:
		_refresh_inspector()

	# Atualiza estado visual dos slots do dock (ferramenta ativa).
	var slot_size: float = 36.0
	for i in range(_dock_slots.size()):
		var slot: TextureRect = _dock_slots[i]
		var tool_id: String = String(slot.name).split("_")[1]
		var active := (_active_tool == tool_id)
		slot.texture = _tex("ui_slot_filled.png") if active else _tex("ui_slot_empty.png")
		slot.custom_minimum_size = Vector2(slot_size, slot_size)


func _refresh_inspector() -> void:
	if _selected_building == null:
		return
	var b: Object = _selected_building as Object
	var name: String = b.get("name") if b.has("name") else "EdifÃ­cio"
	_inspector_title.text = name
	var hp: float = b.get("hp") if b.has("hp") else 1.0
	var hp_max: float = b.get("hp_max") if b.has("hp_max") else 1.0
	var hp_ratio := clampf(hp / hp_max, 0.0, 1.0) if hp_max > 0 else 0.0
	if _inspector_hp_bar != null:
		_inspector_hp_bar.custom_minimum_size = Vector2(_inspector_hp_bar.custom_minimum_size.x * hp_ratio, _inspector_hp_bar.custom_minimum_size.y)
	var cycle: float = b.get("cycle") if b.has("cycle") else 0.0
	var cycle_max: float = b.get("cycle_max") if b.has("cycle_max") else 1.0
	var cy_ratio := clampf(cycle / cycle_max, 0.0, 1.0) if cycle_max > 0 else 0.0
	if _inspector_cycle_bar != null:
		_inspector_cycle_bar.custom_minimum_size = Vector2(_inspector_cycle_bar.custom_minimum_size.x * cy_ratio, _inspector_cycle_bar.custom_minimum_size.y)

	# Barras de estoque (recriadas simplificadamente).
	for sb in _inspector_stock_bars:
		_inspector_panel.remove_child(sb["label"])
		_inspector_panel.remove_child(sb["bg"])
		_inspector_panel.remove_child(sb["bar"])
	_inspector_stock_bars.clear()
	var iy: float = 8.0 + 18.0 + 16.0 + 14.0 + 14.0 + 8.0 + 36.0 + 8.0 + 36.0 + 8.0 + 36.0 + 8.0
	var stock: Dictionary = b.get("input_stock") if b.has("input_stock") else {}
	if typeof(stock) == TYPE_DICTIONARY:
		for key in stock.keys():
			var lbl: Label = _make_label(String(key) + ": " + str(stock[key]), 9, Color("cbd5e1"))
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
