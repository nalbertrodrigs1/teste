extends Node2D

## Main RTS controller orchestrating IsoWorld, Camera2D, WorldOverlay, and ProceduralHud.

const MIN_ZOOM := 0.6
const MAX_ZOOM := 2.0
const ZOOM_STEP := 0.12
const PAN_SPEED := 520.0
const STARTER_CENTER_TILE := Vector2i(11, 11)

# Instâncias das classes de dados (carregadas via preload para quebrar
# o círculo vicioso de class_name não registrada).
var _math = preload("res://scripts/iso_math.gd").new()
var _eco = preload("res://scripts/economy_data.gd").new()

@onready var world: Node2D = $IsoWorld
@onready var world_overlay: Node2D = $WorldOverlay
@onready var animated_routes: Node2D = $AnimatedRoutes
@onready var camera: Camera2D = $Camera2D
@onready var hud = $ProceduralHud

var _active_tool := "select"
var _hovered_tile := Vector2i(-1, -1)
var _prev_hovered_tile: Vector2i = Vector2i(-1, -1)
var _selected_building: Object = null
var _selected_soldiers: Array = []
var _link_source_building: Object = null

var _is_panning := false
var _space_held := false
var _space_dragged := false
var _pan_last_screen := Vector2.ZERO

var _is_box_selecting := false
var _box_start_screen := Vector2.ZERO
var _box_end_screen := Vector2.ZERO

var _is_painting_roads := false
var _last_road_tile := Vector2i(-999, -999)

var _last_nonzero_speed := 1.0
var _anim_time := 0.0

# Array of { "unit": Object, "tile": Vector2i, "ttl": float }
var _move_markers: Array[Dictionary] = []
# { "target": Object, "ttl": float }
var _attack_marker: Dictionary = {}


func _ready() -> void:
	world_overlay.z_index = 100
	world_overlay.draw.connect(_on_world_overlay_draw)

	camera.position = _math.tile_center_world(STARTER_CENTER_TILE)
	camera.zoom = Vector2.ONE

	hud.setup(world, camera)
	hud.tool_selected.connect(_on_hud_tool_selected)
	hud.speed_requested.connect(_on_hud_speed_requested)
	hud.wave_call_requested.connect(_on_hud_wave_call_requested)
	hud.center_camera_requested.connect(_on_hud_center_camera_requested)
	hud.minimap_pan_requested.connect(_on_hud_minimap_pan_requested)
	hud.hire_carrier_requested.connect(_on_hud_hire_carrier_requested)
	hud.start_link_requested.connect(_on_hud_start_link_requested)
	hud.clear_links_requested.connect(_on_hud_clear_links_requested)
	hud.toggle_pause_requested.connect(_on_hud_toggle_pause_requested)
	hud.demolish_building_requested.connect(_on_hud_demolish_building_requested)
	hud.select_all_soldiers_requested.connect(_on_hud_select_all_soldiers_requested)
	hud.stop_soldiers_requested.connect(_on_hud_stop_soldiers_requested)
	hud.clear_selection_requested.connect(_clear_all_selection)


var _overlay_dirty: bool = false

func _process(delta: float) -> void:
	_anim_time += delta
	_update_keyboard_camera_pan(delta)
	_update_hovered_tile()
	_update_markers(delta)
	_prune_invalid_selections()
	# Redesenha o overlay apenas quando algo mudou (hover, selecao, marcadores,
	# rotas). Nao faz queue_redraw() todo frame (PLANO-0002, passo 4).
	if _overlay_dirty:
		_overlay_dirty = false
		world_overlay.queue_redraw()
		_apply_animated_routes()
		animated_routes.queue_redraw()

func _mark_overlay_dirty() -> void:
	_overlay_dirty = true


