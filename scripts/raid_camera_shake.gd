extends Camera2D

var shake_time: float = 0.0
var shake_duration: float = 0.0
var shake_strength: float = 0.0
var base_offset: Vector2 = Vector2.ZERO
var rng := RandomNumberGenerator.new()


func _ready() -> void:
	base_offset = offset
	rng.randomize()
	set_process(true)


func shake(strength: float = 5.0, duration: float = 0.14) -> void:
	shake_strength = max(shake_strength, strength)
	shake_duration = max(shake_duration, duration)
	shake_time = max(shake_time, duration)


func _process(delta: float) -> void:
	if shake_time <= 0.0:
		offset = offset.lerp(base_offset, min(1.0, delta * 18.0))
		shake_duration = 0.0
		shake_strength = 0.0
		return
	shake_time = max(0.0, shake_time - delta)
	var t: float = 1.0
	if shake_duration > 0.0:
		t = shake_time / shake_duration
	var amount: float = shake_strength * t * t
	offset = base_offset + Vector2(
		rng.randf_range(-amount, amount),
		rng.randf_range(-amount, amount)
	)
