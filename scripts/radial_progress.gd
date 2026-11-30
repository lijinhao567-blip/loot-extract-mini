extends Control

var progress: float = 0.0
var label_text: String = ""


func set_progress(value: float, text: String = "") -> void:
	progress = clampf(value, 0.0, 1.0)
	label_text = text
	queue_redraw()


func _draw() -> void:
	var center: Vector2 = size * 0.5
	var radius: float = min(size.x, size.y) * 0.42
	draw_circle(center, radius, Color(0.02, 0.025, 0.025, 0.72))
	draw_arc(center, radius, -PI * 0.5, PI * 1.5, 48, Color(0.20, 0.16, 0.08, 0.95), 5.0)
	draw_arc(center, radius, -PI * 0.5, -PI * 0.5 + TAU * progress, 48, Color(0.92, 0.72, 0.28, 1.0), 5.5)
	if not label_text.is_empty():
		var font := get_theme_default_font()
		var font_size: int = 12
		var text_size: Vector2 = font.get_string_size(label_text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size)
		draw_string(font, center - text_size * 0.5 + Vector2(0, font_size * 0.35), label_text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, Color(0.94, 0.92, 0.82, 1.0))
