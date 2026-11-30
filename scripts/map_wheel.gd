class_name MapWheel
extends Control

signal map_chosen(map_name: String)
signal center_pressed

const MAP_ORDER: Array[String] = [
	"黄河地下陵寝",
	"秦岭皇陵",
	"苗疆蛊墓",
	"楼兰废陵",
	"昆仑地宫",
]

const MAP_COVER_TEXTURE_PATHS: Dictionary = {
	"黄河地下陵寝": "res://assets/maps/huanghe_cover.png",
	"秦岭皇陵": "res://assets/maps/qinling_cover.png",
	"苗疆蛊墓": "res://assets/maps/miaojiang_cover.png",
	"楼兰废陵": "res://assets/maps/loulan_cover.png",
	"昆仑地宫": "res://assets/maps/kunlun_cover.png",
}

const MAP_COVER_UV_OFFSETS: Dictionary = {
	"黄河地下陵寝": Vector2(0.04, -0.03),
	"秦岭皇陵": Vector2(0.02, -0.08),
	"苗疆蛊墓": Vector2(0.00, -0.10),
	"楼兰废陵": Vector2(-0.06, -0.02),
	"昆仑地宫": Vector2(-0.02, -0.08),
}

const MAP_LABEL_OFFSETS: Dictionary = {
	"黄河地下陵寝": Vector2(10.0, -4.0),
	"秦岭皇陵": Vector2(8.0, 2.0),
	"苗疆蛊墓": Vector2(0.0, 14.0),
	"楼兰废陵": Vector2(-10.0, 4.0),
	"昆仑地宫": Vector2(-10.0, -6.0),
}

const MAP_LABEL_RADIUS_FACTORS: Dictionary = {
	"黄河地下陵寝": 0.63,
	"秦岭皇陵": 0.60,
	"苗疆蛊墓": 0.66,
	"楼兰废陵": 0.58,
	"昆仑地宫": 0.60,
}

const MAP_BRIGHTNESS_TINTS: Dictionary = {
	"黄河地下陵寝": Color(1.28, 1.24, 1.16, 1.0),
	"秦岭皇陵": Color(1.24, 1.22, 1.16, 1.0),
	"苗疆蛊墓": Color(1.14, 1.15, 1.12, 1.0),
	"楼兰废陵": Color(1.18, 1.14, 1.08, 1.0),
	"昆仑地宫": Color(1.14, 1.16, 1.18, 1.0),
}

const CENTER_BUTTON_TEXTURE_PATH := "res://assets/ui/wheel_center_button.png"
const CENTER_PRESS_OFFSET_Y := 5.0
const CENTER_PRESS_SCALE := 0.965
const SEGMENT_HOVER_SCALE := 1.055
const SEGMENT_LABEL_FONT_SIZE := 16
const SELECTED_SEGMENT_SCALE := 1.025

@export var selected_map: String = "黄河地下陵寝"

var _center_button_root: Control
var _center_button_texture: TextureRect
var _center_button_label: Label
var _center_button_tween: Tween
var _center_button_base_position := Vector2.ZERO
var _center_button_pressing := false
var _hovered_map: String = ""
var _map_cover_textures: Dictionary = {}
var _wheel_time: float = 0.0
var _selected_flash: float = 0.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	resized.connect(_on_resized)
	_preload_map_covers()
	_setup_center_button()
	_update_center_button_layout()
	set_process(true)
	queue_redraw()


func _process(delta: float) -> void:
	_wheel_time += delta
	_selected_flash = max(0.0, _selected_flash - delta * 2.8)
	_update_center_button_idle_visual()
	queue_redraw()


