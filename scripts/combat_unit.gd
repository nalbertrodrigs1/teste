class_name CombatUnit
extends Node2D

# Instâncias das classes de dados (preload para quebrar círculo vicioso).
var _eco = preload("res://scripts/economy_data.gd").new()
var _math = preload("res://scripts/iso_math.gd").new()

enum Team { PLAYER, ENEMY }
enum UnitState { IDLE, MOVING, ENGAGING, DEAD }

var unit_id: int = 0
var team: Team = Team.PLAYER
var home_barracks: Object = null
var world_ref: Node = null

var state: UnitState = UnitState.IDLE
var max_hp: float = 100.0
var hp: float = 100.0
var attack_damage: float = 15.0
var attack_range: float = 1.35
var attack_cooldown: float = 1.0
var cooldown_timer: float = 0.0
var move_speed: float = 75.0
var aggro_range: float = 6.5

var grid_tile: Vector2i = Vector2i.ZERO
var path: Array[Vector2i] = []
var path_idx: int = 0

var target_unit: CombatUnit = null
var target_building: Object = null
var has_manual_order: bool = false
var manual_dest: Vector2i = Vector2i.ZERO
var is_selected: bool = false:
	set(value):
		if is_selected != value:
			is_selected = value
			queue_redraw()
var attack_flash: float = 0.0
var facing_dir: Vector2 = Vector2.RIGHT

var _repath_timer: float = 0.0
var _last_goal_tile: Vector2i = Vector2i(-1, -1)


func init_unit(id: int, unit_team: Team, start_tile: Vector2i, world: Node, barracks: Object = null) -> void:
	unit_id = id
	team = unit_team
	grid_tile = start_tile
	world_ref = world
	home_barracks = barracks

	var stats: Dictionary = _eco.SOLDIER_STATS if team == Team.PLAYER else _eco.RAIDER_STATS
	max_hp = float(stats.get("max_hp", 100.0))
	hp = max_hp
	attack_damage = float(stats.get("attack", 15.0))
	attack_range = float(stats.get("range_tiles", 1.35))
	attack_cooldown = float(stats.get("cooldown", 1.0))
	move_speed = float(stats.get("speed", 75.0))
	aggro_range = float(stats.get("aggro_tiles", 6.5))

	state = UnitState.IDLE
	cooldown_timer = 0.0
	attack_flash = 0.0
	has_manual_order = false
	target_unit = null
	target_building = null
	path.clear()
	path_idx = 0
	is_selected = false
	_repath_timer = 0.0
	_last_goal_tile = Vector2i(-1, -1)

	position = _math.tile_center_world(start_tile)
	queue_redraw()


func command_move(dest_tile: Vector2i) -> void:
	if state == UnitState.DEAD:
		return

	var target_tile: Vector2i = dest_tile
	if world_ref != null:
		var pf: Object = world_ref.get("pathfinder") as Object
		if pf != null and not pf.is_walkable(target_tile):
			var nearest: Vector2i = pf.find_nearest_walkable(target_tile, 4)
			if nearest.x != -1:
				target_tile = nearest

	target_unit = null
	target_building = null
	has_manual_order = true
	manual_dest = target_tile
	state = UnitState.MOVING
	_compute_path_to(manual_dest)
	queue_redraw()


func command_attack(enemy: CombatUnit) -> void:
	if state == UnitState.DEAD or not _is_unit_alive(enemy):
		return
	has_manual_order = false
	target_building = null
	target_unit = enemy
	state = UnitState.ENGAGING
	_compute_path_to(enemy.grid_tile)
	queue_redraw()


func step_combat(dt: float) -> void:
	if state == UnitState.DEAD or hp <= 0.0 or dt <= 0.0:
		return

	cooldown_timer = maxf(0.0, cooldown_timer - dt)
	_repath_timer = maxf(0.0, _repath_timer - dt)
	if attack_flash > 0.0:
		attack_flash = maxf(0.0, attack_flash - dt)
		queue_redraw()

	if team == Team.PLAYER:
		_step_player_unit(dt)
	else:
		_step_enemy_unit(dt)


func _step_player_unit(dt: float) -> void:
	if has_manual_order:
		var arrived: bool = _move_along_path(dt)
		if arrived or _grid_distance_to_tile(manual_dest) <= 0.25:
			has_manual_order = false
			path.clear()
			state = UnitState.IDLE
		return

	if not _is_unit_alive(target_unit):
		target_unit = null

	if target_unit == null:
		target_unit = _find_nearest_enemy_in_range(aggro_range)

	if target_unit != null:
		state = UnitState.ENGAGING
		var dist_tiles: float = _grid_distance_to_world(target_unit.position)
		if dist_tiles <= attack_range:
			_face_world(target_unit.position)
			if cooldown_timer <= 0.0:
				cooldown_timer = attack_cooldown
				attack_flash = 0.18
				target_unit.take_damage(attack_damage)
				queue_redraw()
		else:
			_chase_tile(target_unit.grid_tile, dt)
	else:
		state = UnitState.IDLE


