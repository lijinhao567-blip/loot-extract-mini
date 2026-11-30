extends Control

@onready var map_label: Label = %MapLabel
@onready var mode_label: Label = %ModeLabel
@onready var stats_label: Label = %StatsLabel
@onready var equipment_list: VBoxContainer = %EquipmentList
@onready var special_skill_select: OptionButton = %SpecialSkillSelect
@onready var special_skill_info: Label = %SpecialSkillInfo
@onready var carry_summary: Label = %CarrySummary
@onready var carry_grid: WarehouseGrid = %CarryGrid
@onready var carry_list: VBoxContainer = %CarryList
@onready var selected_carry_label: Label = %SelectedCarryLabel
@onready var remove_carry_button: Button = %RemoveCarryButton
@onready var hint_dialog: AcceptDialog = %HintDialog

var selected_carry_item: Dictionary = {}
var special_skill_ids: Array[String] = []


func _ready() -> void:
	UiArt.apply_scene(self)
	if SaveManager.active_save.is_empty():
		get_tree().call_deferred("change_scene_to_file", "res://scenes/start_menu.tscn")
		return
	carry_grid.item_selected.connect(_on_carry_item_selected)
	carry_grid.item_dropped.connect(_on_carry_item_dropped)
	special_skill_select.item_selected.connect(_on_special_skill_selected)
	_refresh_page()


func _refresh_page() -> void:
	map_label.text = "地图：%s" % SaveManager.selected_map
	mode_label.text = "模式：%s" % SaveManager.selected_mode
	_refresh_stats()
	_refresh_equipment()
	_refresh_special_skills()
	_refresh_carry()


func _refresh_stats() -> void:
	var stats: Dictionary = SaveManager.get_player_stats()
	stats_label.text = "血量：%d    护甲：%d\n速度：%d    攻击：%d" % [
		int(stats.get("hp", 0)),
		int(stats.get("armor", 0)),
		int(stats.get("speed", 0)),
		int(stats.get("attack", 0)),
	]


func _refresh_equipment() -> void:
	for child: Node in equipment_list.get_children():
		child.queue_free()

	for slot_name: String in ["armor", "accessory", "backpack", "weapon", "safe"]:
		var label: Label = Label.new()
		var item: Dictionary = SaveManager.get_equipment_item(slot_name)
		if item.is_empty():
			label.text = "%s：未装备" % _slot_display(slot_name)
		else:
			label.text = "%s：%s" % [_slot_display(slot_name), String(item.get("name", "未命名装备"))]
		equipment_list.add_child(label)


func _refresh_special_skills() -> void:
	special_skill_ids = []
	special_skill_select.clear()
	var selected_id: String = SaveManager.get_selected_special_skill_id()
	var selected_index: int = 0
	for skill: Dictionary in DataManager.get_special_skills():
		var skill_id: String = String(skill.get("id", "none"))
		special_skill_ids.append(skill_id)
		special_skill_select.add_item(String(skill.get("name", "特殊技能")))
		if skill_id == selected_id:
			selected_index = special_skill_ids.size() - 1
	if special_skill_ids.is_empty():
		special_skill_ids.append("none")
		special_skill_select.add_item("不携带特殊技能")
	special_skill_select.select(selected_index)
	_update_special_skill_info(special_skill_ids[selected_index])


func _on_special_skill_selected(index: int) -> void:
	if index < 0 or index >= special_skill_ids.size():
		return
	var skill_id: String = special_skill_ids[index]
	SaveManager.update_special_skill(skill_id)
	_update_special_skill_info(skill_id)


func _update_special_skill_info(skill_id: String) -> void:
	var skill: Dictionary = DataManager.get_special_skill(skill_id)
	if skill.is_empty():
		special_skill_info.text = "不携带特殊技能"
		return
	special_skill_info.text = "%s\n%s\n次数：%s  冷却：%s  效果数：%d" % [
		String(skill.get("name", "特殊技能")),
		String(skill.get("description", "后续按文档填写具体效果。")),
		String(skill.get("uses_per_battle", "-")),
		String(skill.get("cooldown", 0)),
		_get_skill_effect_count(skill),
	]


