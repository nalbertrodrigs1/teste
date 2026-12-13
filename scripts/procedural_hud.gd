extends CanvasLayer

## (PLANO-0004) HUD procedural mantido temporariamente até a remoção definitiva
## (passo 7 do plano). O HUD ativo agora é scripts/ui/hud.gd (class_name ProceduralHud),
## construído com texturas do kit Forge2D. Esta classe não está mais instanciada.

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


class ChamferPanel extends Control:
	var fill_color := Color(0.05, 0.08, 0.13, 0.90)
	var border_color := Color(0.24, 0.56, 0.78, 0.85)
	var accent_color := Color("38bdf8")
	var chamfer_tl := 14.0
	var chamfer_tr := 14.0
	var chamfer_br := 14.0
	var chamfer_bl := 14.0
	var block_input := true

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_STOP if block_input else Control.MOUSE_FILTER_IGNORE

	func get_polygon() -> PackedVector2Array:
		var w := size.x
		var h := size.y
		return PackedVector2Array([
			Vector2(chamfer_tl, 0.0),
			Vector2(w - chamfer_tr, 0.0),
			Vector2(w, chamfer_tr),
			Vector2(w, h - chamfer_br),
			Vector2(w - chamfer_br, h),
			Vector2(chamfer_bl, h),
			Vector2(0.0, h - chamfer_bl),
			Vector2(0.0, chamfer_tl),
		])

	func _has_point(point: Vector2) -> bool:
		if not block_input:
			return false
		return Geometry2D.is_point_in_polygon(point, get_polygon())

	func _draw() -> void:
		var poly := get_polygon()
		if poly.size() < 3:
			return
		var shadow := PackedVector2Array()
		for pt in poly:
			shadow.append(pt + Vector2(2.0, 3.0))
		draw_colored_polygon(shadow, Color(0.0, 0.0, 0.0, 0.40))
		draw_colored_polygon(poly, fill_color)

		# Subtle diagonal tech stripe near top-left
		if chamfer_tl > 4.0:
			draw_line(Vector2(0.0, chamfer_tl + 8.0), Vector2(chamfer_tl + 8.0, 0.0), Color(accent_color.r, accent_color.g, accent_color.b, 0.25), 1.2, true)

		var closed := poly.duplicate()
		closed.append(poly[0])
		draw_polyline(closed, border_color, 1.5, true)

		# Glowing corner bevel highlights
		draw_line(poly[7], poly[0], accent_color, 2.0, true)
		draw_line(poly[3], poly[4], accent_color, 2.0, true)


