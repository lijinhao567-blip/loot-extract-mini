class_name CollectionShowcaseRegistry
extends RefCounted

const GROUP_SHOWCASE_PATHS := {
	"玉器珍宝类": "res://assets/showcase/collection_showcase_jade_treasures.png",
	"金属礼器类": "res://assets/showcase/collection_showcase_bronze_rituals.png",
	"文书典籍类": "res://assets/showcase/collection_showcase_manuscripts.png",
	"古币类": "res://assets/showcase/collection_showcase_ancient_coins.png",
	"墓室器物类": "res://assets/showcase/collection_showcase_tomb_artifacts.png",
	"棺椁陪葬类": "res://assets/showcase/collection_showcase_burial_companions.png",
	"织物服饰类": "res://assets/showcase/collection_showcase_textile_relics.png",
}

static var _texture_cache: Dictionary = {}


static func get_texture_for_item(item: Dictionary) -> Texture2D:
	for group_name: String in _read_groups(item):
		var texture: Texture2D = get_texture_for_group(group_name)
		if texture != null:
			return texture
	return null


static func get_texture_for_group(group_name: String) -> Texture2D:
	var normalized_name: String = group_name.strip_edges()
	if normalized_name.is_empty():
		return null
	var texture_path: String = String(GROUP_SHOWCASE_PATHS.get(normalized_name, ""))
	if texture_path.is_empty():
		return null
	if _texture_cache.has(texture_path):
		return _texture_cache[texture_path] as Texture2D
	var texture := load(texture_path) as Texture2D
	_texture_cache[texture_path] = texture
	return texture


static func _read_groups(item: Dictionary) -> Array[String]:
	var result: Array[String] = []
	var groups_value: Variant = item.get("collection_groups", [])
	if groups_value is Array:
		for group_value: Variant in groups_value as Array:
			var group_name: String = String(group_value).strip_edges()
			if not group_name.is_empty() and not result.has(group_name):
				result.append(group_name)
	var primary_group: String = String(item.get("collection_group", "")).strip_edges()
	if not primary_group.is_empty() and not result.has(primary_group):
		result.append(primary_group)
	return result
