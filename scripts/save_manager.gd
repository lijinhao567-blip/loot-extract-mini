extends Node

const MAX_SAVES := 6
const SAVE_DIR := "user://saves/"
const STORAGE_COLUMNS := 12
const STORAGE_ROWS := 10

const QUALITY_COLORS: Dictionary = {
	"白": "#DCE3E6",
	"绿": "#7DDB77",
	"蓝": "#70C8FF",
	"紫": "#C8A7FF",
	"金": "#F3C85A",
	"红": "#FF6666",
}

var selected_map: String = "黄河地下陵寝"
var selected_mode: String = "凡陵"
var active_save: Dictionary = {}

var map_rules: Dictionary = {
	"黄河地下陵寝": ["凡陵", "秘陵"],
	"秦岭龙脉皇陵": ["凡陵", "秘陵"],
	"苗疆蛊墓": ["秘陵", "天陵"],
	"沙漠楼兰废陵": ["秘陵", "天陵"],
	"昆仑仙墟地宫": ["天陵"],
}

var map_descriptions: Dictionary = {
	"黄河地下陵寝": "凡陵入门地宫，河泥、陶器和古铜钱较多，适合熟悉摸金节奏。",
	"秦岭龙脉皇陵": "龙脉皇陵支脉，机关与石俑更密集，完整陪葬品出现率更高。",
	"苗疆蛊墓": "秘陵起步的蛊墓，蛊尸与供箱并存，收益和风险都会明显抬升。",
	"沙漠楼兰废陵": "楼兰废陵埋于风沙之下，撤离窗口短，高价值器物更常见。",
	"昆仑仙墟地宫": "天陵级地宫，机关傀儡守护核心秘藏，适合后期高压摸金。",
}


func _ready() -> void:
	DirAccess.make_dir_absolute(SAVE_DIR)


func get_map_modes(map_name: String) -> Array[String]:
	var modes_variant: Variant = map_rules.get(map_name, [])
	if modes_variant is Array:
		var result: Array[String] = []
		for mode_name in modes_variant:
			result.append(String(mode_name))
		return result
	return []


func get_map_description(map_name: String) -> String:
	return String(map_descriptions.get(map_name, "其他地图仍在开发中。"))


func list_saves() -> Array[Dictionary]:
	DirAccess.make_dir_absolute(SAVE_DIR)
	var saves: Array[Dictionary] = []
	var dir := DirAccess.open(SAVE_DIR)
	if dir == null:
		return saves

	dir.list_dir_begin()
	var file_name: String = dir.get_next()
	while file_name != "":
		if not dir.current_is_dir() and file_name.ends_with(".json"):
			var path: String = SAVE_DIR + file_name
			var file := FileAccess.open(path, FileAccess.READ)
			if file:
				var data: Variant = JSON.parse_string(file.get_as_text())
				if data is Dictionary:
					data["file_path"] = path
					saves.append(data)
		file_name = dir.get_next()
	dir.list_dir_end()

	saves.sort_custom(func(a: Dictionary, b: Dictionary): return a.get("created_unix", 0) > b.get("created_unix", 0))
	return saves


func create_new_save() -> Dictionary:
	var saves: Array[Dictionary] = list_saves()
	if saves.size() >= MAX_SAVES:
		return {}

	var save_index: int = saves.size() + 1
	var now: int = int(Time.get_unix_time_from_system())
	var save_data: Dictionary = {
		"slot_name": "行动者 %d" % save_index,
		"level": 1,
		"player_id": "SZ-%s" % _make_short_id(),
		"created_at": Time.get_datetime_string_from_unix_time(now, true),
		"created_unix": now,
		"inventory": [],
		"credits": 0,
		"collection": [],
		"avatar_color": "#B2E870",
		"character_id": "role_1",
		"selected_special_skill": "none",
		"warehouse_items": [],
		"backpack_items": [],
		"insurance_items": [],
		"keycase_tier": "basic",
		"keycase_items": [],
		"equipment": {
			"armor": {},
			"accessory": {},
			"backpack": {},
			"weapon": {},
			"safe": {},
		},
	}

	var file_path: String = "%ssave_%d.json" % [SAVE_DIR, now]
	save_data["file_path"] = file_path
	_ensure_save_defaults(save_data)
	_write_save(save_data)
	active_save = save_data.duplicate(true)
	return active_save


func load_save(file_path: String) -> Dictionary:
	var file := FileAccess.open(file_path, FileAccess.READ)
	if file == null:
		return {}

	var data: Variant = JSON.parse_string(file.get_as_text())
	if data is Dictionary:
		var save_data: Dictionary = data as Dictionary
		save_data["file_path"] = file_path
		_ensure_save_defaults(save_data)
		active_save = save_data.duplicate(true)
		return active_save
	return {}


func save_active() -> void:
	if active_save.is_empty():
		return
	_ensure_save_defaults(active_save)
	_write_save(active_save)


func delete_save(file_path: String) -> void:
	if FileAccess.file_exists(file_path):
		DirAccess.remove_absolute(file_path)
	if active_save.get("file_path", "") == file_path:
		active_save = {}


func prepare_run(map_name: String, mode_name: String) -> void:
	selected_map = map_name
	selected_mode = mode_name


func add_loot(item_name: String, value: int) -> void:
	if active_save.is_empty():
		return
	_ensure_save_defaults(active_save)
	active_save["inventory"].append(item_name)
	active_save["credits"] = int(active_save.get("credits", 0)) + value
	var loot_template: Dictionary = {
		"name": item_name,
		"category": "收集品",
		"quality": _quality_from_value(value),
		"price": value,
		"size": Vector2i(1, 1),
	}
	_add_item_instance_to_storage(loot_template)
	save_active()


func add_inventory_item(item_name: String, quantity: int, item_template: Dictionary = {}) -> int:
	if active_save.is_empty():
		return 0
	_ensure_save_defaults(active_save)
	var added_count: int = 0
	for i: int in range(quantity):
		var template: Dictionary = item_template.duplicate(true)
		if template.is_empty():
			template = {
				"name": item_name,
				"category": "杂物",
				"quality": "白",
				"price": 0,
				"size": Vector2i(1, 1),
			}
		template["name"] = item_name
		if _add_item_instance_to_storage(template):
			active_save["inventory"].append(item_name)
			added_count += 1
	save_active()
	return added_count


func level_up() -> void:
	if active_save.is_empty():
		return
	active_save["level"] = int(active_save.get("level", 1)) + 1
	save_active()


