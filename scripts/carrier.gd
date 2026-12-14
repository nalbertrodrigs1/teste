class_name Carrier
extends Node2D

# Instâncias das classes de dados (preload para quebrar círculo vicioso).
var _eco = preload("res://scripts/economy_data.gd").new()
var _math = preload("res://scripts/iso_math.gd").new()

enum State { IDLE, TO_PICKUP, TO_DELIVER, RETURNING }

var carrier_id: int = 0
var home_building: Object = null
var world_ref: Node = null

var state: State = State.IDLE
var carrying_item: String = ""
var carrying_amount: int = 0
var source_building: Object = null
var target_building: Object = null

var grid_tile: Vector2i = Vector2i.ZERO
var path: Array[Vector2i] = []
var path_idx: int = 0
var base_speed: float = 72.0
var status_text: String = "Aguardando carga"
var job_cooldown: float = 0.0

var _reserved_item: String = ""
var _reserved_source_amt: int = 0
var _reserved_target_amt: int = 0


func init_carrier(id: int, home: Object, world: Node) -> void:
	carrier_id = id
	home_building = home
	world_ref = world
	state = State.IDLE
	carrying_item = ""
	carrying_amount = 0
	source_building = null
	target_building = null
	path.clear()
	path_idx = 0
	job_cooldown = 0.0
	_reserved_item = ""
	_reserved_source_amt = 0
	_reserved_target_amt = 0

	if is_instance_valid(home):
		grid_tile = home.grid_pos
		position = _math.tile_center_world(grid_tile)
	status_text = "Aguardando carga"
	queue_redraw()


func cancel_reservations() -> void:
	if _reserved_source_amt > 0 and _is_building_valid(source_building):
		source_building.release_output_reservation(_reserved_item, _reserved_source_amt)
	if _reserved_target_amt > 0 and _is_building_valid(target_building):
		target_building.release_input_reservation(_reserved_item, _reserved_target_amt)
	_reserved_item = ""
	_reserved_source_amt = 0
	_reserved_target_amt = 0
	source_building = null
	target_building = null


func step_carrier(dt: float) -> void:
	if dt <= 0.0:
		return

	if not _is_building_valid(home_building):
		cancel_reservations()
		carrying_item = ""
		carrying_amount = 0
		status_text = "Sem base"
		return

	match state:
		State.IDLE:
			_step_idle(dt)
		State.TO_PICKUP:
			_step_to_pickup(dt)
		State.TO_DELIVER:
			_step_to_deliver(dt)
		State.RETURNING:
			_step_returning(dt)


func _step_idle(dt: float) -> void:
	if job_cooldown > 0.0:
		job_cooldown = maxf(0.0, job_cooldown - dt)
		return

	if _try_acquire_job():
		return

	job_cooldown = 0.25
	if grid_tile != home_building.grid_pos:
		var home_path: Array[Vector2i] = _find_path(grid_tile, home_building.grid_pos)
		if not home_path.is_empty():
			_set_path(home_path)
			state = State.RETURNING
			status_text = "Retornando"
			return
	status_text = "Aguardando carga"


func _step_to_pickup(dt: float) -> void:
	if not _is_building_valid(source_building) or not _is_building_valid(target_building):
		cancel_reservations()
		_begin_return_or_idle()
		return

	var arrived: bool = _move_along_path(dt)
	if not arrived:
		return

	var taken: int = source_building.take_output(_reserved_item, _reserved_source_amt)
	_reserved_source_amt = 0

	if taken <= 0:
		if _reserved_target_amt > 0:
			target_building.release_input_reservation(_reserved_item, _reserved_target_amt)
			_reserved_target_amt = 0
		_reserved_item = ""
		source_building = null
		target_building = null
		_begin_return_or_idle()
		return

	if taken < _reserved_target_amt:
		target_building.release_input_reservation(_reserved_item, _reserved_target_amt - taken)
		_reserved_target_amt = taken

	carrying_item = _reserved_item
	carrying_amount = taken

	var deliver_path: Array[Vector2i] = _find_path(grid_tile, target_building.grid_pos)
	if deliver_path.is_empty():
		# Restore output if delivery path became obstructed
		source_building.output_stock[carrying_item] = int(source_building.output_stock.get(carrying_item, 0)) + carrying_amount
		target_building.release_input_reservation(carrying_item, _reserved_target_amt)
		_reserved_target_amt = 0
		_reserved_item = ""
		carrying_item = ""
		carrying_amount = 0
		source_building = null
		target_building = null
		_begin_return_or_idle()
		return

	_set_path(deliver_path)
	state = State.TO_DELIVER
	status_text = "Levando %s (%d)" % [_eco.get_item_name(carrying_item), carrying_amount]
	queue_redraw()


