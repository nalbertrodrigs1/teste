class_name Building
extends Node2D

signal produced(building: Building, item_id: String, amount: int)
signal bread_sold(amount: int, gold_earned: int)
signal soldier_trained(building: Building)
signal destroyed(building: Building)

var building_id: int = 0
var building_type: String = ""
var grid_pos: Vector2i = Vector2i.ZERO
var def: Dictionary = {}
var world_ref: Node = null

var max_hp: float = 100.0
var hp: float = 100.0
var is_paused: bool = false:
	set(value):
		if is_paused != value:
			is_paused = value
			queue_redraw()
var on_fertile: bool = false
var is_selected: bool = false:
	set(value):
		if is_selected != value:
			is_selected = value
			queue_redraw()

var input_stock: Dictionary = {}
var output_stock: Dictionary = {}
var reserved_out: Dictionary = {}
var reserved_in: Dictionary = {}

var supply_targets: Array[Building] = []
var carriers: Array = []
var soldiers: Array = []

var cycle_progress: float = 0.0
var status_text: String = "Iniciando"


func init_building(id: int, type_id: String, tile: Vector2i, world: Node, fertile: bool = false) -> void:
	building_id = id
	building_type = type_id
	grid_pos = tile
	world_ref = world
	on_fertile = fertile

	def = EconomyData.get_building_def(type_id)
	max_hp = float(def.get("max_hp", 100.0))
	hp = max_hp
	is_paused = false
	is_selected = false

	input_stock.clear()
	output_stock.clear()
	reserved_out.clear()
	reserved_in.clear()
	supply_targets.clear()
	carriers.clear()
	soldiers.clear()

	cycle_progress = 0.0
	status_text = "Iniciando"
	position = IsoMath.tile_center_world(tile)
	queue_redraw()


func step_production(dt: float) -> void:
	if hp <= 0.0 or is_queued_for_deletion():
		return

	if is_paused:
		status_text = "Pausado"
		queue_redraw()
		return

	var cycle_time: float = maxf(0.1, float(def.get("cycle_time", 1.0)))

	if bool(def.get("is_market", false)):
		_step_market(dt, cycle_time)
	elif bool(def.get("is_barracks", false)):
		_step_barracks(dt, cycle_time)
	elif bool(def.get("is_warehouse", false)):
		_step_warehouse()
	else:
		_step_standard_producer(dt, cycle_time)


func _step_market(dt: float, cycle_time: float) -> void:
	if int(input_stock.get("bread", 0)) < 1:
		cycle_progress = 0.0
		status_text = "Aguardando Pão"
		queue_redraw()
		return

	status_text = "Vendendo Pão"
	cycle_progress += dt / cycle_time
	var gold_per_bread: int = int(def.get("gold_per_bread", 18))

	while cycle_progress >= 1.0 and int(input_stock.get("bread", 0)) >= 1:
		cycle_progress -= 1.0
		var rem: int = int(input_stock.get("bread", 0)) - 1
		if rem <= 0:
			input_stock.erase("bread")
		else:
			input_stock["bread"] = rem
		bread_sold.emit(1, gold_per_bread)

	if int(input_stock.get("bread", 0)) < 1:
		cycle_progress = 0.0
	queue_redraw()


func _step_barracks(dt: float, cycle_time: float) -> void:
	_prune_dead_soldiers()
	var max_soldiers: int = int(def.get("max_soldiers", 4))
	if soldiers.size() >= max_soldiers:
		cycle_progress = 0.0
		status_text = "Guarnição cheia (%d/%d)" % [soldiers.size(), max_soldiers]
		queue_redraw()
		return

	var required: Dictionary = def.get("inputs", {})
	var missing: String = _find_missing_input(required)
	if missing != "":
		cycle_progress = 0.0
		status_text = "Falta %s" % EconomyData.get_item_name(missing)
		queue_redraw()
		return

	status_text = "Treinando Soldado"
	cycle_progress += dt / cycle_time
	if cycle_progress >= 1.0:
		cycle_progress -= 1.0
		_consume_inputs(required)
		soldier_trained.emit(self)

	queue_redraw()