func _update_keyboard_camera_pan(delta: float) -> void:
	var dir := Vector2.ZERO
	if Input.is_action_pressed("cam_up") or Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
		dir.y -= 1.0
	if Input.is_action_pressed("cam_down") or Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):
		dir.y += 1.0
	if Input.is_action_pressed("cam_left") or Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
		dir.x -= 1.0
	if Input.is_action_pressed("cam_right") or Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
		dir.x += 1.0

	if dir != Vector2.ZERO:
		camera.position += dir.normalized() * (PAN_SPEED / camera.zoom.x) * delta
		_clamp_camera()


func _clamp_camera() -> void:
	camera.position.x = clampf(camera.position.x, -920.0, 920.0)
	camera.position.y = clampf(camera.position.y, -120.0, 900.0)


func _update_hovered_tile() -> void:
	var mouse_world := get_global_mouse_position()
	var new_tile := _math.world_to_tile(mouse_world)
	if new_tile != _hovered_tile:
		_hovered_tile = new_tile
		_mark_overlay_dirty()


func _update_markers(delta: float) -> void:
	var kept: Array[Dictionary] = []
	for m in _move_markers:
		var ttl := float(m["ttl"]) - delta
		var unit: Object = m["unit"]
		if ttl > 0.0 and unit != null and is_instance_valid(unit):
			var reached: bool = ("grid_tile" in unit) and (unit.get("grid_tile") == m["tile"])
			if not reached or ttl > 1.4:
				m["ttl"] = ttl
				kept.append(m)
	var markers_changed := kept.size() != _move_markers.size()
	_move_markers = kept

	if not _attack_marker.is_empty():
		var ttl := float(_attack_marker["ttl"]) - delta
		var tgt: Object = _attack_marker["target"]
		if ttl <= 0.0 or tgt == null or not is_instance_valid(tgt):
			_attack_marker.clear()
			markers_changed = true
		else:
			_attack_marker["ttl"] = ttl

	if markers_changed:
		_mark_overlay_dirty()


func _prune_invalid_selections() -> void:
	if _selected_building != null and not _is_valid_building(_selected_building):
		_selected_building = null
		hud.set_selected_building(null)

	if _link_source_building != null and not _is_valid_building(_link_source_building):
		_link_source_building = null

	if not _selected_soldiers.is_empty():
		var world_soldiers: Array = world.get("soldiers") if "soldiers" in world else []
		var valid: Array = []
		for s in _selected_soldiers:
			if s != null and is_instance_valid(s) and (s in world_soldiers):
				valid.append(s)
		if valid.size() != _selected_soldiers.size():
			_selected_soldiers = valid
			hud.set_selected_soldiers(_selected_soldiers)


func _input(event: InputEvent) -> void:
	# Finish drags cleanly even if mouse was released over a HUD control
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if not mb.pressed:
			if mb.button_index == MOUSE_BUTTON_MIDDLE and _is_panning:
				_is_panning = false
			if mb.button_index == MOUSE_BUTTON_LEFT:
				if _is_panning:
					_is_panning = false
				if _is_painting_roads:
					_is_painting_roads = false
					_last_road_tile = Vector2i(-999, -999)
				if _is_box_selecting:
					_finish_box_select()

	if event is InputEventKey:
		var ke := event as InputEventKey
		if ke.keycode == KEY_SPACE:
			if ke.pressed and not ke.echo:
				_space_held = true
				_space_dragged = false
			elif not ke.pressed:
				if _space_held and not _space_dragged:
					_toggle_pause_sim()
				_space_held = false
				_space_dragged = false
				_is_panning = false


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		_handle_hotkey(event as InputEventKey)
		return

	if event is InputEventMouseButton:
		_handle_mouse_button(event as InputEventMouseButton)
	elif event is InputEventMouseMotion:
		_handle_mouse_motion(event as InputEventMouseMotion)