func update_profile(player_name: String, avatar_color: String) -> void:
	if active_save.is_empty():
		return
	active_save["slot_name"] = player_name
	active_save["avatar_color"] = avatar_color
	save_active()


func update_character(character_id: String) -> void:
	if active_save.is_empty():
		return
	active_save["character_id"] = character_id
	save_active()


func update_special_skill(skill_id: String) -> void:
	if active_save.is_empty():
		return
	active_save["selected_special_skill"] = skill_id
	save_active()


func get_selected_special_skill_id() -> String:
	if active_save.is_empty():
		return "none"
	_ensure_save_defaults(active_save)
	return String(active_save.get("selected_special_skill", "none"))


func get_credits() -> int:
	if active_save.is_empty():
		return 0
	_ensure_save_defaults(active_save)
	return int(active_save.get("credits", 0))


func add_credits(amount: int) -> void:
	if active_save.is_empty():
		return
	_ensure_save_defaults(active_save)
	active_save["credits"] = max(0, get_credits() + amount)
	save_active()


func spend_credits(amount: int) -> bool:
	if active_save.is_empty():
		return false
	_ensure_save_defaults(active_save)
	if amount <= 0:
		return true
	var current_credits: int = get_credits()
	if current_credits < amount:
		return false
	active_save["credits"] = current_credits - amount
	save_active()
	return true


func sell_warehouse_item(item_id: String) -> int:
	if active_save.is_empty():
		return 0
	_ensure_save_defaults(active_save)
	var items_variant: Variant = active_save.get("warehouse_items", [])
	if not items_variant is Array:
		return 0

	var warehouse_items: Array = items_variant as Array
	for index: int in range(warehouse_items.size()):
		var item_variant: Variant = warehouse_items[index]
		if item_variant is Dictionary:
			var item: Dictionary = item_variant as Dictionary
			if String(item.get("id", "")) == item_id:
				var sell_value: int = int(item.get("sell_value", item.get("value", 0)))
				warehouse_items.remove_at(index)
				_remove_inventory_name(String(item.get("name", "")))
				active_save["credits"] = get_credits() + sell_value
				save_active()
				return sell_value
	return 0


func discard_warehouse_item(item_id: String) -> Dictionary:
	if active_save.is_empty():
		return {"ok": false, "message": "没有正在使用的存档。"}
	_ensure_save_defaults(active_save)
	var items_variant: Variant = active_save.get("warehouse_items", [])
	if not items_variant is Array:
		return {"ok": false, "message": "仓库数据异常。"}

	var warehouse_items: Array = items_variant as Array
	for index: int in range(warehouse_items.size()):
		var item_variant: Variant = warehouse_items[index]
		if item_variant is Dictionary:
			var item: Dictionary = item_variant as Dictionary
			if String(item.get("id", "")) == item_id:
				warehouse_items.remove_at(index)
				_remove_inventory_name(String(item.get("name", "")))
				save_active()
				return {"ok": true, "message": "已丢弃物品。"}
	return {"ok": false, "message": "没有找到该物品。"}


func equip_warehouse_item(item_id: String) -> Dictionary:
	return equip_warehouse_item_to_slot(item_id, "")


func equip_warehouse_item_to_slot(item_id: String, target_slot_name: String = "") -> Dictionary:
	if active_save.is_empty():
		return {"ok": false, "message": "没有正在使用的存档。"}
	_ensure_save_defaults(active_save)
	var items_variant: Variant = active_save.get("warehouse_items", [])
	if not items_variant is Array:
		return {"ok": false, "message": "仓库数据异常。"}

	var warehouse_items: Array = items_variant as Array
	for index: int in range(warehouse_items.size()):
		var item_variant: Variant = warehouse_items[index]
		if item_variant is Dictionary:
			var item: Dictionary = item_variant as Dictionary
			if String(item.get("id", "")) == item_id:
				var slot_name: String = _equipment_slot_from_category(String(item.get("category", "")))
				if slot_name.is_empty():
					return {"ok": false, "message": "这个物品暂时不能装备。"}
				if not target_slot_name.is_empty() and slot_name != target_slot_name:
					return {"ok": false, "message": "这个物品不能放到%s槽位。" % _equipment_slot_display(target_slot_name)}

				var equipment: Dictionary = active_save["equipment"] as Dictionary
				var equipped_variant: Variant = equipment.get(slot_name, {})
				if equipped_variant is Dictionary and not (equipped_variant as Dictionary).is_empty():
					return {"ok": false, "message": "该槽位已有装备，请先卸下。"}

				warehouse_items.remove_at(index)
				item["x"] = -1
				item["y"] = -1
				equipment[slot_name] = item.duplicate(true)
				save_active()
				return {"ok": true, "message": "已装备到%s槽位。" % _equipment_slot_display(slot_name)}
	return {"ok": false, "message": "没有找到该物品。"}


func can_equip_category(category: String) -> bool:
	return not _equipment_slot_from_category(category).is_empty()


func unequip_item(slot_name: String) -> Dictionary:
	if active_save.is_empty():
		return {"ok": false, "message": "没有正在使用的存档。"}
	_ensure_save_defaults(active_save)
	var equipment: Dictionary = active_save["equipment"] as Dictionary
	var item_variant: Variant = equipment.get(slot_name, {})
	if not item_variant is Dictionary or (item_variant as Dictionary).is_empty():
		return {"ok": false, "message": "该槽位没有装备。"}

	var item: Dictionary = (item_variant as Dictionary).duplicate(true)
	var position: Vector2i = _find_storage_space(int(item.get("w", 1)), int(item.get("h", 1)))
	if position.x < 0:
		return {"ok": false, "message": "仓库空间不足，无法卸下。"}

	item["x"] = position.x
	item["y"] = position.y
	var warehouse_items: Array = active_save["warehouse_items"] as Array
	warehouse_items.append(item)
	equipment[slot_name] = {}
	save_active()
	return {"ok": true, "message": "已卸下%s。" % _equipment_slot_display(slot_name)}


