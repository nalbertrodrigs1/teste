class_name ProceduralMinimap
extends Control

## Procedural beveled-octagon tactical minimap rendering the 24x24 isometric world,
## units, buildings, roads, and live Camera2D viewport frustum.

signal pan_requested(world_pos: Vector2)

const HEADER_HEIGHT := 22.0
const CHAMFER := 18.0
const INNER_PAD := 10.0

var _world: Node2D = null
var _camera: Camera2D = null
var _dragging := false
var _hovered := false
var _pulse_time := 0.0

var _cached_terrain_polys: Array[PackedVector2Array] = []
var _cached_terrain_colors: PackedColorArray = PackedColorArray()
var _cached_grid_w := 0
var _cached_grid_h := 0
var _cached_size := Vector2.ZERO


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	custom_minimum_size = Vector2(256.0, 166.0)
	mouse_entered.connect(_on_mouse_entered)
	mouse_exited.connect(_on_mouse_exited)
	resized.connect(_invalidate_terrain_cache)


func setup(world: Node2D, camera: Camera2D) -> void:
	_world = world
	_camera = camera
	_invalidate_terrain_cache()
	queue_redraw()


func _process(delta: float) -> void:
	_pulse_time += delta
	if _world != null:
		queue_redraw()


func _on_mouse_entered() -> void:
	_hovered = true
	queue_redraw()


func _on_mouse_exited() -> void:
	_hovered = false
	queue_redraw()


func _invalidate_terrain_cache() -> void:
	_cached_terrain_polys.clear()
	_cached_terrain_colors.clear()
	_cached_size = Vector2.ZERO


func _has_point(point: Vector2) -> bool:
	return Geometry2D.is_point_in_polygon(point, _get_outer_octagon()) \
		or Geometry2D.is_point_in_polygon(point, _get_header_tab())


func _gui_input(event: InputEvent) -> void:
	if _world == null:
		return
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT:
			if mb.pressed:
				if Geometry2D.is_point_in_polygon(mb.position, _get_outer_octagon()):
					_dragging = true
					_emit_pan_for_point(mb.position)
					accept_event()
			else:
				if _dragging:
					_dragging = false
					accept_event()
	elif event is InputEventMouseMotion and _dragging:
		var mm := event as InputEventMouseMotion
		_emit_pan_for_point(mm.position)
		accept_event()


func _emit_pan_for_point(mini_pos: Vector2) -> void:
	var target_world := minimap_to_world(mini_pos)
	var gw := _get_grid_w()
	var gh := _get_grid_h()
	var g := IsoMath.world_to_grid(target_world)
	g.x = clampf(g.x, 0.5, float(gw) - 0.5)
	g.y = clampf(g.y, 0.5, float(gh) - 0.5)
	pan_requested.emit(IsoMath.grid_to_world(g))


func _get_grid_w() -> int:
	if _world != null and "GRID_W" in _world:
		return int(_world.get("GRID_W"))
	return 24


func _get_grid_h() -> int:
	if _world != null and "GRID_H" in _world:
		return int(_world.get("GRID_H"))
	return 24


func _get_outer_octagon() -> PackedVector2Array:
	var w := size.x
	var h := size.y
	var top := HEADER_HEIGHT - 4.0
	var c := CHAMFER
	return PackedVector2Array([
		Vector2(c, top),
		Vector2(w - c, top),
		Vector2(w, top + c),
		Vector2(w, h - c),
		Vector2(w - c, h),
		Vector2(c, h),
		Vector2(0.0, h - c),
		Vector2(0.0, top + c),
	])


func _get_inner_octagon(inset: float = 5.0) -> PackedVector2Array:
	var w := size.x
	var h := size.y
	var top := HEADER_HEIGHT - 4.0 + inset
	var left := inset
	var right := w - inset
	var bottom := h - inset
	var c := maxf(4.0, CHAMFER - inset * 0.55)
	return PackedVector2Array([
		Vector2(left + c, top),
		Vector2(right - c, top),
		Vector2(right, top + c),
		Vector2(right, bottom - c),
		Vector2(right - c, bottom),
		Vector2(left + c, bottom),
		Vector2(left, bottom - c),
		Vector2(left, top + c),
	])


func _get_header_tab() -> PackedVector2Array:
	var tab_w := minf(142.0, size.x * 0.62)
	return PackedVector2Array([
		Vector2(14.0, 0.0),
		Vector2(tab_w - 14.0, 0.0),
		Vector2(tab_w, HEADER_HEIGHT - 4.0),
		Vector2(2.0, HEADER_HEIGHT - 4.0),
	])