func _handle_hotkey(ke: InputEventKey) -> void:
	match ke.keycode:
		KEY_1:
			_set_tool("road")
		KEY_2:
			_set_tool(_building_for_hotkey("2"))
		KEY_3:
			_set_tool(_building_for_hotkey("3"))
		KEY_4:
			_set_tool(_building_for_hotkey("4"))
		KEY_5:
			_set_tool(_building_for_hotkey("5"))
		KEY_6:
			_set_tool(_building_for_hotkey("6"))
		KEY_7:
			_set_tool(_building_for_hotkey("7"))
		KEY_8:
			_set_tool(_building_for_hotkey("8"))
		KEY_9:
			_set_tool(_building_for_hotkey("9"))
		KEY_R:
			_set_tool("connect_route")
		KEY_X:
			_set_tool("demolish")
		KEY_ESCAPE:
			if _active_tool != "select":
				_set_tool("select")
			else:
				_clear_all_selection()


func _building_for_hotkey(hk: String) -> String:
	for b_id in _eco.BUILD_ORDER:
		var def := _eco.get_building_def(b_id)
		if str(def.get("hotkey", "")) == hk:
			return b_id
	return "select"


func _handle_mouse_button(mb: InputEventMouseButton) -> void:
	if mb.button_index == MOUSE_BUTTON_WHEEL_UP and mb.pressed:
		_zoom_camera(ZOOM_STEP)
		return
	if mb.button_index == MOUSE_BUTTON_WHEEL_DOWN and mb.pressed:
		_zoom_camera(-ZOOM_STEP)
		return

	if mb.button_index == MOUSE_BUTTON_MIDDLE:
		if mb.pressed:
			_is_panning = true
			_pan_last_screen = mb.position
		return

	if mb.button_index == MOUSE_BUTTON_RIGHT and mb.pressed:
		if _active_tool != "select":
			_set_tool("select")
		elif not _selected_soldiers.is_empty():
			_issue_soldier_right_click_command(get_global_mouse_position())
		return

	if mb.button_index == MOUSE_BUTTON_LEFT and mb.pressed:
		if _space_held:
			_is_panning = true
			_pan_last_screen = mb.position
			return

		var world_pos := get_global_mouse_position()
		var tile := _math.world_to_tile(world_pos)

		match _active_tool:
			"select":
				_is_box_selecting = true
				_box_start_screen = mb.position
				_box_end_screen = mb.position
			"road":
				_is_painting_roads = true
				_try_paint_road(tile)
			"connect_route":
				_handle_connect_route_click(tile)
			"demolish":
				_handle_demolish_click(tile)
			_:
				if _eco.BUILDINGS.has(_active_tool):
					world.call("place_building", _active_tool, tile)
					hud.refresh_all()


func _handle_mouse_motion(mm: InputEventMouseMotion) -> void:
	if _is_panning:
		var delta := mm.position - _pan_last_screen
		_pan_last_screen = mm.position
		camera.position -= delta / camera.zoom
		_clamp_camera()
		if _space_held and delta.length() > 1.0:
			_space_dragged = true
		return

	if _is_painting_roads:
		var tile := _math.world_to_tile(get_global_mouse_position())
		_try_paint_road(tile)
		return

	if _is_box_selecting:
		_box_end_screen = mm.position


func _zoom_camera(step: float) -> void:
	var before_world := get_global_mouse_position()
	var next_z := clampf(camera.zoom.x + step, MIN_ZOOM, MAX_ZOOM)
	camera.zoom = Vector2(next_z, next_z)
	var after_world := get_global_mouse_position()
	camera.position += (before_world - after_world)
	_clamp_camera()


func _try_paint_road(tile: Vector2i) -> void:
	if tile == _last_road_tile:
		return
	_last_road_tile = tile
	if world.has_method("place_road"):
		world.call("place_road", tile)
		hud.refresh_all()
	_mark_overlay_dirty()


