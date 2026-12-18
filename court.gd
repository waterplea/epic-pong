@tool
extends Control

const LINE := Color("#34383e")
const ACCENT := Color("#d7ff57")


func _draw() -> void:
	var center := size / 2
	draw_rect(Rect2(Vector2.ZERO, size), Color("#101318"))
	draw_rect(Rect2(Vector2.ZERO, size), LINE, false, 2)
	draw_dashed_line(Vector2(center.x, 0), Vector2(center.x, size.y), LINE, 2, 10)
	draw_arc(center, 92, 0, TAU, 96, LINE, 2, true)

	for x in [0, size.x]:
		draw_line(Vector2(x, center.y - 28), Vector2(x, center.y + 28), ACCENT, 4)
		for y in [0, size.y]:
			var corner := Vector2(x, y)
			draw_line(corner, corner + Vector2(signf(center.x - x) * 24, 0), Color.WHITE, 2)
			draw_line(corner, corner + Vector2(0, signf(center.y - y) * 24), Color.WHITE, 2)