func _get_projection_params() -> Dictionary:
	var gw := float(_get_grid_w())
	var gh := float(_get_grid_h())
	var world_center := IsoMath.grid_to_world(Vector2(gw * 0.5, gh * 0.5))
	var world_half_w := (gw + gh) * 0.5 * IsoMath.HALF_W
	var world_half_h := (gw + gh) * 0.5 * IsoMath.HALF_H

	var view_top := HEADER_HEIGHT + INNER_PAD
	var view_bottom := size.y - INNER_PAD
	var avail_w := maxf(10.0, size.x - INNER_PAD * 2.0)
	var avail_h := maxf(10.0, view_bottom - view_top)
	var scale_factor := minf((avail_w * 0.5) / world_half_w, (avail_h * 0.5) / world_half_h)
	var map_center := Vector2(size.x * 0.5, (view_top + view_bottom) * 0.5)
	return {
		"world_center": world_center,
		"map_center": map_center,
		"scale": scale_factor,
	}


func world_to_minimap(world_pos: Vector2) -> Vector2:
	var p := _get_projection_params()
	return (p["map_center"] as Vector2) + (world_pos - (p["world_center"] as Vector2)) * float(p["scale"])


func minimap_to_world(mini_pos: Vector2) -> Vector2:
	var p := _get_projection_params()
	return (p["world_center"] as Vector2) + (mini_pos - (p["map_center"] as Vector2)) / float(p["scale"])


func _rebuild_terrain_cache() -> void:
	_cached_terrain_polys.clear()
	_cached_terrain_colors.clear()
	if _world == null or not ("terrain" in _world):
		return
	var terrain: Array = _world.get("terrain")
	if terrain.is_empty():
		return

	var gw := _get_grid_w()
	var gh := _get_grid_h()
	_cached_grid_w = gw
	_cached_grid_h = gh
	_cached_size = size

	for y in range(gh):
		if y >= terrain.size():
			break
		var row: Array = terrain[y]
		for x in range(gw):
			if x >= row.size():
				break
			var t_type := int(row[x])
			var c := _terrain_color(t_type)
			var p0 := world_to_minimap(IsoMath.grid_to_world(Vector2(float(x), float(y))))
			var p1 := world_to_minimap(IsoMath.grid_to_world(Vector2(float(x + 1), float(y))))
			var p2 := world_to_minimap(IsoMath.grid_to_world(Vector2(float(x + 1), float(y + 1))))
			var p3 := world_to_minimap(IsoMath.grid_to_world(Vector2(float(x), float(y + 1))))
			_cached_terrain_polys.append(PackedVector2Array([p0, p1, p2, p3]))
			_cached_terrain_colors.append(c)


func _terrain_color(t_type: int) -> Color:
	match t_type:
		EconomyData.TerrainType.GRASS:
			return Color("1e3a2f")
		EconomyData.TerrainType.FERTILE:
			return Color("365314")
		EconomyData.TerrainType.FOREST:
			return Color("14532d")
		EconomyData.TerrainType.WATER:
			return Color("0c4a6e")
	return Color("1e293b")


func _draw() -> void:
	var outer := _get_outer_octagon()
	var inner := _get_inner_octagon()
	var tab := _get_header_tab()

	# Outer shadow & dark chamfered hull
	var shadow_poly := PackedVector2Array()
	for pt in outer:
		shadow_poly.append(pt + Vector2(2.0, 3.0))
	draw_colored_polygon(shadow_poly, Color(0.0, 0.0, 0.0, 0.45))
	draw_colored_polygon(outer, Color(0.05, 0.08, 0.13, 0.94))
	draw_colored_polygon(inner, Color(0.03, 0.05, 0.09, 0.96))

	# Subtle tactical grid inside inner frame
	_draw_subtle_grid(inner)

	if _world != null:
		var gw := _get_grid_w()
		var gh := _get_grid_h()
		if _cached_terrain_polys.is_empty() or _cached_size != size or _cached_grid_w != gw or _cached_grid_h != gh:
			_rebuild_terrain_cache()

		for i in range(_cached_terrain_polys.size()):
			draw_colored_polygon(_cached_terrain_polys[i], _cached_terrain_colors[i])

		_draw_map_diamond_border(gw, gh)
		_draw_roads()
		_draw_buildings()
		_draw_carriers()
		_draw_soldiers()
		_draw_enemies()
		_draw_camera_viewport(inner)

	# Crisp inner & outer polygonal frames
	var border_col := Color("38bdf8") if _hovered or _dragging else Color(0.24, 0.56, 0.78, 0.85)
	_draw_closed_polyline(inner, Color(0.15, 0.30, 0.44, 0.65), 1.0)
	_draw_closed_polyline(outer, border_col, 1.8)

	# Glowing chamfer corner accents
	_draw_chamfer_accents(outer, Color("38bdf8") if _hovered else Color("0ea5e9"))

	# Angled header tab "MAPA TÁTICO"
	draw_colored_polygon(tab, Color(0.08, 0.14, 0.22, 0.96))
	_draw_closed_polyline(tab, border_col, 1.4)
	var font := ThemeDB.fallback_font
	draw_string(font, Vector2(18.0, 14.0), "MAPA TÁTICO", HORIZONTAL_ALIGNMENT_LEFT, -1.0, 11, Color("e0f2fe"))