func _handle_connect_route_click(tile: Vector2i) -> void:
	var clicked_b: Object = world.call("get_building_at_tile", tile) if world.has_method("get_building_at_tile") else null
	if clicked_b == null:
		hud.show_toast("Clique em um edifício válido para conectar rota.", Color("f59e0b"))
		return

	if _link_source_building == null or not _is_valid_building(_link_source_building):
		_link_source_building = clicked_b
		_select_building(clicked_b)
		var def: Dictionary = clicked_b.get("def") if "def" in clicked_b else {}
		hud.show_toast("Origem: %s. Clique no destino." % str(def.get("name", "Edifício")), Color("22d3ee"))
		return

	if clicked_b == _link_source_building:
		hud.show_toast("Selecione um edifício diferente como destino.", Color("f59e0b"))
		return

	if world.has_method("link_buildings"):
		var ok := bool(world.call("link_buildings", _link_source_building, clicked_b))
		if ok:
			hud.refresh_all()
			_link_source_building = null
			_set_tool("select")
		_mark_overlay_dirty()


func _handle_demolish_click(tile: Vector2i) -> void:
	var b: Object = world.call("get_building_at_tile", tile) if world.has_method("get_building_at_tile") else null
	if b != null:
		if _selected_building == b:
			_select_building(null)
		if world.has_method("demolish_building"):
			world.call("demolish_building", b)
		hud.refresh_all()
		_mark_overlay_dirty()
		return

	if "roads" in world:
		var roads: Dictionary = world.get("roads")
		if roads.has(tile) and bool(roads[tile]):
			if world.has_method("remove_road"):
				world.call("remove_road", tile)
			else:
				roads.erase(tile)
				world.queue_redraw()
			hud.show_toast("Estrada removida.", Color("f87171"))
			hud.refresh_all()


func _finish_box_select() -> void:
	_is_box_selecting = false
	var drag_dist := _box_start_screen.distance_to(_box_end_screen)
	if drag_dist <= 7.0:
		_handle_single_select_click(get_global_mouse_position())
		return

	var p1 := _screen_to_world(_box_start_screen)
	var p2 := _screen_to_world(_box_end_screen)
	var rect := Rect2(p1, p2 - p1).abs()

	var picked: Array = []
	var soldiers: Array = world.get("soldiers") if "soldiers" in world else []
	for s in soldiers:
		if s == null or not is_instance_valid(s):
			continue
		var wpos := _entity_world_pos(s)
		if rect.has_point(wpos):
			picked.append(s)

	if not picked.is_empty():
		_select_soldiers(picked)
	else:
		_clear_all_selection()


func _handle_single_select_click(world_pos: Vector2) -> void:
	var shift := Input.is_key_pressed(KEY_SHIFT)
	var unit: Object = world.call("get_unit_at_world", world_pos, 22.0) if world.has_method("get_unit_at_world") else null
	var soldiers: Array = world.get("soldiers") if "soldiers" in world else []

	if unit != null and (unit in soldiers):
		if shift:
			var next := _selected_soldiers.duplicate()
			if unit in next:
				next.erase(unit)
			else:
				next.append(unit)
			_select_soldiers(next)
		else:
			_select_soldiers([unit])
		return

	var tile := _math.world_to_tile(world_pos)
	var b: Object = world.call("get_building_at_tile", tile) if world.has_method("get_building_at_tile") else null
	if b != null:
		_select_building(b)
		return

	_clear_all_selection()


func _issue_soldier_right_click_command(world_pos: Vector2) -> void:
	var enemy := _find_enemy_near(world_pos, 28.0)
	if enemy != null:
		for s in _selected_soldiers:
			if s != null and is_instance_valid(s) and s.has_method("command_attack"):
				s.call("command_attack", enemy)
		_attack_marker = {"target": enemy, "ttl": 1.6}
		hud.show_toast("Ordem de ataque emitida!", Color("ef4444"))
		return

	var base_tile := _math.world_to_tile(world_pos)
	if world.has_method("is_in_bounds") and not bool(world.call("is_in_bounds", base_tile)):
		return

	var offsets: Array[Vector2i] = [
		Vector2i(0, 0), Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1),
		Vector2i(1, 1), Vector2i(-1, 1), Vector2i(1, -1), Vector2i(-1, -1),
		Vector2i(2, 0), Vector2i(-2, 0), Vector2i(0, 2), Vector2i(0, -2),
	]
	_move_markers.clear()
	for i in range(_selected_soldiers.size()):
		var s: Object = _selected_soldiers[i]
		if s == null or not is_instance_valid(s):
			continue
		var off := offsets[i % offsets.size()]
		var dest := base_tile + off
		if not _is_walkable_tile(dest):
			dest = base_tile
		if s.has_method("command_move"):
			s.call("command_move", dest)
		_move_markers.append({"unit": s, "tile": dest, "ttl": 2.0})