func _step_to_deliver(dt: float) -> void:
	if not _is_building_valid(target_building):
		_reserved_target_amt = 0
		_reserved_item = ""
		carrying_item = ""
		carrying_amount = 0
		source_building = null
		target_building = null
		_begin_return_or_idle()
		return

	var arrived: bool = _move_along_path(dt)
	if not arrived:
		return

	target_building.deliver_input(carrying_item, carrying_amount)
	_reserved_target_amt = 0
	_reserved_item = ""
	carrying_item = ""
	carrying_amount = 0
	source_building = null
	target_building = null
	queue_redraw()

	if _try_acquire_job():
		return
	_begin_return_or_idle()


func _step_returning(dt: float) -> void:
	if job_cooldown > 0.0:
		job_cooldown = maxf(0.0, job_cooldown - dt)
	elif _try_acquire_job():
		return

	var arrived: bool = _move_along_path(dt)
	if arrived:
		state = State.IDLE
		status_text = "Aguardando carga"
		job_cooldown = 0.0
		queue_redraw()


func _begin_return_or_idle() -> void:
	if _is_building_valid(home_building) and grid_tile != home_building.grid_pos:
		var home_path: Array[Vector2i] = _find_path(grid_tile, home_building.grid_pos)
		if not home_path.is_empty():
			_set_path(home_path)
			state = State.RETURNING
			status_text = "Retornando"
			queue_redraw()
			return
	state = State.IDLE
	status_text = "Aguardando carga"
	queue_redraw()


func _try_acquire_job() -> bool:
	if world_ref == null:
		return false

	if bool(home_building.def.get("is_warehouse", false)):
		return _try_warehouse_job()
	return _try_producer_job()


func _try_producer_job() -> bool:
	var best_item: String = ""
	var best_target: Object = null
	var best_amount: int = 0
	var best_dist: int = 999999

	for item_key: Variant in home_building.output_stock.keys():
		var item_id: String = String(item_key)
		var avail: int = home_building.get_available_output(item_id)
		if avail <= 0:
			continue

		var candidates: Array = _gather_target_candidates(home_building, item_id)
		for dst: Object in candidates:
			var free_space: int = dst.get_free_input_space(item_id)
			if free_space <= 0:
				continue
			var amount: int = mini(_eco.CARRIER_CAPACITY, mini(avail, free_space))
			if amount <= 0:
				continue
			var d: int = _manhattan(grid_tile, home_building.grid_pos) + _manhattan(home_building.grid_pos, dst.grid_pos)
			if d < best_dist:
				if not _paths_valid(grid_tile, home_building.grid_pos, dst.grid_pos):
					continue
				best_dist = d
				best_item = item_id
				best_target = dst
				best_amount = amount

	if best_target == null:
		return false

	return _start_job(home_building, best_target, best_item, best_amount)


