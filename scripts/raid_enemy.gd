extends Area2D

signal enemy_contacted(enemy: Area2D, event_data: Dictionary)

@export var patrol_speed: float = 58.0
@export var chase_speed: float = 112.0
@export var aggro_radius: float = 0.0
@export var leash_radius: float = 220.0
@export var contact_radius: float = 44.0
@export var retreat_contact_cooldown: float = 2.2

const ENEMY_VISUAL_SCALE_RATIO := 0.8

var enemy_data: Dictionary = {}
var player: Node2D = null
var movement_validator: Callable = Callable()
var movement_bounds: Rect2 = Rect2()
var patrol_points: Array[Vector2] = []
var patrol_index: int = 0
var home_position: Vector2 = Vector2.ZERO
var state: String = "patrol"
var triggered: bool = false
var contact_cooldown_remaining: float = 0.0
var visual_time: float = 0.0
var facing_sign: float = 1.0
var flash_time: float = 0.0
var contact_boost: float = 0.0
var disappearing: bool = false

@onready var sprite: Sprite2D = get_node_or_null("Sprite") as Sprite2D
@onready var shadow: Polygon2D = get_node_or_null("Shadow") as Polygon2D


func _ready() -> void:
	home_position = global_position
	body_entered.connect(_on_body_entered)
	area_entered.connect(_on_area_entered)
	set_physics_process(true)


func configure(config: Dictionary, player_node: Node2D, validator: Callable) -> void:
	enemy_data = config.duplicate(true)
	player = player_node
	movement_validator = validator
	patrol_speed = float(enemy_data.get("patrol_speed", patrol_speed))
	chase_speed = float(enemy_data.get("chase_speed", chase_speed))
	aggro_radius = float(enemy_data.get("aggro_radius", aggro_radius))
	leash_radius = float(enemy_data.get("leash_radius", leash_radius))
	contact_radius = float(enemy_data.get("contact_radius", contact_radius))
	retreat_contact_cooldown = float(enemy_data.get("retreat_contact_cooldown", retreat_contact_cooldown))
	movement_bounds = _read_rect(enemy_data.get("movement_bounds", []))
	patrol_points = []
	var points_value: Variant = enemy_data.get("patrol_points", [])
	if points_value is Array:
		for point_value: Variant in points_value as Array:
			var point: Vector2 = _read_position(point_value, global_position)
			if _is_position_valid(point):
				patrol_points.append(point)
	if patrol_points.is_empty():
		patrol_points.append(global_position)
	home_position = patrol_points[0]
	patrol_index = 1 if patrol_points.size() > 1 else 0


func consume() -> void:
	if disappearing:
		return
	disappearing = true
	triggered = true
	set_physics_process(false)
	monitoring = false
	monitorable = false
	flash_time = maxf(flash_time, 0.12)
	contact_boost = maxf(contact_boost, 0.55)
	var tween := create_tween()
	tween.set_parallel(true)
	tween.tween_property(self, "modulate", Color(1.0, 1.0, 1.0, 0.0), 0.22).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tween.tween_property(self, "scale", scale * 0.82, 0.22).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(self, "position", position + Vector2(0.0, -5.0), 0.22).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	await tween.finished
	queue_free()


func reset_point() -> void:
	triggered = false
	state = "return"
	set_physics_process(true)


func retreat_from_player(_player_position: Vector2 = Vector2.ZERO) -> void:
	triggered = false
	state = "return"
	contact_cooldown_remaining = max(contact_cooldown_remaining, retreat_contact_cooldown)
	set_physics_process(true)


func flash_contact() -> void:
	flash_time = maxf(flash_time, 0.08)
	contact_boost = maxf(contact_boost, 1.0)


func flash_hit(duration: float = 0.10, boost: float = 0.42) -> void:
	flash_time = maxf(flash_time, duration)
	contact_boost = maxf(contact_boost, boost)


func _physics_process(delta: float) -> void:
	if disappearing or triggered or player == null or not is_instance_valid(player):
		return
	if contact_cooldown_remaining > 0.0:
		contact_cooldown_remaining = max(0.0, contact_cooldown_remaining - delta)
	_update_state()
	match state:
		"chase":
			_move_toward(player.global_position, chase_speed * delta)
		"return":
			_move_toward(home_position, patrol_speed * delta)
			if global_position.distance_to(home_position) <= 6.0:
				state = "patrol"
		_:
			_patrol(delta)
	if contact_cooldown_remaining <= 0.0 and _is_player_in_contact_range():
		_trigger_contact()
		return
	_update_depth_z()
	_update_visuals(delta)


func _update_state() -> void:
	if aggro_radius <= 0.0:
		return
	var distance_to_player: float = global_position.distance_to(player.global_position)
	if state == "chase":
		if distance_to_player > leash_radius:
			state = "return"
	elif distance_to_player <= aggro_radius:
		state = "chase"


func _patrol(delta: float) -> void:
	if patrol_points.size() <= 1:
		return
	var target: Vector2 = patrol_points[patrol_index]
	_move_toward(target, patrol_speed * delta)
	if global_position.distance_to(target) <= 6.0:
		patrol_index = (patrol_index + 1) % patrol_points.size()


