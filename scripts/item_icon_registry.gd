class_name ItemIconRegistry
extends RefCounted

const ITEM_ICON_PATHS_PATH := "res://data/item_icon_paths.json"

static var _icon_paths: Dictionary = {}
static var _icon_paths_loaded := false
static var _texture_cache: Dictionary = {}


static func get_specific_icon(item: Dictionary) -> Texture2D:
	var item_name: String = String(item.get("name", "")).strip_edges()
	if item_name.is_empty():
		return null
	var texture_path: String = String(_get_icon_paths().get(item_name, ""))
	if texture_path.is_empty():
		return null
	if _texture_cache.has(texture_path):
		return _texture_cache[texture_path] as Texture2D
	var image := Image.new()
	var err := image.load(texture_path)
	if err != OK:
		_texture_cache[texture_path] = null
		return null
	var texture := ImageTexture.create_from_image(image)
	_texture_cache[texture_path] = texture
	return texture


static func _get_icon_paths() -> Dictionary:
	if _icon_paths_loaded:
		return _icon_paths
	_icon_paths_loaded = true
	_icon_paths = {}

	var file := FileAccess.open(ITEM_ICON_PATHS_PATH, FileAccess.READ)
	if file == null:
		return _icon_paths
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if not parsed is Dictionary:
		return _icon_paths

	for key: Variant in (parsed as Dictionary).keys():
		_icon_paths[String(key)] = String((parsed as Dictionary)[key])
	return _icon_paths