func _get_skill_effect_count(skill: Dictionary) -> int:
	var effects_value: Variant = skill.get("effects", [])
	if effects_value is Array:
		return (effects_value as Array).size()
	return 0


func _refresh_carry() -> void:
	for child: Node in carry_list.get_children():
		child.queue_free()

	var run_items: Array[Dictionary] = SaveManager.get_run_backpack_items()
	var insurance_items: Array[Dictionary] = SaveManager.get_run_insurance_items()
	var keycase_items: Array[Dictionary] = SaveManager.get_keycase_items()
	var used_area: int = SaveManager.get_items_area(run_items)
	var insurance_area: int = SaveManager.get_items_area(insurance_items)
	var keycase_area: int = SaveManager.get_items_area(keycase_items)
	var backpack_capacity: int = SaveManager.get_run_backpack_capacity()
	var insurance_capacity: int = SaveManager.get_run_insurance_capacity()
	var keycase_capacity: int = SaveManager.get_keycase_capacity()
	var backpack_grid_size: Vector2i = _grid_size_from_capacity(backpack_capacity)
	_normalize_display_positions(run_items, backpack_grid_size)
	carry_grid.configure_grid(backpack_grid_size.x, backpack_grid_size.y, 38)
	carry_grid.set_items(run_items)
	carry_summary.text = "入局背包：%d/%d    保险箱：%d/%d    钥匙卡包：%d/%d" % [used_area, backpack_capacity, insurance_area, insurance_capacity, keycase_area, keycase_capacity]
	selected_carry_item = {}
	selected_carry_label.text = "未选中携带物品"
	remove_carry_button.disabled = true

	if run_items.is_empty() and insurance_items.is_empty() and keycase_items.is_empty():
		var empty_label: Label = Label.new()
		empty_label.text = "暂未携带入局道具。可在仓库页把任意物品放入背包，非武器放入保险箱，钥匙放入钥匙卡包。"
		empty_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		carry_list.add_child(empty_label)
		return

	if not run_items.is_empty():
		_add_carry_section_label("本局背包")
	for item: Dictionary in run_items:
		_add_carry_item_label(item)
	if not insurance_items.is_empty():
		_add_carry_section_label("本局保险箱")
	for item: Dictionary in insurance_items:
		_add_carry_item_label(item)
	if not keycase_items.is_empty():
		_add_carry_section_label("%s（死亡不掉）" % SaveManager.get_keycase_tier_display())
	for item: Dictionary in keycase_items:
		_add_carry_item_label(item)


func _add_carry_section_label(text: String) -> void:
	var label: Label = Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", 16)
	carry_list.add_child(label)


func _add_carry_item_label(item: Dictionary) -> void:
	var label: Label = Label.new()
	label.text = "%s    %s品质    %dx%d" % [
		String(item.get("name", "入局物品")),
		String(item.get("quality", "白")),
		int(item.get("w", 1)),
		int(item.get("h", 1)),
	]
	carry_list.add_child(label)


func _on_carry_item_selected(item: Dictionary) -> void:
	selected_carry_item = item.duplicate(true)
	selected_carry_label.text = "已选中：%s" % String(item.get("name", "入局物品"))
	remove_carry_button.disabled = false


func _on_carry_item_dropped(item: Dictionary, global_position: Vector2) -> void:
	var item_id: String = String(item.get("id", ""))
	if item_id.is_empty():
		return
	if not carry_grid.get_global_rect().has_point(global_position):
		_show_hint("请把物品拖到入局背包格子内。")
		return
	var target_cell: Vector2i = carry_grid.get_cell_at_global(global_position)
	var result: Dictionary = SaveManager.move_run_backpack_item_to_position(item_id, target_cell.x, target_cell.y)
	_refresh_page()
	if not bool(result.get("ok", false)):
		_show_hint(String(result.get("message", "目标位置放不下。")))


func _on_remove_carry_pressed() -> void:
	if selected_carry_item.is_empty():
		_show_hint("请先点击格子中的携带物品。")
		return
	var result: Dictionary = SaveManager.move_run_backpack_item_to_warehouse(String(selected_carry_item.get("id", "")))
	_refresh_page()
	if bool(result.get("ok", false)):
		_show_hint(String(result.get("message", "已移回仓库。")))
	else:
		_show_hint(String(result.get("message", "移回失败。")))


