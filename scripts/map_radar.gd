extends Control

var layout: Dictionary = {}
var player: Node2D = null
var map_size: Vector2 = Vector2(1280, 720)


func configure(map_layout: Dictionary, player_node: Node2D) -> void:
	layout = map_layout.duplicate(true)
	player = player_node
	var size_value: Variant = layout.get("map_size", [1280, 720])
	if size_value is Array and size_value.size() >= 2:
		map_size = Vector2(float(size_value[0]), float(size_value[1]))
	queue_redraw()


func _process(_delta: float) -> void:
	if visible:
		queue_redraw()


func _draw() -> void:
	var radar_rect := Rect2(Vector2.ZERO, size)
	draw_rect(radar_rect, Color(0.015, 0.020, 0.020, 0.78), true)
	draw_rect(radar_rect, Color(0.65, 0.48, 0.18, 0.86), false, 2.0)
	var inner := radar_rect.grow(-8.0)
	draw_rect(inner, Color(0.035, 0.052, 0.050, 0.86), true)

	var scale_value: float = min(inner.size.x / maxf(1.0, map_size.x), inner.size.y / maxf(1.0, map_size.y))
	var offset: Vector2 = inner.position + (inner.size - map_size * scale_value) * 0.5

	var rooms_value: Variant = layout.get("room_blueprints", [])
	if rooms_value is Array:
		for room_value: Variant in rooms_value as Array:
			if not room_value is Dictionary:
				continue
			var room: Dictionary = room_value as Dictionary
			var bounds: Rect2 = _read_rect(room.get("bounds", []))
			if bounds.size.x <= 0.0 or bounds.size.y <= 0.0:
				continue
			var mapped := Rect2(offset + bounds.position * scale_value, bounds.size * scale_value)
			var fill: Color = _room_color(String(room.get("role", room.get("type", "normal"))))
			draw_rect(mapped, fill, true)
			draw_rect(mapped, Color(fill.r + 0.18, fill.g + 0.18, fill.b + 0.18, 0.85), false, 1.0)

			var doors_value: Variant = room.get("doors", [])
			if doors_value is Array:
				for door_value: Variant in doors_value as Array:
					if not door_value is Dictionary:
						continue
					var door_rect: Rect2 = _read_rect((door_value as Dictionary).get("rect", []))
					if door_rect.size.x > 0.0 and door_rect.size.y > 0.0:
						var door_mapped := Rect2(offset + door_rect.position * scale_value, door_rect.size * scale_value)
						draw_rect(door_mapped, Color(0.90, 0.74, 0.28, 0.95), true)
	else:
		_draw_fallback_rects(layout.get("walkable_rects", []), offset, scale_value)

	var extract_value: Variant = layout.get("extraction_point", {})
	if extract_value is Dictionary:
		var extract_position: Vector2 = _read_position((extract_value as Dictionary).get("position", [0, 0]))
		draw_circle(offset + extract_position * scale_value, 3.2, Color(0.25, 1.0, 0.55, 0.95))

	if player != null and is_instance_valid(player):
		draw_circle(offset + player.global_position * scale_value, 4.2, Color(0.95, 0.25, 0.18, 1.0))


func _draw_fallback_rects(rects_value: Variant, offset: Vector2, scale_value: float) -> void:
	if not rects_value is Array:
		return
	for entry_value: Variant in rects_value as Array:
		var rect: Rect2 = Rect2()
		if entry_value is Dictionary:
			rect = _read_rect((entry_value as Dictionary).get("rect", []))
		else:
			rect = _read_rect(entry_value)
		if rect.size.x <= 0.0 or rect.size.y <= 0.0:
			continue
		draw_rect(Rect2(offset + rect.position * scale_value, rect.size * scale_value), Color(0.16, 0.28, 0.24, 0.82), true)


func _read_rect(value: Variant) -> Rect2:
	if value is Array and value.size() >= 4:
		return Rect2(float(value[0]), float(value[1]), float(value[2]), float(value[3]))
	return Rect2()


func _read_position(value: Variant) -> Vector2:
	if value is Array and value.size() >= 2:
		return Vector2(float(value[0]), float(value[1]))
	if value is Dictionary:
		var dict: Dictionary = value as Dictionary
		return Vector2(float(dict.get("x", 0.0)), float(dict.get("y", 0.0)))
	return Vector2.ZERO


func _room_color(room_type: String) -> Color:
	match room_type:
		"safe":
			return Color(0.12, 0.25, 0.23, 0.88)
		"plaza":
			return Color(0.25, 0.31, 0.20, 0.88)
		"locked":
			return Color(0.20, 0.24, 0.46, 0.88)
		"elite":
			return Color(0.48, 0.32, 0.17, 0.88)
		"boss":
			return Color(0.52, 0.18, 0.17, 0.88)
		_:
			return Color(0.14, 0.30, 0.24, 0.86)
