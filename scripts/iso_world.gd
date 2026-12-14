class_name IsoWorld
extends Node2D

signal economy_changed()
signal toast_requested(message: String, color: Color)
signal building_destroyed(building)
signal wave_started(wave_num: int, enemy_count: int)

const GRID_W := 24
const GRID_H := 24

# Carrega as classes dependentes antes de compilar, para evitar o círculo
# vicioso onde iso_world.gd falha e nenhuma class_name é registrada.
const _Building: Script = preload("res://scripts/building.gd")
const _Carrier: Script = preload("res://scripts/carrier.gd")
const _CombatUnit: Script = preload("res://scripts/combat_unit.gd")
const _GridPathfinder: Script = preload("res://scripts/pathfinder.gd")
const _EconomyData: Script = preload("res://scripts/economy_data.gd")
const _IsoMath: Script = preload("res://scripts/iso_math.gd")

var terrain: Array = []
var roads: Dictionary = {}
var building_grid: Dictionary = {}
var buildings: Array = []
var carriers: Array = []
var soldiers: Array = []
var enemies: Array = []
var pathfinder = _GridPathfinder.new()

var gold: int = 450
var bread_sold_total: int = 0
var enemies_defeated: int = 0
var wave_number: int = 0
var wave_timer: float = 40.0
var sim_speed: float = 1.0
var auto_wave_enabled: bool = true

var entities_layer: Node2D = null

var _texture_cache: Dictionary = {}
var _tile_centers: Array[Vector2] = []
var _terrain_textures: Dictionary = {}
var _road_texture: Texture2D = null
var _next_building_id: int = 1
var _next_carrier_id: int = 1
var _next_unit_id: int = 1
var _initialized: bool = false


func _ready() -> void:
	if not _initialized:
		initialize_world()


func initialize_world() -> void:
	if _initialized:
		return
	_initialized = true
	_ensure_entities_layer()
	_generate_terrain()
	pathfinder.setup(GRID_W, GRID_H)
	_sync_all_pathfinder_tiles()
	_setup_starter_settlement()
	_prepare_tile_cache()
	queue_redraw()


func _ensure_entities_layer() -> void:
	if entities_layer != null and is_instance_valid(entities_layer):
		return
	entities_layer = Node2D.new()
	entities_layer.name = "EntitiesLayer"
	entities_layer.y_sort_enabled = true
	add_child(entities_layer)


func _process(delta: float) -> void:
	if sim_speed <= 0.0:
		return
	step_world(delta * sim_speed)


func step_world(dt: float) -> void:
	if dt <= 0.0:
		return

	if auto_wave_enabled:
		wave_timer -= dt
		if wave_timer <= 0.0:
			spawn_raider_wave()
			wave_timer = maxf(22.0, 42.0 - float(wave_number) * 1.5)

	for b: Object in buildings.duplicate():
		if is_instance_valid(b) and not b.is_queued_for_deletion() and b.hp > 0.0:
			b.step_production(dt)

	for c: Object in carriers.duplicate():
		if not is_instance_valid(c) or c.is_queued_for_deletion():
			carriers.erase(c)
			continue
		c.step_carrier(dt)

	for s: Object in soldiers.duplicate():
		if not is_instance_valid(s) or s.is_queued_for_deletion() or s.state == 3:
			soldiers.erase(s)
			continue
		s.step_combat(dt)

	for e: Object in enemies.duplicate():
		if not is_instance_valid(e) or e.is_queued_for_deletion() or e.state == 3:
			enemies.erase(e)
			continue
		e.step_combat(dt)


func get_cached_texture(key: String) -> Texture2D:
	if _texture_cache.has(key):
		return _texture_cache[key] as Texture2D

	var path: String = String(_EconomyData.ASSET_PATHS.get(key, ""))
	if path == "":
		_texture_cache[key] = null
		return null

	if ResourceLoader.exists(path):
		var res: Resource = ResourceLoader.load(path)
		if res is Texture2D:
			_texture_cache[key] = res
			return res as Texture2D

	var abs_path: String = ProjectSettings.globalize_path(path)
	if FileAccess.file_exists(abs_path):
		var img := Image.new()
		if img.load(abs_path) == OK:
			var tex := ImageTexture.create_from_image(img)
			_texture_cache[key] = tex
			return tex

	_texture_cache[key] = null
	return null