func _is_walkable_tile(tile: Vector2i) -> bool:
	if world.has_method("is_in_bounds") and not bool(world.call("is_in_bounds", tile)):
		return false
	if "terrain" in world:
		var terrain: Array = world.get("terrain")
		if tile.y >= 0 and tile.y < terrain.size():
			var row: Array = terrain[tile.y]
			if tile.x >= 0 and tile.x < row.size():
				if int(row[tile.x]) == _eco.TerrainType.WATER:
					return false
	return true


func _find_enemy_near(world_pos: Vector2, radius: float) -> Object:
	var enemies: Array = world.get("enemies") if "enemies" in world else []
	if world.has_method("get_unit_at_world"):
		var u: Object = world.call("get_unit_at_world", world_pos, radius)
		if u != null and (u in enemies):
			return u
	var best: Object = null
	var best_d := radius
	for e in enemies:
		if e == null or not is_instance_valid(e):
			continue
		var d := _entity_world_pos(e).distance_to(world_pos)
		if d <= best_d:
			best_d = d
			best = e
	return best


func _select_building(b: Object) -> void:
	_clear_soldier_flags()
	if _selected_building != null and is_instance_valid(_selected_building) and ("is_selected" in _selected_building):
		_selected_building.set("is_selected", false)
	_selected_building = b
	if _selected_building != null and ("is_selected" in _selected_building):
		_selected_building.set("is_selected", true)
	hud.set_selected_building(_selected_building)
	_mark_overlay_dirty()


func _select_soldiers(soldiers: Array) -> void:
	if _selected_building != null and is_instance_valid(_selected_building) and ("is_selected" in _selected_building):
		_selected_building.set("is_selected", false)
	_selected_building = null
	_clear_soldier_flags()
	_selected_soldiers = soldiers.duplicate()
	for s in _selected_soldiers:
		if s != null and is_instance_valid(s) and ("is_selected" in s):
			s.set("is_selected", true)
	hud.set_selected_soldiers(_selected_soldiers)
	_mark_overlay_dirty()


func _clear_soldier_flags() -> void:
	for s in _selected_soldiers:
		if s != null and is_instance_valid(s) and ("is_selected" in s):
			s.set("is_selected", false)
	_selected_soldiers.clear()


func _clear_all_selection() -> void:
	if _selected_building != null and is_instance_valid(_selected_building) and ("is_selected" in _selected_building):
		_selected_building.set("is_selected", false)
	_selected_building = null
	_clear_soldier_flags()
	hud.set_selected_building(null)
	hud.set_selected_soldiers([])
	_mark_overlay_dirty()


func _set_tool(tool_id: String) -> void:
	_active_tool = tool_id
	if tool_id != "connect_route":
		_link_source_building = null
	hud.set_active_tool(tool_id)


func _toggle_pause_sim() -> void:
	if not ("sim_speed" in world):
		return
	var cur := float(world.get("sim_speed"))
	if cur > 0.0:
		_last_nonzero_speed = cur
		world.set("sim_speed", 0.0)
		hud.show_toast("Simulação Pausada", Color("f59e0b"))
	else:
		world.set("sim_speed", _last_nonzero_speed)
		hud.show_toast("Simulação Retomada (%.0fx)" % _last_nonzero_speed, Color("38bdf8"))
	hud.refresh_all()


