extends Control

var layout: Dictionary = {}
var player: Node2D = null
var map_size: Vector2 = Vector2(1280, 720)
var label_layer: Control = null


func _ready() -> void:
	clip_contents = true
	label_layer = Control.new()
	label_layer.name = "MapLabelLayer"
	label_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label_layer.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(label_layer)
	resized.connect(_refresh_labels)


func configure(map_layout: Dictionary, player_node: Node2D) -> void:
	layout = map_layout.duplicate(true)
	player = player_node
	var size_value: Variant = layout.get("map_size", [1280, 720])
	if size_value is Array and size_value.size() >= 2:
		map_size = Vector2(float(size_value[0]), float(size_value[1]))
	_refresh_labels()
	queue_redraw()


func _process(_delta: float) -> void:
	if visible:
		queue_redraw()


func _draw() -> void:
	var panel_rect := Rect2(Vector2.ZERO, size)
	draw_rect(panel_rect, Color(0.014, 0.019, 0.018, 1.0), true)
	draw_rect(panel_rect, Color(0.50, 0.40, 0.19, 0.78), false, 1.5)

	var transform: Dictionary = _get_map_transform()
	var offset: Vector2 = transform.get("offset", Vector2.ZERO) as Vector2
	var origin: Vector2 = transform.get("origin", Vector2.ZERO) as Vector2
	var focus_size: Vector2 = transform.get("focus_size", map_size) as Vector2
	var scale_value: float = float(transform.get("scale", 1.0))
	var mapped_bounds := Rect2(offset, focus_size * scale_value)
	draw_rect(mapped_bounds.grow(8.0), Color(0.76, 0.60, 0.30, 0.14), true)
	draw_rect(mapped_bounds.grow(8.0), Color(0.62, 0.48, 0.22, 0.58), false, 1.0)

	_draw_rect_entries(layout.get("paths", []), offset, origin, scale_value, Color(0.16, 0.22, 0.20, 0.96), Color(0.40, 0.33, 0.19, 0.34), 1.0)
	_draw_rooms(offset, origin, scale_value)
	_draw_rect_entries(layout.get("blockers", []), offset, origin, scale_value, Color(0.045, 0.048, 0.045, 0.94), Color(0.48, 0.40, 0.24, 0.62), 1.2)
	_draw_extraction(offset, origin, scale_value)
	_draw_player(offset, origin, scale_value)


func _draw_rooms(offset: Vector2, origin: Vector2, scale_value: float) -> void:
	var rooms_value: Variant = layout.get("room_blueprints", [])
	if not rooms_value is Array:
		return
	for room_value: Variant in rooms_value as Array:
		if not room_value is Dictionary:
			continue
		var room: Dictionary = room_value as Dictionary
		var bounds: Rect2 = _read_rect(room.get("bounds", []))
		if bounds.size.x <= 0.0 or bounds.size.y <= 0.0:
			continue
		var mapped := Rect2(_map_point(bounds.position, offset, origin, scale_value), bounds.size * scale_value)
		var fill: Color = _room_color(String(room.get("role", room.get("type", "normal"))))
		draw_rect(mapped, fill, true)
		draw_rect(mapped, Color(fill.r + 0.15, fill.g + 0.15, fill.b + 0.15, 0.84), false, 1.4)
		_draw_doors(room.get("doors", []), offset, origin, scale_value)


func _draw_doors(doors_value: Variant, offset: Vector2, origin: Vector2, scale_value: float) -> void:
	if not doors_value is Array:
		return
	for door_value: Variant in doors_value as Array:
		if not door_value is Dictionary:
			continue
		var door_rect: Rect2 = _read_rect((door_value as Dictionary).get("rect", []))
		if door_rect.size.x <= 0.0 or door_rect.size.y <= 0.0:
			continue
		var mapped := Rect2(_map_point(door_rect.position, offset, origin, scale_value), door_rect.size * scale_value)
		draw_rect(mapped.grow(1.5), Color(0.96, 0.70, 0.22, 0.94), true)


func _draw_rect_entries(entries_value: Variant, offset: Vector2, origin: Vector2, scale_value: float, fill: Color, border: Color, border_width: float) -> void:
	if not entries_value is Array:
		return
	for entry_value: Variant in entries_value as Array:
		var rect: Rect2 = Rect2()
		if entry_value is Dictionary:
			rect = _read_rect((entry_value as Dictionary).get("rect", []))
		else:
			rect = _read_rect(entry_value)
		if rect.size.x <= 0.0 or rect.size.y <= 0.0:
			continue
		var mapped := Rect2(_map_point(rect.position, offset, origin, scale_value), rect.size * scale_value)
		draw_rect(mapped, fill, true)
		draw_rect(mapped, border, false, border_width)


