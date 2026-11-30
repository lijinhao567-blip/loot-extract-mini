extends Node

const SHOP_ITEMS_PATH := "res://data/shop_items.json"
const CHARACTERS_PATH := "res://data/characters.json"
const LOOT_POOLS_PATH := "res://data/loot_pools.json"
const GAME_SETTINGS_PATH := "res://data/game_settings.json"
const MAP_EVENTS_PATH := "res://data/map_events.json"
const ENEMY_PROFILES_PATH := "res://data/enemy_profiles.json"
const LOOT_RULES_PATH := "res://data/loot_rules.json"
const SPECIAL_SKILLS_PATH := "res://data/special_skills.json"
const LOOT_CONTAINERS_PATH := "res://data/loot_containers.json"
const MAP_LAYOUTS_PATH := "res://data/map_layouts.json"

var shop_categories: Array[String] = []
var shop_items: Dictionary = {}
var characters: Array[Dictionary] = []
var loot_pools: Dictionary = {}
var game_settings: Dictionary = {}
var map_events: Dictionary = {}
var enemy_profiles: Dictionary = {}
var loot_rules: Dictionary = {}
var special_skills: Array[Dictionary] = []
var loot_containers: Dictionary = {}
var map_layouts: Dictionary = {}


func _ready() -> void:
	reload_data()


func reload_data() -> void:
	_load_shop_data()
	_load_character_data()
	_load_loot_data()
	_load_game_settings()
	_load_map_events()
	_load_enemy_profiles()
	_load_loot_rules()
	_load_special_skills()
	_load_loot_containers()
	_load_map_layouts()


func get_shop_categories() -> Array[String]:
	return shop_categories.duplicate()


func get_shop_items(category: String) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	var items_variant: Variant = shop_items.get(category, [])
	if items_variant is Array:
		for item_variant: Variant in items_variant:
			if item_variant is Dictionary:
				result.append((item_variant as Dictionary).duplicate(true))
	return result


func get_characters() -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for character: Dictionary in characters:
		result.append(character.duplicate(true))
	return result


func get_character(character_id: String) -> Dictionary:
	for character: Dictionary in characters:
		if String(character.get("id", "")) == character_id:
			return character.duplicate(true)
	if characters.is_empty():
		return {}
	return characters[0].duplicate(true)


func get_loot_pool(pool_name: String) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	var pool_variant: Variant = loot_pools.get(pool_name, [])
	if pool_variant is Array:
		for item_variant: Variant in pool_variant:
			if item_variant is Dictionary:
				result.append((item_variant as Dictionary).duplicate(true))
	return result


func get_setting_bool(setting_name: String, default_value: bool = false) -> bool:
	return bool(game_settings.get(setting_name, default_value))


func get_setting_int(setting_name: String, default_value: int = 0) -> int:
	return int(game_settings.get(setting_name, default_value))


func get_setting_dictionary(setting_name: String) -> Dictionary:
	var value: Variant = game_settings.get(setting_name, {})
	if value is Dictionary:
		return (value as Dictionary).duplicate(true)
	return {}


func get_map_events(map_name: String, mode_name: String) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	var source: Variant = map_events.get(map_name, map_events.get("default", []))
	var events_value: Variant = []
	if source is Dictionary:
		var source_dict: Dictionary = source as Dictionary
		events_value = source_dict.get(mode_name, source_dict.get("default", []))
	else:
		events_value = source
	if events_value is Array:
		for event_variant: Variant in events_value:
			if event_variant is Dictionary:
				result.append((event_variant as Dictionary).duplicate(true))
	return result


func get_map_layout(map_name: String, mode_name: String) -> Dictionary:
	var source: Variant = map_layouts.get(map_name, {})
	if source is Dictionary:
		var source_dict: Dictionary = source as Dictionary
		var layout_value: Variant = source_dict.get(mode_name, source_dict.get("default", {}))
		if layout_value is Dictionary:
			return (layout_value as Dictionary).duplicate(true)
	return {}


func get_enemy_profile(map_name: String, mode_name: String) -> Dictionary:
	var source: Variant = enemy_profiles.get(map_name, enemy_profiles.get("default", {}))
	if source is Dictionary:
		var source_dict: Dictionary = source as Dictionary
		var profile: Variant = source_dict.get(mode_name, source_dict.get("default", {}))
		if profile is Dictionary:
			return (profile as Dictionary).duplicate(true)
	return {}


func get_loot_rules(map_name: String, mode_name: String) -> Dictionary:
	var base_rules: Dictionary = {}
	var default_value: Variant = loot_rules.get("default", {})
	if default_value is Dictionary:
		base_rules = (default_value as Dictionary).duplicate(true)
	var source: Variant = loot_rules.get(map_name, {})
	if source is Dictionary:
		var source_dict: Dictionary = source as Dictionary
		var mode_rules: Variant = source_dict.get(mode_name, source_dict.get("default", {}))
		if mode_rules is Dictionary:
			for key: Variant in (mode_rules as Dictionary).keys():
				base_rules[String(key)] = (mode_rules as Dictionary)[key]
	return base_rules


func get_special_skills() -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for skill: Dictionary in special_skills:
		result.append(skill.duplicate(true))
	return result