func move_warehouse_item_to_run_backpack(item_id: String) -> Dictionary:
	if active_save.is_empty():
		return {"ok": false, "message": "没有正在使用的存档。"}
	_ensure_save_defaults(active_save)
	var items_variant: Variant = active_save.get("warehouse_items", [])
	if not items_variant is Array:
		return {"ok": false, "message": "仓库数据异常。"}

	var warehouse_items: Array = items_variant as Array
	for index: int in range(warehouse_items.size()):
		var item_variant: Variant = warehouse_items[index]
		if item_variant is Dictionary:
			var item: Dictionary = item_variant as Dictionary
			if String(item.get("id", "")) == item_id:
				var category: String = String(item.get("category", ""))
				if category == "钥匙":
					var max_durability: int = max(1, int(item.get("max_durability", 20)))
					if String(item.get("key_id", "")).is_empty():
						item["key_id"] = String(item.get("name", ""))
					item["max_durability"] = max_durability
					item["durability"] = clampi(int(item.get("durability", max_durability)), 0, max_durability)
				var loadout_items: Array = active_save["backpack_items"] as Array
				var backpack_grid_size: Vector2i = _grid_size_from_capacity(_get_backpack_capacity_for_save())
				var item_w: int = _get_item_w(item)
				var item_h: int = _get_item_h(item)
				var position: Vector2i = _find_container_space(loadout_items, backpack_grid_size, item_w, item_h)
				if position.x < 0:
					return {"ok": false, "message": "入局背包空间不足。"}
				warehouse_items.remove_at(index)
				item["w"] = item_w
				item["h"] = item_h
				item["x"] = position.x
				item["y"] = position.y
				loadout_items.append(item.duplicate(true))
				save_active()
				return {"ok": true, "message": "已放入本局背包。"}
	return {"ok": false, "message": "没有找到该物品。"}


func move_warehouse_item_to_run_insurance(item_id: String) -> Dictionary:
	if active_save.is_empty():
		return {"ok": false, "message": "没有正在使用的存档。"}
	_ensure_save_defaults(active_save)
	var items_variant: Variant = active_save.get("warehouse_items", [])
	if not items_variant is Array:
		return {"ok": false, "message": "仓库数据异常。"}

	var warehouse_items: Array = items_variant as Array
	for index: int in range(warehouse_items.size()):
		var item_variant: Variant = warehouse_items[index]
		if item_variant is Dictionary:
			var item: Dictionary = item_variant as Dictionary
			if String(item.get("id", "")) == item_id:
				if String(item.get("category", "")) == "武器":
					return {"ok": false, "message": "保险箱不能携带武器。"}
				var insurance_items: Array = active_save["insurance_items"] as Array
				var insurance_grid_size: Vector2i = _grid_size_from_capacity(get_run_insurance_capacity())
				var item_w: int = _get_item_w(item)
				var item_h: int = _get_item_h(item)
				var position: Vector2i = _find_container_space(insurance_items, insurance_grid_size, item_w, item_h)
				if position.x < 0:
					return {"ok": false, "message": "保险箱空间不足。"}
				warehouse_items.remove_at(index)
				item["w"] = item_w
				item["h"] = item_h
				item["x"] = position.x
				item["y"] = position.y
				insurance_items.append(item.duplicate(true))
				save_active()
				return {"ok": true, "message": "已放入本局保险箱。"}
	return {"ok": false, "message": "没有找到该物品。"}


func move_warehouse_item_to_keycase(item_id: String) -> Dictionary:
	if active_save.is_empty():
		return {"ok": false, "message": "没有正在使用的存档。"}
	_ensure_save_defaults(active_save)
	var items_variant: Variant = active_save.get("warehouse_items", [])
	if not items_variant is Array:
		return {"ok": false, "message": "仓库数据异常。"}

	var warehouse_items: Array = items_variant as Array
	for index: int in range(warehouse_items.size()):
		var item_variant: Variant = warehouse_items[index]
		if item_variant is Dictionary:
			var item: Dictionary = item_variant as Dictionary
			if String(item.get("id", "")) == item_id:
				if String(item.get("category", "")) != "钥匙":
					return {"ok": false, "message": "只有钥匙可以放入钥匙卡包。"}
				var keycase_items: Array = active_save["keycase_items"] as Array
				var keycase_grid_size: Vector2i = Vector2i(get_keycase_capacity(), 1)
				var item_w: int = _get_item_w(item)
				var item_h: int = _get_item_h(item)
				var position: Vector2i = _find_container_space(keycase_items, keycase_grid_size, item_w, item_h)
				if position.x < 0:
					return {"ok": false, "message": "钥匙卡包空间不足。"}
				var max_durability: int = max(1, int(item.get("max_durability", 20)))
				if String(item.get("key_id", "")).is_empty():
					item["key_id"] = String(item.get("name", ""))
				warehouse_items.remove_at(index)
				item["max_durability"] = max_durability
				item["durability"] = clampi(int(item.get("durability", max_durability)), 0, max_durability)
				item["w"] = item_w
				item["h"] = item_h
				item["x"] = position.x
				item["y"] = position.y
				keycase_items.append(item.duplicate(true))
				save_active()
				return {"ok": true, "message": "已放入钥匙卡包，死亡不会掉落。"}
	return {"ok": false, "message": "没有找到该物品。"}


func move_warehouse_item_to_position(item_id: String, grid_x: int, grid_y: int) -> Dictionary:
	if active_save.is_empty():
		return {"ok": false, "message": "没有正在使用的存档。"}
	_ensure_save_defaults(active_save)
	var items_variant: Variant = active_save.get("warehouse_items", [])
	if not items_variant is Array:
		return {"ok": false, "message": "仓库数据异常。"}
	var warehouse_items: Array = items_variant as Array
	for item_variant: Variant in warehouse_items:
		if not item_variant is Dictionary:
			continue
		var item: Dictionary = item_variant as Dictionary
		if String(item.get("id", "")) != item_id:
			continue
		var item_w: int = _get_item_w(item)
		var item_h: int = _get_item_h(item)
		if not _can_place_item_in_storage(warehouse_items, item_id, grid_x, grid_y, item_w, item_h):
			return {"ok": false, "message": "目标位置放不下。"}
		item["x"] = grid_x
		item["y"] = grid_y
		item["w"] = item_w
		item["h"] = item_h
		save_active()
		return {"ok": true, "message": "已移动物品。"}
	return {"ok": false, "message": "没有找到该物品。"}


func move_run_backpack_item_to_warehouse(item_id: String) -> Dictionary:
	if active_save.is_empty():
		return {"ok": false, "message": "没有正在使用的存档。"}
	_ensure_save_defaults(active_save)
	var loadout_variant: Variant = active_save.get("backpack_items", [])
	if not loadout_variant is Array:
		return {"ok": false, "message": "入局背包数据异常。"}

	var loadout_items: Array = loadout_variant as Array
	for index: int in range(loadout_items.size()):
		var item_variant: Variant = loadout_items[index]
		if item_variant is Dictionary:
			var item: Dictionary = (item_variant as Dictionary).duplicate(true)
			if String(item.get("id", "")) == item_id:
				var position: Vector2i = _find_storage_space(int(item.get("w", 1)), int(item.get("h", 1)))
				if position.x < 0:
					return {"ok": false, "message": "仓库空间不足，无法移回。"}
				loadout_items.remove_at(index)
				item["x"] = position.x
				item["y"] = position.y
				var warehouse_items: Array = active_save["warehouse_items"] as Array
				warehouse_items.append(item)
				save_active()
				return {"ok": true, "message": "已移回仓库。"}
	return {"ok": false, "message": "没有找到该物品。"}


