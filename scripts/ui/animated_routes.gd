extends Node2D

# Nó dedicado à animação das setas de rotas de suprimento.
# Redesenha sozinho (sem depender do WorldOverlay global) e só atualiza
# quando as rotas ou o estado de selecao mudam. Evita o queue_redraw()
# todo frame no WorldOverlay (PLANO-0002, passo 4).

signal routes_changed()

var _routes: Array[Dictionary] = []  # {from: Vector2, to: Vector2, color: Color, width: float}
var _hovered_building: Object = null
var _link_source: Object = null
var _selected_building: Object = null
var _anim_time: float = 0.0
var _needs_redraw: bool = true
var _redraw_pending: bool = false

func _ready() -> void:
	set_process(true)
	queue_redraw()

func _process(delta: float) -> void:
	_anim_time += delta
	# A animacao das setas (dash offset) muda todo frame, entao redesenha
	# apenas se houver rotas visiveis. Caso contrario, fica parado.
	if _routes.size() > 0:
		_queue_redraw_throttled()

func _queue_redraw_throttled() -> void:
	if _redraw_pending:
		return
	_redraw_pending = true
	call_deferred("_do_redraw")

func _do_redraw() -> void:
	_redraw_pending = false
	queue_redraw()

func _needs_animation() -> bool:
	return _routes.size() > 0

func set_routes(routes: Array) -> void:
	_routes = routes.duplicate()
	_needs_redraw = true
	queue_redraw()
	routes_changed.emit()

func set_hovered_building(b: Object) -> void:
	_hovered_building = b
	_request_redraw()

func set_link_source(b: Object) -> void:
	_link_source = b
	_request_redraw()

func set_selected_building(b: Object) -> void:
	_selected_building = b
	_request_redraw()

func _request_redraw() -> void:
	_needs_redraw = true
	queue_redraw()

func _draw() -> void:
	if _routes.is_empty():
		return

	var pulse := 0.5 + 0.5 * sin(_anim_time * 8.0)

	for r in _routes:
		var from: Vector2 = r["from"]
		var to: Vector2 = r["to"]
		var col: Color = r["color"]
		var width: float = r["width"]

		# Ajuste de cor por estado (selecao / link).
		if _selected_building != null and r.has("target_building") and r["target_building"] == _selected_building:
			col = Color("22d3ee")
		if _link_source != null and r.has("source_building") and r["source_building"] == _link_source:
			col = Color("4ade80")

		var vec := to - from
		var dist := vec.length()
		if dist < 6.0:
			continue
		var dir := vec / dist
		var dash_len := 10.0
		var gap_len := 8.0
		var step := dash_len + gap_len
		var offset := fmod(_anim_time * 42.0, step)

		var d := offset - step
		while d < dist - 8.0:
			var seg_start := maxf(0.0, d)
			var seg_end := minf(dist - 8.0, d + dash_len)
			if seg_end > seg_start:
				draw_line(from + dir * seg_start, from + dir * seg_end, col, width, true)
			d += step

		# Arrowhead.
		var tip := to - dir * 6.0
		var perp := Vector2(-dir.y, dir.x)
		var head := PackedVector2Array([
			tip,
			tip - dir * 10.0 + perp * 5.0,
			tip - dir * 10.0 - perp * 5.0,
		])
		draw_colored_polygon(head, col)
