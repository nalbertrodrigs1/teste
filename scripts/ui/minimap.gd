class_name ProceduralMinimap
extends Control

## Minimapa da fase 1: moldura do kit Forge2D + fundo estático pré-renderizado.
## Nunca redesenha todo frame (_process vazio). O conteúdo só é atualizado por
## mudança e no máximo a cada 10 Hz via _tick. Mantém o sinal pan_requested
## usado pelo HUD.

signal pan_requested(world_pos: Vector2)

const HEADER_HEIGHT := 22.0
const CHAMFER := 18.0
const INNER_PAD := 10.0
const TICK_INTERVAL := 0.1   # 10 Hz, nunca 60 Hz

var _world: Node2D = null
var _camera: Camera2D = null
var _dragging := false
var _hovered := false
var _tick_accum := 0.0

# Cache de projeção/terreno (estático: só se reconstrói quando o mundo muda).
var _proj: Dictionary = null
var _terrain_img: Image = null
var _terrain_tex: Texture2D = null
var _cached_grid_w := 0
var _cached_grid_h := 0
var _cached_size := Vector2.ZERO

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	custom_minimum_size = Vector2(160.0, 120.0)  # tamanho da moldura do kit
	mouse_entered.connect(_on_mouse_entered)
	mouse_exited.connect(_on_mouse_exited)
	resized.connect(_invalidate_cache)
	set_process(true)  # ligado, mas _tick só dispara a 10 Hz (TICK_INTERVAL)

func setup(world: Node2D, camera: Camera2D) -> void:
	_world = world
	_camera = camera
	_invalidate_cache()
	_queue_redraw()

func _invalidate_cache() -> void:
	_proj = null
	_terrain_img = null
	_terrain_tex = null
	_cached_grid_w = 0
	_cached_grid_h = 0
	_cached_size = Vector2.ZERO


func _get_grid_w() -> int:
	if _world != null and "GRID_W" in _world:
		return int(_world.get("GRID_W"))
	return 24


func _get_grid_h() -> int:
	if _world != null and "GRID_H" in _world:
		return int(_world.get("GRID_H"))
	return 24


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
	var p: Dictionary = _get_projection_params()
	return (p["map_center"] as Vector2) + (world_pos - (p["world_center"] as Vector2)) * float(p["scale"])


func minimap_to_world(mini_pos: Vector2) -> Vector2:
	var p: Dictionary = _get_projection_params()
	return (p["world_center"] as Vector2) + (mini_pos - (p["map_center"] as Vector2)) / float(p["scale"])


func _ensure_projection() -> void:
	if _proj != null:
		return
	if _world == null:
		return
	var gw: int = _get_grid_w()
	var gh: int = _get_grid_h()
	if _cached_size != size or _cached_grid_w != gw or _cached_grid_h != gh:
		_rebuild_terrain_cache()
	_proj = _get_projection_params()


func _rebuild_terrain_cache() -> void:
	# Reconstrói o terreno estático como uma Image (fundo pré-renderizado).
	# Só chama quando o mundo ou o tamanho mudam (não a cada frame).
	var gw: int = _get_grid_w()
	var gh: int = _get_grid_h()
	if _world == null or not ("terrain" in _world):
		return
	var terrain: Array = _world.get("terrain")
	if terrain.is_empty():
		return

	var p: Dictionary = _get_projection_params()
	var world_center: Vector2 = proj["world_center"] as Vector2
	var map_center: Vector2 = proj["map_center"] as Vector2
	var scale: float = float(proj["scale"])

	var min_x := 1e9
	var max_x := -1e9
	var min_y := 1e9
	var max_y := -1e9
	var cells: Array[Dictionary] = []
	for y in range(gh):
		if y >= terrain.size():
			break
		var row: Array = terrain[y]
		for x in range(gw):
			if x >= row.size():
				break
			var t_type := int(row[x])
			var col := _terrain_color(t_type)
			var p0 := IsoMath.grid_to_world(Vector2(float(x), float(y)))
			var p1 := IsoMath.grid_to_world(Vector2(float(x + 1), float(y)))
			var p2 := IsoMath.grid_to_world(Vector2(float(x + 1), float(y + 1)))
			var p3 := IsoMath.grid_to_world(Vector2(float(x), float(y + 1)))
			var q0 := map_center + (p0 - world_center) * scale
			var q1 := map_center + (p1 - world_center) * scale
			var q2 := map_center + (p2 - world_center) * scale
			var q3 := map_center + (p3 - world_center) * scale
			for q in [q0, q1, q2, q3]:
				min_x = mini(min_x, q.x)
				max_x = maxi(max_x, q.x)
				min_y = mini(min_y, q.y)
				max_y = maxi(max_y, q.y)
			cells.append({
				"pts": [q0, q1, q2, q3],
				"col": col,
			})

	var canvas_w := maxi(4, int(ceil(max_x - min_x)))
	var canvas_h := maxi(4, int(ceil(max_y - min_y)))
	var ox := min_x
	var oy := min_y
	var img := Image.create_empty(canvas_w, canvas_h, false, Image.FORMAT_RGBA8)
	var bg := Color("#1e293b")
	for yy in range(canvas_h):
		for xx in range(canvas_w):
			img.set_pixel(xx, yy, bg)
	for c in cells:
		var pts: Array = c["pts"] as Array
		var col: Color = c["col"] as Color
		_fill_poly_img(img, pts, ox, oy, col)

	_terrain_img = img
	_terrain_tex = ImageTexture.create_from_image(img)
	_cached_grid_w = gw
	_cached_grid_h = gh
	_cached_size = size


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