class PolygonButton extends Control:
	enum ShapeStyle {
		CHAMFER,
		PARALLELOGRAM_R,
		PARALLELOGRAM_L,
		HEXAGON,
		TRAPEZOID,
	}

	signal pressed()
	signal hover_changed(btn: PolygonButton, hovered: bool)

	var shape_style: ShapeStyle = ShapeStyle.CHAMFER
	var skew_px := 9.0
	var chamfer_px := 8.0
	var label_text := ""
	var sub_text := ""
	var hotkey_text := ""
	var icon_id := ""
	var icon_texture: Texture2D = null
	var accent_color := Color("38bdf8")
	var base_fill := Color(0.07, 0.11, 0.18, 0.90)
	var is_active := false
	var is_disabled := false
	var tooltip_title := ""
	var tooltip_body := ""
	var compact_mode := false

	var _hovered := false
	var _down := false

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_STOP
		mouse_entered.connect(_on_enter)
		mouse_exited.connect(_on_exit)

	func _on_enter() -> void:
		_hovered = true
		queue_redraw()
		hover_changed.emit(self, true)

	func _on_exit() -> void:
		_hovered = false
		_down = false
		queue_redraw()
		hover_changed.emit(self, false)

	func get_polygon() -> PackedVector2Array:
		var w := size.x
		var h := size.y
		match shape_style:
			ShapeStyle.PARALLELOGRAM_R:
				var s := minf(skew_px, w * 0.35)
				return PackedVector2Array([
					Vector2(s, 0.0),
					Vector2(w, 0.0),
					Vector2(w - s, h),
					Vector2(0.0, h),
				])
			ShapeStyle.PARALLELOGRAM_L:
				var s := minf(skew_px, w * 0.35)
				return PackedVector2Array([
					Vector2(0.0, 0.0),
					Vector2(w - s, 0.0),
					Vector2(w, h),
					Vector2(s, h),
				])
			ShapeStyle.HEXAGON:
				var c := minf(chamfer_px, minf(w, h) * 0.32)
				return PackedVector2Array([
					Vector2(c, 0.0),
					Vector2(w - c, 0.0),
					Vector2(w, h * 0.5),
					Vector2(w - c, h),
					Vector2(c, h),
					Vector2(0.0, h * 0.5),
				])
			ShapeStyle.TRAPEZOID:
				var s := minf(skew_px, w * 0.25)
				return PackedVector2Array([
					Vector2(s, 0.0),
					Vector2(w - s, 0.0),
					Vector2(w, h),
					Vector2(0.0, h),
				])
			_:
				var c := minf(chamfer_px, minf(w, h) * 0.35)
				return PackedVector2Array([
					Vector2(c, 0.0),
					Vector2(w - c, 0.0),
					Vector2(w, c),
					Vector2(w, h - c),
					Vector2(w - c, h),
					Vector2(c, h),
					Vector2(0.0, h - c),
					Vector2(0.0, c),
				])

	func _has_point(point: Vector2) -> bool:
		return Geometry2D.is_point_in_polygon(point, get_polygon())

	func _gui_input(event: InputEvent) -> void:
		if is_disabled:
			return
		if event is InputEventMouseButton:
			var mb := event as InputEventMouseButton
			if mb.button_index == MOUSE_BUTTON_LEFT:
				if mb.pressed:
					_down = true
					queue_redraw()
					accept_event()
				else:
					if _down:
						_down = false
						queue_redraw()
						if _has_point(mb.position):
							pressed.emit()
						accept_event()

	func _draw() -> void:
		var poly := get_polygon()
		if poly.size() < 3:
			return
		var fill := base_fill
		var border := Color(accent_color.r, accent_color.g, accent_color.b, 0.55)
		if is_disabled:
			fill = Color(0.06, 0.08, 0.11, 0.65)
			border = Color(0.3, 0.35, 0.42, 0.4)
		elif is_active:
			fill = Color(accent_color.r * 0.26 + 0.06, accent_color.g * 0.26 + 0.08, accent_color.b * 0.26 + 0.12, 0.96)
			border = accent_color
		elif _down:
			fill = Color(accent_color.r * 0.20 + 0.08, accent_color.g * 0.20 + 0.10, accent_color.b * 0.20 + 0.14, 0.96)
			border = accent_color
		elif _hovered:
			fill = Color(accent_color.r * 0.16 + 0.08, accent_color.g * 0.16 + 0.11, accent_color.b * 0.16 + 0.16, 0.95)
			border = accent_color.lightened(0.2)

		draw_colored_polygon(poly, fill)
		var closed := poly.duplicate()
		closed.append(poly[0])
		draw_polyline(closed, border, 2.0 if is_active else 1.3, true)

		var font := ThemeDB.fallback_font
		var text_col := Color(0.55, 0.62, 0.70) if is_disabled else Color("f1f5f9")

		# Dock-style button with icon + hotkey + label + cost
		if icon_id != "" or icon_texture != null:
			var icon_center := Vector2(size.x * 0.5, 22.0)
			if icon_texture != null:
				draw_texture_rect(icon_texture, Rect2(icon_center - Vector2(11.0, 11.0), Vector2(22.0, 22.0)), false)
			else:
				_draw_vector_glyph(icon_center, 9.5, accent_color if not is_disabled else text_col)

			if hotkey_text != "":
				var tag := PackedVector2Array([
					Vector2(chamfer_px * 0.5, 0.0),
					Vector2(chamfer_px * 0.5 + 17.0, 0.0),
					Vector2(chamfer_px * 0.5 + 13.0, 14.0),
					Vector2(chamfer_px * 0.5 - 2.0, 14.0),
				])
				draw_colored_polygon(tag, Color(accent_color.r, accent_color.g, accent_color.b, 0.85 if is_active else 0.30))
				draw_string(font, Vector2(chamfer_px * 0.5 + 3.0, 11.0), hotkey_text, HORIZONTAL_ALIGNMENT_LEFT, -1.0, 10, Color("f8fafc"))

			if label_text != "":
				draw_string(font, Vector2(4.0, size.y - (16.0 if sub_text != "" else 8.0)), label_text, HORIZONTAL_ALIGNMENT_CENTER, size.x - 8.0, 10, text_col)
			if sub_text != "":
				draw_string(font, Vector2(4.0, size.y - 5.0), sub_text, HORIZONTAL_ALIGNMENT_CENTER, size.x - 8.0, 10, Color("fbbf24") if not is_disabled else text_col)
		else:
			# Compact text / pill button
			var fsize := 11 if compact_mode else 12
			var y_pos := size.y * 0.5 + float(fsize) * 0.36
			if sub_text != "":
				y_pos = size.y * 0.44
				draw_string(font, Vector2(6.0, size.y * 0.82), sub_text, HORIZONTAL_ALIGNMENT_CENTER, size.x - 12.0, 10, accent_color.lightened(0.25))
			draw_string(font, Vector2(6.0, y_pos), label_text, HORIZONTAL_ALIGNMENT_CENTER, size.x - 12.0, fsize, text_col)

	func _draw_vector_glyph(c: Vector2, r: float, col: Color) -> void:
		match icon_id:
			"road":
				var p := PackedVector2Array([
					c + Vector2(-r, r * 0.6),
					c + Vector2(-r * 0.25, -r * 0.65),
					c + Vector2(r * 0.55, -r * 0.65),
					c + Vector2(r, r * 0.6),
				])
				draw_colored_polygon(p, Color("94a3b8"))
				draw_line(c + Vector2(-r * 0.05, r * 0.4), c + Vector2(r * 0.15, -r * 0.45), Color("e2e8f0"), 1.5, true)
			"well":
				var drop := PackedVector2Array([
					c + Vector2(0.0, -r),
					c + Vector2(r * 0.7, r * 0.2),
					c + Vector2(0.0, r * 0.85),
					c + Vector2(-r * 0.7, r * 0.2),
				])
				draw_colored_polygon(drop, col)
			"woodcutter":
				draw_line(c + Vector2(-r * 0.6, r * 0.7), c + Vector2(r * 0.5, -r * 0.5), Color("d97706"), 2.4, true)
				var blade := PackedVector2Array([
					c + Vector2(r * 0.0, -r * 0.75),
					c + Vector2(r * 0.75, -r * 0.25),
					c + Vector2(r * 0.25, r * 0.15),
				])
				draw_colored_polygon(blade, Color("cbd5e1"))
			"farm":
				for i in range(-1, 2):
					var ox := float(i) * r * 0.45
					draw_line(c + Vector2(ox, r * 0.75), c + Vector2(ox, -r * 0.75), col, 2.0, true)
					draw_circle(c + Vector2(ox, -r * 0.65), 2.2, Color("fde047"))
			"windmill":
				draw_line(c + Vector2(-r * 0.65, -r * 0.65), c + Vector2(r * 0.65, r * 0.65), Color("f8fafc"), 2.2, true)
				draw_line(c + Vector2(r * 0.65, -r * 0.65), c + Vector2(-r * 0.65, r * 0.65), Color("f8fafc"), 2.2, true)
				draw_circle(c, 2.8, Color("ef4444"))
			"bakery":
				var loaf := PackedVector2Array([
					c + Vector2(-r * 0.8, r * 0.4),
					c + Vector2(-r * 0.55, -r * 0.45),
					c + Vector2(r * 0.55, -r * 0.45),
					c + Vector2(r * 0.8, r * 0.4),
				])
				draw_colored_polygon(loaf, Color("f97316"))
				draw_line(c + Vector2(-r * 0.2, -r * 0.2), c + Vector2(r * 0.0, r * 0.15), Color("fed7aa"), 1.5, true)
			"warehouse":
				var box := PackedVector2Array([
					c + Vector2(0.0, -r * 0.8),
					c + Vector2(r * 0.8, -r * 0.3),
					c + Vector2(r * 0.8, r * 0.55),
					c + Vector2(0.0, r * 0.9),
					c + Vector2(-r * 0.8, r * 0.55),
					c + Vector2(-r * 0.8, -r * 0.3),
				])
				draw_colored_polygon(box, Color("64748b"))
				draw_line(c + Vector2(-r * 0.7, -r * 0.2), c + Vector2(r * 0.7, -r * 0.2), Color("cbd5e1"), 1.5, true)
			"market":
				var roof := PackedVector2Array([
					c + Vector2(-r * 0.85, -r * 0.1),
					c + Vector2(0.0, -r * 0.8),
					c + Vector2(r * 0.85, -r * 0.1),
				])
				draw_colored_polygon(roof, Color("22c55e"))
				draw_circle(c + Vector2(0.0, r * 0.45), r * 0.4, Color("fbbf24"))
			"barracks":
				var shield := PackedVector2Array([
					c + Vector2(-r * 0.65, -r * 0.7),
					c + Vector2(r * 0.65, -r * 0.7),
					c + Vector2(r * 0.65, r * 0.1),
					c + Vector2(0.0, r * 0.85),
					c + Vector2(-r * 0.65, r * 0.1),
				])
				draw_colored_polygon(shield, Color("dc2626"))
				draw_line(c + Vector2(0.0, -r * 0.45), c + Vector2(0.0, r * 0.45), Color("fecaca"), 1.8, true)
			"connect_route":
				draw_circle(c + Vector2(-r * 0.55, r * 0.35), 3.0, Color("38bdf8"))
				draw_circle(c + Vector2(r * 0.55, -r * 0.35), 3.0, Color("22d3ee"))
				draw_line(c + Vector2(-r * 0.45, r * 0.25), c + Vector2(r * 0.45, -r * 0.25), Color("7dd3fc"), 2.0, true)
			"demolish":
				draw_line(c + Vector2(-r * 0.6, -r * 0.6), c + Vector2(r * 0.6, r * 0.6), Color("f87171"), 2.5, true)
				draw_line(c + Vector2(r * 0.6, -r * 0.6), c + Vector2(-r * 0.6, r * 0.6), Color("f87171"), 2.5, true)
			_:
				draw_circle(c, r * 0.55, col)


