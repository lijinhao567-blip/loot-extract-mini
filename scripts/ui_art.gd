class_name UiArt
extends RefCounted

const BACKDROP_SCRIPT := preload("res://scripts/tomb_backdrop.gd")
const SCENE_ATMOSPHERE_SCRIPT := preload("res://scripts/scene_atmosphere.gd")
const START_MENU_BACKGROUND_PATH := "res://assets/backgrounds/start_menu_hero.png"
const MAIN_HUB_BACKGROUND_PATH := "res://assets/backgrounds/main_hub_hero.png"
const RUN_PREP_BACKGROUND_PATH := "res://assets/backgrounds/run_prep_hero.png"
const HUANGHE_TOMB_MAP_PATH := "res://assets/maps/huanghe_tomb_base_v2_1280.png"

const INK := Color(0.032, 0.044, 0.045, 1.0)
const STONE := Color(0.065, 0.078, 0.074, 1.0)
const STONE_LIGHT := Color(0.090, 0.110, 0.102, 1.0)
const BRONZE := Color(0.66, 0.49, 0.22, 1.0)
const BRONZE_BRIGHT := Color(0.92, 0.72, 0.34, 1.0)
const JADE := Color(0.48, 0.86, 0.64, 1.0)
const TEXT := Color(0.92, 0.94, 0.88, 1.0)
const MUTED := Color(0.62, 0.68, 0.62, 1.0)
const DANGER := Color(0.80, 0.22, 0.18, 1.0)

static var _shared_theme: Theme = null


static func apply_scene(root: Node) -> void:
	if root is Control:
		(root as Control).theme = shared_theme()
	_add_backdrop_if_needed(root)
	_apply_scene_background_textures(root)
	_add_atmosphere_if_needed(root)
	_style_tree(root)


static func apply_raid_map(root: Node) -> void:
	_disable_legacy_raid_map_texture(root)
	_style_raid_world(root)
	_style_tree(root)


static func build_theme() -> Theme:
	var theme := Theme.new()
	theme.default_font_size = 17
	theme.set_color("font_color", "Label", TEXT)
	theme.set_color("font_shadow_color", "Label", Color(0, 0, 0, 0.55))
	theme.set_constant("shadow_offset_x", "Label", 1)
	theme.set_constant("shadow_offset_y", "Label", 1)

	theme.set_stylebox("panel", "PanelContainer", panel_style())
	theme.set_stylebox("normal", "Button", button_style(STONE_LIGHT, BRONZE, 1))
	theme.set_stylebox("hover", "Button", button_style(Color(0.120, 0.145, 0.128, 1.0), BRONZE_BRIGHT, 2))
	theme.set_stylebox("pressed", "Button", button_style(Color(0.052, 0.064, 0.060, 1.0), JADE, 2))
	theme.set_stylebox("disabled", "Button", button_style(Color(0.050, 0.055, 0.052, 0.72), Color(0.16, 0.18, 0.16, 1.0), 1))
	theme.set_color("font_color", "Button", TEXT)
	theme.set_color("font_hover_color", "Button", Color(1.0, 0.92, 0.70, 1.0))
	theme.set_color("font_pressed_color", "Button", JADE)
	theme.set_color("font_disabled_color", "Button", Color(0.40, 0.43, 0.39, 1.0))

	theme.set_stylebox("normal", "LineEdit", input_style())
	theme.set_stylebox("focus", "LineEdit", input_style(JADE))
	theme.set_color("font_color", "LineEdit", TEXT)
	theme.set_color("font_placeholder_color", "LineEdit", MUTED)

	theme.set_stylebox("normal", "TextEdit", input_style())
	theme.set_stylebox("focus", "TextEdit", input_style(JADE))
	theme.set_color("font_color", "TextEdit", TEXT)

	theme.set_stylebox("background", "ProgressBar", bar_background_style())
	theme.set_stylebox("fill", "ProgressBar", bar_fill_style(JADE))
	theme.set_color("font_color", "ProgressBar", TEXT)
	return theme


static func shared_theme() -> Theme:
	if _shared_theme == null:
		_shared_theme = build_theme()
	return _shared_theme


static func panel_style(fill: Color = Color(-1, -1, -1, -1), border: Color = Color(-1, -1, -1, -1), width: int = 1, radius: int = 8) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = STONE if fill.r < 0.0 else fill
	style.border_color = Color(0.18, 0.26, 0.22, 1.0) if border.r < 0.0 else border
	style.border_width_left = width
	style.border_width_top = width
	style.border_width_right = width
	style.border_width_bottom = width
	style.corner_radius_top_left = radius
	style.corner_radius_top_right = radius
	style.corner_radius_bottom_left = radius
	style.corner_radius_bottom_right = radius
	style.shadow_color = Color(0, 0, 0, 0.45)
	style.shadow_size = 8
	style.content_margin_left = 10
	style.content_margin_top = 10
	style.content_margin_right = 10
	style.content_margin_bottom = 10
	return style


static func button_style(fill: Color, border: Color, width: int) -> StyleBoxFlat:
	var style := panel_style(fill, border, width, 6)
	style.shadow_size = 4
	style.content_margin_left = 12
	style.content_margin_top = 8
	style.content_margin_right = 12
	style.content_margin_bottom = 8
	return style


static func input_style(border: Color = Color(-1, -1, -1, -1)) -> StyleBoxFlat:
	return panel_style(Color(0.030, 0.038, 0.038, 1.0), Color(0.18, 0.25, 0.22, 1.0) if border.r < 0.0 else border, 1, 5)


