class_name IsoMath
extends RefCounted

const TILE_WIDTH := 64.0
const TILE_HEIGHT := 32.0
const HALF_W := TILE_WIDTH * 0.5
const HALF_H := TILE_HEIGHT * 0.5


static func grid_to_world(grid_pos: Vector2) -> Vector2:
	return Vector2(
		(grid_pos.x - grid_pos.y) * HALF_W,
		(grid_pos.x + grid_pos.y) * HALF_H
	)


static func world_to_grid(world_pos: Vector2) -> Vector2:
	var gx := (world_pos.x / HALF_W + world_pos.y / HALF_H) * 0.5
	var gy := (world_pos.y / HALF_H - world_pos.x / HALF_W) * 0.5
	return Vector2(gx, gy)


static func world_to_tile(world_pos: Vector2) -> Vector2i:
	var g := world_to_grid(world_pos)
	return Vector2i(int(floor(g.x)), int(floor(g.y)))


static func tile_center_world(tile: Vector2i) -> Vector2:
	return grid_to_world(Vector2(float(tile.x) + 0.5, float(tile.y) + 0.5))


static func tile_diamond(center: Vector2, scale: float = 1.0) -> PackedVector2Array:
	var hw := HALF_W * scale
	var hh := HALF_H * scale
	return PackedVector2Array([
		center + Vector2(0.0, -hh),
		center + Vector2(hw, 0.0),
		center + Vector2(0.0, hh),
		center + Vector2(-hw, 0.0),
	])


static func iso_prism_faces(base_center: Vector2, footprint_scale: float, height_px: float) -> Dictionary:
	var hw := HALF_W * footprint_scale
	var hh := HALF_H * footprint_scale
	var up := Vector2(0.0, -height_px)

	var top_n := base_center + Vector2(0.0, -hh) + up
	var top_e := base_center + Vector2(hw, 0.0) + up
	var top_s := base_center + Vector2(0.0, hh) + up
	var top_w := base_center + Vector2(-hw, 0.0) + up

	var bot_e := base_center + Vector2(hw, 0.0)
	var bot_s := base_center + Vector2(0.0, hh)
	var bot_w := base_center + Vector2(-hw, 0.0)

	return {
		"top": PackedVector2Array([top_n, top_e, top_s, top_w]),
		"left": PackedVector2Array([top_w, top_s, bot_s, bot_w]),
		"right": PackedVector2Array([top_s, top_e, bot_e, bot_s]),
	}
