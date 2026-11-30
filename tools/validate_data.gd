extends SceneTree

const DATA_DIR := "res://data/"
const QUALITIES := ["白", "绿", "蓝", "紫", "金", "红"]
const CATEGORIES := ["武器", "盔甲", "饰品", "背包", "保险", "药品", "收集品", "钥匙"]
const STATS := ["hp", "armor", "speed", "attack"]
const SKILL_EFFECTS := ["damage", "true_damage", "heal", "armor", "enemy_armor_damage", "buff", "enemy_debuff"]
const EVENT_TYPES := ["loot", "enemy", "extract"]
const MODES := ["凡陵", "秘陵", "天陵", "default"]

var errors: Array[String] = []
var warnings: Array[String] = []
var known_loot_containers: Array[String] = []


func _initialize() -> void:
	validate_all()
	print("")
	print("数据校验完成：%d 个错误，%d 个提醒。" % [errors.size(), warnings.size()])
	for warning: String in warnings:
		print("[提醒] %s" % warning)
	for error: String in errors:
		printerr("[错误] %s" % error)
	quit(1 if errors.size() > 0 else 0)


func validate_all() -> void:
	var shop_data: Variant = read_json("shop_items.json")
	var loot_data: Variant = read_json("loot_pools.json")
	var characters_data: Variant = read_json("characters.json")
	var special_skills_data: Variant = read_json("special_skills.json")
	var map_events_data: Variant = read_json("map_events.json")
	var enemy_profiles_data: Variant = read_json("enemy_profiles.json")
	var loot_rules_data: Variant = read_json("loot_rules.json")
	var loot_containers_data: Variant = read_json("loot_containers.json")
	var settings_data: Variant = read_json("game_settings.json")

	validate_shop_items(shop_data)
	validate_loot_pools(loot_data)
	validate_characters(characters_data)
	validate_special_skills(special_skills_data)
	validate_loot_containers(loot_containers_data)
	validate_map_events(map_events_data)
	validate_enemy_profiles(enemy_profiles_data)
	validate_loot_rules(loot_rules_data)
	validate_game_settings(settings_data)


func read_json(file_name: String) -> Variant:
	var path: String = DATA_DIR + file_name
	if not FileAccess.file_exists(path):
		add_error(file_name, "文件不存在。")
		return null
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		add_error(file_name, "无法打开文件。")
		return null
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if parsed == null:
		add_error(file_name, "JSON 格式错误。")
	return parsed


func validate_shop_items(data: Variant) -> void:
	var context := "shop_items.json"
	if not require_dictionary(data, context):
		return
	var root: Dictionary = data as Dictionary
	if not root.get("categories", []) is Array:
		add_error(context, "categories 必须是数组。")
	if not root.get("items", {}) is Dictionary:
		add_error(context, "items 必须是字典。")
		return
	var items_by_category: Dictionary = root["items"] as Dictionary
	for category: Variant in items_by_category.keys():
		var category_name: String = String(category)
		if not CATEGORIES.has(category_name):
			add_warning(context, "未知商城分类：%s。" % category_name)
		var items_value: Variant = items_by_category[category]
		if not items_value is Array:
			add_error(context, "%s 分类必须是数组。" % category_name)
			continue
		var index: int = 0
		for item_value: Variant in items_value as Array:
			validate_item(item_value, "%s/%s[%d]" % [context, category_name, index], category_name)
			index += 1


func validate_loot_pools(data: Variant) -> void:
	var context := "loot_pools.json"
	if not require_dictionary(data, context):
		return
	var root: Dictionary = data as Dictionary
	for pool_name: Variant in root.keys():
		var items_value: Variant = root[pool_name]
		if not items_value is Array:
			add_error(context, "%s 必须是数组。" % String(pool_name))
			continue
		var index: int = 0
		for item_value: Variant in items_value as Array:
			validate_item(item_value, "%s/%s[%d]" % [context, String(pool_name), index])
			index += 1


func validate_characters(data: Variant) -> void:
	var context := "characters.json"
	if not require_array(data, context):
		return
	var seen_ids: Dictionary = {}
	var index: int = 0
	for character_value: Variant in data as Array:
		var item_context: String = "%s[%d]" % [context, index]
		if not require_dictionary(character_value, item_context):
			index += 1
			continue
		var character: Dictionary = character_value as Dictionary
		validate_unique_id(character, item_context, seen_ids)
		require_string_field(character, "name", item_context)
		require_string_field(character, "color", item_context)
		validate_skill(character.get("active_skill", {}), item_context + "/active_skill", false)
		validate_skill(character.get("passive_skill", {}), item_context + "/passive_skill", false)
		index += 1


