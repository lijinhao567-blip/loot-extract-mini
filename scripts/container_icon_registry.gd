class_name ContainerIconRegistry
extends RefCounted

const CLOSED_ICON_PATHS := {
	"陶瓮": "res://assets/icons/containers/container_pottery_jar.png",
	"铜罐": "res://assets/icons/containers/container_pottery_jar.png",
	"龙纹罐": "res://assets/icons/containers/container_pottery_jar.png",
	"布囊": "res://assets/icons/containers/container_cloth_pouch.png",
	"秘囊": "res://assets/icons/containers/container_cloth_pouch.png",
	"木匣": "res://assets/icons/containers/container_wooden_casket.png",
	"铁箱": "res://assets/icons/containers/container_wooden_casket.png",
	"石龛": "res://assets/icons/containers/container_wooden_casket.png",
	"玉龛": "res://assets/icons/containers/container_wooden_casket.png",
	"金龛": "res://assets/icons/containers/container_wooden_casket.png",
	"青铜鼎": "res://assets/icons/containers/container_bronze_ding.png",
	"陵主棺龛": "res://assets/icons/containers/container_tomb_lord_coffin_niche.png",
}

const OPENED_ICON_PATHS := {
	"陶瓮": "res://assets/icons/containers/container_pottery_jar_opened.png",
	"铜罐": "res://assets/icons/containers/container_pottery_jar_opened.png",
	"龙纹罐": "res://assets/icons/containers/container_pottery_jar_opened.png",
	"布囊": "res://assets/icons/containers/container_cloth_pouch_opened.png",
	"秘囊": "res://assets/icons/containers/container_cloth_pouch_opened.png",
	"木匣": "res://assets/icons/containers/container_wooden_casket_opened.png",
	"铁箱": "res://assets/icons/containers/container_wooden_casket_opened.png",
	"石龛": "res://assets/icons/containers/container_wooden_casket_opened.png",
	"玉龛": "res://assets/icons/containers/container_wooden_casket_opened.png",
	"金龛": "res://assets/icons/containers/container_wooden_casket_opened.png",
	"青铜鼎": "res://assets/icons/containers/container_bronze_ding_opened.png",
	"陵主棺龛": "res://assets/icons/containers/container_tomb_lord_coffin_niche_opened.png",
}

static var _texture_cache: Dictionary = {}


static func get_icon(container_name: String, opened: bool = false) -> Texture2D:
	var normalized_name: String = container_name.strip_edges()
	if normalized_name.is_empty():
		return null
	var paths: Dictionary = OPENED_ICON_PATHS if opened else CLOSED_ICON_PATHS
	var texture_path: String = String(paths.get(normalized_name, ""))
	if texture_path.is_empty() and opened:
		texture_path = String(CLOSED_ICON_PATHS.get(normalized_name, ""))
	if texture_path.is_empty():
		return null
	if _texture_cache.has(texture_path):
		return _texture_cache[texture_path] as Texture2D
	if not FileAccess.file_exists(texture_path):
		return null
	var image := Image.new()
	if image.load(texture_path) != OK:
		return null
	var texture := ImageTexture.create_from_image(image)
	_texture_cache[texture_path] = texture
	return texture
