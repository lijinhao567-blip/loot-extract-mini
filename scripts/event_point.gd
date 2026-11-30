extends Area2D

signal event_triggered(event_data: Dictionary)
signal player_entered(point: Area2D)
signal player_exited(point: Area2D)

const CONTAINER_ICON_REGISTRY := preload("res://scripts/container_icon_registry.gd")

@export var event_type: String = "loot"
@export var event_title: String = "补给箱"
@export_multiline var description: String = "这里似乎有值得搜索的东西。"

const ICON_PATHS := {
	"loot": "res://assets/icons/event_loot_v2.png",
	"enemy": "res://assets/icons/event_enemy_v2.png",
	"extract": "res://assets/icons/event_extract_v2.png",
}

var event_payload: Dictionary = {}
var triggered: bool = false
var searched: bool = false
var stored_loot_items: Array[Dictionary] = []
var pulse_time: float = 0.0
var marker_base_scale: Vector2 = Vector2(0.36, 0.36)
var feedback_boost: float = 0.0
var open_feedback_time: float = 0.0
var searched_pose_strength: float = 0.0

@onready var marker: ColorRect = get_node_or_null("Marker") as ColorRect
@onready var marker_icon: Sprite2D = get_node_or_null("MarkerIcon") as Sprite2D
@onready var shadow: Polygon2D = get_node_or_null("Shadow") as Polygon2D


func _ready() -> void:
	_ensure_shadow()
	_apply_marker_art()
	set_process(true)


func _process(delta: float) -> void:
	_update_depth_z()
	feedback_boost = maxf(0.0, feedback_boost - delta * 4.4)
	open_feedback_time = maxf(0.0, open_feedback_time - delta)
	searched_pose_strength = move_toward(searched_pose_strength, 1.0 if searched else 0.0, delta * 7.0)
	pulse_time += delta
	_apply_marker_pulse()


func _on_body_entered(body: Node2D) -> void:
	if triggered:
		return
	if not body.is_in_group("player"):
		return
	player_entered.emit(self)


func _on_body_exited(body: Node2D) -> void:
	if not body.is_in_group("player"):
		return
	player_exited.emit(self)


func interact() -> void:
	if triggered:
		return
	triggered = true
	var payload: Dictionary = event_payload.duplicate(true)
	payload["type"] = event_type
	payload["title"] = event_title
	payload["description"] = description
	payload["source"] = self
	payload["searched"] = searched
	event_triggered.emit(payload)


func consume() -> void:
	queue_free()


func reset_point() -> void:
	triggered = false
	_apply_marker_art()


func set_searched(is_searched: bool) -> void:
	var was_searched: bool = searched
	searched = is_searched
	_apply_marker_art()
	if searched and not was_searched:
		open_feedback_time = maxf(open_feedback_time, 0.30)
		feedback_boost = maxf(feedback_boost, 0.82)


func play_open_feedback() -> void:
	if event_type != "loot":
		return
	feedback_boost = 1.0
	open_feedback_time = 0.34


func _apply_marker_art() -> void:
	if marker_icon == null:
		return
	var texture: Texture2D = _load_texture_for_type(event_type)
	if texture != null:
		marker_icon.texture = texture
		marker_icon.visible = true
		marker_icon.centered = true
		marker_base_scale = _marker_scale_for_texture(texture)
		marker_icon.scale = marker_base_scale
		marker_icon.position = Vector2.ZERO
		marker_icon.modulate = Color.WHITE
		marker_icon.z_index = 5
		if shadow != null:
			shadow.visible = event_type == "loot"
		if marker != null:
			marker.visible = false
	else:
		marker_icon.visible = false
		if shadow != null:
			shadow.visible = false
		if marker != null:
			marker.visible = true