func _move_toward(target: Vector2, max_distance: float) -> void:
	var delta: Vector2 = target - global_position
	if delta.length() <= 0.01:
		return
	var direction: Vector2 = delta.normalized()
	var distance: float = min(max_distance, delta.length())
	var next_position: Vector2 = global_position + direction * distance
	if _try_set_position(next_position):
		return
	if absf(direction.x) > absf(direction.y):
		if _try_set_position(global_position + Vector2(direction.x * distance, 0.0)):
			return
		_try_set_position(global_position + Vector2(0.0, direction.y * distance))
	else:
		if _try_set_position(global_position + Vector2(0.0, direction.y * distance)):
			return
		_try_set_position(global_position + Vector2(direction.x * distance, 0.0))


func _try_set_position(next_position: Vector2) -> bool:
	if not _is_position_valid(next_position):
		return false
	global_position = next_position
	return true


func _is_position_valid(point: Vector2) -> bool:
	if movement_bounds.size.x > 0.0 and movement_bounds.size.y > 0.0 and not movement_bounds.has_point(point):
		return false
	if movement_validator.is_valid():
		return bool(movement_validator.call(point))
	return true


func _on_body_entered(body: Node2D) -> void:
	if triggered or not body.is_in_group("player"):
		return
	_trigger_contact()


func _on_area_entered(area: Area2D) -> void:
	if triggered or not area.is_in_group("player"):
		return
	_trigger_contact()


func _is_player_in_contact_range() -> bool:
	if player == null or not is_instance_valid(player):
		return false
	if global_position.distance_to(player.global_position) <= contact_radius:
		return true
	for body: Node2D in get_overlapping_bodies():
		if body.is_in_group("player"):
			return true
	for area: Area2D in get_overlapping_areas():
		if area.is_in_group("player"):
			return true
	return false


func _trigger_contact() -> void:
	triggered = true
	flash_contact()
	set_physics_process(false)
	var payload: Dictionary = enemy_data.duplicate(true)
	payload["type"] = "enemy"
	payload["title"] = String(enemy_data.get("title", "遭遇敌人"))
	payload["description"] = String(enemy_data.get("description", "敌人扑了上来。"))
	payload["source"] = self
	enemy_contacted.emit(self, payload)


func _update_visuals(delta: float) -> void:
	visual_time += delta
	flash_time = maxf(0.0, flash_time - delta)
	contact_boost = maxf(0.0, contact_boost - delta * 5.5)
	var move_hint: Vector2 = Vector2.ZERO
	if state == "chase" and player != null and is_instance_valid(player):
		move_hint = player.global_position - global_position
	elif not patrol_points.is_empty():
		move_hint = patrol_points[patrol_index] - global_position
	if absf(move_hint.x) > 1.0:
		facing_sign = signf(move_hint.x)
	if facing_sign == 0.0:
		facing_sign = 1.0
	var moving: bool = move_hint.length() > 5.0
	var bob: float = sin(visual_time * (7.4 if moving else 2.8)) * (2.4 if moving else 1.0)
	if sprite != null:
		var base_scale: float = float(enemy_data.get("sprite_scale", 0.075)) * ENEMY_VISUAL_SCALE_RATIO
		var squash: float = 0.045 if moving else 0.018
		var sway: float = absf(sin(visual_time * (8.6 if moving else 3.0)))
		sprite.scale = Vector2(base_scale * facing_sign * (1.0 + squash * sway + contact_boost * 0.08), base_scale * (1.0 - squash * 0.55 * sway))
		sprite.position = Vector2(0.0, float(enemy_data.get("sprite_y", -56.0)) * ENEMY_VISUAL_SCALE_RATIO + bob - contact_boost * 4.0)
		sprite.rotation = deg_to_rad(clampf(move_hint.normalized().x, -1.0, 1.0) * (2.8 if moving else 0.8))
		sprite.modulate = Color(1.7, 1.7, 1.6, 1.0) if flash_time > 0.0 else Color(1.0, 1.0, 1.0, 1.0)
	if shadow != null:
		shadow.scale = Vector2(1.0 + contact_boost * 0.10, 1.0 - contact_boost * 0.08)
		shadow.modulate.a = 0.24 if moving else 0.34


func _update_depth_z() -> void:
	z_index = 100 + int(round(global_position.y / 8.0))


func _read_position(value: Variant, fallback: Vector2) -> Vector2:
	if value is Vector2:
		return value
	if value is Array and value.size() >= 2:
		return Vector2(float(value[0]), float(value[1]))
	if value is Dictionary:
		var dict: Dictionary = value as Dictionary
		return Vector2(float(dict.get("x", fallback.x)), float(dict.get("y", fallback.y)))
	return fallback


func _read_rect(value: Variant) -> Rect2:
	if value is Rect2:
		return value
	if value is Array and value.size() >= 4:
		return Rect2(float(value[0]), float(value[1]), float(value[2]), float(value[3]))
	if value is Dictionary:
		var dict: Dictionary = value as Dictionary
		return Rect2(
			float(dict.get("x", 0.0)),
			float(dict.get("y", 0.0)),
			float(dict.get("w", dict.get("width", 0.0))),
			float(dict.get("h", dict.get("height", 0.0)))
		)
	return Rect2()