func _try_warehouse_job() -> bool:
	# 1. Push from warehouse output_stock -> linked supply_targets (or compatible consumers)
	var best_src: Object = null
	var best_dst: Object = null
	var best_item: String = ""
	var best_amt: int = 0
	var best_dist: int = 999999

	for item_key: Variant in home_building.output_stock.keys():
		var item_id: String = String(item_key)
		var avail: int = home_building.get_available_output(item_id)
		if avail <= 0:
			continue
		var push_targets: Array = _gather_warehouse_push_targets(item_id)
		for dst: Object in push_targets:
			var free_space: int = dst.get_free_input_space(item_id)
			if free_space <= 0:
				continue
			var amount: int = mini(_eco.CARRIER_CAPACITY, mini(avail, free_space))
			var d: int = _manhattan(grid_tile, home_building.grid_pos) + _manhattan(home_building.grid_pos, dst.grid_pos)
			if d < best_dist and _paths_valid(grid_tile, home_building.grid_pos, dst.grid_pos):
				best_dist = d
				best_src = home_building
				best_dst = dst
				best_item = item_id
				best_amt = amount

	if best_src != null:
		return _start_job(best_src, best_dst, best_item, best_amt)

	# 2. Pull from producers linked to warehouse -> warehouse input_stock
	var world_buildings: Array = world_ref.get("buildings")
	for b_var: Variant in world_buildings:
		var src: Object = b_var as Object
		if not _is_building_valid(src) or src == home_building:
			continue
		if bool(src.def.get("is_warehouse", false)):
			continue
		var is_linked: bool = src.supply_targets.has(home_building) or home_building.supply_targets.has(src)
		if not is_linked:
			continue
		for item_key: Variant in src.output_stock.keys():
			var item_id: String = String(item_key)
			var avail: int = src.get_available_output(item_id)
			if avail <= 0:
				continue
			var free_space: int = home_building.get_free_input_space(item_id)
			if free_space <= 0:
				continue
			var amount: int = mini(_eco.CARRIER_CAPACITY, mini(avail, free_space))
			var d: int = _manhattan(grid_tile, src.grid_pos) + _manhattan(src.grid_pos, home_building.grid_pos)
			if d < best_dist and _paths_valid(grid_tile, src.grid_pos, home_building.grid_pos):
				best_dist = d
				best_src = src
				best_dst = home_building
				best_item = item_id
				best_amt = amount

	if best_src != null:
		return _start_job(best_src, best_dst, best_item, best_amt)

	return false


func _gather_target_candidates(src: Object, item_id: String) -> Array:
	var result: Array = []
	if not src.supply_targets.is_empty():
		for t: Object in src.supply_targets:
			if _is_building_valid(t) and t.get_free_input_space(item_id) > 0:
				result.append(t)
		return result

	# Auto-discover nearest compatible consumers or warehouses if no explicit link
	var world_buildings: Array = world_ref.get("buildings")
	var consumers: Array = []
	var warehouses: Array = []
	for b_var: Variant in world_buildings:
		var b: Object = b_var as Object
		if not _is_building_valid(b) or b == src:
			continue
		if b.get_free_input_space(item_id) <= 0:
			continue
		if bool(b.def.get("is_warehouse", false)):
			warehouses.append(b)
		else:
			consumers.append(b)

	result.append_array(consumers)
	if result.is_empty():
		result.append_array(warehouses)
	return result


func _gather_warehouse_push_targets(item_id: String) -> Array:
	var result: Array = []
	if not home_building.supply_targets.is_empty():
		for t: Object in home_building.supply_targets:
			if _is_building_valid(t) and not bool(t.def.get("is_warehouse", false)) and t.get_free_input_space(item_id) > 0:
				result.append(t)
		return result

	var world_buildings: Array = world_ref.get("buildings")
	for b_var: Variant in world_buildings:
		var b: Object = b_var as Object
		if not _is_building_valid(b) or b == home_building:
			continue
		if bool(b.def.get("is_warehouse", false)):
			continue
		if b.get_free_input_space(item_id) > 0:
			result.append(b)
	return result


func _start_job(src: Object, dst: Object, item_id: String, amount: int) -> bool:
	var pickup_path: Array[Vector2i] = _find_path(grid_tile, src.grid_pos)
	if pickup_path.is_empty():
		return false
	# Não iniciar entrega para edificios em construcao ou criticamente danificados
	if src.has_method("can_produce") and not bool(src.can_produce()):
		return false
	if dst.has_method("can_accept_input") and not bool(dst.can_accept_input(item_id, amount)):
		return false
	if not src.reserve_output(item_id, amount):
		return false
	if not dst.reserve_input(item_id, amount):
		src.release_output_reservation(item_id, amount)
		return false

	source_building = src
	target_building = dst
	_reserved_item = item_id
	_reserved_source_amt = amount
	_reserved_target_amt = amount
	_set_path(pickup_path)
	state = State.TO_PICKUP
	status_text = "Buscando %s" % _eco.get_item_name(item_id)
	queue_redraw()
	return true


