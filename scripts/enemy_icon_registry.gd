class_name EnemyIconRegistry
extends RefCounted

const DEFAULT_ICON_PATH := "res://assets/icons/event_enemy_v2.png"
const ENEMY_ICON_PATHS := {
	"守墓古尸": "res://assets/icons/enemies/enemy_tomb_guardian_corpse.png",
	"精锐守墓者": "res://assets/icons/enemies/enemy_tomb_guardian_corpse.png",
	"湿尸巡墓者": "res://assets/icons/enemies/enemy_wet_tomb_corpse.png",
	"陵寝镇墓尸": "res://assets/icons/enemies/enemy_wet_tomb_corpse.png",
	"高危机关傀儡": "res://assets/icons/enemies/enemy_mechanism_puppet.png",
	"昆仑机关傀儡": "res://assets/icons/enemies/enemy_mechanism_puppet.png",
	"蛊尸守卫": "res://assets/icons/enemies/enemy_gu_corpse_guard.png",
	"石俑守卫": "res://assets/icons/enemies/enemy_stone_warrior_guard.png",
	"楼兰怨卫": "res://assets/icons/enemies/enemy_loulan_wraith_guard.png",
}

static var _texture_cache: Dictionary = {}


static func get_icon(enemy_name: String) -> Texture2D:
	var normalized_name: String = enemy_name.strip_edges()
	var texture_path: String = DEFAULT_ICON_PATH
	if not normalized_name.is_empty():
		texture_path = String(ENEMY_ICON_PATHS.get(normalized_name, DEFAULT_ICON_PATH))
	if _texture_cache.has(texture_path):
		return _texture_cache[texture_path] as Texture2D
	var texture := load(texture_path) as Texture2D
	_texture_cache[texture_path] = texture
	return texture
