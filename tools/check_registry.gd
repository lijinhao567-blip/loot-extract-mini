extends SceneTree

func _init() -> void:
	var script := load("res://scripts/item_icon_registry.gd")
	if script == null:
		push_error("Failed to load item_icon_registry.gd")
	else:
		print("Loaded item_icon_registry.gd successfully")
	quit()
