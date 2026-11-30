extends CharacterBody2D

const DEFAULT_PLAYER_SPRITE := "res://assets/characters/raid_player_scout.png"
const PLAYER_SPRITE_SCALE := 0.0704
const PLAYER_SPRITE_BASE_POSITION := Vector2(0, -46.4)

@export var move_speed: float = 240.0
@export var acceleration: float = 1850.0
@export var deceleration: float = 2600.0

@onready var body_visual: CanvasItem = get_node_or_null("BodyVisual") as CanvasItem
@onready var player_sprite: Sprite2D = get_node_or_null("PlayerSprite") as Sprite2D
@onready var shadow: Polygon2D = get_node_or_null("Shadow") as Polygon2D
@onready var feet_glow: Polygon2D = get_node_or_null("FeetGlow") as Polygon2D

var visual_time: float = 0.0
var facing_sign: float = 1.0
var sprite_base_position: Vector2 = PLAYER_SPRITE_BASE_POSITION
var shadow_base_scale: Vector2 = Vector2.ONE
var glow_base_scale: Vector2 = Vector2.ONE
var movement_validator: Callable = Callable()
var last_valid_position: Vector2 = Vector2.ZERO
var flash_time: float = 0.0


func _ready() -> void:
	last_valid_position = global_position
	if body_visual != null:
		body_visual.visible = false
	if player_sprite != null:
		if player_sprite.texture == null:
			player_sprite.texture = _load_image_texture(DEFAULT_PLAYER_SPRITE)
		player_sprite.position = PLAYER_SPRITE_BASE_POSITION
		player_sprite.scale = Vector2(PLAYER_SPRITE_SCALE, PLAYER_SPRITE_SCALE)
		sprite_base_position = PLAYER_SPRITE_BASE_POSITION
	if shadow != null:
		shadow_base_scale = shadow.scale
	if feet_glow != null:
		glow_base_scale = feet_glow.scale
		feet_glow.visible = false


func set_movement_validator(validator: Callable) -> void:
	movement_validator = validator
	if not movement_validator.is_valid() or bool(movement_validator.call(global_position)):
		last_valid_position = global_position


func set_valid_position(new_position: Vector2) -> void:
	global_position = new_position
	last_valid_position = new_position
	velocity = Vector2.ZERO


func _physics_process(delta: float) -> void:
	var input_vector: Vector2 = Vector2.ZERO
	input_vector.x = int(Input.is_key_pressed(KEY_D)) - int(Input.is_key_pressed(KEY_A))
	input_vector.y = int(Input.is_key_pressed(KEY_S)) - int(Input.is_key_pressed(KEY_W))

	if input_vector == Vector2.ZERO:
		input_vector.x = Input.get_axis("ui_left", "ui_right")
		input_vector.y = Input.get_axis("ui_up", "ui_down")

	var target_velocity: Vector2 = input_vector.normalized() * move_speed
	var accel_value: float = acceleration if target_velocity.length() > 1.0 else deceleration
	velocity = velocity.move_toward(target_velocity, accel_value * delta)
	move_and_slide()
	if movement_validator.is_valid():
		if bool(movement_validator.call(global_position)):
			last_valid_position = global_position
		else:
			global_position = last_valid_position
			velocity = Vector2.ZERO
	else:
		last_valid_position = global_position
	_update_depth_z()
	_update_visuals(delta, velocity / move_speed if move_speed > 0.0 else Vector2.ZERO)


func flash_hit(duration: float = 0.06) -> void:
	flash_time = maxf(flash_time, duration)


func _update_visuals(delta: float, move_direction: Vector2) -> void:
	visual_time += delta
	var is_moving: bool = move_direction.length() > 0.01
	flash_time = maxf(0.0, flash_time - delta)
	if absf(move_direction.x) > 0.08:
		facing_sign = signf(move_direction.x)
	if facing_sign == 0.0:
		facing_sign = 1.0

	var bob_speed: float = 8.2 if is_moving else 3.1
	var bob_amount: float = 2.8 if is_moving else 1.2
	var bob: float = sin(visual_time * bob_speed) * bob_amount
	var sway: float = sin(visual_time * (10.0 if is_moving else 4.0))
	var squash: float = 0.035 if is_moving else 0.016

	if player_sprite != null:
		player_sprite.position = sprite_base_position + Vector2(move_direction.x * 2.5, bob - maxf(0.0, move_direction.y) * 2.5)
		player_sprite.scale = Vector2(PLAYER_SPRITE_SCALE * facing_sign * (1.0 + squash * absf(sway)), PLAYER_SPRITE_SCALE * (1.0 - squash * 0.55 * absf(sway)))
		player_sprite.rotation = deg_to_rad(move_direction.x * 3.2)
		player_sprite.modulate = Color(1.0, 1.0, 1.0, 1.0) if flash_time <= 0.0 else Color(1.85, 1.85, 1.75, 1.0)

	if shadow != null:
		var shadow_breath: float = 0.95 - absf(bob) * 0.015
		shadow.scale = Vector2(shadow_base_scale.x * (shadow_breath + absf(move_direction.x) * 0.08), shadow_base_scale.y * (shadow_breath - absf(move_direction.y) * 0.04))
		shadow.modulate.a = 0.26 if is_moving else 0.32

	if feet_glow != null:
		feet_glow.visible = false


func _update_depth_z() -> void:
	z_index = 100 + int(round(global_position.y / 8.0))


func _load_image_texture(path: String) -> Texture2D:
	if path.is_empty() or not FileAccess.file_exists(path):
		return null
	var image := Image.new()
	if image.load(path) != OK:
		return null
	return ImageTexture.create_from_image(image)