func _step_warehouse() -> void:
	var output_cap: int = int(def.get("output_cap", 20))
	var moved: bool = false

	for key: Variant in input_stock.keys().duplicate():
		var item_id: String = String(key)
		var qty: int = int(input_stock.get(item_id, 0))
		if qty <= 0:
			input_stock.erase(item_id)
			continue
		var free_out: int = maxi(0, output_cap - get_total_output())
		if free_out <= 0:
			break
		var transfer: int = mini(qty, free_out)
		if transfer > 0:
			output_stock[item_id] = int(output_stock.get(item_id, 0)) + transfer
			var rem: int = qty - transfer
			if rem <= 0:
				input_stock.erase(item_id)
			else:
				input_stock[item_id] = rem
			moved = true

	var total_out: int = get_total_output()
	if total_out > 0 or get_total_input() > 0:
		status_text = "Estocado (%d/%d)" % [total_out, output_cap]
	else:
		status_text = "Aguardando carga"
	cycle_progress = 0.0
	if moved:
		queue_redraw()


func _step_standard_producer(dt: float, cycle_time: float) -> void:
	var required: Dictionary = def.get("inputs", {})
	var outputs: Dictionary = def.get("outputs", {})
	var output_cap: int = int(def.get("output_cap", 10))

	var missing: String = _find_missing_input(required)
	if missing != "":
		cycle_progress = 0.0
		status_text = "Falta %s" % EconomyData.get_item_name(missing)
		queue_redraw()
		return

	var batch_out: int = _sum_dict_ints(outputs)
	if get_total_output() + batch_out > output_cap:
		status_text = "Saída cheia"
		queue_redraw()
		return

	var speed_mult: float = 1.35 if (building_type == "farm" and on_fertile) else 1.0
	status_text = "Produzindo (+35%)" if speed_mult > 1.0 else "Produzindo"
	cycle_progress += (dt * speed_mult) / cycle_time

	while cycle_progress >= 1.0:
		if _find_missing_input(required) != "":
			cycle_progress = 0.0
			break
		if get_total_output() + batch_out > output_cap:
			cycle_progress = 0.99
			status_text = "Saída cheia"
			break
		cycle_progress -= 1.0
		_consume_inputs(required)
		for out_key: Variant in outputs.keys():
			var out_id: String = String(out_key)
			var out_amt: int = int(outputs[out_key])
			if out_amt > 0:
				output_stock[out_id] = int(output_stock.get(out_id, 0)) + out_amt
				produced.emit(self, out_id, out_amt)

	queue_redraw()


func _find_missing_input(required: Dictionary) -> String:
	for req_key: Variant in required.keys():
		var item_id: String = String(req_key)
		var needed: int = int(required[req_key])
		if int(input_stock.get(item_id, 0)) < needed:
			return item_id
	return ""


func _consume_inputs(required: Dictionary) -> void:
	for req_key: Variant in required.keys():
		var item_id: String = String(req_key)
		var needed: int = int(required[req_key])
		var rem: int = int(input_stock.get(item_id, 0)) - needed
		if rem <= 0:
			input_stock.erase(item_id)
		else:
			input_stock[item_id] = rem


func _prune_dead_soldiers() -> void:
	var alive: Array = []
	for s: Variant in soldiers:
		if is_instance_valid(s) and s is Node:
			var s_node: Node = s as Node
			if not s_node.is_queued_for_deletion() and float(s_node.get("hp")) > 0.0:
				alive.append(s)
	soldiers = alive


func get_available_output(item_id: String) -> int:
	var stock: int = int(output_stock.get(item_id, 0))
	var res: int = int(reserved_out.get(item_id, 0))
	return maxi(0, stock - res)


