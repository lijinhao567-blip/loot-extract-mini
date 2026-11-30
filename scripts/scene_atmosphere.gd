class_name SceneAtmosphere
extends Control

@export var glow_color: Color = Color(0.42, 0.82, 0.62, 0.12)
@export var lantern_color: Color = Color(0.95, 0.66, 0.28, 0.10)

var elapsed: float = 0.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_process(true)


func _process(delta: float) -> void:
	elapsed += delta
	queue_redraw()


func _draw() -> void:
	var rect := Rect2(Vector2.ZERO, size)
	if rect.size.x <= 1.0 or rect.size.y <= 1.0:
		return
	_draw_moving_mist(rect)
	_draw_light_pulses(rect)
	_draw_vignette(rect)


func _draw_moving_mist(rect: Rect2) -> void:
	for index: int in range(7):
		var band_width: float = rect.size.x * (0.24 + float(index % 3) * 0.08)
		var band_height: float = 18.0 + float(index % 2) * 10.0
		var speed: float = 10.0 + float(index % 4) * 4.0
		var x: float = fmod(elapsed * speed + float(index) * 181.0, rect.size.x + band_width) - band_width
		var y: float = rect.size.y * (0.20 + float(index) * 0.095)
		var alpha: float = 0.035 + 0.014 * sin(elapsed * 0.55 + float(index))
		draw_rect(Rect2(Vector2(x, y), Vector2(band_width, band_height)), Color(0.32, 0.52, 0.45, alpha), true)
		draw_rect(Rect2(Vector2(x + band_width * 0.16, y + band_height + 8.0), Vector2(band_width * 0.54, band_height * 0.46)), Color(0.18, 0.32, 0.30, alpha * 0.65), true)


func _draw_light_pulses(rect: Rect2) -> void:
	var pulse: float = 0.5 + 0.5 * sin(elapsed * 1.2)
	var center_glow: Color = glow_color
	center_glow.a *= 0.65 + pulse * 0.35
	draw_circle(rect.size * Vector2(0.52, 0.42), min(rect.size.x, rect.size.y) * 0.16, center_glow)

	var warm: Color = lantern_color
	warm.a *= 0.70 + (0.5 + 0.5 * sin(elapsed * 2.1 + 1.8)) * 0.45
	draw_circle(rect.size * Vector2(0.22, 0.72), min(rect.size.x, rect.size.y) * 0.09, warm)
	draw_circle(rect.size * Vector2(0.78, 0.68), min(rect.size.x, rect.size.y) * 0.08, warm)


func _draw_vignette(rect: Rect2) -> void:
	draw_rect(Rect2(Vector2.ZERO, Vector2(rect.size.x, 70.0)), Color(0, 0, 0, 0.18), true)
	draw_rect(Rect2(Vector2(0.0, rect.size.y - 90.0), Vector2(rect.size.x, 90.0)), Color(0, 0, 0, 0.22), true)
	draw_rect(Rect2(Vector2.ZERO, Vector2(76.0, rect.size.y)), Color(0, 0, 0, 0.16), true)
	draw_rect(Rect2(Vector2(rect.size.x - 76.0, 0.0), Vector2(76.0, rect.size.y)), Color(0, 0, 0, 0.16), true)
