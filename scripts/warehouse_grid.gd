class_name WarehouseGrid
extends Control

const ITEM_DRAG_PREVIEW_SCRIPT := preload("res://scripts/item_drag_preview.gd")
const ITEM_ICON_REGISTRY := preload("res://scripts/item_icon_registry.gd")
const GRID_TEXTURE_PATH := "res://assets/ui/inventory_grid_texture.png"
const ITEM_CATEGORY_ICON_ATLAS_PATH := "res://assets/items/item_category_icons_atlas.png"
const ITEM_CATEGORY_ICON_COLUMNS := 4
const ITEM_CATEGORY_ICON_ROWS := 2

signal item_selected(item: Dictionary)
signal item_moved(item_id: String, grid_x: int, grid_y: int)
signal item_dropped(item: Dictionary, global_position: Vector2)
signal item_context_requested(item: Dictionary, global_position: Vector2)

@export var columns: int = 12
@export var rows: int = 10
@export var cell_size: int = 38

var items: Array[Dictionary] = []
var dragging_item: Dictionary = {}
var drag_start_position: Vector2 = Vector2.ZERO
var drag_current_position: Vector2 = Vector2.ZERO
var drag_started: bool = false
var drag_threshold: float = 6.0
var drag_preview: Control
var grid_texture: Texture2D
var item_category_icon_atlas: Texture2D


func _ready() -> void:
	grid_texture = _load_image_texture(GRID_TEXTURE_PATH)
	item_category_icon_atlas = _load_image_texture(ITEM_CATEGORY_ICON_ATLAS_PATH)
	custom_minimum_size = Vector2(columns * cell_size, rows * cell_size)
	queue_redraw()


func _load_image_texture(texture_path: String) -> Texture2D:
	var image := Image.new()
	var err := image.load(texture_path)
	if err != OK:
		return null
	return ImageTexture.create_from_image(image)


func _process(_delta: float) -> void:
	if _has_identifying_item():
		queue_redraw()


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mouse_event: InputEventMouseButton = event
		if mouse_event.button_index == MOUSE_BUTTON_RIGHT and mouse_event.pressed:
			var context_item: Dictionary = _get_item_at(mouse_event.position)
			if not context_item.is_empty():
				item_context_requested.emit(context_item, get_global_mouse_position())
			return
		if mouse_event.button_index != MOUSE_BUTTON_LEFT:
			return
		if mouse_event.pressed:
			drag_start_position = mouse_event.position
			drag_current_position = mouse_event.position
			dragging_item = _get_item_at(mouse_event.position)
			drag_started = false
		else:
			_finish_drag_release(get_global_mouse_position())
	elif event is InputEventMouseMotion:
		var motion_event: InputEventMouseMotion = event
		if dragging_item.is_empty():
			return
		drag_current_position = motion_event.position
		if drag_start_position.distance_to(drag_current_position) >= drag_threshold:
			drag_started = true
			_update_global_drag_preview()
			queue_redraw()


func _input(event: InputEvent) -> void:
	if dragging_item.is_empty():
		return
	if event is InputEventMouseMotion:
		drag_current_position = get_global_transform().affine_inverse() * get_global_mouse_position()
		if drag_start_position.distance_to(drag_current_position) >= drag_threshold:
			drag_started = true
			_update_global_drag_preview()
			queue_redraw()
	elif event is InputEventMouseButton:
		var mouse_event: InputEventMouseButton = event
		if mouse_event.button_index == MOUSE_BUTTON_LEFT and not mouse_event.pressed:
			_finish_drag_release(get_global_mouse_position())


func _finish_drag_release(global_position: Vector2) -> void:
	if dragging_item.is_empty():
		return
	if drag_started:
		item_dropped.emit(dragging_item.duplicate(true), global_position)
	else:
		item_selected.emit(dragging_item)
	_clear_global_drag_preview()
	dragging_item = {}
	drag_started = false
	queue_redraw()


func set_items(new_items: Array[Dictionary]) -> void:
	items = new_items.duplicate(true)
	queue_redraw()


func configure_grid(new_columns: int, new_rows: int, new_cell_size: int = -1) -> void:
	columns = max(1, new_columns)
	rows = max(1, new_rows)
	if new_cell_size > 0:
		cell_size = new_cell_size
	custom_minimum_size = Vector2(columns * cell_size, rows * cell_size)
	queue_redraw()