func set_selected_map(map_name: String) -> void:
	if selected_map != map_name:
		_selected_flash = 1.0
	selected_map = map_name
	queue_redraw()


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		_update_hover_state(event.position)
		return

	if event is not InputEventMouseButton:
		return

	var mouse_event: InputEventMouseButton = event
	if mouse_event.button_index != MOUSE_BUTTON_LEFT:
		return

	var click_position: Vector2 = mouse_event.position
	var center: Vector2 = size / 2.0
	var delta: Vector2 = click_position - center
	var distance: float = delta.length()
	var outer_radius: float = min(size.x, size.y) * 0.48
	var inner_radius: float = outer_radius * 0.46

	if mouse_event.pressed:
		if distance <= inner_radius:
			_center_button_pressing = true
			_set_center_button_pressed_visual(true)
			accept_event()
			return

		if distance > inner_radius and distance <= outer_radius:
			var segment_index: int = _segment_index_from_angle(rad_to_deg(delta.angle()))
			if segment_index >= 0 and segment_index < MAP_ORDER.size():
				map_chosen.emit(MAP_ORDER[segment_index])
				accept_event()
			return
		return

	if not _center_button_pressing:
		return

	_center_button_pressing = false
	var released_inside_center: bool = distance <= inner_radius
	_set_center_button_pressed_visual(false)
	if released_inside_center:
		center_pressed.emit()
	accept_event()


func _draw() -> void:
	var center: Vector2 = size / 2.0
	var outer_radius: float = min(size.x, size.y) * 0.48
	var inner_radius: float = outer_radius * 0.46
	var gap_angle: float = 8.0
	var segment_angle: float = 360.0 / float(MAP_ORDER.size())

	draw_circle(center, outer_radius + 10.0, Color(0.015, 0.022, 0.022, 0.90))
	draw_circle(center, outer_radius + 7.0, Color(0.72, 0.57, 0.28, 0.24))
	draw_circle(center, outer_radius + 2.5, Color(0.43, 0.31, 0.12, 0.50))
	draw_circle(center, outer_radius - 2.0, Color(0.68, 0.52, 0.20, 0.14))
	_draw_orbit_lines(center, inner_radius, outer_radius)

	for index: int in MAP_ORDER.size():
		var map_name: String = MAP_ORDER[index]
		var start_deg: float = -90.0 + segment_angle * float(index) + gap_angle * 0.5
		var end_deg: float = -90.0 + segment_angle * float(index + 1) - gap_angle * 0.5
		var color: Color = MAP_BRIGHTNESS_TINTS.get(map_name, Color(1.16, 1.13, 1.06, 1.0))
		var segment_outer_radius: float = outer_radius
		if map_name == selected_map:
			segment_outer_radius *= SELECTED_SEGMENT_SCALE + _selected_flash * 0.018
			color = color.lightened(0.06 + _selected_flash * 0.08)
		if map_name == _hovered_map:
			segment_outer_radius *= SEGMENT_HOVER_SCALE
			color = color.lightened(0.08)
		_draw_segment(
			center,
			inner_radius + 10.0,
			segment_outer_radius,
			start_deg,
			end_deg,
			color,
			_map_cover_textures.get(map_name),
			map_name
		)
		if map_name == selected_map:
			_draw_selected_segment_glow(center, inner_radius + 7.0, segment_outer_radius + 7.0, start_deg, end_deg)
		_draw_segment_label(center, inner_radius, segment_outer_radius, start_deg, end_deg, _format_map_label(map_name), map_name)

	draw_circle(center, inner_radius + 14.0, Color(0.68, 0.54, 0.22, 0.44))
	draw_circle(center, inner_radius + 8.0, Color(0.20, 0.15, 0.08, 0.72))
	draw_circle(center, inner_radius + 2.0, Color(0.08, 0.08, 0.07, 0.64))
	draw_circle(center, inner_radius - 1.0, Color(0.76, 0.62, 0.26, 0.12))
	var pulse: float = 0.5 + 0.5 * sin(_wheel_time * 1.6)
	draw_arc(center, inner_radius + 18.0, _wheel_time * 0.22, TAU + _wheel_time * 0.22, 96, Color(0.88, 0.72, 0.34, 0.18 + pulse * 0.08), 2.0, true)