func validate_special_skills(data: Variant) -> void:
	var context := "special_skills.json"
	if not require_array(data, context):
		return
	var seen_ids: Dictionary = {}
	var index: int = 0
	for skill_value: Variant in data as Array:
		var skill_context: String = "%s[%d]" % [context, index]
		if require_dictionary(skill_value, skill_context):
			validate_unique_id(skill_value as Dictionary, skill_context, seen_ids)
			validate_skill(skill_value, skill_context, true)
		index += 1


func validate_map_events(data: Variant) -> void:
	var context := "map_events.json"
	if not require_dictionary(data, context):
		return
	var root: Dictionary = data as Dictionary
	for map_name: Variant in root.keys():
		var value: Variant = root[map_name]
		if value is Array:
			validate_event_array(value as Array, "%s/%s" % [context, String(map_name)])
		elif value is Dictionary:
			for mode_name: Variant in (value as Dictionary).keys():
				if not MODES.has(String(mode_name)):
					add_warning(context, "%s 下存在未知模式：%s。" % [String(map_name), String(mode_name)])
				var events_value: Variant = (value as Dictionary)[mode_name]
				if events_value is Array:
					validate_event_array(events_value as Array, "%s/%s/%s" % [context, String(map_name), String(mode_name)])
				else:
					add_error(context, "%s/%s 必须是事件数组。" % [String(map_name), String(mode_name)])
		else:
			add_error(context, "%s 必须是数组或按难度划分的字典。" % String(map_name))


func validate_event_array(events: Array, context: String) -> void:
	for index: int in range(events.size()):
		var event_context: String = "%s[%d]" % [context, index]
		if not require_dictionary(events[index], event_context):
			continue
		var event_data: Dictionary = events[index] as Dictionary
		var event_type: String = String(event_data.get("type", ""))
		if not EVENT_TYPES.has(event_type):
			add_error(event_context, "type 非法：%s。" % event_type)
		require_string_field(event_data, "title", event_context)
		require_string_field(event_data, "description", event_context)
		if event_type == "loot" and event_data.has("loot_container"):
			var container_name: String = String(event_data.get("loot_container", ""))
			if container_name.is_empty():
				add_error(event_context, "loot_container 不能为空。")
			elif not known_loot_containers.is_empty() and not known_loot_containers.has(container_name):
				add_warning(event_context, "未知物资点容器：%s。" % container_name)
		validate_position(event_data.get("position", null), event_context + "/position")


func validate_enemy_profiles(data: Variant) -> void:
	var context := "enemy_profiles.json"
	if not require_dictionary(data, context):
		return
	for map_name: Variant in (data as Dictionary).keys():
		var value: Variant = (data as Dictionary)[map_name]
		if require_dictionary(value, "%s/%s" % [context, String(map_name)]):
			for mode_name: Variant in (value as Dictionary).keys():
				validate_enemy_profile((value as Dictionary)[mode_name], "%s/%s/%s" % [context, String(map_name), String(mode_name)])


func validate_enemy_profile(value: Variant, context: String) -> void:
	if not require_dictionary(value, context):
		return
	var profile: Dictionary = value as Dictionary
	require_string_field(profile, "name", context)
	for field: String in ["hp", "armor", "speed", "attack"]:
		validate_number(profile.get(field, null), "%s/%s" % [context, field], 0)


func validate_loot_rules(data: Variant) -> void:
	var context := "loot_rules.json"
	if not require_dictionary(data, context):
		return
	for rule_name: Variant in (data as Dictionary).keys():
		var value: Variant = (data as Dictionary)[rule_name]
		if value is Dictionary and _looks_like_loot_rule(value as Dictionary):
			validate_loot_rule(value as Dictionary, "%s/%s" % [context, String(rule_name)])
		elif value is Dictionary:
			for mode_name: Variant in (value as Dictionary).keys():
				if require_dictionary((value as Dictionary)[mode_name], "%s/%s/%s" % [context, String(rule_name), String(mode_name)]):
					validate_loot_rule((value as Dictionary)[mode_name] as Dictionary, "%s/%s/%s" % [context, String(rule_name), String(mode_name)])
		else:
			add_error(context, "%s 必须是规则字典。" % String(rule_name))