func get_free_input_space(item_id: String) -> int:
	var input_cap: int = int(def.get("input_cap", 0))
	if input_cap <= 0:
		return 0

	var total_used: int = get_total_input() + _sum_dict_ints(reserved_in)
	var total_free: int = maxi(0, input_cap - total_used)
	if total_free <= 0:
		return 0

	if bool(def.get("is_warehouse", false)):
		return total_free if EconomyData.ITEMS.has(item_id) else 0

	var inputs: Dictionary = def.get("inputs", {})
	if not inputs.has(item_id):
		return 0

	if inputs.size() <= 1:
		return total_free

	var req_amt: int = int(inputs.get(item_id, 1))
	var fair_share: int = maxi(req_amt * 2, int(floor(float(input_cap) / float(inputs.size()))))
	var current_for_item: int = int(input_stock.get(item_id, 0)) + int(reserved_in.get(item_id, 0))
	return mini(total_free, maxi(0, fair_share - current_for_item))


func can_accept_input(item_id: String, amount: int = 1) -> bool:
	return amount > 0 and get_free_input_space(item_id) >= amount


func reserve_output(item_id: String, amount: int) -> bool:
	if amount <= 0:
		return false
	if get_available_output(item_id) < amount:
		return false
	reserved_out[item_id] = int(reserved_out.get(item_id, 0)) + amount
	return true


func release_output_reservation(item_id: String, amount: int) -> void:
	if amount <= 0:
		return
	var cur: int = int(reserved_out.get(item_id, 0))
	var nxt: int = maxi(0, cur - amount)
	if nxt <= 0:
		reserved_out.erase(item_id)
	else:
		reserved_out[item_id] = nxt


func take_output(item_id: String, amount: int) -> int:
	if amount <= 0:
		return 0
	var avail: int = int(output_stock.get(item_id, 0))
	var taken: int = mini(amount, avail)
	if taken <= 0:
		release_output_reservation(item_id, amount)
		return 0

	var rem: int = avail - taken
	if rem <= 0:
		output_stock.erase(item_id)
	else:
		output_stock[item_id] = rem

	release_output_reservation(item_id, amount)
	queue_redraw()
	return taken


func reserve_input(item_id: String, amount: int) -> bool:
	if amount <= 0:
		return false
	if get_free_input_space(item_id) < amount:
		return false
	reserved_in[item_id] = int(reserved_in.get(item_id, 0)) + amount
	return true


func release_input_reservation(item_id: String, amount: int) -> void:
	if amount <= 0:
		return
	var cur: int = int(reserved_in.get(item_id, 0))
	var nxt: int = maxi(0, cur - amount)
	if nxt <= 0:
		reserved_in.erase(item_id)
	else:
		reserved_in[item_id] = nxt


func deliver_input(item_id: String, amount: int) -> void:
	if amount <= 0:
		return
	release_input_reservation(item_id, amount)
	input_stock[item_id] = int(input_stock.get(item_id, 0)) + amount
	queue_redraw()


func add_supply_target(target: Building) -> bool:
	if target == null or not is_instance_valid(target) or target.is_queued_for_deletion():
		return false
	if target == self or supply_targets.has(target):
		return false
	supply_targets.append(target)
	return true


func remove_supply_target(target: Building) -> void:
	supply_targets.erase(target)


func clear_supply_targets() -> void:
	supply_targets.clear()


func get_total_input() -> int:
	return _sum_dict_ints(input_stock)


func get_total_output() -> int:
	return _sum_dict_ints(output_stock)


func take_damage(dmg: float) -> void:
	if hp <= 0.0 or dmg <= 0.0:
		return
	hp = maxf(0.0, hp - dmg)
	queue_redraw()
	if hp <= 0.0:
		status_text = "Destruído"
		destroyed.emit(self)


func _sum_dict_ints(d: Dictionary) -> int:
	var total: int = 0
	for v: Variant in d.values():
		total += int(v)
	return total