func has_road(tile: Vector2i) -> bool:
	return bool(roads.get(tile, false))


func is_in_bounds(tile: Vector2i) -> bool:
	return tile.x >= 0 and tile.y >= 0 and tile.x < GRID_W and tile.y < GRID_H


func can_place_building(type_id: String, tile: Vector2i) -> bool:
	if not is_in_bounds(tile):
		return false
	if _EconomyData.get_building_def(type_id).is_empty():
		return false
	if terrain.is_empty():
		return false
	if int(terrain[tile.y][tile.x]) == _EconomyData.TerrainType.WATER:
		return false
	if building_grid.has(tile):
		return false
	return true


func place_building(type_id: String, tile: Vector2i, free: bool = false) -> Object:
	if not can_place_building(type_id, tile):
		return null

	var def: Dictionary = _EconomyData.get_building_def(type_id)
	var cost: int = int(def.get("cost", 0))
	if not free and gold < cost:
		toast_requested.emit("Ouro insuficiente!", Color.TOMATO)
		return null

	if not free:
		gold -= cost

	if roads.has(tile):
		roads.erase(tile)

	_ensure_entities_layer()
	var b: Object = _Building.new()
	var is_fertile: bool = (int(terrain[tile.y][tile.x]) == _EconomyData.TerrainType.FERTILE)
	b.init_building(_next_building_id, type_id, tile, self, is_fertile)
	_next_building_id += 1

	b.bread_sold.connect(_on_bread_sold)
	b.soldier_trained.connect(_on_soldier_trained)
	b.destroyed.connect(_on_building_destroyed)

	entities_layer.add_child(b)
	buildings.append(b)
	building_grid[tile] = b
	pathfinder.set_tile_state(tile, false, false)

	var starter_carriers: int = int(def.get("initial_carriers", 0))
	for _i: int in range(starter_carriers):
		_spawn_carrier_for(b)

	economy_changed.emit()
	queue_redraw()
	return b


func demolish_building(b: Object) -> void:
	if b == null or not is_instance_valid(b) or b.is_queued_for_deletion():
		return
	var refund: int = int(b.def.get("cost", 0)) / 2
	gold += refund
	_remove_building_internal(b)
	economy_changed.emit()
	queue_redraw()


func place_road(tile: Vector2i, free: bool = false) -> bool:
	if not is_in_bounds(tile):
		return false
	if int(terrain[tile.y][tile.x]) == _EconomyData.TerrainType.WATER:
		return false
	if building_grid.has(tile) or has_road(tile):
		return false
	if not free and gold < _EconomyData.ROAD_COST:
		toast_requested.emit("Ouro insuficiente para estrada!", Color.TOMATO)
		return false

	if not free:
		gold -= _EconomyData.ROAD_COST

	roads[tile] = true
	pathfinder.set_tile_state(tile, true, true)
	economy_changed.emit()
	queue_redraw()
	return true


func remove_road(tile: Vector2i) -> bool:
	if not has_road(tile):
		return false
	roads.erase(tile)
	pathfinder.set_tile_state(tile, not building_grid.has(tile), false)
	economy_changed.emit()
	queue_redraw()
	return true


func hire_carrier(b: Object) -> Object:
	if b == null or not is_instance_valid(b) or b.is_queued_for_deletion() or b.hp <= 0.0:
		return null
	if gold < _EconomyData.CARRIER_HIRE_COST:
		toast_requested.emit("Ouro insuficiente para carregador!", Color.TOMATO)
		return null

	gold -= _EconomyData.CARRIER_HIRE_COST
	var c: Object = _spawn_carrier_for(b)
	economy_changed.emit()
	return c


func link_buildings(src: Object, dst: Object) -> bool:
	if src == null or dst == null or not is_instance_valid(src) or not is_instance_valid(dst):
		return false
	if src == dst or src.hp <= 0.0 or dst.hp <= 0.0:
		return false
	return src.add_supply_target(dst)