func move_run_backpack_item_to_position(item_id: String, grid_x: int, grid_y: int) -> Dictionary:
	if active_save.is_empty():
		return {"ok": false, "message": "没有正在使用的存档。"}
	_ensure_save_defaults(active_save)
	var loadout_variant: Variant = active_save.get("backpack_items", [])
	if not loadout_variant is Array:
		return {"ok": false, "message": "入局背包数据异常。"}
	var loadout_items: Array = loadout_variant as Array
	var grid_size: Vector2i = _grid_size_from_capacity(_get_backpack_capacity_for_save())
	for item_variant: Variant in loadout_items:
		if not item_variant is Dictionary:
			continue
		var item: Dictionary = item_variant as Dictionary
		if String(item.get("id", "")) != item_id:
			continue
		var item_w: int = _get_item_w(item)
		var item_h: int = _get_item_h(item)
		if not _can_place_container_item_except(loadout_items, item_id, grid_x, grid_y, item_w, item_h, grid_size):
			return {"ok": false, "message": "目标位置放不下。"}
		item["x"] = grid_x
		item["y"] = grid_y
		item["w"] = item_w
		item["h"] = item_h
		save_active()
		return {"ok": true, "message": "已移动入局背包物品。"}
	return {"ok": false, "message": "没有找到该物品。"}


func move_run_insurance_item_to_warehouse(item_id: String) -> Dictionary:
	if active_save.is_empty():
		return {"ok": false, "message": "没有正在使用的存档。"}
	_ensure_save_defaults(active_save)
	var loadout_variant: Variant = active_save.get("insurance_items", [])
	if not loadout_variant is Array:
		return {"ok": false, "message": "保险箱数据异常。"}

	var loadout_items: Array = loadout_variant as Array
	for index: int in range(loadout_items.size()):
		var item_variant: Variant = loadout_items[index]
		if item_variant is Dictionary:
			var item: Dictionary = (item_variant as Dictionary).duplicate(true)
			if String(item.get("id", "")) == item_id:
				var position: Vector2i = _find_storage_space(int(item.get("w", 1)), int(item.get("h", 1)))
				if position.x < 0:
					return {"ok": false, "message": "仓库空间不足，无法移回。"}
				loadout_items.remove_at(index)
				item["x"] = position.x
				item["y"] = position.y
				var warehouse_items: Array = active_save["warehouse_items"] as Array
				warehouse_items.append(item)
				save_active()
				return {"ok": true, "message": "已从保险箱移回仓库。"}
	return {"ok": false, "message": "没有找到该物品。"}


func move_run_insurance_item_to_position(item_id: String, grid_x: int, grid_y: int) -> Dictionary:
	if active_save.is_empty():
		return {"ok": false, "message": "没有正在使用的存档。"}
	_ensure_save_defaults(active_save)
	var loadout_variant: Variant = active_save.get("insurance_items", [])
	if not loadout_variant is Array:
		return {"ok": false, "message": "保险箱数据异常。"}
	var loadout_items: Array = loadout_variant as Array
	var grid_size: Vector2i = _grid_size_from_capacity(get_run_insurance_capacity())
	for item_variant: Variant in loadout_items:
		if not item_variant is Dictionary:
			continue
		var item: Dictionary = item_variant as Dictionary
		if String(item.get("id", "")) != item_id:
			continue
		var item_w: int = _get_item_w(item)
		var item_h: int = _get_item_h(item)
		if not _can_place_container_item_except(loadout_items, item_id, grid_x, grid_y, item_w, item_h, grid_size):
			return {"ok": false, "message": "目标位置放不下。"}
		item["x"] = grid_x
		item["y"] = grid_y
		item["w"] = item_w
		item["h"] = item_h
		save_active()
		return {"ok": true, "message": "已移动保险箱物品。"}
	return {"ok": false, "message": "没有找到该物品。"}


func move_keycase_item_to_warehouse(item_id: String) -> Dictionary:
	if active_save.is_empty():
		return {"ok": false, "message": "没有正在使用的存档。"}
	_ensure_save_defaults(active_save)
	var keycase_variant: Variant = active_save.get("keycase_items", [])
	if not keycase_variant is Array:
		return {"ok": false, "message": "钥匙卡包数据异常。"}

	var keycase_items: Array = keycase_variant as Array
	for index: int in range(keycase_items.size()):
		var item_variant: Variant = keycase_items[index]
		if item_variant is Dictionary:
			var item: Dictionary = (item_variant as Dictionary).duplicate(true)
			if String(item.get("id", "")) == item_id:
				var position: Vector2i = _find_storage_space(int(item.get("w", 1)), int(item.get("h", 1)))
				if position.x < 0:
					return {"ok": false, "message": "仓库空间不足，无法移回。"}
				keycase_items.remove_at(index)
				item["x"] = position.x
				item["y"] = position.y
				var warehouse_items: Array = active_save["warehouse_items"] as Array
				warehouse_items.append(item)
				save_active()
				return {"ok": true, "message": "已从钥匙卡包移回仓库。"}
	return {"ok": false, "message": "没有找到该钥匙。"}


func move_keycase_item_to_position(item_id: String, grid_x: int, grid_y: int) -> Dictionary:
	if active_save.is_empty():
		return {"ok": false, "message": "没有正在使用的存档。"}
	_ensure_save_defaults(active_save)
	var keycase_variant: Variant = active_save.get("keycase_items", [])
	if not keycase_variant is Array:
		return {"ok": false, "message": "钥匙卡包数据异常。"}
	var keycase_items: Array = keycase_variant as Array
	var grid_size: Vector2i = Vector2i(get_keycase_capacity(), 1)
	for item_variant: Variant in keycase_items:
		if not item_variant is Dictionary:
			continue
		var item: Dictionary = item_variant as Dictionary
		if String(item.get("id", "")) != item_id:
			continue
		var item_w: int = _get_item_w(item)
		var item_h: int = _get_item_h(item)
		if not _can_place_container_item_except(keycase_items, item_id, grid_x, grid_y, item_w, item_h, grid_size):
			return {"ok": false, "message": "目标位置放不下。"}
		item["x"] = grid_x
		item["y"] = grid_y
		item["w"] = item_w
		item["h"] = item_h
		save_active()
		return {"ok": true, "message": "已移动钥匙。"}
	return {"ok": false, "message": "没有找到该钥匙。"}