func _draw() -> void:
	var background_rect: Rect2 = Rect2(Vector2.ZERO, Vector2(columns * cell_size, rows * cell_size))
	draw_rect(background_rect, Color(0.016, 0.020, 0.019, 1.0), true)
	if grid_texture != null:
		draw_texture_rect(grid_texture, background_rect, false, Color(0.92, 0.88, 0.76, 0.58))
	_draw_grid_vignette(background_rect)
	draw_rect(background_rect, Color(0.68, 0.50, 0.24, 0.36), false, 2.0)
	draw_rect(background_rect.grow(-3), Color(1.0, 0.82, 0.42, 0.08), false, 1.0)

	for x: int in range(columns + 1):
		var x_pos: float = float(x * cell_size)
		var v_line_color := Color(0.56, 0.43, 0.22, 0.30)
		if x % 3 == 0:
			v_line_color = Color(0.70, 0.52, 0.25, 0.36)
		draw_line(Vector2(x_pos, 0), Vector2(x_pos, rows * cell_size), v_line_color, 1.0)

	for y: int in range(rows + 1):
		var y_pos: float = float(y * cell_size)
		var h_line_color := Color(0.56, 0.43, 0.22, 0.30)
		if y % 3 == 0:
			h_line_color = Color(0.70, 0.52, 0.25, 0.36)
		draw_line(Vector2(0, y_pos), Vector2(columns * cell_size, y_pos), h_line_color, 1.0)

	for item: Dictionary in items:
		_draw_item(item)


func _draw_grid_vignette(background_rect: Rect2) -> void:
	draw_rect(background_rect, Color(0.0, 0.0, 0.0, 0.10), true)
	draw_rect(Rect2(background_rect.position, Vector2(background_rect.size.x, 18)), Color(1.0, 0.88, 0.54, 0.06), true)
	draw_rect(Rect2(Vector2(0, background_rect.size.y - 22), Vector2(background_rect.size.x, 22)), Color(0.0, 0.0, 0.0, 0.18), true)
	draw_rect(Rect2(background_rect.position, Vector2(18, background_rect.size.y)), Color(0.0, 0.0, 0.0, 0.12), true)
	draw_rect(Rect2(Vector2(background_rect.size.x - 18, 0), Vector2(18, background_rect.size.y)), Color(0.0, 0.0, 0.0, 0.12), true)


func _draw_item(item: Dictionary) -> void:
	if drag_started and String(item.get("id", "")) == String(dragging_item.get("id", "")):
		return
	_draw_item_at(item, Vector2(int(item.get("x", -1)) * cell_size + 2, int(item.get("y", -1)) * cell_size + 2))


func _draw_item_at(item: Dictionary, item_position: Vector2) -> void:
	var grid_x: int = int(item.get("x", -1))
	var grid_y: int = int(item.get("y", -1))
	var item_w: int = int(item.get("w", 1))
	var item_h: int = int(item.get("h", 1))
	if grid_x < 0 or grid_y < 0:
		return

	var item_rect: Rect2 = Rect2(
		item_position,
		Vector2(item_w * cell_size - 4, item_h * cell_size - 4)
	)
	var quality_color: Color = Color(String(item.get("quality_color", "#DCE3E6")))
	var identified: bool = bool(item.get("identified", true))
	if not identified:
		quality_color = Color(0.02, 0.02, 0.02, 1.0)
	var item_fill := quality_color.darkened(0.52)
	if identified:
		item_fill = item_fill.lerp(Color(0.050, 0.044, 0.034, 1.0), 0.36)
	draw_rect(Rect2(item_rect.position + Vector2(3, 4), item_rect.size), Color(0, 0, 0, 0.30), true)
	draw_rect(item_rect, item_fill, true)
	draw_rect(Rect2(item_rect.position, Vector2(item_rect.size.x, max(8.0, item_rect.size.y * 0.22))), Color(1.0, 0.94, 0.72, 0.08), true)
	draw_rect(item_rect.grow(-2), Color(0.02, 0.018, 0.014, 0.36), true)
	if identified:
		_draw_item_icon(item, item_rect)
	draw_rect(Rect2(item_rect.position + Vector2(3, 3), Vector2(4, item_rect.size.y - 6)), quality_color.lightened(0.12), true)
	draw_rect(item_rect, quality_color.lightened(0.22) if not identified else quality_color, false, 2.0)
	draw_rect(item_rect.grow(-3), Color(1.0, 0.90, 0.62, 0.10), false, 1.0)
	if not identified:
		_draw_unidentified_noise(item_rect)
	if bool(item.get("identifying", false)):
		_draw_identify_spinner(item, item_rect)

	var font: Font = get_theme_default_font()
	var font_size: int = 12
	var item_name: String = String(item.get("name", "物品"))
	if not identified:
		item_name = "鉴定中" if bool(item.get("identifying", false)) else "%dx%d" % [item_w, item_h]
	var label: String = _shorten_name(item_name)
	var text_position: Vector2 = item_rect.position + Vector2(6, min(20, int(item_rect.size.y * 0.5)))
	draw_string(font, text_position + Vector2(1, 1), label, HORIZONTAL_ALIGNMENT_LEFT, item_rect.size.x - 10, font_size, Color(0, 0, 0, 0.58))
	draw_string(font, text_position, label, HORIZONTAL_ALIGNMENT_LEFT, item_rect.size.x - 10, font_size, Color.WHITE)