func spawn_raider_wave(count_override: int = -1) -> void:
	wave_number += 1
	var count: int = count_override if count_override > 0 else (2 + wave_number)
	var spawn_tiles: Array[Vector2i] = _collect_border_walkable_tiles()
	if spawn_tiles.is_empty():
		return

	_ensure_entities_layer()
	for i: int in range(count):
		var tile: Vector2i = spawn_tiles[(i * 7 + wave_number * 3) % spawn_tiles.size()]
		var raider: Object = _CombatUnit.new()
		raider.init_unit(_next_unit_id, 1, tile, self, null)
		_next_unit_id += 1
		entities_layer.add_child(raider)
		enemies.append(raider)

	wave_started.emit(wave_number, count)
	toast_requested.emit("Onda %d: %d invasores!" % [wave_number, count], Color.ORANGE_RED)


func get_building_at_tile(tile: Vector2i) -> Object:
	return building_grid.get(tile, null) as Object


func get_unit_at_world(world_pos: Vector2, radius: float = 20.0) -> Object:
	var best: Object = null
	var best_dist: float = radius

	for s: Object in soldiers:
		if not is_instance_valid(s) or s.state == 3:
			continue
		var d: float = s.position.distance_to(world_pos)
		if d <= best_dist:
			best_dist = d
			best = s

	if best != null:
		return best

	for e: Object in enemies:
		if not is_instance_valid(e) or e.state == 3:
			continue
		var d: float = e.position.distance_to(world_pos)
		if d <= best_dist:
			best_dist = d
			best = e

	return best


func get_in_transit_count() -> int:
	var total: int = 0
	for c: Object in carriers:
		if is_instance_valid(c) and not c.is_queued_for_deletion():
			total += c.carrying_amount
	return total


func get_total_local_goods() -> int:
	var total: int = 0
	for b: Object in buildings:
		if is_instance_valid(b) and not b.is_queued_for_deletion():
			total += b.get_total_input() + b.get_total_output()
	return total


func on_unit_died(unit: Object) -> void:
	if unit == null or not is_instance_valid(unit):
		return
	if unit.team == 1:
		enemies_defeated += 1
		enemies.erase(unit)
	else:
		soldiers.erase(unit)
		if is_instance_valid(unit.home_barracks):
			unit.home_barracks.soldiers.erase(unit)
	unit.queue_free()
	economy_changed.emit()


func _spawn_carrier_for(b: Object) -> Object:
	_ensure_entities_layer()
	var c: Object = _Carrier.new()
	c.init_carrier(_next_carrier_id, b, self)
	_next_carrier_id += 1
	entities_layer.add_child(c)
	carriers.append(c)
	b.carriers.append(c)
	return c


func _spawn_soldier_for(barracks: Object, tile: Vector2i) -> Object:
	_ensure_entities_layer()
	var s: Object = _CombatUnit.new()
	s.init_unit(_next_unit_id, 0, tile, self, barracks)
	_next_unit_id += 1
	entities_layer.add_child(s)
	soldiers.append(s)
	if is_instance_valid(barracks):
		barracks.soldiers.append(s)
	return s


func _on_bread_sold(amount: int, gold_earned: int) -> void:
	bread_sold_total += amount
	gold += gold_earned
	economy_changed.emit()


func _on_soldier_trained(barracks: Object) -> void:
	if not is_instance_valid(barracks):
		return
	var spawn_tile: Vector2i = pathfinder.find_nearest_walkable(barracks.grid_pos, 3)
	if spawn_tile.x == -1:
		spawn_tile = barracks.grid_pos
	_spawn_soldier_for(barracks, spawn_tile)
	toast_requested.emit("Novo soldado treinado!", Color.CYAN)
	economy_changed.emit()


func _on_building_destroyed(b: Object) -> void:
	if b == null or not is_instance_valid(b):
		return
	var b_name: String = String(b.def.get("name", "Edifício"))
	_remove_building_internal(b)
	building_destroyed.emit(b)
	toast_requested.emit("%s foi destruído!" % b_name, Color.RED)
	economy_changed.emit()
	queue_redraw()