func move_loadout_item_between_containers(item_id: String, source_container: String, target_container: String, grid_x: int, grid_y: int) -> Dictionary:
	if active_save.is_empty():
		return {"ok": false, "message": "没有正在使用的存档。"}
	_ensure_save_defaults(active_save)
	if source_container == target_container:
		if source_container == "insurance":
			return move_run_insurance_item_to_position(item_id, grid_x, grid_y)
		return move_run_backpack_item_to_position(item_id, grid_x, grid_y)
	var source_items: Array = active_save["backpack_items"] as Array
	if source_container == "insurance":
		source_items = active_save["insurance_items"] as Array
	var target_items: Array = active_save["backpack_items"] as Array
	var target_grid_size: Vector2i = _grid_size_from_capacity(_get_backpack_capacity_for_save())
	if target_container == "insurance":
		target_items = active_save["insurance_items"] as Array
		target_grid_size = _grid_size_from_capacity(get_run_insurance_capacity())
	for index: int in range(source_items.size()):
		var item_variant: Variant = source_items[index]
		if not item_variant is Dictionary:
			continue
		var item: Dictionary = (item_variant as Dictionary).duplicate(true)
		if String(item.get("id", "")) != item_id:
			continue
		if target_container == "insurance" and String(item.get("category", "")) == "武器":
			return {"ok": false, "message": "保险箱不能携带武器。"}
		var item_w: int = _get_item_w(item)
		var item_h: int = _get_item_h(item)
		if not _can_place_container_item(target_items, grid_x, grid_y, item_w, item_h, target_grid_size):
			return {"ok": false, "message": "目标位置放不下。"}
		source_items.remove_at(index)
		item["x"] = grid_x
		item["y"] = grid_y
		item["w"] = item_w
		item["h"] = item_h
		target_items.append(item)
		save_active()
		return {"ok": true, "message": "已移动入局物品。"}
	return {"ok": false, "message": "没有找到该物品。"}


func move_all_run_backpack_items_to_warehouse() -> Dictionary:
	if active_save.is_empty():
		return {"ok": false, "message": "没有正在使用的存档。"}
	_ensure_save_defaults(active_save)
	var loadout_variant: Variant = active_save.get("backpack_items", [])
	if not loadout_variant is Array:
		return {"ok": false, "message": "入局背包数据异常。"}

	var loadout_items: Array = loadout_variant as Array
	var moved_count: int = 0
	var remaining: Array = []
	for item_variant: Variant in loadout_items:
		if not item_variant is Dictionary:
			continue
		var item: Dictionary = (item_variant as Dictionary).duplicate(true)
		var position: Vector2i = _find_storage_space(int(item.get("w", 1)), int(item.get("h", 1)))
		if position.x < 0:
			remaining.append(item)
			continue
		item["x"] = position.x
		item["y"] = position.y
		var warehouse_items: Array = active_save["warehouse_items"] as Array
		warehouse_items.append(item)
		moved_count += 1
	active_save["backpack_items"] = remaining
	save_active()
	if remaining.is_empty():
		return {"ok": true, "message": "已清空入局背包，移回 %d 件物品。" % moved_count}
	return {"ok": false, "message": "仓库空间不足，已移回 %d 件，剩余 %d 件仍在入局背包。" % [moved_count, remaining.size()]}


func move_warehouse_item_to_collection(item_id: String) -> Dictionary:
	if active_save.is_empty():
		return {"ok": false, "message": "没有正在使用的存档。"}
	_ensure_save_defaults(active_save)
	var items_variant: Variant = active_save.get("warehouse_items", [])
	if not items_variant is Array:
		return {"ok": false, "message": "仓库数据异常。"}

	var warehouse_items: Array = items_variant as Array
	for index: int in range(warehouse_items.size()):
		var item_variant: Variant = warehouse_items[index]
		if item_variant is Dictionary:
			var item: Dictionary = item_variant as Dictionary
			if String(item.get("id", "")) == item_id:
				if String(item.get("category", "")) != "收集品" or String(item.get("quality", "")) != "红":
					return {"ok": false, "message": "只有红色收集品可以点亮收藏图鉴。"}
				var collection_items: Array = active_save["collection"] as Array
				for collected_value: Variant in collection_items:
					if collected_value is Dictionary and String((collected_value as Dictionary).get("name", "")) == String(item.get("name", "")):
						return {"ok": false, "message": "该红色藏品已经点亮过。"}
				warehouse_items.remove_at(index)
				item["x"] = -1
				item["y"] = -1
				collection_items.append(item.duplicate(true))
				_remove_inventory_name(String(item.get("name", "")))
				save_active()
				return {"ok": true, "message": "已点亮收藏图鉴。"}
	return {"ok": false, "message": "没有找到该物品。"}


func take_run_backpack_items() -> Array[Dictionary]:
	if active_save.is_empty():
		return []
	_ensure_save_defaults(active_save)
	var result: Array[Dictionary] = []
	var items_variant: Variant = active_save.get("backpack_items", [])
	if items_variant is Array:
		for item_variant: Variant in items_variant:
			if item_variant is Dictionary:
				result.append((item_variant as Dictionary).duplicate(true))
	active_save["backpack_items"] = []
	save_active()
	return result


func get_run_backpack_items() -> Array[Dictionary]:
	if active_save.is_empty():
		return []
	_ensure_save_defaults(active_save)
	var result: Array[Dictionary] = []
	var items_variant: Variant = active_save.get("backpack_items", [])
	if items_variant is Array:
		for item_variant: Variant in items_variant:
			if item_variant is Dictionary:
				result.append((item_variant as Dictionary).duplicate(true))
	return result


func take_run_insurance_items() -> Array[Dictionary]:
	if active_save.is_empty():
		return []
	_ensure_save_defaults(active_save)
	var result: Array[Dictionary] = []
	var items_variant: Variant = active_save.get("insurance_items", [])
	if items_variant is Array:
		for item_variant: Variant in items_variant:
			if item_variant is Dictionary:
				result.append((item_variant as Dictionary).duplicate(true))
	active_save["insurance_items"] = []
	save_active()
	return result