class AngledBar extends Control:
	var value := 0.0
	var max_value := 1.0
	var fill_color := Color("38bdf8")
	var bg_color := Color(0.08, 0.12, 0.18, 0.92)
	var left_label := ""
	var right_label := ""
	var skew_px := 7.0

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		custom_minimum_size = Vector2(120.0, 18.0)

	func _draw() -> void:
		var w := size.x
		var h := size.y
		var s := minf(skew_px, w * 0.15)
		var bg := PackedVector2Array([
			Vector2(s, 0.0),
			Vector2(w, 0.0),
			Vector2(w - s, h),
			Vector2(0.0, h),
		])
		draw_colored_polygon(bg, bg_color)

		var ratio := clampf(value / maxf(0.0001, max_value), 0.0, 1.0)
		if ratio > 0.005:
			var fw := (w - s) * ratio
			var fill_poly := PackedVector2Array([
				Vector2(s, 1.5),
				Vector2(s + fw, 1.5),
				Vector2(fw, h - 1.5),
				Vector2(0.0, h - 1.5),
			])
			draw_colored_polygon(fill_poly, fill_color)

		var closed := bg.duplicate()
		closed.append(bg[0])
		draw_polyline(closed, Color(fill_color.r, fill_color.g, fill_color.b, 0.55), 1.1, true)

		var font := ThemeDB.fallback_font
		if left_label != "":
			draw_string(font, Vector2(s + 5.0, h - 4.5), left_label, HORIZONTAL_ALIGNMENT_LEFT, w * 0.65, 11, Color("f8fafc"))
		if right_label != "":
			draw_string(font, Vector2(0.0, h - 4.5), right_label, HORIZONTAL_ALIGNMENT_RIGHT, w - s - 4.0, 11, Color("e2e8f0"))


class ResourceStripBadge extends Control:
	var title_text := ""
	var value_text := "0"
	var tag_text := ""
	var accent_color := Color("fbbf24")
	var skew_px := 10.0

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_STOP

	func get_polygon() -> PackedVector2Array:
		var w := size.x
		var h := size.y
		var s := minf(skew_px, w * 0.2)
		return PackedVector2Array([
			Vector2(s, 0.0),
			Vector2(w, 0.0),
			Vector2(w - s, h),
			Vector2(0.0, h),
		])

	func _has_point(point: Vector2) -> bool:
		return Geometry2D.is_point_in_polygon(point, get_polygon())

	func _draw() -> void:
		var poly := get_polygon()
		draw_colored_polygon(poly, Color(0.05, 0.08, 0.13, 0.90))
		# Left accent slash
		var slash := PackedVector2Array([
			poly[0],
			poly[0] + Vector2(4.0, 0.0),
			poly[3] + Vector2(4.0, 0.0),
			poly[3],
		])
		draw_colored_polygon(slash, accent_color)
		var closed := poly.duplicate()
		closed.append(poly[0])
		draw_polyline(closed, Color(accent_color.r, accent_color.g, accent_color.b, 0.65), 1.3, true)

		var font := ThemeDB.fallback_font
		draw_string(font, Vector2(skew_px + 8.0, 14.0), title_text, HORIZONTAL_ALIGNMENT_LEFT, size.x - 20.0, 10, Color("94a3b8"))
		draw_string(font, Vector2(skew_px + 8.0, 31.0), value_text, HORIZONTAL_ALIGNMENT_LEFT, size.x - 20.0, 15, Color("f8fafc"))
		if tag_text != "":
			draw_string(font, Vector2(skew_px + 8.0, 42.0), tag_text, HORIZONTAL_ALIGNMENT_LEFT, size.x - 18.0, 9, accent_color)


class HudToast extends Control:
	var message := ""
	var accent_color := Color("38bdf8")
	var _life := 0.0
	var _max_life := 3.0

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		visible = false

	func show_message(msg: String, col: Color, duration: float = 3.0) -> void:
		message = msg
		accent_color = col
		_life = duration
		_max_life = duration
		visible = true
		queue_redraw()

	func _process(delta: float) -> void:
		if not visible:
			return
		_life -= delta
		if _life <= 0.0:
			visible = false
			return
		queue_redraw()

	func _draw() -> void:
		if not visible or message == "":
			return
		var alpha := clampf(_life / 0.55, 0.0, 1.0)
		var w := size.x
		var h := size.y
		var s := 14.0
		var poly := PackedVector2Array([
			Vector2(s, 0.0),
			Vector2(w - s, 0.0),
			Vector2(w, h * 0.5),
			Vector2(w - s, h),
			Vector2(s, h),
			Vector2(0.0, h * 0.5),
		])
		draw_colored_polygon(poly, Color(0.05, 0.09, 0.15, 0.92 * alpha))
		var closed := poly.duplicate()
		closed.append(poly[0])
		draw_polyline(closed, Color(accent_color.r, accent_color.g, accent_color.b, 0.92 * alpha), 1.6, true)
		var font := ThemeDB.fallback_font
		draw_string(font, Vector2(18.0, h * 0.64), message, HORIZONTAL_ALIGNMENT_CENTER, w - 36.0, 12, Color(0.96, 0.98, 1.0, alpha))


class AngledTooltip extends Control:
	var title_text := ""
	var body_text := ""
	var accent_color := Color("38bdf8")

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		visible = false

	func _draw() -> void:
		if not visible:
			return
		var w := size.x
		var h := size.y
		var c := 10.0
		var poly := PackedVector2Array([
			Vector2(c, 0.0),
			Vector2(w - c, 0.0),
			Vector2(w, c),
			Vector2(w, h - c),
			Vector2(w - c, h),
			Vector2(c, h),
			Vector2(0.0, h - c),
			Vector2(0.0, c),
		])
		draw_colored_polygon(poly, Color(0.04, 0.07, 0.12, 0.95))
		var closed := poly.duplicate()
		closed.append(poly[0])
		draw_polyline(closed, accent_color, 1.5, true)
		var font := ThemeDB.fallback_font
		draw_string(font, Vector2(12.0, 17.0), title_text, HORIZONTAL_ALIGNMENT_LEFT, w - 24.0, 12, Color("f8fafc"))
		draw_string(font, Vector2(12.0, 34.0), body_text, HORIZONTAL_ALIGNMENT_LEFT, w - 24.0, 10, Color("cbd5e1"))


var _world: Node2D = null
var _camera: Camera2D = null

var _selected_building: Object = null
var _selected_soldiers: Array = []
var _active_tool := "select"

# Top-left strip
var _badge_gold: ResourceStripBadge
var _badge_bread: ResourceStripBadge
var _badge_transit: ResourceStripBadge
var _badge_wave: ResourceStripBadge
var _btn_call_wave: PolygonButton
var _speed_buttons: Dictionary = {}

# Top-right minimap + center button
var _minimap: ProceduralMinimap
var _btn_center_cam: PolygonButton
var _badge_army: ResourceStripBadge

# Bottom dock
var _dock_panel: ChamferPanel
var _dock_buttons: Dictionary = {}
var _tooltip: AngledTooltip

# Left inspector
var _inspector_panel: ChamferPanel
var _inspector_close_btn: PolygonButton
var _inspector_hp_bar: AngledBar
var _inspector_cycle_bar: AngledBar
var _inspector_stock_bars: Array[AngledBar] = []
var _inspector_action_buttons: Array[PolygonButton] = []
var _inspector_info_lines: Array[Dictionary] = []
var _inspector_title := ""
var _inspector_subtitle := ""
var _inspector_mode := "none" # "none", "building", "soldiers"

# Soldier inspector buttons
var _btn_select_all_soldiers: PolygonButton
var _btn_stop_soldiers: PolygonButton