func get_special_skill(skill_id: String) -> Dictionary:
	for skill: Dictionary in special_skills:
		if String(skill.get("id", "")) == skill_id:
			return skill.duplicate(true)
	return {}


func get_loot_container(container_name: String) -> Dictionary:
	if loot_containers.has(container_name) and loot_containers[container_name] is Dictionary:
		return (loot_containers[container_name] as Dictionary).duplicate(true)
	for category_name: Variant in loot_containers.keys():
		var category: Variant = loot_containers[category_name]
		if not category is Dictionary:
			continue
		var containers: Variant = (category as Dictionary).get("containers", [])
		if containers is Array:
			for item_name: Variant in containers as Array:
				if String(item_name) == container_name:
					var profile: Dictionary = (category as Dictionary).duplicate(true)
					profile["category_name"] = String(category_name)
					profile["name"] = container_name
					return profile
	return {}


func get_loot_container_categories() -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for category_name: Variant in loot_containers.keys():
		var category: Variant = loot_containers[category_name]
		if category is Dictionary:
			var entry: Dictionary = (category as Dictionary).duplicate(true)
			entry["category_name"] = String(category_name)
			result.append(entry)
	return result


func get_default_loot_container() -> Dictionary:
	if loot_containers.has("低爆率物资点") and loot_containers["低爆率物资点"] is Dictionary:
		var profile: Dictionary = (loot_containers["低爆率物资点"] as Dictionary).duplicate(true)
		profile["category_name"] = "低爆率物资点"
		var containers: Variant = profile.get("containers", [])
		if containers is Array and not (containers as Array).is_empty():
			profile["name"] = String((containers as Array)[0])
		return profile
	return {}


func get_enemy_gallery_entries() -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for map_name: Variant in enemy_profiles.keys():
		var value: Variant = enemy_profiles[map_name]
		if not value is Dictionary:
			continue
		for mode_name: Variant in (value as Dictionary).keys():
			var profile_value: Variant = (value as Dictionary)[mode_name]
			if profile_value is Dictionary:
				var entry: Dictionary = (profile_value as Dictionary).duplicate(true)
				entry["map_name"] = String(map_name)
				entry["mode_name"] = String(mode_name)
				result.append(entry)
	return result


func _load_shop_data() -> void:
	var data: Variant = _read_json_file(SHOP_ITEMS_PATH)
	shop_categories = []
	shop_items = {}
	if not data is Dictionary:
		return
	var source: Dictionary = data as Dictionary
	var categories_variant: Variant = source.get("categories", [])
	if categories_variant is Array:
		for category_variant: Variant in categories_variant:
			shop_categories.append(String(category_variant))
	var items_variant: Variant = source.get("items", {})
	if items_variant is Dictionary:
		shop_items = (items_variant as Dictionary).duplicate(true)


func _load_character_data() -> void:
	characters = []
	var data: Variant = _read_json_file(CHARACTERS_PATH)
	if not data is Array:
		return
	for character_variant: Variant in data as Array:
		if character_variant is Dictionary:
			characters.append((character_variant as Dictionary).duplicate(true))


func _load_loot_data() -> void:
	loot_pools = {}
	var data: Variant = _read_json_file(LOOT_POOLS_PATH)
	if data is Dictionary:
		loot_pools = (data as Dictionary).duplicate(true)


func _load_game_settings() -> void:
	game_settings = {}
	var data: Variant = _read_json_file(GAME_SETTINGS_PATH)
	if data is Dictionary:
		game_settings = (data as Dictionary).duplicate(true)


func _load_map_events() -> void:
	map_events = {}
	var data: Variant = _read_json_file(MAP_EVENTS_PATH)
	if data is Dictionary:
		map_events = (data as Dictionary).duplicate(true)


func _load_enemy_profiles() -> void:
	enemy_profiles = {}
	var data: Variant = _read_json_file(ENEMY_PROFILES_PATH)
	if data is Dictionary:
		enemy_profiles = (data as Dictionary).duplicate(true)


func _load_loot_rules() -> void:
	loot_rules = {}
	var data: Variant = _read_json_file(LOOT_RULES_PATH)
	if data is Dictionary:
		loot_rules = (data as Dictionary).duplicate(true)


func _load_special_skills() -> void:
	special_skills = []
	var data: Variant = _read_json_file(SPECIAL_SKILLS_PATH)
	if data is Array:
		for skill_variant: Variant in data as Array:
			if skill_variant is Dictionary:
				special_skills.append((skill_variant as Dictionary).duplicate(true))


func _load_loot_containers() -> void:
	loot_containers = {}
	var data: Variant = _read_json_file(LOOT_CONTAINERS_PATH)
	if data is Dictionary:
		loot_containers = (data as Dictionary).duplicate(true)


func _load_map_layouts() -> void:
	map_layouts = {}
	var data: Variant = _read_json_file(MAP_LAYOUTS_PATH)
	if data is Dictionary:
		map_layouts = (data as Dictionary).duplicate(true)


func _read_json_file(path: String) -> Variant:
	if not FileAccess.file_exists(path):
		push_warning("Data file not found: %s" % path)
		return null
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		push_warning("Cannot open data file: %s" % path)
		return null
	var data: Variant = JSON.parse_string(file.get_as_text())
	if data == null:
		push_warning("Invalid JSON data file: %s" % path)
	return data