func _on_hud_tool_selected(tool_id: String) -> void:
	_set_tool(tool_id)


func _on_hud_speed_requested(speed: float) -> void:
	if "sim_speed" in world:
		world.set("sim_speed", speed)
	if speed > 0.0:
		_last_nonzero_speed = speed
	hud.refresh_all()


func _on_hud_wave_call_requested() -> void:
	if world.has_method("spawn_raider_wave"):
		world.call("spawn_raider_wave")
		hud.refresh_all()


func _on_hud_center_camera_requested() -> void:
	camera.position = _math.tile_center_world(STARTER_CENTER_TILE)
	camera.zoom = Vector2.ONE


func _on_hud_minimap_pan_requested(world_pos: Vector2) -> void:
	camera.position = world_pos
	_clamp_camera()


func _on_hud_hire_carrier_requested(building: Object) -> void:
	if world.has_method("hire_carrier"):
		world.call("hire_carrier", building)
		hud.refresh_all()


func _on_hud_start_link_requested(building: Object) -> void:
	_active_tool = "connect_route"
	_link_source_building = building
	hud.set_active_tool("connect_route")
	var def: Dictionary = building.get("def") if "def" in building else {}
	hud.show_toast("Clique no destino para %s" % str(def.get("name", "Edifício")), Color("22d3ee"))


func _on_hud_clear_links_requested(building: Object) -> void:
	if building != null and is_instance_valid(building) and building.has_method("clear_supply_targets"):
		building.call("clear_supply_targets")
		hud.show_toast("Rotas do edifício limpas.", Color("94a3b8"))
		hud.refresh_all()


func _on_hud_toggle_pause_requested(building: Object) -> void:
	if building != null and is_instance_valid(building) and ("is_paused" in building):
		var next := not bool(building.get("is_paused"))
		building.set("is_paused", next)
		hud.show_toast("Produção pausada." if next else "Produção retomada.", Color("f59e0b"))
		hud.refresh_all()


func _on_hud_demolish_building_requested(building: Object) -> void:
	if building == _selected_building:
		_select_building(null)
	if world.has_method("demolish_building"):
		world.call("demolish_building", building)
	hud.refresh_all()


func _on_hud_select_all_soldiers_requested() -> void:
	var soldiers: Array = world.get("soldiers") if "soldiers" in world else []
	var alive: Array = []
	for s in soldiers:
		if s != null and is_instance_valid(s):
			alive.append(s)
	_select_soldiers(alive)


func _on_hud_stop_soldiers_requested() -> void:
	for s in _selected_soldiers:
		if s != null and is_instance_valid(s) and s.has_method("command_move") and ("grid_tile" in s):
			s.call("command_move", s.get("grid_tile"))
	_move_markers.clear()
	hud.show_toast("Soldados parados.", Color("f59e0b"))


func _is_valid_building(b: Object) -> bool:
	if b == null or not is_instance_valid(b):
		return false
	if "buildings" in world:
		var list: Array = world.get("buildings")
		return b in list
	return true


func _screen_to_world(screen_pos: Vector2) -> Vector2:
	return get_canvas_transform().affine_inverse() * screen_pos


func _entity_world_pos(entity: Object) -> Vector2:
	if entity is Node2D:
		return (entity as Node2D).global_position
	if "world_pos" in entity:
		return entity.get("world_pos")
	if "position" in entity:
		return entity.get("position")
	if "pos" in entity:
		return entity.get("pos")
	if "grid_tile" in entity:
		return _math.tile_center_world(entity.get("grid_tile"))
	if "grid_pos" in entity:
		return _math.tile_center_world(entity.get("grid_pos"))
	return Vector2.ZERO


func _on_world_overlay_draw() -> void:
	_draw_supply_routes()
	_draw_hovered_tile_preview()
	_draw_soldier_markers()
	_draw_box_selection()