# Toast
var _toast: HudToast

var _refresh_accum := 0.0


func _ready() -> void:
	layer = 10
	_build_ui()
	get_viewport().size_changed.connect(_layout_ui)
	_layout_ui()


func setup(world: Node2D, camera: Camera2D) -> void:
	_world = world
	_camera = camera
	if _minimap != null:
		_minimap.setup(world, camera)
	if _world != null:
		if _world.has_signal("economy_changed") and not _world.economy_changed.is_connected(_on_world_changed):
			_world.economy_changed.connect(_on_world_changed)
		if _world.has_signal("toast_requested") and not _world.toast_requested.is_connected(show_toast):
			_world.toast_requested.connect(show_toast)
		if _world.has_signal("building_destroyed") and not _world.building_destroyed.is_connected(_on_building_destroyed):
			_world.building_destroyed.connect(_on_building_destroyed)
		if _world.has_signal("wave_started") and not _world.wave_started.is_connected(_on_wave_started):
			_world.wave_started.connect(_on_wave_started)
		if _world.has_method("get_cached_texture"):
			for tool_id in _dock_buttons.keys():
				var btn: PolygonButton = _dock_buttons[tool_id]
				if btn.icon_texture == null:
					var key := "tile_road" if str(tool_id) == "road" else "bldg_" + str(tool_id)
					var tex_var: Variant = _world.call("get_cached_texture", key)
					if tex_var is Texture2D:
						btn.icon_texture = tex_var as Texture2D
						btn.queue_redraw()
	refresh_all()


func _process(delta: float) -> void:
	_refresh_accum += delta
	if _refresh_accum >= 0.12:
		_refresh_accum = 0.0
		refresh_all()


func _on_world_changed() -> void:
	refresh_all()


func _on_building_destroyed(building: Object) -> void:
	if _selected_building == building:
		_selected_building = null
		_rebuild_inspector()


func _on_wave_started(_wave_num: int, _enemy_count: int) -> void:
	refresh_all()


func show_toast(message: String, color: Color = Color("38bdf8")) -> void:
	if _toast != null:
		_toast.show_message(message, color, 3.2)


func set_active_tool(tool_id: String) -> void:
	_active_tool = tool_id
	for key in _dock_buttons.keys():
		var btn: PolygonButton = _dock_buttons[key]
		btn.is_active = (key == tool_id)
		btn.queue_redraw()


func set_selected_building(building: Object) -> void:
	_selected_building = building
	if building != null:
		_selected_soldiers.clear()
	_rebuild_inspector()


func set_selected_soldiers(soldiers: Array) -> void:
	_selected_soldiers = soldiers.duplicate()
	if not _selected_soldiers.is_empty():
		_selected_building = null
	_rebuild_inspector()


func _build_ui() -> void:
	_build_top_left_strip()
	_build_top_right_minimap()
	_build_bottom_dock()
	_build_inspector()

	_toast = HudToast.new()
	_toast.size = Vector2(380.0, 34.0)
	add_child(_toast)

	_tooltip = AngledTooltip.new()
	_tooltip.size = Vector2(310.0, 46.0)
	add_child(_tooltip)


func _build_top_left_strip() -> void:
	_badge_gold = ResourceStripBadge.new()
	_badge_gold.title_text = "OURO"
	_badge_gold.accent_color = Color("fbbf24")
	_badge_gold.size = Vector2(104.0, 44.0)
	add_child(_badge_gold)

	_badge_bread = ResourceStripBadge.new()
	_badge_bread.title_text = "PÃES VENDIDOS"
	_badge_bread.accent_color = Color("f97316")
	_badge_bread.size = Vector2(118.0, 44.0)
	add_child(_badge_bread)

	_badge_transit = ResourceStripBadge.new()
	_badge_transit.title_text = "EM TRÂNSITO"
	_badge_transit.tag_text = "LOGÍSTICA FÍSICA"
	_badge_transit.accent_color = Color("38bdf8")
	_badge_transit.size = Vector2(138.0, 48.0)
	add_child(_badge_transit)

	_badge_wave = ResourceStripBadge.new()
	_badge_wave.title_text = "ONDA DE COMBATE"
	_badge_wave.accent_color = Color("ef4444")
	_badge_wave.size = Vector2(146.0, 48.0)
	add_child(_badge_wave)

	_btn_call_wave = PolygonButton.new()
	_btn_call_wave.shape_style = PolygonButton.ShapeStyle.PARALLELOGRAM_R
	_btn_call_wave.label_text = "Chamar Onda"
	_btn_call_wave.accent_color = Color("ef4444")
	_btn_call_wave.compact_mode = true
	_btn_call_wave.size = Vector2(104.0, 28.0)
	_btn_call_wave.pressed.connect(func() -> void: wave_call_requested.emit())
	add_child(_btn_call_wave)

	var speeds := [
		{"label": "||", "val": 0.0, "color": Color("f59e0b")},
		{"label": "1x", "val": 1.0, "color": Color("38bdf8")},
		{"label": "2x", "val": 2.0, "color": Color("22d3ee")},
		{"label": "4x", "val": 4.0, "color": Color("a855f7")},
	]
	for sp in speeds:
		var sbtn := PolygonButton.new()
		sbtn.shape_style = PolygonButton.ShapeStyle.PARALLELOGRAM_R
		sbtn.skew_px = 7.0
		sbtn.label_text = str(sp["label"])
		sbtn.accent_color = sp["color"]
		sbtn.compact_mode = true
		sbtn.size = Vector2(44.0, 26.0)
		var speed_val := float(sp["val"])
		sbtn.pressed.connect(_on_speed_button_pressed.bind(speed_val))
		add_child(sbtn)
		_speed_buttons[speed_val] = sbtn


func _build_top_right_minimap() -> void:
	_minimap = ProceduralMinimap.new()
	_minimap.size = Vector2(256.0, 166.0)
	_minimap.pan_requested.connect(func(wpos: Vector2) -> void: minimap_pan_requested.emit(wpos))
	add_child(_minimap)

	_btn_center_cam = PolygonButton.new()
	_btn_center_cam.shape_style = PolygonButton.ShapeStyle.PARALLELOGRAM_L
	_btn_center_cam.label_text = "Centralizar"
	_btn_center_cam.accent_color = Color("38bdf8")
	_btn_center_cam.compact_mode = true
	_btn_center_cam.size = Vector2(104.0, 26.0)
	_btn_center_cam.pressed.connect(func() -> void: center_camera_requested.emit())
	add_child(_btn_center_cam)

	_badge_army = ResourceStripBadge.new()
	_badge_army.title_text = "TROPAS / INIM."
	_badge_army.accent_color = Color("22d3ee")
	_badge_army.size = Vector2(124.0, 42.0)
	add_child(_badge_army)