func get_run_insurance_items() -> Array[Dictionary]:
	if active_save.is_empty():
		return []
	_ensure_save_defaults(active_save)
	var result: Array[Dictionary] = []
	var items_variant: Variant = active_save.get("insurance_items", [])
	if items_variant is Array:
		for item_variant: Variant in items_variant:
			if item_variant is Dictionary:
				result.append((item_variant as Dictionary).duplicate(true))
	return result


func get_keycase_items() -> Array[Dictionary]:
	if active_save.is_empty():
		return []
	_ensure_save_defaults(active_save)
	var result: Array[Dictionary] = []
	var items_variant: Variant = active_save.get("keycase_items", [])
	if items_variant is Array:
		for item_variant: Variant in items_variant:
			if item_variant is Dictionary:
				result.append((item_variant as Dictionary).duplicate(true))
	return result


func get_keycase_capacity() -> int:
	if active_save.is_empty():
		return 3
	_ensure_save_defaults(active_save)
	match String(active_save.get("keycase_tier", "basic")):
		"medium":
			return 5
		"advanced":
			return 7
		_:
			return 3


func get_keycase_tier_display() -> String:
	if active_save.is_empty():
		return "初等钥匙卡包"
	_ensure_save_defaults(active_save)
	match String(active_save.get("keycase_tier", "basic")):
		"medium":
			return "中等钥匙卡包"
		"advanced":
			return "高级钥匙卡包"
		_:
			return "初等钥匙卡包"


func consume_keycase_key_durability(key_item_id: String, cost: int) -> Dictionary:
	if active_save.is_empty() or key_item_id.is_empty():
		return {"ok": false, "removed": false}
	_ensure_save_defaults(active_save)
	var keycase_variant: Variant = active_save.get("keycase_items", [])
	if not keycase_variant is Array:
		return {"ok": false, "removed": false}
	var keycase_items: Array = keycase_variant as Array
	for index: int in range(keycase_items.size()):
		var item_variant: Variant = keycase_items[index]
		if not item_variant is Dictionary:
			continue
		var item: Dictionary = item_variant as Dictionary
		if String(item.get("id", "")) != key_item_id:
			continue
		var max_durability: int = max(1, int(item.get("max_durability", 20)))
		var durability: int = clampi(int(item.get("durability", max_durability)) - cost, 0, max_durability)
		item["max_durability"] = max_durability
		item["durability"] = durability
		var removed: bool = durability <= 0
		if removed:
			keycase_items.remove_at(index)
		save_active()
		return {"ok": true, "removed": removed, "durability": durability}
	return {"ok": false, "removed": false}


func get_run_backpack_capacity() -> int:
	if active_save.is_empty():
		return 6
	_ensure_save_defaults(active_save)
	return _get_backpack_capacity_for_save()


func get_run_insurance_capacity() -> int:
	if active_save.is_empty():
		return 2
	_ensure_save_defaults(active_save)
	var safe: Dictionary = get_equipment_item("safe")
	return _get_equipment_capacity(safe, 2)


func get_items_area(items: Array[Dictionary]) -> int:
	var plain_items: Array = []
	for item: Dictionary in items:
		plain_items.append(item)
	return _get_items_area(plain_items)


func get_collection_items() -> Array[Dictionary]:
	if active_save.is_empty():
		return []
	_ensure_save_defaults(active_save)
	var result: Array[Dictionary] = []
	var collection_variant: Variant = active_save.get("collection", [])
	if collection_variant is Array:
		for item_variant: Variant in collection_variant:
			if item_variant is Dictionary:
				result.append((item_variant as Dictionary).duplicate(true))
	return result


func get_collection_value() -> int:
	var total: int = 0
	for item: Dictionary in get_collection_items():
		total += int(item.get("value", 0))
	return total


func get_warehouse_items() -> Array[Dictionary]:
	if active_save.is_empty():
		return []
	_ensure_save_defaults(active_save)
	var items: Array[Dictionary] = []
	var items_variant: Variant = active_save.get("warehouse_items", [])
	if items_variant is Array:
		for item_variant: Variant in items_variant:
			if item_variant is Dictionary:
				items.append(item_variant)
	return items


func get_quality_color(quality: String) -> Color:
	return Color(String(QUALITY_COLORS.get(quality, QUALITY_COLORS["白"])))


func get_warehouse_value() -> int:
	var total: int = 0
	for item: Dictionary in get_warehouse_items():
		total += int(item.get("value", 0))
	return total


func get_equipment_value() -> int:
	if active_save.is_empty():
		return 0
	_ensure_save_defaults(active_save)
	var equipment_variant: Variant = active_save.get("equipment", {})
	if not equipment_variant is Dictionary:
		return 0

	var total: int = 0
	var equipment: Dictionary = equipment_variant as Dictionary
	for slot_name: String in ["armor", "accessory", "backpack", "weapon", "safe"]:
		var item_variant: Variant = equipment.get(slot_name, {})
		if item_variant is Dictionary:
			var item: Dictionary = item_variant as Dictionary
			total += int(item.get("value", 0))
	return total


func get_equipment_item(slot_name: String) -> Dictionary:
	if active_save.is_empty():
		return {}
	_ensure_save_defaults(active_save)
	var equipment_variant: Variant = active_save.get("equipment", {})
	if not equipment_variant is Dictionary:
		return {}
	var equipment: Dictionary = equipment_variant as Dictionary
	var item_variant: Variant = equipment.get(slot_name, {})
	if item_variant is Dictionary:
		return (item_variant as Dictionary).duplicate(true)
	return {}


func update_equipment_item(slot_name: String, item: Dictionary) -> void:
	if active_save.is_empty():
		return
	_ensure_save_defaults(active_save)
	var equipment: Dictionary = active_save["equipment"] as Dictionary
	equipment[slot_name] = item.duplicate(true)
	save_active()


func remove_equipment_item(slot_name: String) -> void:
	if active_save.is_empty():
		return
	_ensure_save_defaults(active_save)
	var equipment: Dictionary = active_save["equipment"] as Dictionary
	equipment[slot_name] = {}
	save_active()


func get_player_stats() -> Dictionary:
	var stats: Dictionary = {
		"hp": 100,
		"armor": 0,
		"speed": 10,
		"attack": 10,
	}
	if active_save.is_empty():
		return stats
	_ensure_save_defaults(active_save)
	_apply_character_stats(stats)
	var equipment_variant: Variant = active_save.get("equipment", {})
	if not equipment_variant is Dictionary:
		return stats

	var equipment: Dictionary = equipment_variant as Dictionary
	for slot_name: String in ["armor", "accessory", "backpack", "weapon", "safe"]:
		var item_variant: Variant = equipment.get(slot_name, {})
		if item_variant is Dictionary:
			_apply_item_stats(stats, item_variant as Dictionary)
	return stats