func _remove_building_internal(b: Object) -> void:
	building_grid.erase(b.grid_pos)
	buildings.erase(b)

	for other: Object in buildings:
		if is_instance_valid(other):
			other.remove_supply_target(b)

	for c_var: Variant in b.carriers.duplicate():
		var c: Object = c_var as Object
		if is_instance_valid(c):
			c.cancel_reservations()
			carriers.erase(c)
			c.queue_free()
	b.carriers.clear()

	for s_var: Variant in b.soldiers.duplicate():
		var s: Object = s_var as Object
		if is_instance_valid(s):
			s.home_barracks = null
	b.soldiers.clear()

	pathfinder.set_tile_state(b.grid_pos, true, has_road(b.grid_pos))
	b.queue_free()


func _generate_terrain() -> void:
	terrain.clear()
	for y: int in range(GRID_H):
		var row: Array = []
		for x: int in range(GRID_W):
			var t: int = _EconomyData.TerrainType.GRASS
			# River/pond on upper-left & bottom-right corners
			if (x <= 1 and y >= 4 and y <= 14) or (x >= 21 and y >= 18):
				t = _EconomyData.TerrainType.WATER
			# Fertile river valley around starter farm (10, 10)
			elif x >= 8 and x <= 11 and y >= 8 and y <= 12:
				t = _EconomyData.TerrainType.FERTILE
			elif x >= 4 and x <= 7 and y >= 16 and y <= 19:
				t = _EconomyData.TerrainType.FERTILE
			# Forest groves around starter woodcutter (14, 11) and south-east
			elif x >= 14 and x <= 18 and y >= 7 and y <= 12:
				t = _EconomyData.TerrainType.FOREST
			elif x >= 5 and x <= 8 and y >= 4 and y <= 7:
				t = _EconomyData.TerrainType.FOREST
			row.append(t)
		terrain.append(row)

	# Guarantee clear walkable settlement heart (keep well/windmill/bakery/market/barracks on GRASS)
	var grass_spots: Array[Vector2i] = [
		Vector2i(9, 10),
		Vector2i(12, 10),
		Vector2i(12, 12),
		Vector2i(11, 13),
		Vector2i(14, 13),
	]
	for spot: Vector2i in grass_spots:
		terrain[spot.y][spot.x] = _EconomyData.TerrainType.GRASS
	terrain[10][10] = _EconomyData.TerrainType.FERTILE
	terrain[11][14] = _EconomyData.TerrainType.FOREST


func _sync_all_pathfinder_tiles() -> void:
	for y: int in range(GRID_H):
		for x: int in range(GRID_W):
			var tile := Vector2i(x, y)
			var is_water: bool = (int(terrain[y][x]) == _EconomyData.TerrainType.WATER)
			var has_bldg: bool = building_grid.has(tile)
			pathfinder.set_tile_state(tile, (not is_water) and (not has_bldg), has_road(tile))


func _setup_starter_settlement() -> void:
	var well: Object = place_building("well", Vector2i(9, 10), true)
	var farm: Object = place_building("farm", Vector2i(10, 10), true)
	var windmill: Object = place_building("windmill", Vector2i(12, 10), true)
	var bakery: Object = place_building("bakery", Vector2i(12, 12), true)
	var woodcutter: Object = place_building("woodcutter", Vector2i(14, 11), true)
	var market: Object = place_building("market", Vector2i(11, 13), true)
	var barracks: Object = place_building("barracks", Vector2i(14, 13), true)

	link_buildings(well, farm)
	link_buildings(farm, windmill)
	link_buildings(windmill, bakery)
	link_buildings(woodcutter, bakery)
	link_buildings(bakery, market)

	var starter_roads: Array[Vector2i] = [
		Vector2i(9, 11),
		Vector2i(10, 11),
		Vector2i(11, 11),
		Vector2i(12, 11),
		Vector2i(13, 11),
		Vector2i(11, 12),
		Vector2i(13, 12),
		Vector2i(12, 13),
		Vector2i(13, 13),
	]
	for r_tile: Vector2i in starter_roads:
		place_road(r_tile, true)

	if barracks != null:
		_spawn_soldier_for(barracks, Vector2i(14, 14))
		_spawn_soldier_for(barracks, Vector2i(15, 13))