func _build_bottom_dock() -> void:
	_dock_panel = ChamferPanel.new()
	_dock_panel.chamfer_tl = 18.0
	_dock_panel.chamfer_tr = 18.0
	_dock_panel.chamfer_br = 6.0
	_dock_panel.chamfer_bl = 6.0
	_dock_panel.fill_color = Color(0.04, 0.07, 0.12, 0.88)
	_dock_panel.border_color = Color(0.24, 0.56, 0.78, 0.78)
	add_child(_dock_panel)

	var entries: Array[Dictionary] = []
	entries.append({
		"id": "road",
		"label": "Estrada",
		"hotkey": "1",
		"cost": "%dg" % EconomyData.ROAD_COST,
		"color": Color("94a3b8"),
		"tex": EconomyData.ASSET_PATHS.get("tile_road", ""),
		"tip_title": "Estrada (Tecla 1) — %d Ouro" % EconomyData.ROAD_COST,
		"tip_body": "Acelera carregadores entre edifícios. Arraste para pintar.",
	})

	for b_id in EconomyData.BUILD_ORDER:
		var def: Dictionary = EconomyData.get_building_def(b_id)
		entries.append({
			"id": b_id,
			"label": _short_building_label(b_id),
			"hotkey": str(def.get("hotkey", "")),
			"cost": "%dg" % int(def.get("cost", 0)),
			"color": def.get("accent", Color("38bdf8")),
			"tex": EconomyData.ASSET_PATHS.get("bldg_" + b_id, ""),
			"tip_title": "%s (Tecla %s) — %d Ouro" % [str(def.get("name", b_id)), str(def.get("hotkey", "")), int(def.get("cost", 0))],
			"tip_body": str(def.get("summary", "")),
		})

	entries.append({
		"id": "connect_route",
		"label": "Rota",
		"hotkey": "R",
		"cost": "LINK",
		"color": Color("22d3ee"),
		"tex": "",
		"tip_title": "Conectar Rota Logística (Tecla R)",
		"tip_body": "Clique na origem e depois no destino para transportar bens.",
	})
	entries.append({
		"id": "demolish",
		"label": "Demolir",
		"hotkey": "X",
		"cost": "REM",
		"color": Color("f87171"),
		"tex": "",
		"tip_title": "Demolir Estrutura (Tecla X)",
		"tip_body": "Remove edifício ou estrada selecionada.",
	})

	for idx in range(entries.size()):
		var item: Dictionary = entries[idx]
		var tool_id := str(item["id"])
		var btn := PolygonButton.new()
		btn.shape_style = PolygonButton.ShapeStyle.HEXAGON if (tool_id == "connect_route" or tool_id == "demolish") else PolygonButton.ShapeStyle.CHAMFER
		btn.chamfer_px = 8.0
		btn.label_text = str(item["label"])
		btn.sub_text = str(item["cost"])
		btn.hotkey_text = str(item["hotkey"])
		btn.icon_id = tool_id
		btn.accent_color = item["color"]
		btn.tooltip_title = str(item["tip_title"])
		btn.tooltip_body = str(item["tip_body"])
		btn.size = Vector2(68.0, 62.0)

		var tex_path := str(item["tex"])
		if tex_path != "" and ResourceLoader.exists(tex_path):
			var loaded := load(tex_path)
			if loaded is Texture2D:
				btn.icon_texture = loaded

		btn.pressed.connect(_on_dock_button_pressed.bind(tool_id))
		btn.hover_changed.connect(_on_dock_btn_hover)
		_dock_panel.add_child(btn)
		_dock_buttons[tool_id] = btn


func _on_speed_button_pressed(speed_val: float) -> void:
	speed_requested.emit(speed_val)


func _on_dock_button_pressed(tool_id: String) -> void:
	var next_tool := "select" if _active_tool == tool_id else tool_id
	tool_selected.emit(next_tool)


func _on_inspector_action_pressed(aid: String) -> void:
	if not _is_building_valid(_selected_building):
		return
	match aid:
		"hire":
			hire_carrier_requested.emit(_selected_building)
		"link":
			start_link_requested.emit(_selected_building)
		"clear_links":
			clear_links_requested.emit(_selected_building)
		"pause":
			toggle_pause_requested.emit(_selected_building)
		"demolish":
			demolish_building_requested.emit(_selected_building)


func _short_building_label(b_id: String) -> String:
	match b_id:
		"well": return "Poço"
		"woodcutter": return "Lenheiro"
		"farm": return "Fazenda"
		"windmill": return "Moinho"
		"bakery": return "Padaria"
		"warehouse": return "Armazém"
		"market": return "Mercado"
		"barracks": return "Quartel"
	return b_id.capitalize()


func _on_dock_btn_hover(btn: PolygonButton, hovered: bool) -> void:
	if not hovered:
		_tooltip.visible = false
		return
	_tooltip.title_text = btn.tooltip_title
	_tooltip.body_text = btn.tooltip_body
	_tooltip.accent_color = btn.accent_color
	var vp := get_viewport().get_visible_rect().size
	var global_pos := btn.global_position
	var tx := clampf(global_pos.x + btn.size.x * 0.5 - _tooltip.size.x * 0.5, 12.0, vp.x - _tooltip.size.x - 12.0)
	var ty := maxf(12.0, _dock_panel.position.y - _tooltip.size.y - 8.0)
	_tooltip.position = Vector2(tx, ty)
	_tooltip.visible = true
	_tooltip.queue_redraw()


func _build_inspector() -> void:
	_inspector_panel = ChamferPanel.new()
	_inspector_panel.chamfer_tl = 12.0
	_inspector_panel.chamfer_tr = 20.0
	_inspector_panel.chamfer_br = 12.0
	_inspector_panel.chamfer_bl = 20.0
	_inspector_panel.size = Vector2(288.0, 410.0)
	_inspector_panel.visible = false
	_inspector_panel.draw.connect(_on_inspector_overlay_draw)
	add_child(_inspector_panel)

	_inspector_close_btn = PolygonButton.new()
	_inspector_close_btn.shape_style = PolygonButton.ShapeStyle.HEXAGON
	_inspector_close_btn.chamfer_px = 6.0
	_inspector_close_btn.label_text = "X"
	_inspector_close_btn.accent_color = Color("94a3b8")
	_inspector_close_btn.compact_mode = true
	_inspector_close_btn.size = Vector2(28.0, 22.0)
	_inspector_close_btn.position = Vector2(246.0, 8.0)
	_inspector_close_btn.pressed.connect(func() -> void: clear_selection_requested.emit())
	_inspector_panel.add_child(_inspector_close_btn)

	_inspector_hp_bar = AngledBar.new()
	_inspector_hp_bar.size = Vector2(256.0, 17.0)
	_inspector_hp_bar.position = Vector2(16.0, 52.0)
	_inspector_panel.add_child(_inspector_hp_bar)

	_inspector_cycle_bar = AngledBar.new()
	_inspector_cycle_bar.size = Vector2(256.0, 14.0)
	_inspector_cycle_bar.position = Vector2(16.0, 74.0)
	_inspector_panel.add_child(_inspector_cycle_bar)

	_btn_select_all_soldiers = PolygonButton.new()
	_btn_select_all_soldiers.shape_style = PolygonButton.ShapeStyle.PARALLELOGRAM_R
	_btn_select_all_soldiers.label_text = "Selecionar Todos"
	_btn_select_all_soldiers.accent_color = Color("22d3ee")
	_btn_select_all_soldiers.compact_mode = true
	_btn_select_all_soldiers.size = Vector2(146.0, 30.0)
	_btn_select_all_soldiers.pressed.connect(func() -> void: select_all_soldiers_requested.emit())
	_inspector_panel.add_child(_btn_select_all_soldiers)

	_btn_stop_soldiers = PolygonButton.new()
	_btn_stop_soldiers.shape_style = PolygonButton.ShapeStyle.PARALLELOGRAM_R
	_btn_stop_soldiers.label_text = "Parar"
	_btn_stop_soldiers.accent_color = Color("f59e0b")
	_btn_stop_soldiers.compact_mode = true
	_btn_stop_soldiers.size = Vector2(102.0, 30.0)
	_btn_stop_soldiers.pressed.connect(func() -> void: stop_soldiers_requested.emit())
	_inspector_panel.add_child(_btn_stop_soldiers)