func _draw_hovered_tile_preview() -> void:
	var in_bounds := true
	if world.has_method("is_in_bounds"):
		in_bounds = bool(world.call("is_in_bounds", _hovered_tile))
	if not in_bounds:
		return

	var center := _math.tile_center_world(_hovered_tile)
	var diamond := _math.tile_diamond(center, 0.96)
	var col := Color(0.85, 0.95, 1.0, 0.35)
	var fill := Color(0.85, 0.95, 1.0, 0.06)

	if _active_tool == "road":
		var valid_road := _is_walkable_tile(_hovered_tile)
		if world.has_method("get_building_at_tile") and world.call("get_building_at_tile", _hovered_tile) != null:
			valid_road = false
		col = Color(0.22, 0.78, 1.0, 0.90) if valid_road else Color(0.96, 0.25, 0.25, 0.85)
		fill = Color(col.r, col.g, col.b, 0.22)
	elif _active_tool == "demolish":
		col = Color(0.98, 0.35, 0.25, 0.90)
		fill = Color(0.98, 0.35, 0.25, 0.20)
	elif _active_tool == "connect_route":
		col = Color(0.15, 0.90, 0.95, 0.85)
		fill = Color(0.15, 0.90, 0.95, 0.16)
	elif _eco.BUILDINGS.has(_active_tool):
		var can_build := false
		if world.has_method("can_place_building"):
			can_build = bool(world.call("can_place_building", _active_tool, _hovered_tile))
		col = Color(0.20, 0.95, 0.45, 0.92) if can_build else Color(0.96, 0.25, 0.25, 0.90)
		fill = Color(col.r, col.g, col.b, 0.24)

		var def := _eco.get_building_def(_active_tool)
		var fp := float(def.get("footprint", 0.8))
		var inner_d := _math.tile_diamond(center, fp)
		_draw_closed_poly(inner_d, col, 1.4)

		var font := ThemeDB.fallback_font
		world_overlay.draw_string(font, center + Vector2(-36.0, -22.0), "%s (%dg)" % [str(def.get("name", _active_tool)), int(def.get("cost", 0))], HORIZONTAL_ALIGNMENT_LEFT, -1.0, 11, col)

	world_overlay.draw_colored_polygon(diamond, fill)
	_draw_closed_poly(diamond, col, 1.8)


func _draw_supply_routes() -> void:
	# As rotas animadas agora sao desenhadas pelo no AnimatedRoutes (separado
	# do WorldOverlay, PLANO-0002, passo 4). Esta funcao fica vazia para evitar
	# desenho duplicado.
	pass


func _draw_soldier_markers() -> void:
	var pulse := 0.5 + 0.5 * sin(_anim_time * 8.0)
	for m in _move_markers:
		var center := _math.tile_center_world(m["tile"])
		var scale := 0.25 + 0.12 * pulse
		var d := _math.tile_diamond(center, scale)
		_draw_closed_poly(d, Color(0.15, 0.90, 1.0, 0.85), 1.8)
		world_overlay.draw_circle(center, 2.4, Color("22d3ee"))

	if not _attack_marker.is_empty():
		var tgt: Object = _attack_marker["target"]
		if tgt != null and is_instance_valid(tgt):
			var p := _entity_world_pos(tgt)
			var r := 12.0 + 3.0 * pulse
			world_overlay.draw_arc(p, r, 0.0, TAU, 24, Color("ef4444"), 2.0, true)


func _draw_box_selection() -> void:
	if not _is_box_selecting:
		return
	if _box_start_screen.distance_to(_box_end_screen) <= 7.0:
		return
	var p1 := _screen_to_world(_box_start_screen)
	var p2 := _screen_to_world(_box_end_screen)
	var rect := Rect2(p1, p2 - p1).abs()
	var c := minf(10.0 / camera.zoom.x, minf(rect.size.x, rect.size.y) * 0.3)
	var x0 := rect.position.x
	var y0 := rect.position.y
	var x1 := rect.position.x + rect.size.x
	var y1 := rect.position.y + rect.size.y

	var poly := PackedVector2Array([
		Vector2(x0 + c, y0),
		Vector2(x1 - c, y0),
		Vector2(x1, y0 + c),
		Vector2(x1, y1 - c),
		Vector2(x1 - c, y1),
		Vector2(x0 + c, y1),
		Vector2(x0, y1 - c),
		Vector2(x0, y0 + c),
	])
	world_overlay.draw_colored_polygon(poly, Color(0.15, 0.82, 0.98, 0.14))
	_draw_closed_poly(poly, Color("22d3ee"), 1.6 / camera.zoom.x)