func _draw_segment(center: Vector2, inner_radius: float, outer_radius: float, start_deg: float, end_deg: float, color: Color, texture: Texture2D = null, map_name: String = "") -> void:
	var points: PackedVector2Array = PackedVector2Array()
	var uvs: PackedVector2Array = PackedVector2Array()
	var steps: int = 18
	var uv_shift: Vector2 = MAP_COVER_UV_OFFSETS.get(map_name, Vector2.ZERO)
	var uv_rect := Rect2(
		center - Vector2(outer_radius, outer_radius) + Vector2(outer_radius * uv_shift.x, outer_radius * uv_shift.y),
		Vector2(outer_radius * 2.0, outer_radius * 2.0)
	)

	for i: int in range(steps + 1):
		var t: float = float(i) / float(steps)
		var angle_deg: float = lerp(start_deg, end_deg, t)
		var angle_rad: float = deg_to_rad(angle_deg)
		var point := center + Vector2(cos(angle_rad), sin(angle_rad)) * outer_radius
		points.append(point)
		uvs.append(_point_to_uv(point, uv_rect))

	for j: int in range(steps, -1, -1):
		var t_back: float = float(j) / float(steps)
		var angle_back_deg: float = lerp(start_deg, end_deg, t_back)
		var angle_back_rad: float = deg_to_rad(angle_back_deg)
		var inner_point := center + Vector2(cos(angle_back_rad), sin(angle_back_rad)) * inner_radius
		points.append(inner_point)
		uvs.append(_point_to_uv(inner_point, uv_rect))

	if texture != null:
		var colors := PackedColorArray()
		for _i in points.size():
			colors.append(color)
		draw_polygon(points, colors, uvs, texture)
		draw_colored_polygon(points, Color(0.25, 0.20, 0.10, 0.08))
		draw_colored_polygon(points, Color(0.12, 0.09, 0.03, 0.06))
	else:
		draw_colored_polygon(points, color)

	draw_polyline(points, Color(0.86, 0.70, 0.34, 0.48), 2.2, true)


func _draw_selected_segment_glow(center: Vector2, inner_radius: float, outer_radius: float, start_deg: float, end_deg: float) -> void:
	var pulse: float = 0.5 + 0.5 * sin(_wheel_time * 2.0)
	var steps: int = 28
	var arc_color := Color(0.98, 0.78, 0.34, 0.42 + pulse * 0.20 + _selected_flash * 0.28)
	var inner_color := Color(0.92, 0.72, 0.30, 0.08 + pulse * 0.05 + _selected_flash * 0.08)
	var points := PackedVector2Array()
	for i: int in range(steps + 1):
		var t: float = float(i) / float(steps)
		var angle_rad: float = deg_to_rad(lerp(start_deg, end_deg, t))
		points.append(center + Vector2(cos(angle_rad), sin(angle_rad)) * outer_radius)
	for j: int in range(steps, -1, -1):
		var t_back: float = float(j) / float(steps)
		var angle_back_rad: float = deg_to_rad(lerp(start_deg, end_deg, t_back))
		points.append(center + Vector2(cos(angle_back_rad), sin(angle_back_rad)) * inner_radius)
	draw_colored_polygon(points, inner_color)
	var outer_arc := PackedVector2Array()
	for i: int in range(steps + 1):
		var t: float = float(i) / float(steps)
		var angle_rad: float = deg_to_rad(lerp(start_deg, end_deg, t))
		outer_arc.append(center + Vector2(cos(angle_rad), sin(angle_rad)) * outer_radius)
	draw_polyline(outer_arc, arc_color, 4.0, false)


func _draw_orbit_lines(center: Vector2, inner_radius: float, outer_radius: float) -> void:
	var ring_color := Color(0.80, 0.64, 0.30, 0.14)
	draw_arc(center, lerp(inner_radius, outer_radius, 0.26), _wheel_time * 0.12, TAU + _wheel_time * 0.12, 96, ring_color, 1.0, true)
	draw_arc(center, lerp(inner_radius, outer_radius, 0.66), -_wheel_time * 0.08, TAU - _wheel_time * 0.08, 96, Color(0.38, 0.62, 0.52, 0.10), 1.0, true)