func _load_texture_for_type(kind: String) -> Texture2D:
	if kind == "loot":
		var container_name: String = String(event_payload.get("loot_container", event_payload.get("container", "")))
		var container_texture: Texture2D = CONTAINER_ICON_REGISTRY.get_icon(container_name, searched)
		if container_texture != null:
			return container_texture
	var path: String = String(ICON_PATHS.get(kind, ""))
	if path.is_empty() or not FileAccess.file_exists(path):
		return null
	var image := Image.new()
	var result: Error = image.load(path)
	if result != OK:
		return null
	return ImageTexture.create_from_image(image)


func _marker_scale_for_texture(texture: Texture2D) -> Vector2:
	var texture_size: Vector2 = texture.get_size()
	if texture_size.x <= 0.0 or texture_size.y <= 0.0:
		return Vector2(0.36, 0.36)
	var max_size: float = 92.0
	if event_type == "loot":
		max_size = 40.0
	var scale_value: float = min(max_size / texture_size.x, max_size / texture_size.y)
	return Vector2(scale_value, scale_value)


func _apply_marker_pulse() -> void:
	var pulse: float = 0.5 + 0.5 * sin(pulse_time * 2.4)
	if marker_icon != null and marker_icon.visible:
		if event_type == "loot":
			var idle_lift: float = sin(pulse_time * 1.6) * (0.65 if searched else 1.05)
			var open_press: float = sin(clampf(open_feedback_time / 0.34, 0.0, 1.0) * PI) * feedback_boost
			var opened_drop: float = searched_pose_strength * 1.6
			marker_icon.position = Vector2(0.0, opened_drop - idle_lift + open_press * 4.2)
			var widen: float = 1.0 + open_press * 0.10 + pulse * 0.010
			var squash: float = 1.0 - open_press * 0.085 - searched_pose_strength * 0.018
			marker_icon.scale = Vector2(marker_base_scale.x * widen, marker_base_scale.y * squash)
			marker_icon.modulate = Color(1.0, 1.0, 1.0, 0.96)
		else:
			marker_icon.position = Vector2.ZERO
			marker_icon.scale = marker_base_scale * (1.0 + pulse * 0.018)
			marker_icon.modulate = Color(1.0, 1.0, 1.0, 0.92 + pulse * 0.08)
	if shadow != null and shadow.visible:
		var texture_size: Vector2 = marker_icon.texture.get_size() if marker_icon != null and marker_icon.texture != null else Vector2(64, 64)
		var visual_size: Vector2 = texture_size * marker_base_scale.abs()
		var shadow_w: float = clampf(visual_size.x / 42.0, 0.72, 1.42)
		var shadow_h: float = clampf(visual_size.y / 86.0, 0.58, 1.04)
		var press: float = sin(clampf(open_feedback_time / 0.34, 0.0, 1.0) * PI) * feedback_boost
		var breath: float = 0.98 + pulse * 0.018
		shadow.scale = Vector2(shadow_w * (breath + press * 0.06), shadow_h * (breath - press * 0.05))
		shadow.modulate = Color(1.0, 1.0, 1.0, 0.82 - pulse * 0.04 + press * 0.08)
	if marker != null and marker.visible:
		var marker_alpha: float = 0.55 + pulse * 0.35
		marker.modulate = Color(1.0, 1.0, 1.0, marker_alpha)


func _ensure_shadow() -> void:
	if shadow != null:
		return
	shadow = Polygon2D.new()
	shadow.name = "Shadow"
	shadow.z_index = -2
	shadow.position = Vector2(0.0, 12.0)
	shadow.color = Color(0.0, 0.0, 0.0, 0.32)
	shadow.polygon = PackedVector2Array([
		Vector2(-24, 0),
		Vector2(-19, 7),
		Vector2(-7, 11),
		Vector2(8, 11),
		Vector2(20, 7),
		Vector2(25, 0),
		Vector2(20, -6),
		Vector2(8, -9),
		Vector2(-7, -9),
		Vector2(-19, -6),
	])
	add_child(shadow)
	move_child(shadow, 1)


func _update_depth_z() -> void:
	z_index = 100 + int(round(global_position.y / 8.0))
