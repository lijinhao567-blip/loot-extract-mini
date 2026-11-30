class_name RaidAtmosphere
extends Node2D

@export var map_size: Vector2 = Vector2(1280, 720)

var elapsed: float = 0.0


func _ready() -> void:
	z_index = 2
	set_process(true)


func _process(delta: float) -> void:
	elapsed += delta
	queue_redraw()


func _draw() -> void:
	_draw_vignette()
	_draw_mist_bands()
	_draw_water_glints()


func _draw_vignette() -> void:
	draw_rect(Rect2(Vector2.ZERO, map_size), Color(0.0, 0.0, 0.0, 0.08), true)
	draw_rect(Rect2(Vector2.ZERO, Vector2(map_size.x, 56.0)), Color(0.0, 0.0, 0.0, 0.16), true)
	draw_rect(Rect2(Vector2(0.0, map_size.y - 60.0), Vector2(map_size.x, 60.0)), Color(0.0, 0.0, 0.0, 0.18), true)
	draw_rect(Rect2(Vector2.ZERO, Vector2(64.0, map_size.y)), Color(0.0, 0.0, 0.0, 0.14), true)
	draw_rect(Rect2(Vector2(map_size.x - 70.0, 0.0), Vector2(70.0, map_size.y)), Color(0.0, 0.0, 0.0, 0.16), true)


func _draw_mist_bands() -> void:
	for index: int in range(8):
		var phase: float = elapsed * (8.0 + float(index % 3) * 2.5) + float(index) * 91.0
		var x: float = fmod(phase, map_size.x + 360.0) - 220.0
		var y: float = map_size.y * (0.18 + float(index) * 0.085)
		var width: float = 250.0 + float(index % 4) * 74.0
		var height: float = 12.0 + float(index % 3) * 7.0
		var alpha: float = 0.035 + 0.012 * sin(elapsed * 0.7 + float(index))
		var color := Color(0.32, 0.58, 0.50, alpha)
		draw_rect(Rect2(Vector2(x, y), Vector2(width, height)), color, true)
		draw_rect(Rect2(Vector2(x + 34.0, y + height + 6.0), Vector2(width * 0.62, max(6.0, height * 0.48))), Color(0.20, 0.38, 0.35, alpha * 0.55), true)


func _draw_water_glints() -> void:
	var glint_color := Color(0.36, 0.82, 0.78, 0.11)
	var water_areas: Array[Rect2] = [
		Rect2(Vector2(690.0, 224.0), Vector2(236.0, 150.0)),
		Rect2(Vector2(708.0, 392.0), Vector2(86.0, 160.0)),
		Rect2(Vector2(342.0, 386.0), Vector2(138.0, 76.0)),
	]
	for area_index: int in range(water_areas.size()):
		var area: Rect2 = water_areas[area_index]
		for line_index: int in range(4):
			var t: float = fmod(elapsed * 0.28 + float(line_index) * 0.23 + float(area_index) * 0.17, 1.0)
			var y: float = area.position.y + area.size.y * t
			var x_start: float = area.position.x + 14.0 + 8.0 * sin(elapsed + float(line_index))
			var x_end: float = area.end.x - 18.0
			draw_line(Vector2(x_start, y), Vector2(x_end, y + 3.0 * sin(elapsed * 1.4 + float(line_index))), glint_color, 1.0)