func validate_loot_rule(rule: Dictionary, context: String) -> void:
	var min_count: int = int(rule.get("search_count_min", 1))
	var max_count: int = int(rule.get("search_count_max", min_count))
	if min_count < 1:
		add_error(context, "search_count_min 必须 >= 1。")
	if max_count < min_count:
		add_error(context, "search_count_max 不能小于 search_count_min。")
	validate_number(rule.get("search_roll_bonus", 0), context + "/search_roll_bonus")
	validate_number(rule.get("enemy_reward_roll_bonus", 0), context + "/enemy_reward_roll_bonus")
	var times_value: Variant = rule.get("identify_time_by_quality", {})
	if times_value is Dictionary:
		for quality: Variant in (times_value as Dictionary).keys():
			if not QUALITIES.has(String(quality)):
				add_warning(context, "未知鉴定品质：%s。" % String(quality))
			validate_number((times_value as Dictionary)[quality], "%s/identify_time_by_quality/%s" % [context, String(quality)], 0)


func validate_game_settings(data: Variant) -> void:
	var context := "game_settings.json"
	if not require_dictionary(data, context):
		return
	var settings: Dictionary = data as Dictionary
	for field: String in ["purchase_cost_enabled", "persist_armor_damage_on_extract", "persist_armor_damage_on_failure", "remove_broken_armor"]:
		if settings.has(field) and not settings[field] is bool:
			add_error(context, "%s 必须是布尔值。" % field)
	if settings.get("run_time_limits", {}) is Dictionary:
		for mode_name: Variant in (settings["run_time_limits"] as Dictionary).keys():
			validate_number((settings["run_time_limits"] as Dictionary)[mode_name], "%s/run_time_limits/%s" % [context, String(mode_name)], 1)


func validate_loot_containers(data: Variant) -> void:
	var context := "loot_containers.json"
	known_loot_containers = []
	if not require_dictionary(data, context):
		return
	for category_name: Variant in (data as Dictionary).keys():
		var category_context: String = "%s/%s" % [context, String(category_name)]
		if not require_dictionary((data as Dictionary)[category_name], category_context):
			continue
		var category: Dictionary = (data as Dictionary)[category_name] as Dictionary
		require_string_field(category, "tier", category_context)
		require_string_field(category, "display_name", category_context)
		require_string_field(category, "description", category_context)
		var min_count: int = int(category.get("search_count_min", 1))
		var max_count: int = int(category.get("search_count_max", min_count))
		validate_number(category.get("search_count_min", null), category_context + "/search_count_min", 1)
		validate_number(category.get("search_count_max", null), category_context + "/search_count_max", 1)
		if max_count < min_count:
			add_error(category_context, "search_count_max 不能小于 search_count_min。")
		validate_number(category.get("search_roll_bonus", 0), category_context + "/search_roll_bonus")
		var guaranteed_quality: String = String(category.get("guaranteed_quality", ""))
		if not guaranteed_quality.is_empty() and not QUALITIES.has(guaranteed_quality):
			add_error(category_context, "guaranteed_quality 非法：%s。" % guaranteed_quality)
		var containers: Variant = category.get("containers", [])
		if not containers is Array:
			add_error(category_context, "containers 必须是数组。")
			continue
		for container: Variant in containers as Array:
			var container_name: String = String(container)
			if container_name.is_empty():
				add_error(category_context, "containers 不能包含空名称。")
			elif known_loot_containers.has(container_name):
				add_warning(category_context, "重复物资点名称：%s。" % container_name)
			else:
				known_loot_containers.append(container_name)


func validate_item(value: Variant, context: String, expected_category: String = "") -> void:
	if not require_dictionary(value, context):
		return
	var item: Dictionary = value as Dictionary
	require_string_field(item, "name", context)
	var category: String = String(item.get("category", ""))
	if category.is_empty():
		add_error(context, "缺少 category。")
	elif not CATEGORIES.has(category):
		add_error(context, "category 非法：%s。" % category)
	elif not expected_category.is_empty() and category != expected_category:
		add_warning(context, "category 与分类不一致：%s / %s。" % [category, expected_category])
	var quality: String = String(item.get("quality", ""))
	if not QUALITIES.has(quality):
		add_error(context, "quality 非法：%s。" % quality)
	validate_number(item.get("price", item.get("value", 0)), context + "/price", 0)
	validate_size(item.get("size", null), context + "/size")
	if item.has("stats"):
		validate_stats(item["stats"], context + "/stats")
	if item.has("skill"):
		validate_skill(item["skill"], context + "/skill", false)