func _draw_extraction(offset: Vector2, origin: Vector2, scale_value: float) -> void:
	var extract_value: Variant = layout.get("extraction_point", {})
	if not extract_value is Dictionary:
		return
	var extraction: Dictionary = extract_value as Dictionary
	var extract_position: Vector2 = _read_position(extraction.get("position", [0, 0]))
	var radius: float = clampf(float(extraction.get("radius", 70.0)) * scale_value * 0.32, 5.0, 14.0)
	var mapped_position: Vector2 = _map_point(extract_position, offset, origin, scale_value)
	draw_circle(mapped_position, radius * 1.75, Color(0.20, 0.88, 0.45, 0.18))
	draw_circle(mapped_position, radius, Color(0.36, 1.0, 0.58, 0.96))


func _draw_player(offset: Vector2, origin: Vector2, scale_value: float) -> void:
	if player == null or not is_instance_valid(player):
		return
	var mapped_position: Vector2 = _map_point(player.global_position, offset, origin, scale_value)
	draw_circle(mapped_position, 9.0, Color(0.96, 0.24, 0.18, 0.22))
	draw_circle(mapped_position, 5.0, Color(0.98, 0.28, 0.20, 1.0))


func _refresh_labels() -> void:
	if label_layer == null:
		return
	for child: Node in label_layer.get_children():
		child.queue_free()
	if size.x <= 0.0 or size.y <= 0.0 or layout.is_empty():
		return
	var transform: Dictionary = _get_map_transform()
	var offset: Vector2 = transform.get("offset", Vector2.ZERO) as Vector2
	var origin: Vector2 = transform.get("origin", Vector2.ZERO) as Vector2
	var scale_value: float = float(transform.get("scale", 1.0))
	var rooms_value: Variant = layout.get("room_blueprints", [])
	if rooms_value is Array:
		for room_value: Variant in rooms_value as Array:
			if not room_value is Dictionary:
				continue
			var room: Dictionary = room_value as Dictionary
			var bounds: Rect2 = _read_rect(room.get("bounds", []))
			if bounds.size.x <= 0.0 or bounds.size.y <= 0.0:
				continue
			var mapped := Rect2(_map_point(bounds.position, offset, origin, scale_value), bounds.size * scale_value)
			if _should_show_room_label(mapped, room):
				_add_map_label(_room_display_name(room), mapped, _label_color_for_room(room), _font_size_for_rect(mapped))


func _add_map_label(text: String, rect: Rect2, color: Color, font_size: int) -> void:
	if text.is_empty() or rect.size.x <= 18.0 or rect.size.y <= 14.0:
		return
	var label_height: float = minf(rect.size.y - 8.0, maxf(15.0, float(font_size) + 8.0))
	var label_rect := Rect2(
		Vector2(rect.position.x + 6.0, rect.position.y + rect.size.y * 0.5 - label_height * 0.5),
		Vector2(maxf(10.0, rect.size.x - 12.0), label_height)
	)
	var background := ColorRect.new()
	background.position = label_rect.position
	background.size = label_rect.size
	background.color = Color(0.015, 0.020, 0.018, 0.46)
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label_layer.add_child(background)

	var label := Label.new()
	label.text = text
	label.position = label_rect.position + Vector2(3.0, 0.0)
	label.size = Vector2(maxf(8.0, label_rect.size.x - 6.0), label_rect.size.y)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.clip_text = true
	label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.74))
	label.add_theme_constant_override("shadow_offset_x", 1)
	label.add_theme_constant_override("shadow_offset_y", 1)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label_layer.add_child(label)


func _get_map_transform() -> Dictionary:
	var focus_rect: Rect2 = _get_focus_rect()
	var inner := Rect2(Vector2(12.0, 12.0), Vector2(maxf(1.0, size.x - 24.0), maxf(1.0, size.y - 24.0)))
	var scale_value: float = minf(inner.size.x / maxf(1.0, focus_rect.size.x), inner.size.y / maxf(1.0, focus_rect.size.y))
	var drawn_size: Vector2 = focus_rect.size * scale_value
	var offset: Vector2 = inner.position + (inner.size - drawn_size) * 0.5
	return {
		"offset": offset,
		"origin": focus_rect.position,
		"focus_size": focus_rect.size,
		"scale": scale_value,
	}