func _write_save(save_data: Dictionary) -> void:
	DirAccess.make_dir_absolute(SAVE_DIR)
	var file := FileAccess.open(String(save_data["file_path"]), FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(save_data, "\t"))


func _ensure_save_defaults(save_data: Dictionary) -> void:
	if not save_data.has("credits"):
		save_data["credits"] = 0
	if not save_data.has("selected_special_skill"):
		save_data["selected_special_skill"] = "none"
	if not save_data.has("inventory") or not save_data["inventory"] is Array:
		save_data["inventory"] = []
	if not save_data.has("collection") or not save_data["collection"] is Array:
		save_data["collection"] = []
	if not save_data.has("warehouse_items") or not save_data["warehouse_items"] is Array:
		save_data["warehouse_items"] = []
	if not save_data.has("backpack_items") or not save_data["backpack_items"] is Array:
		save_data["backpack_items"] = []
	if not save_data.has("insurance_items") or not save_data["insurance_items"] is Array:
		save_data["insurance_items"] = []
	if not save_data.has("keycase_tier") or String(save_data["keycase_tier"]).is_empty():
		save_data["keycase_tier"] = "basic"
	if not save_data.has("keycase_items") or not save_data["keycase_items"] is Array:
		save_data["keycase_items"] = []
	if not save_data.has("equipment") or not save_data["equipment"] is Dictionary:
		save_data["equipment"] = {}
	var equipment: Dictionary = save_data["equipment"] as Dictionary
	for slot_name: String in ["armor", "accessory", "backpack", "weapon", "safe"]:
		if not equipment.has(slot_name) or not equipment[slot_name] is Dictionary:
			equipment[slot_name] = {}


func _add_item_instance_to_storage(template: Dictionary) -> bool:
	var item: Dictionary = _create_item_instance(template)
	var position: Vector2i = _find_storage_space(int(item["w"]), int(item["h"]))
	if position.x < 0:
		return false

	item["x"] = position.x
	item["y"] = position.y
	active_save["warehouse_items"].append(item)
	return true


func _create_item_instance(template: Dictionary) -> Dictionary:
	var size: Vector2i = _read_item_size(template.get("size", Vector2i(1, 1)))
	var quality: String = String(template.get("quality", "白"))
	var now: int = int(Time.get_unix_time_from_system())
	var stats: Dictionary = _read_stats(template.get("stats", {}))
	var max_durability: int = int(template.get("max_durability", template.get("durability", stats.get("armor", 0))))
	var durability: int = int(template.get("durability", max_durability))
	return {
		"id": "%d_%d" % [now, randi()],
		"name": String(template.get("name", "未命名物品")),
		"category": String(template.get("category", "杂物")),
		"key_id": String(template.get("key_id", "")),
		"subtype": String(template.get("subtype", "")),
		"collection_group": String(template.get("collection_group", "")),
		"collection_groups": _read_string_array(template.get("collection_groups", [])),
		"description": String(template.get("description", template.get("remark", ""))),
		"quality": quality,
		"quality_color": String(QUALITY_COLORS.get(quality, QUALITY_COLORS["白"])),
		"value": int(template.get("price", template.get("value", 0))),
		"sell_value": int(template.get("sell_value", template.get("price", template.get("value", 0)))),
		"heal": int(template.get("heal", 0)),
		"skill_damage": int(template.get("skill_damage", 0)),
		"skill": _read_dictionary(template.get("skill", {})),
		"capacity": int(template.get("capacity", 0)),
		"capacity_size": _read_int_array(template.get("capacity_size", [])),
		"durability": max(0, durability),
		"max_durability": max(0, max_durability),
		"stats": stats,
		"w": max(1, size.x),
		"h": max(1, size.y),
		"x": -1,
		"y": -1,
		"identified": true,
	}


func _read_item_size(size_value: Variant) -> Vector2i:
	if size_value is Vector2i:
		return size_value
	if size_value is Vector2:
		return Vector2i(int(size_value.x), int(size_value.y))
	if size_value is Array and size_value.size() >= 2:
		return Vector2i(int(size_value[0]), int(size_value[1]))
	if size_value is Dictionary:
		return Vector2i(int(size_value.get("w", 1)), int(size_value.get("h", 1)))
	return Vector2i(1, 1)


func _read_stats(stats_value: Variant) -> Dictionary:
	var stats: Dictionary = {}
	if stats_value is Dictionary:
		var source: Dictionary = stats_value as Dictionary
		for key: Variant in source.keys():
			stats[String(key)] = int(source[key])
	return stats


func _read_dictionary(value: Variant) -> Dictionary:
	if value is Dictionary:
		return (value as Dictionary).duplicate(true)
	return {}


func _read_string_array(value: Variant) -> Array[String]:
	var result: Array[String] = []
	if value is Array:
		for item: Variant in value as Array:
			result.append(String(item))
	return result


func _read_int_array(value: Variant) -> Array[int]:
	var result: Array[int] = []
	if value is Array:
		for item: Variant in value as Array:
			result.append(int(item))
	return result


func _find_storage_space(item_w: int, item_h: int) -> Vector2i:
	var occupied: Array = []
	for y: int in range(STORAGE_ROWS):
		var row: Array[bool] = []
		for x: int in range(STORAGE_COLUMNS):
			row.append(false)
		occupied.append(row)

	var stored_items_variant: Variant = active_save.get("warehouse_items", [])
	if stored_items_variant is Array:
		for item_variant: Variant in stored_items_variant:
			if item_variant is Dictionary:
				_mark_occupied(occupied, item_variant)

	for y: int in range(STORAGE_ROWS - item_h + 1):
		for x: int in range(STORAGE_COLUMNS - item_w + 1):
			if _can_place_at(occupied, x, y, item_w, item_h):
				return Vector2i(x, y)
	return Vector2i(-1, -1)


func _mark_occupied(occupied: Array, item: Dictionary) -> void:
	var item_x: int = int(item.get("x", -1))
	var item_y: int = int(item.get("y", -1))
	var item_w: int = int(item.get("w", 1))
	var item_h: int = int(item.get("h", 1))
	for y: int in range(item_y, item_y + item_h):
		for x: int in range(item_x, item_x + item_w):
			if x >= 0 and x < STORAGE_COLUMNS and y >= 0 and y < STORAGE_ROWS:
				occupied[y][x] = true


