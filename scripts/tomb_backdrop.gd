class_name TombBackdrop
extends Control

var base_color: Color = Color(0.035, 0.065, 0.070, 1.0)
var vignette_color: Color = Color(0.010, 0.018, 0.020, 1.0)
var mist_color: Color = Color(0.18, 0.31, 0.28, 0.16)
var bronze_color: Color = Color(0.72, 0.55, 0.26, 0.18)


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _draw() -> void:
	var rect := Rect2(Vector2.ZERO, size)
	draw_rect(rect, base_color, true)

	var center := size * 0.5
	var max_radius: float = max(size.x, size.y) * 0.72
	for index: int in range(10):
		var t: float = float(index) / 9.0
		var color: Color = vignette_color
		color.a = lerpf(0.0, 0.72, t)
		draw_circle(center, lerpf(max_radius * 0.22, max_radius, t), color)

	for index: int in range(7):
		var y: float = size.y * (0.18 + float(index) * 0.11)
		var wave_width: float = size.x * (0.35 + float(index % 3) * 0.09)
		var x: float = size.x * (0.10 + float((index * 19) % 70) / 100.0)
		var fog_rect := Rect2(Vector2(x, y), Vector2(wave_width, 18.0 + float(index % 2) * 10.0))
		draw_rect(fog_rect, mist_color, true)

	var grid_color := Color(0.32, 0.42, 0.34, 0.08)
	var step: int = 72
	for x_pos: int in range(0, int(size.x) + step, step):
		draw_line(Vector2(x_pos, 0), Vector2(x_pos - 180, size.y), grid_color, 1.0)
	for y_pos: int in range(0, int(size.y) + step, step):
		draw_line(Vector2(0, y_pos), Vector2(size.x, y_pos - 120), grid_color, 1.0)

	for index: int in range(4):
		var radius: float = 120.0 + float(index) * 42.0
		draw_arc(center + Vector2(0, 18), radius, -PI * 0.88, PI * 0.88, 96, bronze_color, 2.0)