func _step_enemy_unit(dt: float) -> void:
	if not _is_unit_alive(target_unit):
		target_unit = null
	if not _is_building_alive(target_building):
		target_building = null

	# Raiders prioritize nearby player soldiers within aggro_range
	var nearest_soldier: CombatUnit = _find_nearest_soldier_in_range(aggro_range)
	if nearest_soldier != null:
		target_unit = nearest_soldier

	if target_unit != null:
		state = UnitState.ENGAGING
		var dist_tiles: float = _grid_distance_to_world(target_unit.position)
		if dist_tiles <= attack_range:
			_face_world(target_unit.position)
			if cooldown_timer <= 0.0:
				cooldown_timer = attack_cooldown
				attack_flash = 0.18
				target_unit.take_damage(attack_damage)
				queue_redraw()
		else:
			_chase_tile(target_unit.grid_tile, dt)
		return

	if target_building == null:
		target_building = _find_nearest_building()

	if target_building != null:
		state = UnitState.ENGAGING
		var dist_tiles: float = _grid_distance_to_world(target_building.position)
		if dist_tiles <= attack_range:
			_face_world(target_building.position)
			if cooldown_timer <= 0.0:
				cooldown_timer = attack_cooldown
				attack_flash = 0.18
				target_building.take_damage(attack_damage)
				queue_redraw()
		else:
			_chase_tile(target_building.grid_pos, dt)
	else:
		state = UnitState.IDLE


func _chase_tile(goal_tile: Vector2i, dt: float) -> void:
	if path.is_empty() or path_idx >= path.size() or (_repath_timer <= 0.0 and _last_goal_tile != goal_tile):
		_compute_path_to(goal_tile)
		_repath_timer = 0.35
	_move_along_path(dt)


func _compute_path_to(goal_tile: Vector2i) -> void:
	_last_goal_tile = goal_tile
	if world_ref == null:
		path = [goal_tile]
		path_idx = 0
		return
	var pf: Object = world_ref.get("pathfinder") as Object
	if pf == null:
		path = [goal_tile]
		path_idx = 0
		return
	path = pf.find_path(grid_tile, goal_tile, true)
	path_idx = 0
	if path.size() > 1 and path[0] == grid_tile:
		path_idx = 1


func _move_along_path(dt: float) -> bool:
	if path.is_empty() or path_idx >= path.size():
		return true

	var on_road: bool = false
	if world_ref != null and world_ref.has_method("has_road"):
		on_road = bool(world_ref.has_road(grid_tile))

	var speed: float = move_speed * (1.25 if on_road else 1.0)
	var remaining: float = speed * dt

	while remaining > 0.0 and path_idx < path.size():
		var target_tile: Vector2i = path[path_idx]
		var target_world: Vector2 = _math.tile_center_world(target_tile)
		var delta: Vector2 = target_world - position
		var dist: float = delta.length()
		if dist > 0.001:
			facing_dir = delta / dist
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


func _find_nearest_enemy_in_range(range_tiles: float) -> CombatUnit:
	if world_ref == null:
		return null
	var list: Array = world_ref.get("enemies")
	return _find_nearest_unit_in_list(list, range_tiles)


func _find_nearest_soldier_in_range(range_tiles: float) -> CombatUnit:
	if world_ref == null:
		return null
	var list: Array = world_ref.get("soldiers")
	return _find_nearest_unit_in_list(list, range_tiles)


func _find_nearest_unit_in_list(list: Array, range_tiles: float) -> CombatUnit:
	var best: CombatUnit = null
	var best_dist: float = range_tiles
	for u_var: Variant in list:
		var u: CombatUnit = u_var as CombatUnit
		if not _is_unit_alive(u):
			continue
		var d: float = _grid_distance_to_world(u.position)
		if d <= best_dist:
			best_dist = d
			best = u
	return best


func _find_nearest_building() -> Object:
	if world_ref == null:
		return null
	var list: Array = world_ref.get("buildings")
	var best: Object = null
	var best_dist: float = INF
	for b_var: Variant in list:
		var b: Object = b_var as Object
		if not _is_building_alive(b):
			continue
		var d: float = _grid_distance_to_world(b.position)
		if d < best_dist:
			best_dist = d
			best = b
	return best


func take_damage(dmg: float) -> void:
	if state == UnitState.DEAD or dmg <= 0.0:
		return
	hp = maxf(0.0, hp - dmg)
	queue_redraw()
	if hp <= 0.0:
		state = UnitState.DEAD
		is_selected = false
		target_unit = null
		target_building = null
		if world_ref != null and world_ref.has_method("on_unit_died"):
			world_ref.on_unit_died(self)


func _face_world(target_pos: Vector2) -> void:
	var diff: Vector2 = target_pos - position
	if diff.length_squared() > 0.001:
		facing_dir = diff.normalized()