func _collect_border_walkable_tiles() -> Array[Vector2i]:
	var tiles: Array[Vector2i] = []
	for x: int in range(GRID_W):
		var top := Vector2i(x, 0)
		if pathfinder.is_walkable(top):
			tiles.append(top)
		var bot := Vector2i(x, GRID_H - 1)
		if pathfinder.is_walkable(bot):
			tiles.append(bot)
	for y: int in range(1, GRID_H - 1):
		var left := Vector2i(0, y)
		if pathfinder.is_walkable(left):
			tiles.append(left)
		var right := Vector2i(GRID_W - 1, y)
		if pathfinder.is_walkable(right):
			tiles.append(right)
	return tiles


func _prepare_tile_cache() -> void:
	# Pre-resolve texturas por tipo de terreno (elimina lookup por string por tile).
	_terrain_textures.clear()
	_terrain_textures[_EconomyData.TerrainType.GRASS] = get_cached_texture("tile_grass")
	_terrain_textures[_EconomyData.TerrainType.FERTILE] = get_cached_texture("tile_fertile")
	_terrain_textures[_EconomyData.TerrainType.FOREST] = get_cached_texture("tile_forest")
	_terrain_textures[_EconomyData.TerrainType.WATER] = get_cached_texture("tile_water")
	_road_texture = get_cached_texture("tile_road")

	# Pre-calcula centros de todos os tiles (elimina _IsoMath.tile_center_world por tile).
	_tile_centers.clear()
	for y: int in range(GRID_H):
		for x: int in range(GRID_W):
			_tile_centers.append(_IsoMath.tile_center_world(Vector2i(x, y)))


func _draw() -> void:
	if terrain.is_empty():
		return

	for y: int in range(GRID_H):
		for x: int in range(GRID_W):
			var idx: int = y * GRID_W + x
			var center: Vector2 = _tile_centers[idx]
			var t_type: int = int(terrain[y][x])

			var fallback_col: Color = Color("3f7d3a")
			match t_type:
				_EconomyData.TerrainType.FERTILE:
					fallback_col = Color("527932")
				_EconomyData.TerrainType.FOREST:
					fallback_col = Color("285936")
				_EconomyData.TerrainType.WATER:
					fallback_col = Color("1d6fa5")

			var tile_tex: Texture2D = _terrain_textures.get(t_type, null)
			if tile_tex != null:
				var sz: Vector2 = tile_tex.get_size()
				draw_texture_rect(tile_tex, Rect2(center - sz * 0.5, sz), false)
			else:
				var diamond: PackedVector2Array = _IsoMath.tile_diamond(center)
				draw_colored_polygon(diamond, fallback_col)
				var border: PackedVector2Array = diamond.duplicate()
				border.append(diamond[0])
				draw_polyline(border, fallback_col.darkened(0.22), 1.0)
				if t_type == _EconomyData.TerrainType.FOREST:
					draw_circle(center + Vector2(-5.0, -3.0), 4.0, Color("14532d"))
					draw_circle(center + Vector2(5.0, 1.0), 3.5, Color("166534"))
				elif t_type == _EconomyData.TerrainType.FERTILE:
					draw_line(center + Vector2(-8.0, 0.0), center + Vector2(8.0, 0.0), Color("84cc16", 0.35), 1.5)

			if has_road(Vector2i(x, y)):
				if _road_texture != null:
					var rsz: Vector2 = _road_texture.get_size()
					draw_texture_rect(_road_texture, Rect2(center - rsz * 0.5, rsz), false)
				else:
					var road_diamond: PackedVector2Array = _IsoMath.tile_diamond(center, 0.68)
					draw_colored_polygon(road_diamond, Color("94a3b8"))
					var r_border: PackedVector2Array = road_diamond.duplicate()
					r_border.append(road_diamond[0])
					draw_polyline(r_border, Color("475569"), 1.0)
