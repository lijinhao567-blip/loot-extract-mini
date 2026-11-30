extends Control

@onready var save_list: VBoxContainer = %SaveList
@onready var dialog: AcceptDialog = %HintDialog
@onready var load_overlay: Control = %LoadOverlay
@onready var load_title: Label = %LoadTitle
@onready var badge_label: Label = $ContentMargin/ContentCenter/ContentColumns/CopyColumn/Badge
@onready var title_label: Label = $ContentMargin/ContentCenter/ContentColumns/CopyColumn/Title
@onready var subtitle_label: Label = $ContentMargin/ContentCenter/ContentColumns/CopyColumn/Subtitle
@onready var new_game_button: Button = $ContentMargin/ContentCenter/ContentColumns/MenuColumn/NewGameButton
@onready var load_game_button: Button = $ContentMargin/ContentCenter/ContentColumns/MenuColumn/LoadGameButton
@onready var settings_button: Button = $ContentMargin/ContentCenter/ContentColumns/MenuColumn/SettingsButton

const MENU_FONT_SIZE := 28
const MENU_HOVER_FONT_SIZE := 34


func _ready() -> void:
	randomize()
	UiArt.apply_scene(self)
	_style_hero_copy()
	_style_hero_buttons()
	_refresh_save_list()
	load_overlay.visible = false


func _on_new_game_pressed() -> void:
	var save_data: Dictionary = SaveManager.create_new_save()
	if save_data.is_empty():
		_open_load_panel("存档已满，请先删除旧存档")
		return

	get_tree().change_scene_to_file("res://scenes/main_hub.tscn")


func _on_load_game_pressed() -> void:
	_open_load_panel("读取存档")


func _on_settings_pressed() -> void:
	_show_hint("设置功能暂未开发。")


func _on_close_load_pressed() -> void:
	load_overlay.visible = false


func _open_load_panel(title_text: String) -> void:
	load_title.text = title_text
	load_overlay.visible = true
	_refresh_save_list()


func _refresh_save_list() -> void:
	for child in save_list.get_children():
		child.queue_free()

	var saves: Array[Dictionary] = SaveManager.list_saves()
	if saves.is_empty():
		var empty_label := Label.new()
		empty_label.text = "当前没有存档，先开始一局新的行动吧。"
		empty_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		save_list.add_child(empty_label)
		return

	for save_data: Dictionary in saves:
		save_list.add_child(_build_save_row(save_data))


func _build_save_row(save_data: Dictionary) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.size_flags_horizontal = Control.SIZE_EXPAND_FILL

	var load_button := Button.new()
	load_button.text = "%s  Lv.%s  %s" % [
		save_data.get("slot_name", "未知行动者"),
		save_data.get("level", 1),
		save_data.get("player_id", "--")
	]
	load_button.tooltip_text = "创建于 %s" % save_data.get("created_at", "--")
	load_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	load_button.pressed.connect(_on_save_selected.bind(save_data.get("file_path", "")))

	var delete_button := Button.new()
	delete_button.text = "删除"
	delete_button.pressed.connect(_on_delete_save.bind(save_data.get("file_path", "")))

	row.add_child(load_button)
	row.add_child(delete_button)
	return row


func _on_save_selected(file_path: String) -> void:
	var result: Dictionary = SaveManager.load_save(file_path)
	if result.is_empty():
		_show_hint("存档读取失败。")
		return
	get_tree().change_scene_to_file("res://scenes/main_hub.tscn")


func _on_delete_save(file_path: String) -> void:
	SaveManager.delete_save(file_path)
	_refresh_save_list()


func _show_hint(message: String) -> void:
	dialog.dialog_text = message
	dialog.popup_centered()


func _style_hero_copy() -> void:
	badge_label.add_theme_color_override("font_color", Color(0.90, 0.86, 0.74, 1.0))
	badge_label.add_theme_font_size_override("font_size", 15)
	title_label.add_theme_font_size_override("font_size", 50)
	subtitle_label.add_theme_color_override("font_color", Color(0.86, 0.88, 0.84, 0.92))
	subtitle_label.add_theme_font_size_override("font_size", 17)


func _style_hero_buttons() -> void:
	for button: Button in [new_game_button, load_game_button, settings_button]:
		button.focus_mode = Control.FOCUS_NONE
		button.add_theme_stylebox_override("normal", StyleBoxEmpty.new())
		button.add_theme_stylebox_override("hover", StyleBoxEmpty.new())
		button.add_theme_stylebox_override("pressed", StyleBoxEmpty.new())
		button.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
		button.add_theme_stylebox_override("disabled", StyleBoxEmpty.new())
		button.add_theme_font_size_override("font_size", MENU_FONT_SIZE)
		button.add_theme_color_override("font_color", Color(0.92, 0.92, 0.86, 0.92))
		button.add_theme_color_override("font_hover_color", Color(1.0, 0.95, 0.78, 1.0))
		button.add_theme_color_override("font_pressed_color", Color(0.72, 0.90, 0.78, 1.0))
		button.mouse_entered.connect(_on_menu_button_hovered.bind(button))
		button.mouse_exited.connect(_on_menu_button_unhovered.bind(button))
		button.pivot_offset = button.size * 0.5

	new_game_button.add_theme_font_size_override("font_size", 30)
	new_game_button.add_theme_color_override("font_color", Color(0.98, 0.95, 0.84, 1.0))


func _on_menu_button_hovered(button: Button) -> void:
	button.add_theme_font_size_override("font_size", MENU_HOVER_FONT_SIZE)


func _on_menu_button_unhovered(button: Button) -> void:
	var base_size: int = 30 if button == new_game_button else MENU_FONT_SIZE
	button.add_theme_font_size_override("font_size", base_size)