func _layout_ui() -> void:
	var vp := get_viewport().get_visible_rect().size
	if vp.x <= 0.0 or vp.y <= 0.0:
		return

	# Top-left angled strip
	var x := 12.0
	_badge_gold.position = Vector2(x, 10.0)
	x += _badge_gold.size.x - 4.0
	_badge_bread.position = Vector2(x, 10.0)
	x += _badge_bread.size.x - 4.0
	_badge_transit.position = Vector2(x, 10.0)
	x += _badge_transit.size.x - 4.0
	_badge_wave.position = Vector2(x, 10.0)
	_btn_call_wave.position = Vector2(x + 18.0, 62.0)

	# Speed pills tucked just below first badges
	var sx := 18.0
	for s_val in [0.0, 1.0, 2.0, 4.0]:
		var sbtn: PolygonButton = _speed_buttons[s_val]
		sbtn.position = Vector2(sx, 62.0)
		sx += sbtn.size.x + 2.0

	# Top-right minimap
	var mx := vp.x - _minimap.size.x - 12.0
	_minimap.position = Vector2(mx, 10.0)
	_btn_center_cam.position = Vector2(mx + _minimap.size.x - _btn_center_cam.size.x, 182.0)
	_badge_army.position = Vector2(mx, 180.0)

	# Bottom centered angled dock
	var btn_count := _dock_buttons.size()
	var gap := 4.0
	var btn_w := 68.0
	var pad_x := 22.0
	var dock_w := float(btn_count) * btn_w + float(maxi(0, btn_count - 1)) * gap + pad_x * 2.0
	var dock_h := 76.0
	_dock_panel.size = Vector2(dock_w, dock_h)
	_dock_panel.position = Vector2((vp.x - dock_w) * 0.5, vp.y - dock_h - 8.0)

	var ordered_keys: Array[String] = ["road"]
	for b_id in EconomyData.BUILD_ORDER:
		ordered_keys.append(b_id)
	ordered_keys.append("connect_route")
	ordered_keys.append("demolish")

	var bx := pad_x
	for k in ordered_keys:
		if _dock_buttons.has(k):
			var dbtn: PolygonButton = _dock_buttons[k]
			dbtn.position = Vector2(bx, 8.0)
			bx += btn_w + gap

	# Toast top-center
	_toast.position = Vector2((vp.x - _toast.size.x) * 0.5, 16.0)

	# Left inspector
	_inspector_panel.position = Vector2(12.0, maxf(102.0, (vp.y - _inspector_panel.size.y) * 0.45))


func refresh_all() -> void:
	if _world == null:
		return

	var gold_val := int(_world.get("gold")) if "gold" in _world else 0
	var bread_val := int(_world.get("bread_sold_total")) if "bread_sold_total" in _world else 0
	var transit_val := int(_world.call("get_in_transit_count")) if _world.has_method("get_in_transit_count") else 0
	var wave_num := int(_world.get("wave_number")) if "wave_number" in _world else 0
	var wave_timer := float(_world.get("wave_timer")) if "wave_timer" in _world else 0.0
	var sim_speed := float(_world.get("sim_speed")) if "sim_speed" in _world else 1.0

	var soldiers_arr: Array = _world.get("soldiers") if "soldiers" in _world else []
	var enemies_arr: Array = _world.get("enemies") if "enemies" in _world else []
	var enemy_count := 0
	for e in enemies_arr:
		if e != null and is_instance_valid(e):
			enemy_count += 1
	var soldier_count := 0
	for s in soldiers_arr:
		if s != null and is_instance_valid(s):
			soldier_count += 1

	_badge_gold.value_text = str(gold_val)
	_badge_gold.queue_redraw()

	_badge_bread.value_text = str(bread_val)
	_badge_bread.queue_redraw()

	_badge_transit.value_text = str(transit_val)
	_badge_transit.queue_redraw()

	_badge_wave.value_text = "Onda #%d" % wave_num
	if enemy_count > 0:
		_badge_wave.tag_text = "ALERTA: %d INIMIGOS" % enemy_count
		_badge_wave.accent_color = Color("ef4444")
	else:
		_badge_wave.tag_text = "Próx. em %ds" % int(ceil(maxf(0.0, wave_timer)))
		_badge_wave.accent_color = Color("f59e0b")
	_badge_wave.queue_redraw()

	_badge_army.value_text = "%d / %d" % [soldier_count, enemy_count]
	_badge_army.accent_color = Color("ef4444") if enemy_count > 0 else Color("22d3ee")
	_badge_army.queue_redraw()

	for s_val in _speed_buttons.keys():
		var sbtn: PolygonButton = _speed_buttons[s_val]
		sbtn.is_active = is_equal_approx(float(s_val), sim_speed)
		sbtn.queue_redraw()

	# Update build button affordability hints
	for b_id in EconomyData.BUILD_ORDER:
		if _dock_buttons.has(b_id):
			var def: Dictionary = EconomyData.get_building_def(b_id)
			var cost := int(def.get("cost", 0))
			var btn: PolygonButton = _dock_buttons[b_id]
			btn.is_disabled = gold_val < cost
			btn.queue_redraw()
	if _dock_buttons.has("road"):
		var rbtn: PolygonButton = _dock_buttons["road"]
		rbtn.is_disabled = gold_val < EconomyData.ROAD_COST
		rbtn.queue_redraw()

	# Refresh live inspector data if visible
	if _inspector_mode == "building":
		if not _is_building_valid(_selected_building):
			_selected_building = null
			_rebuild_inspector()
		else:
			_update_building_inspector_live()
	elif _inspector_mode == "soldiers":
		_prune_dead_soldiers()
		if _selected_soldiers.is_empty():
			_rebuild_inspector()
		else:
			_update_soldiers_inspector_live()


func _is_building_valid(b: Object) -> bool:
	if b == null or not is_instance_valid(b):
		return false
	if _world != null and "buildings" in _world:
		var list: Array = _world.get("buildings")
		return b in list
	return true


func _prune_dead_soldiers() -> void:
	var alive: Array = []
	var world_soldiers: Array = _world.get("soldiers") if (_world != null and "soldiers" in _world) else []
	for s in _selected_soldiers:
		if s != null and is_instance_valid(s) and (world_soldiers.is_empty() or (s in world_soldiers)):
			alive.append(s)
	_selected_soldiers = alive


func _clear_dynamic_inspector_nodes() -> void:
	for bar in _inspector_stock_bars:
		if is_instance_valid(bar):
			bar.queue_free()
	_inspector_stock_bars.clear()

	for btn in _inspector_action_buttons:
		if is_instance_valid(btn):
			btn.queue_free()
	_inspector_action_buttons.clear()
	_inspector_info_lines.clear()


