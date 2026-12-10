extends Node2D

const GRID_SIZE := Vector2i(27, 15)
const CELL_SIZE := 28
const FONT_SIZE := 20
const FLOOR_COLOR := Color(0.085, 0.119, 0.113)
const WALL_COLOR := Color(0.135, 0.197, 0.183)
const FLOOR_INK := Color(0.28, 0.39, 0.36)
const WALL_INK := Color(0.65, 0.78, 0.73)

@export var glyph_font: Font
@export var wall_body: StaticBody2D


func _draw() -> void:
	var font: Font = glyph_font if glyph_font != null else ThemeDB.fallback_font
	var wall_rects: Array[Rect2] = _wall_rects()
	var baseline: float = (font.get_ascent(FONT_SIZE) - font.get_descent(FONT_SIZE)) * 0.5
	var floor_half_width: float = font.get_string_size(".", HORIZONTAL_ALIGNMENT_LEFT, -1, FONT_SIZE).x * 0.5
	var wall_half_width: float = font.get_string_size("#", HORIZONTAL_ALIGNMENT_LEFT, -1, FONT_SIZE).x * 0.5

	draw_rect(Rect2(Vector2.ZERO, Vector2(GRID_SIZE) * CELL_SIZE), FLOOR_COLOR)
	for rect in wall_rects:
		draw_rect(rect, WALL_COLOR)

	for y in range(GRID_SIZE.y):
		for x in range(GRID_SIZE.x):
			var center := (Vector2(x, y) + Vector2(0.5, 0.5)) * CELL_SIZE
			if _is_wall_cell(center, wall_rects):
				draw_string(font, center + Vector2(-wall_half_width, baseline), "#",
						HORIZONTAL_ALIGNMENT_LEFT, -1, FONT_SIZE, WALL_INK)
			else:
				draw_string(font, center + Vector2(-floor_half_width, baseline), ".",
						HORIZONTAL_ALIGNMENT_LEFT, -1, FONT_SIZE, FLOOR_INK)


func _wall_rects() -> Array[Rect2]:
	var rects: Array[Rect2] = []
	if wall_body == null:
		return rects

	# 原型墙体使用轴对齐的矩形：从碰撞体读取边界，避免字符与墙的位置分开维护。
	for child in wall_body.get_children():
		var collider := child as CollisionShape2D
		if collider == null or collider.disabled:
			continue
		var shape := collider.shape as RectangleShape2D
		if shape != null:
			var corner := to_local(collider.global_position) - shape.size * 0.5
			rects.append(Rect2(corner, shape.size))
	return rects


func _is_wall_cell(center: Vector2, wall_rects: Array[Rect2]) -> bool:
	for rect in wall_rects:
		if rect.has_point(center):
			return true
	return false