func _draw_subtle_grid(inner: PackedVector2Array) -> void:
	var min_x := inner[0].x
	var max_x := inner[2].x
	var min_y := inner[0].y
	var max_y := inner[4].y
	var cx := (min_x + max_x) * 0.5
	var cy := (min_y + max_y) * 0.5
	var grid_col := Color(0.22, 0.42, 0.58, 0.14)
	draw_line(Vector2(cx, min_y + 4.0), Vector2(cx, max_y - 4.0), grid_col, 1.0)
	draw_line(Vector2(min_x + 4.0, cy), Vector2(max_x - 4.0, cy), grid_col, 1.0)


func _draw_map_diamond_border(gw: int, gh: int) -> void:
	var n := world_to_minimap(IsoMath.grid_to_world(Vector2(0.0, 0.0)))
	var e := world_to_minimap(IsoMath.grid_to_world(Vector2(float(gw), 0.0)))
	var s := world_to_minimap(IsoMath.grid_to_world(Vector2(float(gw), float(gh))))
	var w := world_to_minimap(IsoMath.grid_to_world(Vector2(0.0, float(gh))))
	_draw_closed_polyline(PackedVector2Array([n, e, s, w]), Color(0.45, 0.72, 0.88, 0.35), 1.0)


func _draw_roads() -> void:
	if not ("roads" in _world):
		return
	var roads: Dictionary = _world.get("roads")
	var road_col := Color("94a3b8")
	for tile_var in roads.keys():
		if not bool(roads[tile_var]):
			continue
		var tile := tile_var as Vector2i
		var center := world_to_minimap(IsoMath.tile_center_world(tile))
		var r := PackedVector2Array([
			center + Vector2(0.0, -1.6),
			center + Vector2(2.6, 0.0),
			center + Vector2(0.0, 1.6),
			center + Vector2(-2.6, 0.0),
		])
		draw_colored_polygon(r, road_col)


func _draw_buildings() -> void:
	if not ("buildings" in _world):
		return
	var buildings: Array = _world.get("buildings")
	for b_var in buildings:
		if b_var == null or not is_instance_valid(b_var):
			continue
		var b := b_var as Object
		var tile := Vector2i.ZERO
		if "grid_pos" in b:
			tile = b.get("grid_pos")
		var def: Dictionary = b.get("def") if "def" in b else {}
		var col: Color = def.get("accent", def.get("color", Color("e2e8f0")))
		var p := world_to_minimap(IsoMath.tile_center_world(tile))
		var d := PackedVector2Array([
			p + Vector2(0.0, -3.2),
			p + Vector2(4.4, 0.0),
			p + Vector2(0.0, 3.2),
			p + Vector2(-4.4, 0.0),
		])
		draw_colored_polygon(d, col)
		if "is_selected" in b and bool(b.get("is_selected")):
			_draw_closed_polyline(d, Color.WHITE, 1.2)


func _draw_carriers() -> void:
	if not ("carriers" in _world):
		return
	var carriers: Array = _world.get("carriers")
	for c_var in carriers:
		if c_var == null or not is_instance_valid(c_var):
			continue
		var wpos := _entity_world_pos(c_var)
		var p := world_to_minimap(wpos)
		draw_circle(p, 1.4, Color("fbbf24"))