func _grid_distance_to_world(world_pos: Vector2) -> float:
	var g_self: Vector2 = _math.world_to_grid(position)
	var g_other: Vector2 = _math.world_to_grid(world_pos)
	return g_self.distance_to(g_other)


func _grid_distance_to_tile(tile: Vector2i) -> float:
	var g_self: Vector2 = _math.world_to_grid(position)
	var g_tile := Vector2(float(tile.x) + 0.5, float(tile.y) + 0.5)
	return g_self.distance_to(g_tile)


func _is_unit_alive(u: CombatUnit) -> bool:
	return u != null and is_instance_valid(u) and not u.is_queued_for_deletion() and u.state != UnitState.DEAD and u.hp > 0.0


func _is_building_alive(b: Object) -> bool:
	return b != null and is_instance_valid(b) and not b.is_queued_for_deletion() and b.hp > 0.0


func _draw() -> void:
	if state == UnitState.DEAD:
		return

	if is_selected:
		var ring_pts := PackedVector2Array([
			Vector2(0.0, -3.0),
			Vector2(11.0, 3.0),
			Vector2(0.0, 9.0),
			Vector2(-11.0, 3.0),
			Vector2(0.0, -3.0),
		])
		draw_polyline(ring_pts, Color(0.25, 0.95, 1.0, 0.95), 2.0)

	draw_circle(Vector2(0.0, 4.0), 6.5, Color(0.0, 0.0, 0.0, 0.32))

	var tex_key: String = "unit_soldier" if team == Team.PLAYER else "unit_raider"
	var tex: Texture2D = null
	if world_ref != null and world_ref.has_method("get_cached_texture"):
		tex = world_ref.get_cached_texture(tex_key)

	var top_y: float = -18.0
	if tex != null:
		var tex_size: Vector2 = tex.get_size()
		var scale_factor: float = 1.0
		if tex_size.x > 40.0:
			scale_factor = 34.0 / tex_size.x
		var draw_size: Vector2 = tex_size * scale_factor
		draw_texture_rect(tex, Rect2(Vector2(-draw_size.x * 0.5, 6.0 - draw_size.y), draw_size), false)
		top_y = 6.0 - draw_size.y - 4.0
	else:
		_draw_primitive_unit()

	if attack_flash > 0.0:
		var dir: Vector2 = facing_dir if facing_dir.length_squared() > 0.01 else Vector2.RIGHT
		var base_angle: float = dir.angle()
		var slash_col: Color = Color(0.95, 0.98, 1.0, clampf(attack_flash / 0.18, 0.0, 1.0))
		draw_arc(Vector2(0.0, -6.0), 14.0, base_angle - 0.85, base_angle + 0.85, 10, slash_col, 2.5)

	# Mini HP bar
	var bar_w: float = 20.0
	var hp_ratio: float = clampf(hp / maxf(1.0, max_hp), 0.0, 1.0)
	var hp_col: Color = Color("22d3ee") if team == Team.PLAYER else Color("ef4444")
	draw_rect(Rect2(-bar_w * 0.5, top_y, bar_w, 3.5), Color(0.06, 0.06, 0.09, 0.88))
	draw_rect(Rect2(-bar_w * 0.5 + 0.5, top_y + 0.5, (bar_w - 1.0) * hp_ratio, 2.5), hp_col)


func _draw_primitive_unit() -> void:
	if team == Team.PLAYER:
		# Knight body + shield + helmet
		var torso := PackedVector2Array([
			Vector2(-5.0, 3.0),
			Vector2(5.0, 3.0),
			Vector2(4.0, -8.0),
			Vector2(-4.0, -8.0),
		])
		draw_colored_polygon(torso, Color("2563eb"))
		draw_polyline(torso, Color("1e3a8a"), 1.0)
		draw_circle(Vector2(0.0, -11.0), 4.0, Color("cbd5e1"))
		draw_rect(Rect2(-7.0, -6.0, 4.0, 7.0), Color("94a3b8"))
		draw_line(Vector2(5.0, -3.0), Vector2(9.0, -11.0), Color("e2e8f0"), 1.8)
	else:
		# Raider body + horned helm + axe
		var torso := PackedVector2Array([
			Vector2(-5.5, 3.0),
			Vector2(5.5, 3.0),
			Vector2(4.5, -8.0),
			Vector2(-4.5, -8.0),
		])
		draw_colored_polygon(torso, Color("991b1b"))
		draw_polyline(torso, Color("450a0a"), 1.0)
		draw_circle(Vector2(0.0, -11.0), 4.0, Color("fca5a5"))
		draw_line(Vector2(-3.0, -14.0), Vector2(-6.0, -18.0), Color("e5e7eb"), 1.5)
		draw_line(Vector2(3.0, -14.0), Vector2(6.0, -18.0), Color("e5e7eb"), 1.5)
		draw_line(Vector2(5.0, -3.0), Vector2(9.0, -10.0), Color("9ca3af"), 2.0)