func _draw_item_icon(item: Dictionary, item_rect: Rect2) -> void:
	var specific_icon: Texture2D = ITEM_ICON_REGISTRY.get_specific_icon(item)
	if specific_icon != null:
		_draw_specific_item_icon(specific_icon, item_rect)
		return
	if item_category_icon_atlas == null:
		return
	var icon_index: int = _get_item_icon_index(item)
	if icon_index < 0:
		return
	var atlas_cell_size := Vector2(
		float(item_category_icon_atlas.get_width()) / float(ITEM_CATEGORY_ICON_COLUMNS),
		float(item_category_icon_atlas.get_height()) / float(ITEM_CATEGORY_ICON_ROWS)
	)
	var source_rect := Rect2(
		Vector2(float(icon_index % ITEM_CATEGORY_ICON_COLUMNS) * atlas_cell_size.x, float(icon_index / ITEM_CATEGORY_ICON_COLUMNS) * atlas_cell_size.y),
		atlas_cell_size
	)
	var icon_size: float = min(item_rect.size.x, item_rect.size.y) - 8.0
	if item_rect.size.x > item_rect.size.y * 1.45:
		icon_size = item_rect.size.y - 8.0
	elif item_rect.size.y > item_rect.size.x * 1.45:
		icon_size = item_rect.size.x - 8.0
	icon_size = max(18.0, icon_size)
	var target_rect := Rect2(item_rect.get_center() - Vector2(icon_size, icon_size) * 0.5, Vector2(icon_size, icon_size))
	draw_texture_rect_region(item_category_icon_atlas, target_rect, source_rect, Color(1, 1, 1, 0.86))


func _draw_specific_item_icon(icon: Texture2D, item_rect: Rect2) -> void:
	var icon_size := icon.get_size()
	if icon_size.x <= 0.0 or icon_size.y <= 0.0:
		return
	var max_width: float = max(18.0, item_rect.size.x - 8.0)
	var max_height: float = max(18.0, item_rect.size.y - 8.0)
	var scale: float = min(max_width / icon_size.x, max_height / icon_size.y)
	var draw_size := icon_size * scale
	var target_rect := Rect2(item_rect.get_center() - draw_size * 0.5, draw_size)
	draw_texture_rect(icon, target_rect, false, Color(1, 1, 1, 0.94))


func _get_item_icon_index(item: Dictionary) -> int:
	if item.has("skill_damage") or _item_has_damage_skill(item):
		return 0
	if item.has("durability") or item.has("max_durability") or _item_stat_value(item, "armor") > 0:
		return 1
	if _item_stat_value(item, "speed") != 0 or _item_stat_value(item, "attack") != 0:
		return 2
	if item.has("capacity"):
		if int(item.get("price", 0)) == 0 and int(item.get("capacity", 0)) <= 9:
			return 4
		return 3
	if item.has("heal"):
		return 5
	if item.has("collection_group") or item.has("collection_groups"):
		return 6
	return 7


func _item_has_damage_skill(item: Dictionary) -> bool:
	var skill_value: Variant = item.get("skill", {})
	if not skill_value is Dictionary:
		return false
	var effects_value: Variant = (skill_value as Dictionary).get("effects", [])
	if not effects_value is Array:
		return false
	for effect_value: Variant in effects_value as Array:
		if effect_value is Dictionary and String((effect_value as Dictionary).get("type", "")) == "damage":
			return true
	return false


func _item_stat_value(item: Dictionary, stat_name: String) -> int:
	var stats_value: Variant = item.get("stats", {})
	if not stats_value is Dictionary:
		return 0
	return int((stats_value as Dictionary).get(stat_name, 0))


func _draw_unidentified_noise(item_rect: Rect2) -> void:
	var stripe_color := Color(0.72, 0.88, 0.90, 0.08)
	var y := item_rect.position.y + 8.0
	while y < item_rect.end.y - 6.0:
		draw_line(Vector2(item_rect.position.x + 8.0, y), Vector2(item_rect.end.x - 8.0, y + 4.0), stripe_color, 1.0)
		y += 10.0