func _draw_segment_label(center: Vector2, inner_radius: float, outer_radius: float, start_deg: float, end_deg: float, lines: Array[String], map_name: String) -> void:
	var font: Font = ThemeDB.fallback_font
	var font_size: int = SEGMENT_LABEL_FONT_SIZE
	var mid_deg: float = (start_deg + end_deg) * 0.5
	var mid_rad: float = deg_to_rad(mid_deg)
	var label_radius_factor: float = MAP_LABEL_RADIUS_FACTORS.get(map_name, 0.61)
	var label_radius: float = lerp(inner_radius, outer_radius, label_radius_factor)
	var anchor: Vector2 = center + Vector2(cos(mid_rad), sin(mid_rad)) * label_radius
	anchor += MAP_LABEL_OFFSETS.get(map_name, Vector2.ZERO)
	var total_height: float = float(lines.size()) * 20.0

	for index: int in range(lines.size()):
		var line: String = lines[index]
		var width: float = font.get_string_size(line, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
		var draw_pos: Vector2 = Vector2(
			anchor.x - width * 0.5,
			anchor.y - total_height * 0.5 + 18.0 + float(index) * 20.0
		)
		var backplate_size := Vector2(width + 14.0, 18.0)
		var backplate_rect := Rect2(
			draw_pos.x - 7.0,
			draw_pos.y - 15.0,
			backplate_size.x,
			backplate_size.y
		)
		draw_rect(backplate_rect, Color(0.03, 0.03, 0.03, 0.28), true)
		draw_string(font, draw_pos + Vector2(1, 2), line, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, Color(0, 0, 0, 0.82))
		draw_string(font, draw_pos, line, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, Color(0.97, 0.95, 0.88, 1.0))


func _segment_index_from_angle(angle_deg: float) -> int:
	var normalized: float = fposmod(angle_deg + 90.0, 360.0)
	var segment_angle: float = 360.0 / float(MAP_ORDER.size())
	return int(floor(normalized / segment_angle))


func _format_map_label(map_name: String) -> Array[String]:
	match map_name:
		"黄河地下陵寝":
			return ["黄河", "陵寝"]
		"秦岭皇陵":
			return ["秦岭", "皇陵"]
		"苗疆蛊墓":
			return ["苗疆", "蛊墓"]
		"楼兰废陵":
			return ["楼兰", "废陵"]
		"昆仑地宫":
			return ["昆仑", "地宫"]
		_:
			return ["其他", "..."]


func _setup_center_button() -> void:
	_center_button_root = Control.new()
	_center_button_root.name = "CenterButtonRoot"
	_center_button_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_center_button_root.z_index = 5
	add_child(_center_button_root)

	_center_button_texture = TextureRect.new()
	_center_button_texture.name = "CenterButtonTexture"
	_center_button_texture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_center_button_texture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_center_button_texture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_center_button_texture.texture = _load_texture(CENTER_BUTTON_TEXTURE_PATH)
	_center_button_root.add_child(_center_button_texture)

	_center_button_label = Label.new()
	_center_button_label.name = "CenterButtonLabel"
	_center_button_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_center_button_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_center_button_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_center_button_label.text = "开始\n游戏"
	_center_button_label.add_theme_color_override("font_color", Color(0.95, 0.96, 0.86, 0.95))
	_center_button_label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.55))
	_center_button_label.add_theme_constant_override("shadow_offset_x", 1)
	_center_button_label.add_theme_constant_override("shadow_offset_y", 2)
	_center_button_root.add_child(_center_button_label)


func _update_center_button_layout() -> void:
	if _center_button_root == null:
		return
	var center: Vector2 = size / 2.0
	var outer_radius: float = min(size.x, size.y) * 0.48
	var inner_radius: float = outer_radius * 0.46
	var button_diameter: float = inner_radius * 2.02
	var button_size: Vector2 = Vector2(button_diameter, button_diameter)
	_center_button_base_position = center - button_size * 0.5
	_center_button_root.position = _center_button_base_position
	_center_button_root.size = button_size
	_center_button_root.pivot_offset = button_size * 0.5
	_center_button_root.scale = Vector2.ONE
	_center_button_texture.position = Vector2.ZERO
	_center_button_texture.size = button_size
	_center_button_texture.modulate = Color(0.92, 0.90, 0.84, 0.96)
	_center_button_label.position = Vector2.ZERO
	_center_button_label.size = button_size
	_center_button_label.add_theme_font_size_override("font_size", int(round(button_diameter * 0.175)))