func _on_clear_carry_pressed() -> void:
	var result: Dictionary = SaveManager.move_all_run_backpack_items_to_warehouse()
	_refresh_page()
	_show_hint(String(result.get("message", "入局背包已处理。")))


func _on_start_run_pressed() -> void:
	if SaveManager.selected_mode.is_empty():
		_show_hint("请先返回主界面选择地图和模式。")
		return
	get_tree().change_scene_to_file("res://scenes/raid_map.tscn")


func _on_back_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/main_hub.tscn")


func _show_hint(message: String) -> void:
	hint_dialog.dialog_text = message
	hint_dialog.popup_centered()


func _slot_display(slot_name: String) -> String:
	match slot_name:
		"armor":
			return "盔甲"
		"accessory":
			return "饰品"
		"backpack":
			return "背包"
		"weapon":
			return "武器"
		"safe":
			return "保险"
		_:
			return "装备"


func _grid_size_from_capacity(capacity: int) -> Vector2i:
	if capacity <= 2:
		return Vector2i(2, 1)
	if capacity <= 4:
		return Vector2i(2, 2)
	if capacity <= 6:
		return Vector2i(3, 2)
	if capacity <= 12:
		return Vector2i(4, 3)
	if capacity <= 18:
		return Vector2i(6, 3)
	var columns: int = int(ceil(sqrt(float(capacity))))
	var rows: int = int(ceil(float(capacity) / float(columns)))
	return Vector2i(columns, rows)


func _normalize_display_positions(items: Array[Dictionary], grid_size: Vector2i) -> void:
	var placed_items: Array[Dictionary] = []
	for item: Dictionary in items:
		_apply_item_size_fields(item)
		var item_x: int = int(item.get("x", -1))
		var item_y: int = int(item.get("y", -1))
		if item_x >= 0 and item_y >= 0 and _can_place_item(placed_items, item_x, item_y, _get_item_w(item), _get_item_h(item), grid_size):
			placed_items.append(item)
			continue
		var position: Vector2i = _find_space(placed_items, grid_size, _get_item_w(item), _get_item_h(item))
		item["x"] = position.x
		item["y"] = position.y
		if position.x >= 0:
			placed_items.append(item)


func _find_space(items: Array[Dictionary], grid_size: Vector2i, item_w: int, item_h: int) -> Vector2i:
	for y: int in range(grid_size.y - item_h + 1):
		for x: int in range(grid_size.x - item_w + 1):
			if _can_place_item(items, x, y, item_w, item_h, grid_size):
				return Vector2i(x, y)
	return Vector2i(-1, -1)


func _can_place_item(items: Array[Dictionary], grid_x: int, grid_y: int, item_w: int, item_h: int, grid_size: Vector2i) -> bool:
	if grid_x < 0 or grid_y < 0 or grid_x + item_w > grid_size.x or grid_y + item_h > grid_size.y:
		return false
	for item: Dictionary in items:
		var other_x: int = int(item.get("x", -1))
		var other_y: int = int(item.get("y", -1))
		var other_w: int = _get_item_w(item)
		var other_h: int = _get_item_h(item)
		var separated: bool = grid_x + item_w <= other_x or other_x + other_w <= grid_x or grid_y + item_h <= other_y or other_y + other_h <= grid_y
		if not separated:
			return false
	return true


func _apply_item_size_fields(item: Dictionary) -> void:
	item["w"] = _get_item_w(item)
	item["h"] = _get_item_h(item)


func _get_item_w(item: Dictionary) -> int:
	var size: Array = _read_item_size_array(item.get("size", [int(item.get("w", 1)), int(item.get("h", 1))]))
	return max(1, int(size[0]))


func _get_item_h(item: Dictionary) -> int:
	var size: Array = _read_item_size_array(item.get("size", [int(item.get("w", 1)), int(item.get("h", 1))]))
	return max(1, int(size[1]))


func _read_item_size_array(size_value: Variant) -> Array:
	if size_value is Array and size_value.size() >= 2:
		return [int(size_value[0]), int(size_value[1])]
	if size_value is Vector2i:
		return [int(size_value.x), int(size_value.y)]
	if size_value is Vector2:
		return [int(size_value.x), int(size_value.y)]
	return [1, 1]