func _get_focus_rect() -> Rect2:
	var has_bounds := false
	var min_point := Vector2.ZERO
	var max_point := Vector2.ZERO
	var bounds := {"has": has_bounds, "min": min_point, "max": max_point}
	_include_rect_entries(bounds, layout.get("paths", []))
	_include_rect_entries(bounds, layout.get("room_blueprints", []), "bounds")
	_include_rect_entries(bounds, layout.get("blockers", []))
	var extract_value: Variant = layout.get("extraction_point", {})
	if extract_value is Dictionary:
		_include_point(bounds, _read_position((extract_value as Dictionary).get("position", Vector2.ZERO)), 120.0)
	if player != null and is_instance_valid(player):
		_include_point(bounds, player.global_position, 90.0)
	if not bool(bounds.get("has", false)):
		return Rect2(Vector2.ZERO, map_size)
	var rect := Rect2(bounds.get("min", Vector2.ZERO) as Vector2, (bounds.get("max", map_size) as Vector2) - (bounds.get("min", Vector2.ZERO) as Vector2))
	return rect.grow(110.0)


func _include_rect_entries(bounds: Dictionary, entries_value: Variant, rect_key: String = "rect") -> void:
	if not entries_value is Array:
		return
	for entry_value: Variant in entries_value as Array:
		var rect: Rect2 = Rect2()
		if entry_value is Dictionary:
			rect = _read_rect((entry_value as Dictionary).get(rect_key, []))
		else:
			rect = _read_rect(entry_value)
		_include_rect(bounds, rect)


func _include_rect(bounds: Dictionary, rect: Rect2) -> void:
	if rect.size.x <= 0.0 or rect.size.y <= 0.0:
		return
	_include_point(bounds, rect.position)
	_include_point(bounds, rect.end)


func _include_point(bounds: Dictionary, point: Vector2, padding: float = 0.0) -> void:
	var min_value: Vector2 = point - Vector2(padding, padding)
	var max_value: Vector2 = point + Vector2(padding, padding)
	if not bool(bounds.get("has", false)):
		bounds["has"] = true
		bounds["min"] = min_value
		bounds["max"] = max_value
		return
	var current_min: Vector2 = bounds.get("min", min_value) as Vector2
	var current_max: Vector2 = bounds.get("max", max_value) as Vector2
	bounds["min"] = Vector2(minf(current_min.x, min_value.x), minf(current_min.y, min_value.y))
	bounds["max"] = Vector2(maxf(current_max.x, max_value.x), maxf(current_max.y, max_value.y))


func _map_point(world_position: Vector2, offset: Vector2, origin: Vector2, scale_value: float) -> Vector2:
	return offset + (world_position - origin) * scale_value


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


func _room_display_name(room: Dictionary) -> String:
	var raw_name: String = String(room.get("name", "墓室"))
	if raw_name.contains(" / "):
		return raw_name.split(" / ")[0]
	return raw_name


func _should_show_room_label(rect: Rect2, room: Dictionary) -> bool:
	var name: String = _room_display_name(room)
	if rect.size.x < 52.0 or rect.size.y < 30.0:
		return false
	if name.length() >= 6 and rect.size.x < 84.0:
		return false
	return true


func _font_size_for_rect(rect: Rect2) -> int:
	if rect.size.x < 78.0 or rect.size.y < 38.0:
		return 10
	if rect.size.x < 118.0:
		return 11
	return 13


func _label_color_for_room(room: Dictionary) -> Color:
	match String(room.get("role", room.get("type", "normal"))):
		"safe":
			return Color(0.76, 1.0, 0.88, 0.96)
		"locked":
			return Color(0.90, 0.92, 1.0, 0.96)
		"elite":
			return Color(1.0, 0.82, 0.58, 0.96)
		"boss":
			return Color(1.0, 0.70, 0.64, 0.96)
		_:
			return Color(0.86, 0.93, 0.87, 0.94)


func _room_color(room_type: String) -> Color:
	match room_type:
		"safe":
			return Color(0.12, 0.26, 0.23, 0.90)
		"plaza":
			return Color(0.26, 0.32, 0.20, 0.90)
		"locked":
			return Color(0.19, 0.23, 0.46, 0.92)
		"elite":
			return Color(0.48, 0.31, 0.17, 0.90)
		"boss":
			return Color(0.52, 0.17, 0.16, 0.92)
		_:
			return Color(0.13, 0.30, 0.24, 0.88)