func _set_center_button_pressed_visual(pressed: bool) -> void:
	if _center_button_root == null:
		return
	if _center_button_tween != null and _center_button_tween.is_valid():
		_center_button_tween.kill()
	_center_button_tween = create_tween()
	if pressed:
		_center_button_tween.set_trans(Tween.TRANS_QUAD)
		_center_button_tween.set_ease(Tween.EASE_OUT)
		_center_button_tween.tween_property(_center_button_root, "position", _center_button_base_position + Vector2(0, CENTER_PRESS_OFFSET_Y), 0.08)
		_center_button_tween.parallel().tween_property(_center_button_root, "scale", Vector2(CENTER_PRESS_SCALE, CENTER_PRESS_SCALE), 0.08)
		_center_button_tween.parallel().tween_property(_center_button_texture, "modulate", Color(0.84, 0.82, 0.78, 0.98), 0.08)
		return

	_center_button_tween.set_trans(Tween.TRANS_BACK)
	_center_button_tween.set_ease(Tween.EASE_OUT)
	_center_button_tween.tween_property(_center_button_root, "position", _center_button_base_position, 0.16)
	_center_button_tween.parallel().tween_property(_center_button_root, "scale", Vector2.ONE, 0.16)
	_center_button_tween.parallel().tween_property(_center_button_texture, "modulate", Color(0.92, 0.90, 0.84, 0.96), 0.14)


func _update_center_button_idle_visual() -> void:
	if _center_button_root == null or _center_button_pressing:
		return
	if _center_button_tween != null and _center_button_tween.is_valid():
		return
	var pulse: float = 0.5 + 0.5 * sin(_wheel_time * 1.8)
	var scale: float = 1.0 + pulse * 0.018
	_center_button_root.position = _center_button_base_position
	_center_button_root.scale = Vector2(scale, scale)
	if _center_button_texture != null:
		_center_button_texture.modulate = Color(0.90 + pulse * 0.06, 0.88 + pulse * 0.05, 0.80 + pulse * 0.04, 0.92 + pulse * 0.06)
	if _center_button_label != null:
		_center_button_label.modulate = Color(1.0, 1.0, 1.0, 0.88 + pulse * 0.12)


func _update_center_cursor(local_position: Vector2) -> void:
	var center: Vector2 = size / 2.0
	var outer_radius: float = min(size.x, size.y) * 0.48
	var inner_radius: float = outer_radius * 0.46
	if local_position.distance_to(center) <= inner_radius:
		mouse_default_cursor_shape = CURSOR_POINTING_HAND
	elif not _hovered_map.is_empty():
		mouse_default_cursor_shape = CURSOR_POINTING_HAND
	else:
		mouse_default_cursor_shape = CURSOR_ARROW


func _on_resized() -> void:
	_update_center_button_layout()
	queue_redraw()


func _load_texture(path: String) -> Texture2D:
	if not FileAccess.file_exists(path):
		return null
	var image := Image.new()
	if image.load(path) != OK:
		return null
	return ImageTexture.create_from_image(image)


func _preload_map_covers() -> void:
	_map_cover_textures.clear()
	for map_name: String in MAP_COVER_TEXTURE_PATHS.keys():
		var texture_path: String = String(MAP_COVER_TEXTURE_PATHS[map_name])
		var texture := _load_texture(texture_path)
		if texture != null:
			_map_cover_textures[map_name] = texture


func _update_hover_state(local_position: Vector2) -> void:
	var center: Vector2 = size / 2.0
	var outer_radius: float = min(size.x, size.y) * 0.48
	var inner_radius: float = outer_radius * 0.46
	var delta: Vector2 = local_position - center
	var distance: float = delta.length()
	var hovered_map := ""
	if distance > inner_radius and distance <= outer_radius:
		var segment_index: int = _segment_index_from_angle(rad_to_deg(delta.angle()))
		if segment_index >= 0 and segment_index < MAP_ORDER.size():
			hovered_map = MAP_ORDER[segment_index]
	if hovered_map != _hovered_map:
		_hovered_map = hovered_map
		queue_redraw()
	_update_center_cursor(local_position)


func _point_to_uv(point: Vector2, uv_rect: Rect2) -> Vector2:
	var local: Vector2 = point - uv_rect.position
	return Vector2(
		clamp(local.x / uv_rect.size.x, 0.0, 1.0),
		clamp(local.y / uv_rect.size.y, 0.0, 1.0)
	)