func _paths_valid(from_tile: Vector2i, src_tile: Vector2i, dst_tile: Vector2i) -> bool:
	if _find_path(from_tile, src_tile).is_empty():
		return false
	if _find_path(src_tile, dst_tile).is_empty():
		return false
	return true


func _find_path(from_tile: Vector2i, to_tile: Vector2i) -> Array[Vector2i]:
	if world_ref == null:
		return []
	var pf: Object = world_ref.get("pathfinder") as Object
	if pf == null:
		return []
	return pf.find_path(from_tile, to_tile, true)


func _set_path(new_path: Array[Vector2i]) -> void:
	path = new_path
	path_idx = 0
	if path.size() > 1 and path[0] == grid_tile:
		path_idx = 1


func _move_along_path(dt: float) -> bool:
	if path.is_empty() or path_idx >= path.size():
		return true

	var on_road: bool = false
	if world_ref != null and world_ref.has_method("has_road"):
		on_road = bool(world_ref.has_road(grid_tile))

	var speed: float = base_speed * (1.65 if on_road else 1.0)
	var remaining: float = speed * dt

	while remaining > 0.0 and path_idx < path.size():
		var target_tile: Vector2i = path[path_idx]
		var target_world: Vector2 = _math.tile_center_world(target_tile)
		var delta: Vector2 = target_world - position
		var dist: float = delta.length()
		if dist <= remaining:
			position = target_world
			grid_tile = target_tile
			remaining -= dist
			path_idx += 1
		else:
			position += delta * (remaining / dist)
			grid_tile = _math.world_to_tile(position)
			remaining = 0.0

	queue_redraw()
	return path_idx >= path.size()


func _is_building_valid(b: Object) -> bool:
	return b != null and is_instance_valid(b) and not b.is_queued_for_deletion() and b.hp > 0.0


func _manhattan(a: Vector2i, b: Vector2i) -> int:
	return absi(a.x - b.x) + absi(a.y - b.y)


func _draw() -> void:
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	draw_circle(Vector2(0.0, 4.0), 6.0, Color(0.0, 0.0, 0.0, 0.28))

	var tex: Texture2D = null
	if world_ref != null and world_ref.has_method("get_cached_texture"):
		tex = world_ref.get_cached_texture("unit_carrier")

	if tex != null:
		var tex_size: Vector2 = tex.get_size()
		var scale_factor: float = 1.0
		if tex_size.x > 36.0:
			scale_factor = 32.0 / tex_size.x
		var draw_size: Vector2 = tex_size * scale_factor
		draw_texture_rect(tex, Rect2(Vector2(-draw_size.x * 0.5, 6.0 - draw_size.y), draw_size), false)
	else:
		# Primitive isometric pawn
		var body_pts := PackedVector2Array([
			Vector2(-4.5, 3.0),
			Vector2(4.5, 3.0),
			Vector2(3.5, -7.0),
			Vector2(-3.5, -7.0),
		])
		draw_colored_polygon(body_pts, Color("0ea5e9"))
		draw_polyline(body_pts, Color("0c4a6e"), 1.0)
		draw_circle(Vector2(0.0, -10.0), 3.6, Color("fde68a"))
		draw_arc(Vector2(0.0, -10.0), 3.6, 0.0, TAU, 12, Color("78350f"), 1.0)

	if carrying_amount > 0:
		var item_col: Color = _eco.get_item_color(carrying_item)
		var crate_rect := Rect2(-4.5, -20.0, 9.0, 7.0)
		draw_rect(crate_rect, item_col)
		draw_rect(crate_rect, Color(0.08, 0.08, 0.1), false, 1.2)
		if carrying_amount > 1:
			var crate_top := Rect2(-3.5, -24.0, 7.0, 4.0)
			draw_rect(crate_top, item_col.lightened(0.18))
			draw_rect(crate_top, Color(0.08, 0.08, 0.1), false, 1.0)
