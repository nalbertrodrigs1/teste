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

var _badge_gold: TextureRect = null
var _badge_wave: TextureRect = null
var _badge_army: TextureRect = null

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

	# --- Dock inferior: ferramentas --------------------------------------
	_dock_panel = Control.new()
	_dock_panel.name = "DockPanel"
	add_child(_dock_panel)

	# --- Inspetor esquerdo (só visível com seleção) -----------------------
	_inspector_panel = Control.new()
	_inspector_panel.name = "InspectorPanel"
	_inspector_panel.visible = false
	add_child(_inspector_panel)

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


func _layout_ui() -> void:
	var vp := get_viewport_rect().size
	var w := vp.x
	var h := vp.y
	var pad := 12.0

	# Topo-esquerda: badges ouro/onda.
	var x := pad
	var y := pad
	_badge_gold.position = Vector2(x, y)
	x += _badge_gold.custom_minimum_size.x + 8.0
	_badge_wave.position = Vector2(x, y)
	x += _badge_wave.custom_minimum_size.x + 12.0
	# Botão onda fica depois da badge onda.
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

	# Inspetor esquerdo.
	_inspector_panel.position = Vector2(pad, 80.0)
	_inspector_panel.size = Vector2(240.0, h - 80.0 - 64.0)

	# Toast canto inferior direito.
	_toast.position = Vector2(w - 240.0 - pad, h - 40.0 - pad)
	_toast.size = Vector2(240.0, 32.0)


func refresh_all() -> void:
	# Atualiza badges de recurso/onda (valores viriam do mundo; placeholder).
	pass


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