func _can_place_at(occupied: Array, grid_x: int, grid_y: int, item_w: int, item_h: int) -> bool:
	for y: int in range(grid_y, grid_y + item_h):
		for x: int in range(grid_x, grid_x + item_w):
			if bool(occupied[y][x]):
				return false
	return true


func _can_place_item_in_storage(items: Array, ignored_item_id: String, grid_x: int, grid_y: int, item_w: int, item_h: int) -> bool:
	if grid_x < 0 or grid_y < 0 or grid_x + item_w > STORAGE_COLUMNS or grid_y + item_h > STORAGE_ROWS:
		return false
	for item_variant: Variant in items:
		if not item_variant is Dictionary:
			continue
		var item: Dictionary = item_variant as Dictionary
		if String(item.get("id", "")) == ignored_item_id:
			continue
		var other_x: int = int(item.get("x", -1))
		var other_y: int = int(item.get("y", -1))
		if other_x < 0 or other_y < 0:
			continue
		var other_w: int = _get_item_w(item)
		var other_h: int = _get_item_h(item)
		var separated: bool = grid_x + item_w <= other_x or other_x + other_w <= grid_x or grid_y + item_h <= other_y or other_y + other_h <= grid_y
		if not separated:
			return false
	return true


func _get_items_area(items: Array) -> int:
	var total: int = 0
	for item_variant: Variant in items:
		if item_variant is Dictionary:
			total += _get_item_area(item_variant as Dictionary)
	return total


func _get_item_area(item: Dictionary) -> int:
	var item_w: int = _get_item_w(item)
	var item_h: int = _get_item_h(item)
	return max(1, item_w) * max(1, item_h)


func _get_item_w(item: Dictionary) -> int:
	var item_w: int = int(item.get("w", 1))
	var size_variant: Variant = item.get("size", [])
	if size_variant is Array and size_variant.size() >= 2:
		item_w = int(size_variant[0])
	return max(1, item_w)


func _get_item_h(item: Dictionary) -> int:
	var item_h: int = int(item.get("h", 1))
	var size_variant: Variant = item.get("size", [])
	if size_variant is Array and size_variant.size() >= 2:
		item_h = int(size_variant[1])
	return max(1, item_h)


func _get_backpack_capacity_for_save() -> int:
	var backpack: Dictionary = get_equipment_item("backpack")
	return _get_equipment_capacity(backpack, 6)


func _get_equipment_capacity(item: Dictionary, default_capacity: int) -> int:
	if item.is_empty():
		return default_capacity
	var explicit_capacity: int = int(item.get("capacity", 0))
	if explicit_capacity > 0:
		return explicit_capacity
	var item_name: String = String(item.get("name", ""))
	if item_name.contains("2"):
		return 18 if default_capacity >= 6 else 6
	return 12 if default_capacity >= 6 else 4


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


func _find_container_space(items: Array, grid_size: Vector2i, item_w: int, item_h: int) -> Vector2i:
	for y: int in range(grid_size.y - item_h + 1):
		for x: int in range(grid_size.x - item_w + 1):
			if _can_place_container_item(items, x, y, item_w, item_h, grid_size):
				return Vector2i(x, y)
	return Vector2i(-1, -1)


func _can_place_container_item(items: Array, grid_x: int, grid_y: int, item_w: int, item_h: int, grid_size: Vector2i) -> bool:
	return _can_place_container_item_except(items, "", grid_x, grid_y, item_w, item_h, grid_size)


func _can_place_container_item_except(items: Array, ignored_item_id: String, grid_x: int, grid_y: int, item_w: int, item_h: int, grid_size: Vector2i) -> bool:
	if grid_x < 0 or grid_y < 0 or grid_x + item_w > grid_size.x or grid_y + item_h > grid_size.y:
		return false
	for item_variant: Variant in items:
		if not item_variant is Dictionary:
			continue
		var item: Dictionary = item_variant as Dictionary
		if not ignored_item_id.is_empty() and String(item.get("id", "")) == ignored_item_id:
			continue
		var other_x: int = int(item.get("x", -1))
		var other_y: int = int(item.get("y", -1))
		if other_x < 0 or other_y < 0:
			continue
		var other_w: int = _get_item_w(item)
		var other_h: int = _get_item_h(item)
		var separated: bool = grid_x + item_w <= other_x or other_x + other_w <= grid_x or grid_y + item_h <= other_y or other_y + other_h <= grid_y
		if not separated:
			return false
	return true


func _remove_inventory_name(item_name: String) -> void:
	var inventory_variant: Variant = active_save.get("inventory", [])
	if not inventory_variant is Array:
		return
	var inventory: Array = inventory_variant as Array
	for index: int in range(inventory.size()):
		if String(inventory[index]) == item_name:
			inventory.remove_at(index)
			return


func _apply_item_stats(stats: Dictionary, item: Dictionary) -> void:
	var item_stats_variant: Variant = item.get("stats", {})
	if not item_stats_variant is Dictionary:
		return
	var item_stats: Dictionary = item_stats_variant as Dictionary
	for key: Variant in item_stats.keys():
		var stat_name: String = String(key)
		var stat_value: int = int(item_stats[key])
		if stat_name == "armor" and String(item.get("category", "")) == "盔甲":
			var max_durability: int = int(item.get("max_durability", stat_value))
			if max_durability > 0:
				stat_value = clampi(int(item.get("durability", max_durability)), 0, max_durability)
		stats[stat_name] = int(stats.get(stat_name, 0)) + stat_value


func _apply_character_stats(stats: Dictionary) -> void:
	var character_id: String = String(active_save.get("character_id", "role_1"))
	if character_id.is_empty():
		return


func _equipment_slot_from_category(category: String) -> String:
	match category:
		"盔甲":
			return "armor"
		"饰品":
			return "accessory"
		"背包":
			return "backpack"
		"武器":
			return "weapon"
		"保险":
			return "safe"
		_:
			return ""


func _equipment_slot_display(slot_name: String) -> String:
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


func _quality_from_value(value: int) -> String:
	if value >= 5000:
		return "红"
	if value >= 3000:
		return "金"
	if value >= 1800:
		return "紫"
	if value >= 900:
		return "蓝"
	if value >= 300:
		return "绿"
	return "白"


func _make_short_id() -> String:
	var alphabet: String = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789"
	var result: String = ""
	for i in 6:
		result += alphabet[randi() % alphabet.length()]
	return result