func validate_skill(value: Variant, context: String, require_id: bool) -> void:
	if not require_dictionary(value, context):
		return
	var skill: Dictionary = value as Dictionary
	if skill.is_empty():
		return
	if require_id:
		require_string_field(skill, "id", context)
	require_string_field(skill, "name", context)
	validate_number(skill.get("uses_per_battle", 1), context + "/uses_per_battle", 0)
	validate_number(skill.get("cooldown", 0), context + "/cooldown", 0)
	var effects_value: Variant = skill.get("effects", [])
	if not effects_value is Array:
		add_error(context, "effects 必须是数组。")
		return
	for index: int in range((effects_value as Array).size()):
		validate_skill_effect((effects_value as Array)[index], "%s/effects[%d]" % [context, index])


func validate_skill_effect(value: Variant, context: String) -> void:
	if not require_dictionary(value, context):
		return
	var effect: Dictionary = value as Dictionary
	var effect_type: String = String(effect.get("type", ""))
	if not SKILL_EFFECTS.has(effect_type):
		add_error(context, "type 非法：%s。" % effect_type)
	validate_number(effect.get("value", 0), context + "/value")
	if effect_type == "buff" or effect_type == "enemy_debuff":
		var stat_name: String = String(effect.get("stat", ""))
		if not STATS.has(stat_name):
			add_error(context, "stat 非法：%s。" % stat_name)


func validate_stats(value: Variant, context: String) -> void:
	if not require_dictionary(value, context):
		return
	for key: Variant in (value as Dictionary).keys():
		if not STATS.has(String(key)):
			add_warning(context, "未知属性字段：%s。" % String(key))
		validate_number((value as Dictionary)[key], "%s/%s" % [context, String(key)])


func validate_size(value: Variant, context: String) -> void:
	if not value is Array or (value as Array).size() < 2:
		add_error(context, "size 必须是 [宽, 高]。")
		return
	validate_number((value as Array)[0], context + "/宽", 1)
	validate_number((value as Array)[1], context + "/高", 1)


func validate_position(value: Variant, context: String) -> void:
	if not value is Array or (value as Array).size() < 2:
		add_error(context, "position 必须是 [x, y]。")
		return
	validate_number((value as Array)[0], context + "/x")
	validate_number((value as Array)[1], context + "/y")
	var x: float = float((value as Array)[0])
	var y: float = float((value as Array)[1])
	if x < 0 or x > 1280 or y < 0 or y > 720:
		add_warning(context, "坐标超出当前 1280x720 视口：[%s, %s]。" % [x, y])


func validate_unique_id(data: Dictionary, context: String, seen_ids: Dictionary) -> void:
	var id_value: String = String(data.get("id", ""))
	if id_value.is_empty():
		add_error(context, "缺少 id。")
		return
	if seen_ids.has(id_value):
		add_error(context, "id 重复：%s。" % id_value)
	seen_ids[id_value] = true


func require_dictionary(value: Variant, context: String) -> bool:
	if value is Dictionary:
		return true
	add_error(context, "必须是字典。")
	return false


func require_array(value: Variant, context: String) -> bool:
	if value is Array:
		return true
	add_error(context, "必须是数组。")
	return false


func require_string_field(data: Dictionary, field: String, context: String) -> void:
	if not data.has(field) or String(data[field]).is_empty():
		add_error(context, "缺少 %s。" % field)


func validate_number(value: Variant, context: String, minimum: float = -INF) -> void:
	if not (value is int or value is float):
		add_error(context, "必须是数字。")
		return
	if float(value) < minimum:
		add_error(context, "不能小于 %s。" % minimum)


func _looks_like_loot_rule(rule: Dictionary) -> bool:
	return rule.has("search_count_min") or rule.has("search_count_max") or rule.has("identify_time_by_quality")


func add_error(context: String, message: String) -> void:
	errors.append("%s：%s" % [context, message])


func add_warning(context: String, message: String) -> void:
	warnings.append("%s：%s" % [context, message])
