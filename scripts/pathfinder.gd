class_name GridPathfinder
extends RefCounted

const CARDINAL_DIRS: Array[Vector2i] = [
	Vector2i(1, 0),
	Vector2i(-1, 0),
	Vector2i(0, 1),
	Vector2i(0, -1),
]

const COST_NORMAL: float = 1.0
const COST_ROAD: float = 0.55

var width: int = 0
var height: int = 0
var _walkable: PackedByteArray = PackedByteArray()
var _roads: PackedByteArray = PackedByteArray()


func setup(w: int, h: int) -> void:
	width = maxi(0, w)
	height = maxi(0, h)
	var total: int = width * height
	_walkable.resize(total)
	_roads.resize(total)
	_walkable.fill(1)
	_roads.fill(0)


func is_in_bounds(tile: Vector2i) -> bool:
	return tile.x >= 0 and tile.y >= 0 and tile.x < width and tile.y < height


func set_tile_state(tile: Vector2i, walkable: bool, has_road: bool) -> void:
	if not is_in_bounds(tile):
		return
	var idx: int = tile.y * width + tile.x
	_walkable[idx] = 1 if walkable else 0
	_roads[idx] = 1 if has_road else 0


func is_walkable(tile: Vector2i) -> bool:
	if not is_in_bounds(tile):
		return false
	return _walkable[tile.y * width + tile.x] == 1


func has_road(tile: Vector2i) -> bool:
	if not is_in_bounds(tile):
		return false
	return _roads[tile.y * width + tile.x] == 1


func find_path(from_tile: Vector2i, to_tile: Vector2i, allow_blocked_endpoints: bool = true) -> Array[Vector2i]:
	var empty: Array[Vector2i] = []
	if width <= 0 or height <= 0:
		return empty
	if not is_in_bounds(from_tile) or not is_in_bounds(to_tile):
		return empty
	if not allow_blocked_endpoints:
		if not is_walkable(from_tile) or not is_walkable(to_tile):
			return empty

	if from_tile == to_tile:
		var single: Array[Vector2i] = [from_tile]
		return single

	var total: int = width * height
	var start_idx: int = from_tile.y * width + from_tile.x
	var goal_idx: int = to_tile.y * width + to_tile.x

	var g_score: PackedFloat32Array = PackedFloat32Array()
	g_score.resize(total)
	g_score.fill(INF)

	var f_score: PackedFloat32Array = PackedFloat32Array()
	f_score.resize(total)
	f_score.fill(INF)

	var came_from: PackedInt32Array = PackedInt32Array()
	came_from.resize(total)
	came_from.fill(-1)

	var closed: PackedByteArray = PackedByteArray()
	closed.resize(total)
	closed.fill(0)

	var in_open: PackedByteArray = PackedByteArray()
	in_open.resize(total)
	in_open.fill(0)

	g_score[start_idx] = 0.0
	f_score[start_idx] = _heuristic(from_tile, to_tile)

	var heap: Array[int] = [start_idx]
	in_open[start_idx] = 1

	while not heap.is_empty():
		var current_idx: int = _heap_pop(heap, f_score)
		in_open[current_idx] = 0

		if current_idx == goal_idx:
			return _reconstruct_path(came_from, goal_idx)

		if closed[current_idx] == 1:
			continue
		closed[current_idx] = 1

		var cx: int = current_idx % width
		var cy: int = current_idx / width
		var current_g: float = g_score[current_idx]

		for dir: Vector2i in CARDINAL_DIRS:
			var nx: int = cx + dir.x
			var ny: int = cy + dir.y
			if nx < 0 or ny < 0 or nx >= width or ny >= height:
				continue

			var n_idx: int = ny * width + nx
			if closed[n_idx] == 1:
				continue

			var is_goal: bool = (n_idx == goal_idx)
			if _walkable[n_idx] == 0:
				if not (allow_blocked_endpoints and is_goal):
					continue

			var step_cost: float = COST_ROAD if _roads[n_idx] == 1 else COST_NORMAL
			var tentative_g: float = current_g + step_cost
			if tentative_g < g_score[n_idx]:
				came_from[n_idx] = current_idx
				g_score[n_idx] = tentative_g
				f_score[n_idx] = tentative_g + _heuristic(Vector2i(nx, ny), to_tile)
				if in_open[n_idx] == 0:
					_heap_push(heap, n_idx, f_score)
					in_open[n_idx] = 1
				else:
					_heap_sift_up_find(heap, n_idx, f_score)

	return empty


func find_nearest_walkable(tile: Vector2i, max_radius: int = 4) -> Vector2i:
	if is_walkable(tile):
		return tile

	var best_tile: Vector2i = Vector2i(-1, -1)
	var best_dist_sq: int = 99999999

	for r: int in range(1, max_radius + 1):
		for dy: int in range(-r, r + 1):
			for dx: int in range(-r, r + 1):
				if maxi(absi(dx), absi(dy)) != r:
					continue
				var cand := Vector2i(tile.x + dx, tile.y + dy)
				if not is_walkable(cand):
					continue
				var dist_sq: int = dx * dx + dy * dy
				if dist_sq < best_dist_sq:
					best_dist_sq = dist_sq
					best_tile = cand
		if best_tile.x != -1:
			return best_tile

	return best_tile


func _heuristic(a: Vector2i, b: Vector2i) -> float:
	return float(absi(a.x - b.x) + absi(a.y - b.y)) * COST_ROAD


func _reconstruct_path(came_from: PackedInt32Array, goal_idx: int) -> Array[Vector2i]:
	var rev: Array[Vector2i] = []
	var cur: int = goal_idx
	while cur != -1:
		rev.append(Vector2i(cur % width, cur / width))
		cur = came_from[cur]
	rev.reverse()
	return rev


func _heap_push(heap: Array[int], node_idx: int, f_score: PackedFloat32Array) -> void:
	heap.append(node_idx)
	_heap_sift_up(heap, heap.size() - 1, f_score)


func _heap_pop(heap: Array[int], f_score: PackedFloat32Array) -> int:
	var top: int = heap[0]
	var last: int = int(heap.pop_back())
	if not heap.is_empty():
		heap[0] = last
		_heap_sift_down(heap, 0, f_score)
	return top


func _heap_sift_up_find(heap: Array[int], node_idx: int, f_score: PackedFloat32Array) -> void:
	var pos: int = heap.find(node_idx)
	if pos > 0:
		_heap_sift_up(heap, pos, f_score)


func _heap_sift_up(heap: Array[int], idx: int, f_score: PackedFloat32Array) -> void:
	var i: int = idx
	while i > 0:
		var parent: int = (i - 1) >> 1
		if f_score[heap[i]] < f_score[heap[parent]]:
			var tmp: int = heap[i]
			heap[i] = heap[parent]
			heap[parent] = tmp
			i = parent
		else:
			break


func _heap_sift_down(heap: Array[int], idx: int, f_score: PackedFloat32Array) -> void:
	var i: int = idx
	var n: int = heap.size()
	while true:
		var left: int = (i << 1) + 1
		var right: int = left + 1
		var smallest: int = i
		if left < n and f_score[heap[left]] < f_score[heap[smallest]]:
			smallest = left
		if right < n and f_score[heap[right]] < f_score[heap[smallest]]:
			smallest = right
		if smallest == i:
			break
		var tmp: int = heap[i]
		heap[i] = heap[smallest]
		heap[smallest] = tmp
		i = smallest
