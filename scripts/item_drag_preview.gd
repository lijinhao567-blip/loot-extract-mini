class_name ItemDragPreview
extends Control

const ITEM_ICON_REGISTRY := preload("res://scripts/item_icon_registry.gd")
const ITEM_CATEGORY_ICON_ATLAS_PATH := "res://assets/items/item_category_icons_atlas.png"
const ITEM_CATEGORY_ICON_COLUMNS := 4
const ITEM_CATEGORY_ICON_ROWS := 2

var item: Dictionary = {}
var cell_size: int = 38
var item_category_icon_atlas: Texture2D


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	item_category_icon_atlas = _load_image_texture(ITEM_CATEGORY_ICON_ATLAS_PATH)


func _load_image_texture(texture_path: String) -> Texture2D:
	var image := Image.new()
	var err := image.load(texture_path)
	if err != OK:
		return null
	return ImageTexture.create_from_image(image)


func set_preview_item(new_item: Dictionary, new_cell_size: int) -> void:
	item = new_item.duplicate(true)
	item["x"] = 0
	item["y"] = 0
	cell_size = max(1, new_cell_size)
	var preview_size: Vector2 = Vector2(
		max(34, int(item.get("w", 1)) * cell_size),
		max(34, int(item.get("h", 1)) * cell_size)
	)
	custom_minimum_size = preview_size
	size = preview_size
	queue_redraw()


func _process(_delta: float) -> void:
	if bool(item.get("identifying", false)):
		queue_redraw()


func _draw() -> void:
	if item.is_empty():
		return
	var item_w: int = max(1, int(item.get("w", 1)))
	var item_h: int = max(1, int(item.get("h", 1)))
	var item_rect: Rect2 = Rect2(
		Vector2(2, 2),
		Vector2(item_w * cell_size - 4, item_h * cell_size - 4)
	)
	var quality_color: Color = Color(String(item.get("quality_color", "#DCE3E6")))
	var identified: bool = bool(item.get("identified", true))
	if not identified:
		quality_color = Color(0.02, 0.02, 0.02, 1.0)

	draw_rect(item_rect, quality_color.darkened(0.25), true)
	if identified:
		_draw_item_icon(item_rect)
	draw_rect(item_rect, quality_color.lightened(0.22) if not identified else quality_color, false, 2.0)
	if bool(item.get("identifying", false)):
		_draw_identify_spinner(item_rect)

	var font: Font = get_theme_default_font()
	var font_size: int = 12
	var item_name: String = String(item.get("name", "物品"))
	if not identified:
		item_name = "鉴定中" if bool(item.get("identifying", false)) else "%dx%d" % [item_w, item_h]
	var text_position: Vector2 = item_rect.position + Vector2(6, min(20, int(item_rect.size.y * 0.5)))
	draw_string(font, text_position, _shorten_name(item_name), HORIZONTAL_ALIGNMENT_LEFT, item_rect.size.x - 10, font_size, Color.WHITE)


func _draw_item_icon(item_rect: Rect2) -> void:
	var specific_icon: Texture2D = ITEM_ICON_REGISTRY.get_specific_icon(item)
	if specific_icon != null:
		_draw_specific_item_icon(specific_icon, item_rect)
		return
	if item_category_icon_atlas == null:
		return
	var icon_index: int = _get_item_icon_index()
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
	var icon_size: float = max(18.0, min(item_rect.size.x, item_rect.size.y) - 8.0)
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


func _get_item_icon_index() -> int:
	if item.has("skill_damage") or _item_has_damage_skill():
		return 0
	if item.has("durability") or item.has("max_durability") or _item_stat_value("armor") > 0:
		return 1
	if _item_stat_value("speed") != 0 or _item_stat_value("attack") != 0:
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


func _item_has_damage_skill() -> bool:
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


func _item_stat_value(stat_name: String) -> int:
	var stats_value: Variant = item.get("stats", {})
	if not stats_value is Dictionary:
		return 0
	return int((stats_value as Dictionary).get(stat_name, 0))


func _draw_identify_spinner(item_rect: Rect2) -> void:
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


func _shorten_name(item_name: String) -> String:
	if item_name.length() <= 6:
		return item_name
	return item_name.substr(0, 6)