func _rebuild_inspector() -> void:
	_clear_dynamic_inspector_nodes()

	if _is_building_valid(_selected_building):
		_inspector_mode = "building"
		_inspector_panel.visible = true
		_btn_select_all_soldiers.visible = false
		_btn_stop_soldiers.visible = false
		_inspector_hp_bar.visible = true
		_inspector_cycle_bar.visible = true
		_build_building_inspector_controls()
		_update_building_inspector_live()
	elif not _selected_soldiers.is_empty():
		_inspector_mode = "soldiers"
		_inspector_panel.visible = true
		_btn_select_all_soldiers.visible = true
		_btn_stop_soldiers.visible = true
		_inspector_hp_bar.visible = true
		_inspector_cycle_bar.visible = false
		_update_soldiers_inspector_live()
	else:
		_inspector_mode = "none"
		_inspector_panel.visible = false

	_layout_ui()
	_inspector_panel.queue_redraw()


func _build_building_inspector_controls() -> void:
	var b := _selected_building
	var def: Dictionary = b.get("def") if "def" in b else {}
	var accent: Color = def.get("accent", Color("38bdf8"))
	_inspector_panel.accent_color = accent
	_inspector_panel.border_color = Color(accent.r, accent.g, accent.b, 0.8)

	# Stock bars for inputs + outputs + warehouse
	var bar_y := 112.0
	var inputs: Dictionary = def.get("inputs", {})
	var outputs: Dictionary = def.get("outputs", {})
	var is_wh := bool(def.get("is_warehouse", false))

	if is_wh:
		for item_id in EconomyData.ITEMS.keys():
			var bar := AngledBar.new()
			bar.size = Vector2(256.0, 15.0)
			bar.position = Vector2(16.0, bar_y)
			bar.fill_color = EconomyData.get_item_color(str(item_id))
			bar.set_meta("stock_kind", "warehouse")
			bar.set_meta("item_id", str(item_id))
			_inspector_panel.add_child(bar)
			_inspector_stock_bars.append(bar)
			bar_y += 18.0
	else:
		for item_id in inputs.keys():
			var bar := AngledBar.new()
			bar.size = Vector2(256.0, 15.0)
			bar.position = Vector2(16.0, bar_y)
			bar.fill_color = EconomyData.get_item_color(str(item_id))
			bar.set_meta("stock_kind", "input")
			bar.set_meta("item_id", str(item_id))
			_inspector_panel.add_child(bar)
			_inspector_stock_bars.append(bar)
			bar_y += 18.0

		for item_id in outputs.keys():
			var bar := AngledBar.new()
			bar.size = Vector2(256.0, 15.0)
			bar.position = Vector2(16.0, bar_y)
			bar.fill_color = EconomyData.get_item_color(str(item_id))
			bar.set_meta("stock_kind", "output")
			bar.set_meta("item_id", str(item_id))
			_inspector_panel.add_child(bar)
			_inspector_stock_bars.append(bar)
			bar_y += 18.0

	# Action buttons below info section (computed dynamically in update)
	var actions := [
		{"id": "hire", "label": "+ Carregador (%dg)" % EconomyData.CARRIER_HIRE_COST, "color": Color("fbbf24"), "w": 152.0},
		{"id": "link", "label": "Conectar Rota", "color": Color("22d3ee"), "w": 100.0},
		{"id": "clear_links", "label": "Limpar Rotas", "color": Color("94a3b8"), "w": 102.0},
		{"id": "pause", "label": "Pausar", "color": Color("f59e0b"), "w": 76.0},
		{"id": "demolish", "label": "Demolir", "color": Color("ef4444"), "w": 70.0},
	]
	for act in actions:
		var abtn := PolygonButton.new()
		abtn.shape_style = PolygonButton.ShapeStyle.PARALLELOGRAM_R
		abtn.skew_px = 6.0
		abtn.label_text = str(act["label"])
		abtn.accent_color = act["color"]
		abtn.compact_mode = true
		abtn.size = Vector2(float(act["w"]), 26.0)
		var aid := str(act["id"])
		abtn.set_meta("action_id", aid)
		abtn.pressed.connect(_on_inspector_action_pressed.bind(aid))
		_inspector_panel.add_child(abtn)
		_inspector_action_buttons.append(abtn)


func _update_building_inspector_live() -> void:
	var b := _selected_building
	var def: Dictionary = b.get("def") if "def" in b else {}
	var b_name := str(def.get("name", b.get("building_type") if "building_type" in b else "Edifício"))
	var gpos: Vector2i = b.get("grid_pos") if "grid_pos" in b else Vector2i.ZERO
	_inspector_title = b_name.to_upper()
	_inspector_subtitle = "Setor (%d, %d) • %s" % [gpos.x, gpos.y, str(def.get("summary", ""))]

	var hp := float(b.get("hp")) if "hp" in b else 100.0
	var max_hp := float(b.get("max_hp")) if "max_hp" in b else 100.0
	_inspector_hp_bar.value = hp
	_inspector_hp_bar.max_value = max_hp
	_inspector_hp_bar.fill_color = Color("22c55e") if hp > max_hp * 0.45 else Color("ef4444")
	_inspector_hp_bar.left_label = "INTEGRIDADE"
	_inspector_hp_bar.right_label = "%d / %d" % [int(ceil(hp)), int(max_hp)]
	_inspector_hp_bar.queue_redraw()

	var cyc := float(b.get("cycle_progress")) if "cycle_progress" in b else 0.0
	var status_txt := str(b.get("status_text")) if "status_text" in b else ""
	var is_paused := bool(b.get("is_paused")) if "is_paused" in b else false
	_inspector_cycle_bar.value = cyc
	_inspector_cycle_bar.max_value = 1.0
	_inspector_cycle_bar.fill_color = Color("f59e0b") if is_paused else def.get("accent", Color("38bdf8"))
	_inspector_cycle_bar.left_label = "PAUSADO" if is_paused else status_txt
	_inspector_cycle_bar.right_label = "%d%%" % int(clampf(cyc, 0.0, 1.0) * 100.0)
	_inspector_cycle_bar.queue_redraw()

	var in_stock: Dictionary = b.get("input_stock") if "input_stock" in b else {}
	var out_stock: Dictionary = b.get("output_stock") if "output_stock" in b else {}
	var in_cap := int(def.get("input_cap", 10))
	var out_cap := int(def.get("output_cap", 10))

	for bar in _inspector_stock_bars:
		var kind := str(bar.get_meta("stock_kind"))
		var item_id := str(bar.get_meta("item_id"))
		var item_name := EconomyData.get_item_name(item_id)
		if kind == "input":
			var amt := int(in_stock.get(item_id, 0))
			bar.value = float(amt)
			bar.max_value = float(maxi(1, in_cap))
			bar.left_label = "IN: %s" % item_name
			bar.right_label = "%d/%d" % [amt, in_cap]
		elif kind == "output":
			var amt := int(out_stock.get(item_id, 0))
			bar.value = float(amt)
			bar.max_value = float(maxi(1, out_cap))
			bar.left_label = "OUT: %s" % item_name
			bar.right_label = "%d/%d" % [amt, out_cap]
		else:
			var amt := int(in_stock.get(item_id, 0)) + int(out_stock.get(item_id, 0))
			var cap := maxi(1, in_cap)
			bar.value = float(amt)
			bar.max_value = float(cap)
			bar.left_label = item_name
			bar.right_label = "%d/%d" % [amt, cap]
		bar.queue_redraw()

	var y_cursor := 114.0 + float(_inspector_stock_bars.size()) * 18.0 + 6.0
	_inspector_info_lines.clear()

	# Carriers section
	var carriers: Array = b.get("carriers") if "carriers" in b else []
	_inspector_info_lines.append({"y": y_cursor, "text": "CARREGADORES (%d)" % carriers.size(), "color": Color("38bdf8"), "size": 10})
	y_cursor += 15.0
	if carriers.is_empty():
		_inspector_info_lines.append({"y": y_cursor, "text": "  Nenhum carregador alocado", "color": Color("64748b"), "size": 10})
		y_cursor += 14.0
	else:
		var max_show := mini(3, carriers.size())
		for i in range(max_show):
			var c_obj: Object = carriers[i]
			var task_str := _describe_carrier_task(c_obj)
			_inspector_info_lines.append({"y": y_cursor, "text": "  #%d %s" % [i + 1, task_str], "color": Color("e2e8f0"), "size": 10})
			y_cursor += 13.0
		if carriers.size() > max_show:
			_inspector_info_lines.append({"y": y_cursor, "text": "  +%d outros..." % (carriers.size() - max_show), "color": Color("94a3b8"), "size": 10})
			y_cursor += 13.0

	# Linked targets section
	y_cursor += 4.0
	var targets: Array = b.get("supply_targets") if "supply_targets" in b else []
	_inspector_info_lines.append({"y": y_cursor, "text": "DESTINOS CONECTADOS (%d)" % targets.size(), "color": Color("22d3ee"), "size": 10})
	y_cursor += 15.0
	if targets.is_empty():
		_inspector_info_lines.append({"y": y_cursor, "text": "  Sem rotas (use Conectar Rota)", "color": Color("64748b"), "size": 10})
		y_cursor += 14.0
	else:
		var max_t := mini(3, targets.size())
		for i in range(max_t):
			var tgt: Object = targets[i]
			if tgt != null and is_instance_valid(tgt):
				var tdef: Dictionary = tgt.get("def") if "def" in tgt else {}
				var tpos: Vector2i = tgt.get("grid_pos") if "grid_pos" in tgt else Vector2i.ZERO
				_inspector_info_lines.append({"y": y_cursor, "text": "  -> %s (%d,%d)" % [str(tdef.get("name", "Destino")), tpos.x, tpos.y], "color": Color("cbd5e1"), "size": 10})
				y_cursor += 13.0

	# Position action buttons cleanly
	y_cursor += 8.0
	var gold_val := int(_world.get("gold")) if (_world != null and "gold" in _world) else 0
	var row1_x := 16.0
	var row2_x := 16.0
	for abtn in _inspector_action_buttons:
		var aid := str(abtn.get_meta("action_id"))
		if aid == "hire":
			abtn.position = Vector2(row1_x, y_cursor)
			abtn.is_disabled = gold_val < EconomyData.CARRIER_HIRE_COST
			row1_x += abtn.size.x + 6.0
		elif aid == "link":
			abtn.position = Vector2(row1_x, y_cursor)
		elif aid == "clear_links":
			abtn.position = Vector2(row2_x, y_cursor + 32.0)
			abtn.is_disabled = targets.is_empty()
			row2_x += abtn.size.x + 5.0
		elif aid == "pause":
			abtn.position = Vector2(row2_x, y_cursor + 32.0)
			abtn.label_text = "Retomar" if is_paused else "Pausar"
			row2_x += abtn.size.x + 5.0
		elif aid == "demolish":
			abtn.position = Vector2(row2_x, y_cursor + 32.0)
		abtn.queue_redraw()

	_inspector_panel.size = Vector2(288.0, maxf(230.0, y_cursor + 70.0))
	_inspector_panel.queue_redraw()