func _draw_identify_spinner(item: Dictionary, item_rect: Rect2) -> void:
	var duration: float = max(0.1, float(item.get("identify_duration", 1.0)))
	var started_at: float = float(item.get("identify_started_at", Time.get_ticks_msec() / 1000.0))
	var elapsed: float = max(0.0, Time.get_ticks_msec() / 1000.0 - started_at)
	var loop_progress: float = fmod(elapsed, 1.0)
	var total_progress: float = clamp(elapsed / duration, 0.0, 1.0)
	var center: Vector2 = item_rect.get_center()
	var radius: float = max(10.0, min(item_rect.size.x, item_rect.size.y) * 0.36)
	var start_angle: float = -PI * 0.5 + loop_progress * TAU
	var end_angle: float = start_angle + TAU * 0.72
	draw_arc(center, radius, 0.0, TAU, 48, Color(0.25, 0.32, 0.34, 0.85), 3.0, true)
	draw_arc(center, radius, start_angle, end_angle, 32, Color(0.82, 0.95, 1.0, 1.0), 4.0, true)
	draw_arc(center, radius + 5.0, -PI * 0.5, -PI * 0.5 + TAU * total_progress, 48, Color(1.0, 0.86, 0.44, 0.9), 2.0, true)


func _update_global_drag_preview() -> void:
	if dragging_item.is_empty():
		return
	if drag_preview == null or not is_instance_valid(drag_preview):
		_create_global_drag_preview()
	drag_preview.set_preview_item(dragging_item, cell_size)
	drag_preview.position = get_viewport().get_mouse_position() - drag_preview.size * 0.5


func _create_global_drag_preview() -> void:
	drag_preview = ITEM_DRAG_PREVIEW_SCRIPT.new()
	drag_preview.mouse_filter = Control.MOUSE_FILTER_IGNORE
	drag_preview.z_index = 1000
	var canvas_layer: CanvasLayer = _find_parent_canvas_layer()
	if canvas_layer != null:
		canvas_layer.add_child(drag_preview)
	else:
		get_tree().root.add_child(drag_preview)


func _clear_global_drag_preview() -> void:
	if drag_preview != null and is_instance_valid(drag_preview):
		drag_preview.queue_free()
	drag_preview = null


func _get_drag_preview_size() -> Vector2:
	return Vector2(
		max(34, int(dragging_item.get("w", 1)) * cell_size),
		max(34, int(dragging_item.get("h", 1)) * cell_size)
	)


func _get_drag_preview_label() -> String:
	var item_name: String = String(dragging_item.get("name", "物品"))
	if not bool(dragging_item.get("identified", true)):
		item_name = "未知%dx%d" % [int(dragging_item.get("w", 1)), int(dragging_item.get("h", 1))]
	return _shorten_name(item_name)


func _find_parent_canvas_layer() -> CanvasLayer:
	var node: Node = self
	while node != null:
		if node is CanvasLayer:
			return node as CanvasLayer
		node = node.get_parent()
	return null


func _shorten_name(item_name: String) -> String:
	if item_name.length() <= 6:
		return item_name
	return item_name.substr(0, 6)


func _has_identifying_item() -> bool:
	for item: Dictionary in items:
		if bool(item.get("identifying", false)):
			return true
	if drag_started and bool(dragging_item.get("identifying", false)):
		return true
	return false


func _get_item_at(local_position: Vector2) -> Dictionary:
	var cell: Vector2i = _position_to_cell(local_position)
	var grid_x: int = cell.x
	var grid_y: int = cell.y
	for i: int in range(items.size() - 1, -1, -1):
		var item: Dictionary = items[i]
		var item_x: int = int(item.get("x", -1))
		var item_y: int = int(item.get("y", -1))
		if item_x < 0 or item_y < 0:
			continue
		var item_w: int = int(item.get("w", 1))
		var item_h: int = int(item.get("h", 1))
		if grid_x >= item_x and grid_x < item_x + item_w and grid_y >= item_y and grid_y < item_y + item_h:
			return item.duplicate(true)
	return {}


func _position_to_cell(local_position: Vector2) -> Vector2i:
	return Vector2i(
		int(floor(local_position.x / float(cell_size))),
		int(floor(local_position.y / float(cell_size)))
	)


func get_cell_at_global(global_position: Vector2) -> Vector2i:
	return _position_to_cell(get_global_transform().affine_inverse() * global_position)