func _draw() -> void:
	if is_selected:
		var halo: PackedVector2Array = IsoMath.tile_diamond(Vector2.ZERO, 1.08)
		draw_colored_polygon(halo, Color(1.0, 0.92, 0.3, 0.24))
		var halo_outline: PackedVector2Array = halo.duplicate()
		halo_outline.append(halo[0])
		draw_polyline(halo_outline, Color(1.0, 0.92, 0.3, 0.95), 2.0)

	var height_px: float = float(def.get("height", 20.0))
	var footprint: float = float(def.get("footprint", 0.8))
	var base_color: Color = def.get("color", Color.GRAY)
	var accent_color: Color = def.get("accent", Color.LIGHT_GRAY)

	var tex: Texture2D = null
	if world_ref != null and world_ref.has_method("get_cached_texture"):
		tex = world_ref.get_cached_texture("bldg_" + building_type)

	if tex != null:
		var tex_size: Vector2 = tex.get_size()
		var scale_factor: float = 1.0
		if tex_size.x > 80.0:
			scale_factor = 72.0 / tex_size.x
		var draw_size: Vector2 = tex_size * scale_factor
		var top_left := Vector2(-draw_size.x * 0.5, IsoMath.HALF_H - draw_size.y)
		draw_texture_rect(tex, Rect2(top_left, draw_size), false)
		height_px = maxf(height_px, draw_size.y * 0.65)
	else:
		var faces: Dictionary = IsoMath.iso_prism_faces(Vector2.ZERO, footprint, height_px)
		var top_face: PackedVector2Array = faces["top"]
		var left_face: PackedVector2Array = faces["left"]
		var right_face: PackedVector2Array = faces["right"]

		draw_colored_polygon(left_face, base_color)
		draw_colored_polygon(right_face, base_color.darkened(0.28))
		draw_colored_polygon(top_face, accent_color)

		var outline: PackedVector2Array = top_face.duplicate()
		outline.append(top_face[0])
		draw_polyline(outline, base_color.darkened(0.45), 1.5)

	if is_paused:
		draw_circle(Vector2(0.0, -height_px - 6.0), 4.0, Color(0.95, 0.75, 0.2))

	var bar_w: float = 28.0
	var bar_x: float = -bar_w * 0.5
	var bar_y: float = -height_px - 10.0

	if cycle_progress > 0.0 and not is_paused:
		draw_rect(Rect2(bar_x, bar_y, bar_w, 4.0), Color(0.08, 0.1, 0.14, 0.85))
		draw_rect(
			Rect2(bar_x + 1.0, bar_y + 1.0, (bar_w - 2.0) * clampf(cycle_progress, 0.0, 1.0), 2.0),
			Color(0.25, 0.9, 0.55)
		)
		bar_y -= 6.0

	if hp < max_hp and max_hp > 0.0:
		var hp_ratio: float = clampf(hp / max_hp, 0.0, 1.0)
		var hp_color: Color = Color(0.92, 0.25, 0.25).lerp(Color(0.22, 0.85, 0.4), hp_ratio)
		draw_rect(Rect2(bar_x, bar_y, bar_w, 4.0), Color(0.08, 0.08, 0.1, 0.9))
		draw_rect(Rect2(bar_x + 1.0, bar_y + 1.0, (bar_w - 2.0) * hp_ratio, 2.0), hp_color)

	_draw_stock_pips()


func _draw_stock_pips() -> void:
	var in_idx: int = 0
	for item_key: Variant in input_stock.keys():
		var item_id: String = String(item_key)
		var count: int = mini(int(input_stock[item_key]), 6)
		var col: Color = EconomyData.get_item_color(item_id)
		for _i: int in range(count):
			if in_idx >= 10:
				break
			var px: float = -22.0 + float(in_idx % 5) * 4.5
			var py: float = 10.0 + float(in_idx / 5) * 4.5
			draw_circle(Vector2(px, py), 2.0, Color.BLACK)
			draw_circle(Vector2(px, py), 1.4, col)
			in_idx += 1

	var out_idx: int = 0
	for item_key: Variant in output_stock.keys():
		var item_id: String = String(item_key)
		var count: int = mini(int(output_stock[item_key]), 6)
		var col: Color = EconomyData.get_item_color(item_id)
		for _i: int in range(count):
			if out_idx >= 10:
				break
			var px: float = 6.0 + float(out_idx % 5) * 4.5
			var py: float = 10.0 + float(out_idx / 5) * 4.5
			draw_circle(Vector2(px, py), 2.0, Color.BLACK)
			draw_circle(Vector2(px, py), 1.4, col)
			out_idx += 1