func _draw_soldiers() -> void:
	if not ("soldiers" in _world):
		return
	var soldiers: Array = _world.get("soldiers")
	for s_var in soldiers:
		if s_var == null or not is_instance_valid(s_var):
			continue
		var p := world_to_minimap(_entity_world_pos(s_var))
		var d := PackedVector2Array([
			p + Vector2(0.0, -2.6),
			p + Vector2(2.6, 0.0),
			p + Vector2(0.0, 2.6),
			p + Vector2(-2.6, 0.0),
		])
		draw_colored_polygon(d, Color("22d3ee"))
		if "is_selected" in s_var and bool(s_var.get("is_selected")):
			_draw_closed_polyline(d, Color.WHITE, 1.0)


func _draw_enemies() -> void:
	if not ("enemies" in _world):
		return
	var enemies: Array = _world.get("enemies")
	var pulse := 0.72 + 0.28 * sin(_pulse_time * 7.0)
	var tri_size := 2.6 + 0.9 * pulse
	var col := Color(1.0, 0.22, 0.22, 0.7 + 0.3 * pulse)
	for e_var in enemies:
		if e_var == null or not is_instance_valid(e_var):
			continue
		var p := world_to_minimap(_entity_world_pos(e_var))
		var tri := PackedVector2Array([
			p + Vector2(0.0, -tri_size),
			p + Vector2(tri_size * 0.9, tri_size * 0.75),
			p + Vector2(-tri_size * 0.9, tri_size * 0.75),
		])
		draw_colored_polygon(tri, col)


func _draw_camera_viewport(clip_poly: PackedVector2Array) -> void:
	if _camera == null:
		return
	var vp_size := get_viewport_rect().size
	if vp_size.x <= 0.0 or vp_size.y <= 0.0:
		return
	var half_view := vp_size * 0.5 / _camera.zoom
	var cam_center := _camera.get_screen_center_position()
	var cam_poly := PackedVector2Array([
		world_to_minimap(cam_center + Vector2(-half_view.x, -half_view.y)),
		world_to_minimap(cam_center + Vector2(half_view.x, -half_view.y)),
		world_to_minimap(cam_center + Vector2(half_view.x, half_view.y)),
		world_to_minimap(cam_center + Vector2(-half_view.x, half_view.y)),
	])
	var clipped := _clip_polygon_to_convex(cam_poly, clip_poly)
	if clipped.size() >= 3:
		draw_colored_polygon(clipped, Color(0.85, 0.96, 1.0, 0.08))
		_draw_closed_polyline(clipped, Color(0.92, 0.98, 1.0, 0.88), 1.3)


func _clip_polygon_to_convex(subject: PackedVector2Array, clip: PackedVector2Array) -> PackedVector2Array:
	var output := subject
	var clip_count := clip.size()
	for i in range(clip_count):
		if output.is_empty():
			break
		var cp1 := clip[i]
		var cp2 := clip[(i + 1) % clip_count]
		var edge := cp2 - cp1
		var input := output
		output = PackedVector2Array()
		var s := input[input.size() - 1]
		for e in input:
			var e_inside := edge.cross(e - cp1) >= 0.0
			var s_inside := edge.cross(s - cp1) >= 0.0
			if e_inside:
				if not s_inside:
					output.append(_line_intersect(s, e, cp1, cp2))
				output.append(e)
			elif s_inside:
				output.append(_line_intersect(s, e, cp1, cp2))
			s = e
	return output


func _line_intersect(a: Vector2, b: Vector2, c: Vector2, d: Vector2) -> Vector2:
	var ab := b - a
	var cd := d - c
	var denom := ab.cross(cd)
	if absf(denom) < 0.0001:
		return a
	var t := (c - a).cross(cd) / denom
	return a + ab * t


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
		return IsoMath.tile_center_world(entity.get("grid_tile"))
	if "grid_pos" in entity:
		return IsoMath.tile_center_world(entity.get("grid_pos"))
	return Vector2.ZERO


func _draw_closed_polyline(pts: PackedVector2Array, color: Color, width: float) -> void:
	if pts.size() < 2:
		return
	var closed := pts.duplicate()
	closed.append(pts[0])
	draw_polyline(closed, color, width, true)


func _draw_chamfer_accents(outer: PackedVector2Array, color: Color) -> void:
	if outer.size() < 8:
		return
	# Highlight angled chamfer diagonals for crisp sci-fi cartographic feel
	draw_line(outer[7], outer[0], color, 2.2, true)
	draw_line(outer[1], outer[2], color, 2.2, true)
	draw_line(outer[3], outer[4], color, 2.2, true)
	draw_line(outer[5], outer[6], color, 2.2, true)