func _describe_carrier_task(c: Object) -> String:
	if c == null or not is_instance_valid(c):
		return "Indisponível"
	for prop in ["task_text", "status_text"]:
		if prop in c:
			var val := str(c.get(prop))
			if val != "":
				return val
	var item_id := ""
	var amt := 0
	if "carrying_item" in c:
		item_id = str(c.get("carrying_item"))
	elif "cargo_item" in c:
		item_id = str(c.get("cargo_item"))
	if "carrying_amount" in c:
		amt = int(c.get("carrying_amount"))
	elif "cargo_amount" in c:
		amt = int(c.get("cargo_amount"))
	elif "cargo_count" in c:
		amt = int(c.get("cargo_count"))
	if item_id != "" and amt > 0:
		return "Levando %dx %s" % [amt, EconomyData.get_item_name(item_id)]
	if "state" in c:
		return "Estado: %s" % str(c.get("state"))
	return "Ocioso na rota"


func _update_soldiers_inspector_live() -> void:
	var count := _selected_soldiers.size()
	var total_hp := 0.0
	var total_max := 0.0
	for s in _selected_soldiers:
		if s == null or not is_instance_valid(s):
			continue
		total_hp += float(s.get("hp")) if "hp" in s else 0.0
		total_max += float(s.get("max_hp")) if "max_hp" in s else 100.0

	var avg_hp := total_hp / float(maxi(1, count))
	var avg_max := total_max / float(maxi(1, count))

	_inspector_panel.accent_color = Color("22d3ee")
	_inspector_panel.border_color = Color("22d3ee")
	_inspector_title = "ESQUADRÃO TÁTICO"
	_inspector_subtitle = "%d Soldado(s) selecionado(s)" % count

	_inspector_hp_bar.value = avg_hp
	_inspector_hp_bar.max_value = maxf(1.0, avg_max)
	_inspector_hp_bar.fill_color = Color("22d3ee")
	_inspector_hp_bar.left_label = "HP MÉDIO"
	_inspector_hp_bar.right_label = "%d / %d" % [int(ceil(avg_hp)), int(avg_max)]
	_inspector_hp_bar.queue_redraw()

	_inspector_info_lines.clear()
	_inspector_info_lines.append({"y": 92.0, "text": "COMANDOS TÁTICOS", "color": Color("38bdf8"), "size": 10})
	_inspector_info_lines.append({"y": 108.0, "text": "Botão Direito: Mover / Atacar", "color": Color("e2e8f0"), "size": 11})
	_inspector_info_lines.append({"y": 124.0, "text": "Arraste Caixa: Selecionar grupo", "color": Color("94a3b8"), "size": 10})

	_btn_select_all_soldiers.position = Vector2(16.0, 140.0)
	_btn_stop_soldiers.position = Vector2(168.0, 140.0)
	_inspector_panel.size = Vector2(288.0, 184.0)
	_inspector_panel.queue_redraw()


func _on_inspector_overlay_draw() -> void:
	if _inspector_mode == "none":
		return
	var font := ThemeDB.fallback_font
	_inspector_panel.draw_string(font, Vector2(16.0, 23.0), _inspector_title, HORIZONTAL_ALIGNMENT_LEFT, 224.0, 13, Color("f8fafc"))
	_inspector_panel.draw_string(font, Vector2(16.0, 39.0), _inspector_subtitle, HORIZONTAL_ALIGNMENT_LEFT, 256.0, 10, Color("94a3b8"))

	if _inspector_mode == "building" and not _inspector_stock_bars.is_empty():
		_inspector_panel.draw_string(font, Vector2(16.0, 104.0), "ESTOQUE LOCAL DO EDIFÍCIO", HORIZONTAL_ALIGNMENT_LEFT, 256.0, 10, Color("cbd5e1"))

	for line in _inspector_info_lines:
		_inspector_panel.draw_string(
			font,
			Vector2(16.0, float(line["y"])),
			str(line["text"]),
			HORIZONTAL_ALIGNMENT_LEFT,
			256.0,
			int(line["size"]),
			line["color"]
		)