static func bar_background_style() -> StyleBoxFlat:
	return panel_style(Color(0.020, 0.026, 0.026, 1.0), Color(0.10, 0.13, 0.12, 1.0), 1, 4)


static func bar_fill_style(fill: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.corner_radius_top_left = 4
	style.corner_radius_top_right = 4
	style.corner_radius_bottom_left = 4
	style.corner_radius_bottom_right = 4
	return style


static func _add_backdrop_if_needed(root: Node) -> void:
	if not root is Control:
		return
	if root.get_node_or_null("ArtBackdrop") != null:
		return
	var backdrop: Control = BACKDROP_SCRIPT.new()
	backdrop.name = "ArtBackdrop"
	backdrop.mouse_filter = Control.MOUSE_FILTER_IGNORE
	backdrop.z_index = -100
	backdrop.set_anchors_preset(Control.PRESET_FULL_RECT)
	(root as Control).add_child(backdrop)
	(root as Control).move_child(backdrop, 0)


static func _add_atmosphere_if_needed(root: Node) -> void:
	if not root is Control:
		return
	if root.get_node_or_null("SceneAtmosphere") != null:
		return
	var atmosphere: Control = SCENE_ATMOSPHERE_SCRIPT.new()
	atmosphere.name = "SceneAtmosphere"
	atmosphere.mouse_filter = Control.MOUSE_FILTER_IGNORE
	atmosphere.z_index = -5
	atmosphere.set_anchors_preset(Control.PRESET_FULL_RECT)
	(root as Control).add_child(atmosphere)
	var background_texture := root.get_node_or_null("BackgroundTexture")
	if background_texture != null:
		(root as Control).move_child(atmosphere, background_texture.get_index() + 1)


static func _apply_scene_background_textures(root: Node) -> void:
	if not root is Control:
		return
	var texture_path: String = _scene_background_path(String(root.name))
	if texture_path.is_empty():
		return
	var texture: Texture2D = _load_texture_from_path(texture_path)
	if texture == null:
		return
	var background := root.get_node_or_null("BackgroundTexture") as TextureRect
	if background != null:
		background.texture = texture
	var probe := root.get_node_or_null("BackgroundProbeTexture") as TextureRect
	if probe != null:
		probe.texture = texture


static func _apply_raid_map_texture(root: Node) -> void:
	var texture: Texture2D = _load_texture_from_path(HUANGHE_TOMB_MAP_PATH)
	if texture == null:
		return
	var map_texture := root.get_node_or_null("MapTexture") as Sprite2D
	if map_texture != null:
		map_texture.texture = texture


static func _disable_legacy_raid_map_texture(root: Node) -> void:
	var map_texture := root.get_node_or_null("MapTexture") as Sprite2D
	if map_texture != null:
		map_texture.texture = null
		map_texture.visible = false


static func _scene_background_path(scene_name: String) -> String:
	match scene_name:
		"StartMenu":
			return START_MENU_BACKGROUND_PATH
		"MainHub":
			return MAIN_HUB_BACKGROUND_PATH
		"RunPrep":
			return RUN_PREP_BACKGROUND_PATH
		_:
			return ""


static func _load_texture_from_path(path: String) -> Texture2D:
	if not FileAccess.file_exists(path):
		return null
	var image := Image.new()
	var load_result: Error = image.load(path)
	if load_result != OK:
		return null
	return ImageTexture.create_from_image(image)


static func _style_tree(node: Node) -> void:
	if node is Control:
		var control := node as Control
		if control.theme == null:
			control.theme = shared_theme()
	if node is PanelContainer:
		var panel := node as PanelContainer
		if not panel.has_theme_stylebox_override("panel"):
			panel.add_theme_stylebox_override("panel", panel_style())
	elif node is Button:
		_style_button(node as Button)
	elif node is Label:
		_style_label(node as Label)
	elif node is RichTextLabel:
		var rich := node as RichTextLabel
		rich.add_theme_color_override("default_color", TEXT)
		rich.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.55))
	elif node is ColorRect:
		_style_color_rect(node as ColorRect)
	for child: Node in node.get_children():
		_style_tree(child)


static func _style_button(button: Button) -> void:
	button.focus_mode = Control.FOCUS_NONE
	button.add_theme_font_size_override("font_size", max(16, button.get_theme_font_size("font_size")))


static func _style_label(label: Label) -> void:
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_theme_color_override("font_color", TEXT)
	label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.55))
	label.add_theme_constant_override("shadow_offset_x", 1)
	label.add_theme_constant_override("shadow_offset_y", 1)


static func _style_color_rect(rect: ColorRect) -> void:
	# Decorative ColorRects should never steal clicks from buttons above them.
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if rect.name == "Background":
		var base := Color(0.030, 0.055, 0.060, rect.color.a)
		rect.color = base
	elif rect.name.begins_with("Overlay") or rect.name.ends_with("Background"):
		return
	elif rect.color.a >= 0.95:
		rect.color = rect.color.lerp(Color(0.040, 0.070, 0.060, 1.0), 0.18)


static func _style_raid_world(root: Node) -> void:
	var ground := root.get_node_or_null("Ground") as ColorRect
	if ground != null:
		ground.color = Color(0.035, 0.105, 0.067, 1.0)
	var stripe_a := root.get_node_or_null("PathStripeA") as ColorRect
	if stripe_a != null:
		stripe_a.color = Color(0.145, 0.155, 0.085, 0.78)
	var stripe_b := root.get_node_or_null("PathStripeB") as ColorRect
	if stripe_b != null:
		stripe_b.color = Color(0.100, 0.145, 0.115, 0.74)