func _draw_closed_poly(pts: PackedVector2Array, col: Color, width: float) -> void:
	if pts.size() < 2:
		return
	var closed := pts.duplicate()
	closed.append(pts[0])
	world_overlay.draw_polyline(closed, col, width, true)


# Coleta os dados das rotas animadas a partir do estado atual do mundo.
# Chamado quando o overlay fica sujo (PLANO-0002, passo 4).
func _collect_route_data() -> Array:
	var routes: Array = []

	if not ("buildings" in world):
		return routes

	var buildings: Array = world.get("buildings")
	var sel: Object = _selected_building if is_instance_valid(_selected_building) else null

	# Rotas de saida do edificio selecionado.
	if sel != null and sel.has("supply_targets"):
		var sel_pos := _math.tile_center_world(sel.get("grid_pos")) + Vector2(0.0, -12.0)
		for tgt in sel.get("supply_targets"):
			if not _is_valid_building(tgt):
				continue
			var dst_pos := _math.tile_center_world(tgt.get("grid_pos")) + Vector2(0.0, -12.0)
			routes.append({
				"from": sel_pos,
				"to": dst_pos,
				"color": Color("22d3ee"),
				"width": 2.4,
				"target_building": sel,
			})

	# Rotas de entrada para o edificio selecionado.
	for b in buildings:
		if not _is_valid_building(b) or b == sel or b.get("supply_targets") == null:
			continue
		var targets: Array = b.get("supply_targets")
		if sel in targets:
			var in_pos := _math.tile_center_world(b.get("grid_pos")) + Vector2(0.0, -12.0)
			var sel_pos := _math.tile_center_world(sel.get("grid_pos")) + Vector2(0.0, -12.0)
			routes.append({
				"from": in_pos,
				"to": sel_pos,
				"color": Color("fbbf24"),
				"width": 1.8,
				"source_building": sel,
			})

	# Todas as rotas (modo conectar rota).
	if _active_tool == "connect_route":
		for b in buildings:
			if not _is_valid_building(b) or not b.has("supply_targets"):
				continue
			var src_pos := _math.tile_center_world(b.get("grid_pos")) + Vector2(0.0, -10.0)
			for tgt in b.get("supply_targets"):
				if not _is_valid_building(tgt):
					continue
				var dst_pos := _math.tile_center_world(tgt.get("grid_pos")) + Vector2(0.0, -10.0)
				routes.append({
					"from": src_pos,
					"to": dst_pos,
					"color": Color(0.22, 0.78, 0.95, 0.35),
					"width": 1.4,
				})

	# Preview de link da origem para o hover.
	if _is_valid_building(_link_source_building):
		var s_pos := _math.tile_center_world(_link_source_building.get("grid_pos")) + Vector2(0.0, -12.0)
		var hover_b: Object = world.call("get_building_at_tile", _hovered_tile) if world.has_method("get_building_at_tile") else null
		var end_pos := get_global_mouse_position()
		var col := Color("22d3ee")
		if hover_b != null and hover_b != _link_source_building:
			end_pos = _math.tile_center_world(hover_b.get("grid_pos")) + Vector2(0.0, -12.0)
			col = Color("4ade80")
		routes.append({
			"from": s_pos,
			"to": end_pos,
			"color": col,
			"width": 2.4,
		})

	return routes

func _apply_animated_routes() -> void:
	animated_routes.call("set_routes", _collect_route_data())