func _fill_poly_img(img: Image, pts: Array, ox: float, oy: float, col: Color) -> void:
	if pts.size() < 3:
		return
	var min_y := 999999
	var max_y := -999999
	for p in pts:
		min_y = mini(min_y, int(floor(p.y)))
		max_y = maxi(max_y, int(ceil(p.y)))
	min_y = maxi(min_y, 0)
	max_y = mini(max_y, img.get_height() - 1)

	var n := pts.size()
	for y in range(min_y, max_y + 1):
		var py := float(y) + 0.5
		var nodes: Array[float] = []
		for i in range(n):
			var p1: Vector2 = pts[i]
			var p2: Vector2 = pts[(i + 1) % n]
			if (p1.y <= py and p2.y > py) or (p2.y <= py and p1.y > py):
				var ix := p1.x + (py - p1.y) / (p2.y - p1.y) * (p2.x - p1.x)
				nodes.append(ix)
		nodes.sort()
		var idx := 0
		while idx + 1 < nodes.size():
			var x_start := int(ceil(nodes[idx] - 0.5))
			var x_end := int(floor(nodes[idx + 1] - 0.5))
			for x in range(x_start, x_end + 1):
				img.set_pixel(int(x - ox), int(y - oy), col)
			idx += 2


func _outer_octagon() -> PackedVector2Array:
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


func _inner_octagon(inset: float = 5.0) -> PackedVector2Array:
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


func _header_tab() -> PackedVector2Array:
	var tab_w := minf(142.0, size.x * 0.62)
	return PackedVector2Array([
		Vector2(14.0, 0.0),
		Vector2(tab_w - 14.0, 0.0),
		Vector2(tab_w, HEADER_HEIGHT - 4.0),
		Vector2(2.0, HEADER_HEIGHT - 4.0),
	])


func _draw_closed_polyline(pts: PackedVector2Array, color: Color, width: float) -> void:
	if pts.size() < 2:
		return
	var closed := pts.duplicate()
	closed.append(pts[0])
	draw_polyline(closed, color, width, true)


func _process(delta: float) -> void:
	# Atualização limitada a 10 Hz (nunca 60 Hz). O desenho do terreno é
	# estático; só reposicionamos marcadores leves quando algo muda.
	_tick_accum += delta
	if _tick_accum >= TICK_INTERVAL:
		_tick_accum = 0.0
		if _world != null:
			_queue_redraw()


