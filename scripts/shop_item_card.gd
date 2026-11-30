extends Button

const ITEM_ICON_REGISTRY := preload("res://scripts/item_icon_registry.gd")
const ITEM_CATEGORY_ICON_ATLAS_PATH := "res://assets/items/item_category_icons_atlas.png"
const ITEM_CATEGORY_ICON_COLUMNS := 4
const ITEM_CATEGORY_ICON_ROWS := 2

static var _atlas_texture: Texture2D

var _item: Dictionary = {}


func configure(item: Dictionary, show_group: bool) -> void:
	_item = item.duplicate(true)
	custom_minimum_size = Vector2(170, 196)
	text = ""
	clip_contents = true
	disabled = false

	for child: Node in get_children():
		child.queue_free()

	var item_name: String = String(_item.get("name", "Item"))
	var item_price: int = int(_item.get("price", 0))
	var item_quality: String = String(_item.get("quality", "Common"))
	var item_size: Array = _read_item_size(_item.get("size", [1, 1]))
	var group_text: String = String(_item.get("collection_group", "")).strip_edges()

	var content_margin := MarginContainer.new()
	content_margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	content_margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	content_margin.add_theme_constant_override("margin_left", 10)
	content_margin.add_theme_constant_override("margin_top", 10)
	content_margin.add_theme_constant_override("margin_right", 10)
	content_margin.add_theme_constant_override("margin_bottom", 10)
	add_child(content_margin)

	var content_vbox := VBoxContainer.new()
	content_vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	content_vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	content_vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	content_vbox.add_theme_constant_override("separation", 6)
	content_margin.add_child(content_vbox)

	var icon_center := CenterContainer.new()
	icon_center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	icon_center.custom_minimum_size = Vector2(0, 84)
	content_vbox.add_child(icon_center)

	var icon_texture: Texture2D = _get_item_icon(_item)
	if icon_texture != null:
		var icon_rect := TextureRect.new()
		icon_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		icon_rect.custom_minimum_size = Vector2(76, 76)
		icon_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon_rect.texture = icon_texture
		icon_center.add_child(icon_rect)

	var name_label := Label.new()
	name_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	name_label.text = item_name
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	name_label.add_theme_font_size_override("font_size", 15)
	content_vbox.add_child(name_label)

	var meta_lines: Array[String] = []
	meta_lines.append("%s  %sx%s" % [item_quality, int(item_size[0]), int(item_size[1])])
	if show_group and not group_text.is_empty():
		meta_lines.append(group_text)
	meta_lines.append("Price: %d" % item_price)

	var meta_label := Label.new()
	meta_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	meta_label.text = "\n".join(meta_lines)
	meta_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	meta_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	meta_label.add_theme_font_size_override("font_size", 13)
	content_vbox.add_child(meta_label)


func _get_item_icon(item: Dictionary) -> Texture2D:
	var specific_icon: Texture2D = ITEM_ICON_REGISTRY.get_specific_icon(item)
	if specific_icon != null:
		return specific_icon
	return _get_category_icon(item)


func _get_category_icon(item: Dictionary) -> Texture2D:
	var atlas: Texture2D = _get_atlas_texture()
	if atlas == null:
		return null
	var icon_index: int = _get_item_icon_index(item)
	if icon_index < 0:
		return null
	var atlas_cell_size := Vector2(
		float(atlas.get_width()) / float(ITEM_CATEGORY_ICON_COLUMNS),
		float(atlas.get_height()) / float(ITEM_CATEGORY_ICON_ROWS)
	)
	var atlas_texture := AtlasTexture.new()
	atlas_texture.atlas = atlas
	atlas_texture.region = Rect2(
		Vector2(float(icon_index % ITEM_CATEGORY_ICON_COLUMNS) * atlas_cell_size.x, float(icon_index / ITEM_CATEGORY_ICON_COLUMNS) * atlas_cell_size.y),
		atlas_cell_size
	)
	return atlas_texture


func _get_atlas_texture() -> Texture2D:
	if _atlas_texture != null:
		return _atlas_texture
	var image := Image.new()
	var err := image.load(ITEM_CATEGORY_ICON_ATLAS_PATH)
	if err != OK:
		return null
	_atlas_texture = ImageTexture.create_from_image(image)
	return _atlas_texture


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


func _read_item_size(size_value: Variant) -> Array:
	if size_value is Array and size_value.size() >= 2:
		return [int(size_value[0]), int(size_value[1])]
	if size_value is Vector2i:
		return [int(size_value.x), int(size_value.y)]
	if size_value is Vector2:
		return [int(size_value.x), int(size_value.y)]
	return [1, 1]