func _draw() -> void:
	var outer := _outer_octagon()
	var inner := _inner_octagon()
	var tab := _header_tab()

	# Moldura do kit (painel minimapa pré-renderizado) como fundo estático.
	if _terrain_tex != null:
		var tx := _terrain_tex.get_width()
		var ty := _terrain_tex.get_height()
		var ix := (size.x - tx) * 0.5
		var iy := HEADER_HEIGHT + (size.y - HEADER_HEIGHT - ty) * 0.5
		draw_texture_rect(_terrain_tex, Rect2(ix, iy, tx, ty), false)

	# Sombra externa e casca chamferada escura.
	var shadow_poly := PackedVector2Array()
	for pt in outer:
		shadow_poly.append(pt + Vector2(2.0, 3.0))
	draw_colored_polygon(shadow_poly, Color(0.0, 0.0, 0.0, 0.45))
	draw_colored_polygon(outer, Color(0.05, 0.08, 0.13, 0.94))
	draw_colored_polygon(inner, Color(0.03, 0.05, 0.09, 0.96))

	# Grade sutil dentro do frame interno.
	var cx := inner[0].x + (inner[2].x - inner[0].x) * 0.5
	var cy := inner[0].y + (inner[4].y - inner[0].y) * 0.5
	var grid_col := Color(0.22, 0.42, 0.58, 0.14)
	draw_line(Vector2(cx, inner[0].y + 4.0), Vector2(cx, inner[4].y - 4.0), grid_col, 1.0)
	draw_line(Vector2(inner[0].x + 4.0, cy), Vector2(inner[2].x - 4.0, cy), grid_col, 1.0)

	if _world != null:
		_ensure_projection()
		var gw := _get_grid_w()
		var gh := _get_grid_h()
		var n := world_to_minimap(IsoMath.grid_to_world(Vector2(0.0, 0.0)))
		var e := world_to_minimap(IsoMath.grid_to_world(Vector2(float(gw), 0.0)))
		var s := world_to_minimap(IsoMath.grid_to_world(Vector2(float(gw), float(gh))))
		var w := world_to_minimap(IsoMath.grid_to_world(Vector2(0.0, float(gh))))
		_draw_closed_polyline(PackedVector2Array([n, e, s, w]), Color(0.45, 0.72, 0.88, 0.35), 1.0)
		_draw_roads()
		_draw_buildings()
		_draw_carriers()
		_draw_soldiers()
		_draw_enemies()
		if _camera != null:
			var vp_size: Vector2 = get_viewport().get_rect().size
			if vp_size.x > 0.0 and vp_size.y > 0.0:
				var half_view := vp_size * 0.5 / _camera.zoom
				var cam_center := _camera.get_screen_center_position()
				var cam_poly := PackedVector2Array([
					world_to_minimap(cam_center + Vector2(-half_view.x, -half_view.y)),
					world_to_minimap(cam_center + Vector2(half_view.x, -half_view.y)),
					world_to_minimap(cam_center + Vector2(half_view.x, half_view.y)),
					world_to_minimap(cam_center + Vector2(-half_view.x, half_view.y)),
				])
				var clipped := _clip_polygon_to_convex(cam_poly, inner)
				if clipped.size() >= 3:
					draw_colored_polygon(clipped, Color(0.85, 0.96, 1.0, 0.08))
					_draw_closed_polyline(clipped, Color(0.92, 0.98, 1.0, 0.88), 1.3)

	var border_col := Color("38bdf8") if (_hovered or _dragging) else Color(0.24, 0.56, 0.78, 0.85)
	_draw_closed_polyline(inner, Color(0.15, 0.30, 0.44, 0.65), 1.0)
	_draw_closed_polyline(outer, border_col, 1.8)

	draw_colored_polygon(tab, Color(0.08, 0.14, 0.22, 0.96))
	_draw_closed_polyline(tab, border_col, 1.4)
	var font := ThemeDB.fallback_font
	draw_string(font, Vector2(18.0, 14.0), "MAPA", HORIZONTAL_ALIGNMENT_LEFT, -1.0, 11, Color("e0f2fe"))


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
	for e_var in enemies:
		if e_var == null or not is_instance_valid(e_var):
			continue
		var p := world_to_minimap(_entity_world_pos(e_var))
		var tri := PackedVector2Array([
			p + Vector2(0.0, -2.6),
			p + Vector2(2.6, 0.0),
			p + Vector2(-2.6, 0.0),
		])
		draw_colored_polygon(tri, Color(1.0, 0.22, 0.22, 0.8))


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


func _gui_input(event: InputEvent) -> void:
	if _world == null:
		return
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT:
			if mb.pressed:
				if Geometry2D.is_point_in_polygon(mb.position, _outer_octagon()) \
						or Geometry2D.is_point_in_polygon(mb.position, _header_tab()):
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
	var gw: int = _get_grid_w()
	var gh: int = _get_grid_h()
	var g := IsoMath.world_to_grid(target_world)
	g.x = clampf(g.x, 0.5, float(gw) - 0.5)
	g.y = clampf(g.y, 0.5, float(gh) - 0.5)
	pan_requested.emit(IsoMath.grid_to_world(g))


func _on_mouse_entered() -> void:
	_hovered = True
	_queue_redraw()


func _on_mouse_exited() -> void:
	_hovered = False
	_queue_redraw()
