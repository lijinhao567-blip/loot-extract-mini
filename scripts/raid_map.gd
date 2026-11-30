extends Node2D

const EVENT_POINT_SCRIPT := preload("res://scripts/event_point.gd")
const CONTAINER_ICON_REGISTRY := preload("res://scripts/container_icon_registry.gd")
const RAID_ENEMY_SCRIPT := preload("res://scripts/raid_enemy.gd")
const MAP_RADAR_SCRIPT := preload("res://scripts/map_radar.gd")
const FULL_MAP_PAGE_SCRIPT := preload("res://scripts/raid_full_map_page.gd")
const RADIAL_PROGRESS_SCRIPT := preload("res://scripts/radial_progress.gd")
const RAID_CAMERA_SHAKE_SCRIPT := preload("res://scripts/raid_camera_shake.gd")
const DEFAULT_WET_CORPSE_SPRITE := "res://assets/characters/enemies/enemy_wet_corpse_sprite.png"
const DEFAULT_TOMB_GUARDIAN_SPRITE := "res://assets/characters/enemies/enemy_tomb_guardian_sprite.png"
const PASSWORD_DOOR_TEXTURE := "res://assets/maps/huanghe_modular/huanghe_password_door_v2.png"
const ENEMY_COLLISION_SIZE := Vector2(30.4, 30.4)
const ENEMY_VISUAL_SCALE_RATIO := 0.8
const LOCKED_DOOR_HOLD_SECONDS := 2.0
const EXTRACT_HOLD_SECONDS := 10.0
const BLUEPRINT_CAMERA_ZOOM := Vector2(1.18, 1.18)
const DEPTH_Z_BASE := 100
const DEPTH_Z_STEP := 8.0

@onready var map_name_label: Label = %MapName
@onready var mode_label: Label = %ModeName
@onready var timer_label: Label = %TimerLabel
@onready var player_stats_label: Label = %PlayerStats
@onready var carry_stats_label: Label = %CarryStats
@onready var backpack_grid: WarehouseGrid = %BackpackGrid
@onready var insurance_grid: WarehouseGrid = %InsuranceGrid
@onready var run_log: RichTextLabel = %RunLog
@onready var popup_panel: PanelContainer = %EventPanel
@onready var popup_title: Label = %EventTitle
@onready var popup_text: RichTextLabel = %EventText
@onready var loot_grid: WarehouseGrid = %LootGrid
@onready var popup_buttons: VBoxContainer = %EventButtons
@onready var hint_dialog: AcceptDialog = %HintDialog
@onready var player: CharacterBody2D = %Player
@onready var interact_prompt: Label = %InteractPrompt
@onready var search_panel: PanelContainer = %SearchPanel
@onready var search_container_icon: TextureRect = %SearchContainerIcon
@onready var search_title: Label = %SearchTitle
@onready var search_run_value: Label = %SearchRunValue
@onready var search_status: RichTextLabel = %SearchStatus
@onready var search_equipment_info: RichTextLabel = %SearchEquipmentInfo
@onready var search_backpack_grid: WarehouseGrid = %SearchBackpackGrid
@onready var search_insurance_grid: WarehouseGrid = %SearchInsuranceGrid
@onready var search_loot_grid: WarehouseGrid = %SearchLootGrid
@onready var search_discard_zone: PanelContainer = %SearchDiscardZone
@onready var search_right_panel: PanelContainer = %SearchRightPanel
@onready var hud_panel: PanelContainer = $UILayer/HudPanel
@onready var tip_text_label: Label = $UILayer/HudPanel/HudMargin/HudVBox/TipText
@onready var carry_grid_panel: PanelContainer = $UILayer/CarryGridPanel
@onready var log_panel: PanelContainer = $UILayer/LogPanel
@onready var leave_run_button: Button = $UILayer/LeaveRunButton

var battle_page_background: ColorRect = null
var battle_page: PanelContainer = null
var battle_title_label: Label = null
var battle_phase_label: Label = null
var battle_hint_label: Label = null
var battle_player_card: PanelContainer = null
var battle_enemy_card: PanelContainer = null
var battle_player_name: Label = null
var battle_enemy_name: Label = null
var battle_player_hp_bar: ProgressBar = null
var battle_player_armor_bar: ProgressBar = null
var battle_enemy_hp_bar: ProgressBar = null
var battle_enemy_armor_bar: ProgressBar = null
var battle_player_stats_text: Label = null
var battle_enemy_stats_text: Label = null
var battle_action_grid: GridContainer = null
var battle_log_text: RichTextLabel = null
var battle_log_entries: Array[String] = []
var full_map_background: ColorRect = null
var full_map_page: PanelContainer = null
var full_map_canvas: Control = null
var full_map_info: RichTextLabel = null
var full_map_title_label: Label = null

var current_event: Dictionary = {}
var extraction_ready: bool = false
var run_stats: Dictionary = {}
var battle_enemy: Dictionary = {}
var battle_round: int = 0
var battle_player_turn: bool = true
var active_skill_used: bool = false
var battle_skill_uses: Dictionary = {}
var battle_skill_cooldowns: Dictionary = {}
var loot_items: Array[Dictionary] = []
var run_time_left: float = 0.0
var run_finished: bool = false
var run_backpack_items: Array[Dictionary] = []
var run_insurance_items: Array[Dictionary] = []
var run_keycase_items: Array[Dictionary] = []
var backpack_capacity: int = 6
var insurance_capacity: int = 2
var backpack_grid_size: Vector2i = Vector2i(3, 2)
var insurance_grid_size: Vector2i = Vector2i(2, 1)
var settlement_open: bool = false
var selected_run_item: Dictionary = {}
var selected_run_container: String = ""
var run_armor_item: Dictionary = {}
var armor_persisted: bool = false
var loot_grid_size: Vector2i = Vector2i(6, 3)
var loot_rules: Dictionary = {}
var identifying_loot: bool = false
var nearby_event_point: Area2D = null
var loot_identify_token: int = 0
var search_panel_mode: String = ""
var search_page_background: ColorRect = null
var current_map_layout: Dictionary = {}
var walkable_rects: Array[Rect2] = []
var walkable_polygons: Array[PackedVector2Array] = []
var blocker_rects: Array[Rect2] = []
var blocker_polygons: Array[PackedVector2Array] = []
var event_anchors: Array[Dictionary] = []
var map_radar: Control = null
var locked_doors: Array[Dictionary] = []
var opened_locked_doors: Dictionary = {}
var active_locked_door: Dictionary = {}
var locked_door_hold_time: float = 0.0
var locked_door_progress: Control = null
var extraction_point: Dictionary = {}
var extraction_hold_time: float = 0.0
var opening_locked_doors: Dictionary = {}
var raid_camera: Camera2D = null


func _ready() -> void:
	if SaveManager.active_save.is_empty():
		get_tree().call_deferred("change_scene_to_file", "res://scenes/start_menu.tscn")
		return
	UiArt.apply_raid_map(self)
	_setup_raid_camera_shake()
	_apply_lightweight_hud()
	_create_search_page_background()
	_create_battle_page()

	map_name_label.text = "地图：%s" % SaveManager.selected_map
	mode_label.text = "模式：%s" % SaveManager.selected_mode
	loot_rules = DataManager.get_loot_rules(SaveManager.selected_map, SaveManager.selected_mode)
	run_time_left = float(_get_run_time_limit())
	_refresh_timer_label()
	run_stats = SaveManager.get_player_stats()
	run_stats["max_hp"] = int(run_stats.get("hp", 100))
	run_stats["max_armor"] = int(run_stats.get("armor", 0))
	run_armor_item = SaveManager.get_equipment_item("armor")
	_apply_equipped_armor_durability_to_run_stats()
	backpack_capacity = _get_backpack_capacity()
	insurance_capacity = _get_insurance_capacity()
	backpack_grid_size = _grid_size_from_capacity(backpack_capacity)
	insurance_grid_size = _grid_size_from_capacity(insurance_capacity)
	backpack_grid.configure_grid(backpack_grid_size.x, backpack_grid_size.y, 32)
	insurance_grid.configure_grid(insurance_grid_size.x, insurance_grid_size.y, 32)
	backpack_grid.item_selected.connect(_on_run_grid_item_selected.bind("背包"))
	insurance_grid.item_selected.connect(_on_run_grid_item_selected.bind("保险"))
	backpack_grid.item_dropped.connect(_on_run_grid_item_dropped.bind("背包"))
	insurance_grid.item_dropped.connect(_on_run_grid_item_dropped.bind("保险"))
	loot_grid.configure_grid(loot_grid_size.x, loot_grid_size.y, 44)
	loot_grid.item_selected.connect(_on_loot_grid_item_selected)
	loot_grid.item_dropped.connect(_on_loot_grid_item_dropped)
	search_backpack_grid.configure_grid(backpack_grid_size.x, backpack_grid_size.y, 68)
	search_insurance_grid.configure_grid(insurance_grid_size.x, insurance_grid_size.y, 68)
	search_loot_grid.configure_grid(loot_grid_size.x, loot_grid_size.y, 58)
	search_backpack_grid.item_selected.connect(_on_run_grid_item_selected.bind("背包"))
	search_insurance_grid.item_selected.connect(_on_run_grid_item_selected.bind("保险"))
	search_backpack_grid.item_dropped.connect(_on_run_grid_item_dropped.bind("背包"))
	search_insurance_grid.item_dropped.connect(_on_run_grid_item_dropped.bind("保险"))
	search_loot_grid.item_selected.connect(_on_loot_grid_item_selected)
	search_loot_grid.item_dropped.connect(_on_loot_grid_item_dropped)
	run_backpack_items = SaveManager.take_run_backpack_items()
	run_insurance_items = SaveManager.take_run_insurance_items()
	run_keycase_items = SaveManager.get_keycase_items()
	_normalize_run_container_positions(run_backpack_items, backpack_grid_size)
	_normalize_run_container_positions(run_insurance_items, insurance_grid_size)
	_refresh_player_stats()
	_refresh_carry_stats()
	popup_panel.visible = false
	_set_search_page_visible(false)
	interact_prompt.visible = false
	_append_log("已进入 %s - %s。" % [SaveManager.selected_map, SaveManager.selected_mode])
	_append_log("当前属性：血量 %d / 护甲 %d / 速度 %d / 攻击 %d。" % [
		int(run_stats.get("hp", 100)),
		int(run_stats.get("armor", 0)),
		int(run_stats.get("speed", 10)),
		int(run_stats.get("attack", 10)),
	])

	_build_configured_map_layout()
	_create_map_radar()
	_create_full_map_page()
	if player.has_method("set_movement_validator"):
		player.set_movement_validator(Callable(self, "_is_map_position_walkable"))
	_build_configured_event_points()
	for event_point: Node in get_tree().get_nodes_in_group("event_point"):
		_connect_event_point(event_point)


func _setup_raid_camera_shake() -> void:
	raid_camera = player.get_node_or_null("PlayerCamera") as Camera2D
	if raid_camera == null:
		return
	if raid_camera.get_script() == null:
		raid_camera.set_script(RAID_CAMERA_SHAKE_SCRIPT)
		raid_camera.set_process(true)
		raid_camera.set("base_offset", raid_camera.offset)


func _shake_camera(strength: float = 4.0, duration: float = 0.12) -> void:
	if raid_camera == null or not is_instance_valid(raid_camera):
		raid_camera = player.get_node_or_null("PlayerCamera") as Camera2D
	if raid_camera != null and raid_camera.has_method("shake"):
		raid_camera.call("shake", strength, duration)


func _depth_z_from_y(sort_y: float, z_offset: int = 0) -> int:
	return DEPTH_Z_BASE + int(round(sort_y / DEPTH_Z_STEP)) + z_offset


func _input(event: InputEvent) -> void:
	if event is InputEventKey:
		var key_event: InputEventKey = event
		if not key_event.pressed or key_event.echo:
			return
		if key_event.keycode == KEY_ESCAPE or key_event.physical_keycode == KEY_ESCAPE:
			if _is_full_map_page_open():
				_close_full_map_page()
			elif search_panel.visible:
				_leave_loot_search()
			elif battle_page != null and battle_page.visible:
				_push_battle_log("战斗中不能直接退出；可使用“尝试撤退”。")
				_refresh_battle_page("战斗中无法直接退出，请选择行动或尝试撤退。")
			elif popup_panel.visible:
				_close_popup()
		elif key_event.keycode == KEY_F or key_event.physical_keycode == KEY_F:
			if not _get_nearby_locked_door().is_empty():
				return
			_try_interact_with_event_point()
		elif key_event.keycode == KEY_TAB or key_event.physical_keycode == KEY_TAB:
			_toggle_inventory_panel()
		elif key_event.keycode == KEY_M or key_event.physical_keycode == KEY_M:
			_toggle_full_map_page()


func _process(delta: float) -> void:
	if run_finished:
		return
	run_time_left = max(0.0, run_time_left - delta)
	_refresh_timer_label()
	if run_time_left <= 0.0:
		_fail_run_by_timeout()
		return
	_update_locked_door_interaction(delta)
	_update_extraction_countdown(delta)


func _apply_lightweight_hud() -> void:
	if hud_panel != null:
		hud_panel.offset_left = 176.0
		hud_panel.offset_top = 14.0
		hud_panel.offset_right = 438.0
		hud_panel.offset_bottom = 82.0
		hud_panel.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	if map_name_label != null:
		map_name_label.add_theme_font_size_override("font_size", 18)
		map_name_label.text = "地图：%s" % SaveManager.selected_map
	if mode_label != null:
		mode_label.add_theme_font_size_override("font_size", 16)
		mode_label.text = "模式：%s" % SaveManager.selected_mode
	if tip_text_label != null:
		tip_text_label.visible = false
	if player_stats_label != null:
		player_stats_label.visible = false
	if carry_stats_label != null:
		carry_stats_label.visible = false
	if carry_grid_panel != null:
		carry_grid_panel.visible = false
	if log_panel != null:
		log_panel.visible = false
	if timer_label != null:
		var timer_parent := timer_label.get_parent()
		var ui_layer := get_node_or_null("UILayer")
		if timer_parent != ui_layer and ui_layer != null:
			timer_parent.remove_child(timer_label)
			ui_layer.add_child(timer_label)
		timer_label.layout_mode = 0
		timer_label.offset_left = 540.0
		timer_label.offset_top = 14.0
		timer_label.offset_right = 740.0
		timer_label.offset_bottom = 46.0
		timer_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		timer_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		timer_label.add_theme_font_size_override("font_size", 18)
		timer_label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.85))
	if leave_run_button != null:
		leave_run_button.text = "返回"
		leave_run_button.offset_left = 1170.0
		leave_run_button.offset_top = 14.0
		leave_run_button.offset_right = 1248.0
		leave_run_button.offset_bottom = 48.0
		leave_run_button.add_theme_font_size_override("font_size", 16)


func _create_map_radar() -> void:
	var ui_layer := get_node_or_null("UILayer")
	if ui_layer == null:
		return
	if map_radar == null or not is_instance_valid(map_radar):
		map_radar = MAP_RADAR_SCRIPT.new()
		map_radar.name = "MapRadar"
		map_radar.mouse_filter = Control.MOUSE_FILTER_IGNORE
		map_radar.z_index = 20
		map_radar.offset_left = 18.0
		map_radar.offset_top = 14.0
		map_radar.offset_right = 158.0
		map_radar.offset_bottom = 116.0
		ui_layer.add_child(map_radar)
	if map_radar.has_method("configure"):
		map_radar.call("configure", current_map_layout, player)


func _create_full_map_page() -> void:
	var ui_layer := get_node_or_null("UILayer")
	if ui_layer == null:
		return
	if full_map_background != null and is_instance_valid(full_map_background):
		_refresh_full_map_page()
		return
	full_map_background = ColorRect.new()
	full_map_background.name = "FullMapBackground"
	full_map_background.visible = false
	full_map_background.color = Color(0.010, 0.014, 0.014, 0.92)
	full_map_background.offset_left = 0.0
	full_map_background.offset_top = 0.0
	full_map_background.offset_right = 1280.0
	full_map_background.offset_bottom = 720.0
	full_map_background.z_index = 42
	ui_layer.add_child(full_map_background)

	full_map_page = PanelContainer.new()
	full_map_page.name = "FullMapPage"
	full_map_page.visible = false
	full_map_page.offset_left = 28.0
	full_map_page.offset_top = 28.0
	full_map_page.offset_right = 1252.0
	full_map_page.offset_bottom = 692.0
	full_map_page.z_index = 43
	full_map_page.add_theme_stylebox_override("panel", _make_panel_style(Color(0.035, 0.044, 0.041, 1.0), Color(0.43, 0.34, 0.16, 0.96), 2, 8))
	ui_layer.add_child(full_map_page)

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 16)
	margin.add_theme_constant_override("margin_top", 14)
	margin.add_theme_constant_override("margin_right", 16)
	margin.add_theme_constant_override("margin_bottom", 14)
	full_map_page.add_child(margin)

	var root_vbox := VBoxContainer.new()
	root_vbox.add_theme_constant_override("separation", 10)
	margin.add_child(root_vbox)

	var top_row := HBoxContainer.new()
	top_row.custom_minimum_size = Vector2(0, 38)
	root_vbox.add_child(top_row)

	full_map_title_label = Label.new()
	full_map_title_label.text = "黄河地下陵寝"
	full_map_title_label.add_theme_font_size_override("font_size", 21)
	full_map_title_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top_row.add_child(full_map_title_label)

	var close_button := Button.new()
	close_button.text = "返回"
	close_button.custom_minimum_size = Vector2(82, 34)
	close_button.add_theme_font_size_override("font_size", 15)
	close_button.pressed.connect(_close_full_map_page)
	top_row.add_child(close_button)

	var body := HBoxContainer.new()
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 12)
	root_vbox.add_child(body)

	full_map_canvas = FULL_MAP_PAGE_SCRIPT.new()
	full_map_canvas.name = "FullMapCanvas"
	full_map_canvas.custom_minimum_size = Vector2(920, 570)
	full_map_canvas.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	full_map_canvas.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_child(full_map_canvas)

	var info_panel := PanelContainer.new()
	info_panel.custom_minimum_size = Vector2(244, 0)
	info_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	info_panel.add_theme_stylebox_override("panel", _make_panel_style(Color(0.026, 0.033, 0.032, 1.0), Color(0.20, 0.27, 0.22, 0.95), 1, 6))
	body.add_child(info_panel)

	var info_margin := MarginContainer.new()
	info_margin.add_theme_constant_override("margin_left", 12)
	info_margin.add_theme_constant_override("margin_top", 12)
	info_margin.add_theme_constant_override("margin_right", 12)
	info_margin.add_theme_constant_override("margin_bottom", 12)
	info_panel.add_child(info_margin)

	full_map_info = RichTextLabel.new()
	full_map_info.bbcode_enabled = true
	full_map_info.fit_content = false
	full_map_info.scroll_active = true
	full_map_info.size_flags_vertical = Control.SIZE_EXPAND_FILL
	full_map_info.add_theme_font_size_override("normal_font_size", 11)
	full_map_info.add_theme_font_size_override("bold_font_size", 12)
	full_map_info.add_theme_color_override("default_color", Color(0.82, 0.88, 0.82, 0.94))
	info_margin.add_child(full_map_info)
	_refresh_full_map_page()


func _toggle_full_map_page() -> void:
	if _is_full_map_page_open():
		_close_full_map_page()
	else:
		_open_full_map_page()


func _open_full_map_page() -> void:
	if run_finished or settlement_open or identifying_loot:
		return
	if popup_panel.visible or search_panel.visible or (battle_page != null and battle_page.visible):
		return
	if full_map_page == null or not is_instance_valid(full_map_page):
		_create_full_map_page()
	_refresh_full_map_page()
	if full_map_background != null and is_instance_valid(full_map_background):
		full_map_background.visible = true
	full_map_page.visible = true
	interact_prompt.visible = false
	player.set_physics_process(false)
	_set_raid_enemies_active(false)


func _close_full_map_page() -> void:
	if full_map_background != null and is_instance_valid(full_map_background):
		full_map_background.visible = false
	if full_map_page != null and is_instance_valid(full_map_page):
		full_map_page.visible = false
	if not run_finished and not settlement_open:
		player.set_physics_process(true)
		_set_raid_enemies_active(true)


func _is_full_map_page_open() -> bool:
	return full_map_page != null and is_instance_valid(full_map_page) and full_map_page.visible


func _refresh_full_map_page() -> void:
	if full_map_title_label != null and is_instance_valid(full_map_title_label):
		full_map_title_label.text = "%s / %s" % [SaveManager.selected_map, SaveManager.selected_mode]
	if full_map_canvas != null and is_instance_valid(full_map_canvas) and full_map_canvas.has_method("configure"):
		full_map_canvas.call("configure", current_map_layout, player)
	if full_map_info != null and is_instance_valid(full_map_info):
		full_map_info.text = _build_full_map_info_text()


func _build_full_map_info_text() -> String:
	if current_map_layout.is_empty():
		return ""
	var rooms_value: Variant = current_map_layout.get("room_blueprints", [])
	var lines: Array[String] = []
	lines.append("[font_size=13][color=#E8D49A]图例[/color][/font_size]")
	lines.append("[font_size=11][color=#C8FFE2]■[/color] 安全房")
	lines.append("[color=#DDE4FF]■[/color] 密码房")
	lines.append("[color=#FFD69A]■[/color] 精英 / BOSS")
	lines.append("[color=#61FF91]●[/color] 撤离点")
	lines.append("[color=#FF5548]●[/color] 当前位置[/font_size]")
	lines.append("")
	lines.append("[font_size=13][color=#E8D49A]当前位置[/color][/font_size]")
	lines.append("[font_size=11]红点为玩家当前位置[/font_size]")
	lines.append("")
	lines.append("[font_size=13][color=#E8D49A]撤离点[/color][/font_size]")
	var extraction_value: Variant = current_map_layout.get("extraction_point", {})
	if extraction_value is Dictionary:
		var extraction: Dictionary = extraction_value as Dictionary
		lines.append("[font_size=11]%s[/font_size]" % String(extraction.get("name", "撤离点")))
	lines.append("")
	lines.append("[font_size=13][color=#E8D49A]密码房[/color][/font_size]")
	var locked_lines: Array[String] = _build_locked_room_lines(rooms_value)
	if locked_lines.is_empty():
		lines.append("[font_size=11]当前地图没有密码房[/font_size]")
	else:
		lines.append_array(locked_lines)
	return "\n".join(lines)


func _build_locked_room_lines(rooms_value: Variant) -> Array[String]:
	var result: Array[String] = []
	if not rooms_value is Array:
		return result
	for room_value: Variant in rooms_value as Array:
		if not room_value is Dictionary:
			continue
		var room: Dictionary = room_value as Dictionary
		if String(room.get("role", room.get("type", ""))) != "locked":
			continue
		var key_name: String = "钥匙"
		var doors_value: Variant = room.get("doors", [])
		if doors_value is Array and not (doors_value as Array).is_empty() and (doors_value as Array)[0] is Dictionary:
			key_name = String(((doors_value as Array)[0] as Dictionary).get("key_name", key_name))
		result.append("[font_size=11]%s\n[color=#9FA897]需要：%s[/color][/font_size]" % [String(room.get("name", "密码房")), key_name])
	return result


func _room_role_display(room: Dictionary) -> String:
	match String(room.get("role", room.get("type", "normal"))):
		"safe":
			return "安全房"
		"locked":
			return "密码房"
		"plaza":
			return "广场"
		"elite":
			return "精英房"
		"boss":
			return "BOSS房"
		_:
			return "普通房"


func _on_event_triggered(event_data: Dictionary) -> void:
	current_event = event_data
	nearby_event_point = null
	player.set_physics_process(false)
	_set_raid_enemies_active(false)
	_show_event(event_data)


func _on_raid_enemy_contacted(enemy: Area2D, event_data: Dictionary) -> void:
	if run_finished or settlement_open or identifying_loot:
		if enemy.has_method("reset_point"):
			enemy.call("reset_point")
		return
	if popup_panel.visible or search_panel.visible or _is_full_map_page_open() or (battle_page != null and battle_page.visible):
		if enemy.has_method("reset_point"):
			enemy.call("reset_point")
		return
	current_event = event_data.duplicate(true)
	current_event["source"] = enemy
	nearby_event_point = null
	interact_prompt.visible = false
	if enemy.has_method("flash_contact"):
		enemy.call("flash_contact")
	_shake_camera(3.0, 0.10)
	player.set_physics_process(false)
	_set_raid_enemies_active(false)
	_show_event(current_event)


func _on_event_point_player_entered(point: Area2D) -> void:
	nearby_event_point = point
	_append_log("发现可交互目标：%s。按 F 互动。" % String(point.event_title))
	_show_interact_prompt(point)


func _on_event_point_player_exited(point: Area2D) -> void:
	if nearby_event_point == point:
		nearby_event_point = null
		interact_prompt.visible = false


func _try_interact_with_event_point() -> void:
	if run_finished or settlement_open or identifying_loot:
		return
	if _is_full_map_page_open():
		return
	if popup_panel.visible or search_panel.visible:
		return
	var target_point: Area2D = _get_interaction_target()
	if target_point == null:
		_show_hint("附近没有可交互目标。请贴近物资点、敌人或撤离点后再按 F。")
		return
	nearby_event_point = target_point
	if target_point.has_method("interact"):
		interact_prompt.visible = false
		target_point.interact()


func _toggle_inventory_panel() -> void:
	if run_finished or settlement_open or popup_panel.visible or identifying_loot or _is_full_map_page_open():
		return
	if search_panel.visible and search_panel_mode == "inventory":
		_close_inventory_panel()
		return
	if search_panel.visible:
		return
	_open_inventory_panel()


func _open_inventory_panel() -> void:
	search_panel_mode = "inventory"
	current_event = {}
	loot_items = []
	player.set_physics_process(false)
	_set_raid_enemies_active(false)
	popup_panel.visible = false
	loot_grid.visible = false
	_set_search_page_visible(true)
	search_right_panel.visible = false
	search_title.text = "背包与状态"
	_update_search_container_icon("")
	search_status.text = ""
	_refresh_search_panel()


func _close_inventory_panel() -> void:
	search_panel_mode = ""
	_set_search_page_visible(false)
	search_right_panel.visible = true
	player.set_physics_process(true)
	_set_raid_enemies_active(true)


func _get_interaction_target() -> Area2D:
	if nearby_event_point != null and is_instance_valid(nearby_event_point):
		return nearby_event_point
	var best_point: Area2D = null
	var best_distance: float = 999999.0
	for node: Node in get_tree().get_nodes_in_group("event_point"):
		var point := node as Area2D
		if point == null or not is_instance_valid(point):
			continue
		if bool(point.get("triggered")):
			continue
		var distance: float = player.global_position.distance_to(point.global_position)
		if distance <= 88.0 and distance < best_distance:
			best_point = point
			best_distance = distance
	return best_point


func _update_locked_door_interaction(delta: float) -> void:
	if popup_panel.visible or search_panel.visible or _is_full_map_page_open() or (battle_page != null and battle_page.visible):
		_reset_locked_door_hold()
		return
	var door: Dictionary = _get_nearby_locked_door()
	if door.is_empty():
		_reset_locked_door_hold()
		return
	active_locked_door = door
	var key_name: String = String(door.get("key_name", "钥匙"))
	var key_item: Dictionary = _find_run_key_item(key_name)
	if key_item.is_empty():
		interact_prompt.text = "需要钥匙：%s" % key_name
		interact_prompt.visible = true
		_reset_locked_door_hold(false)
		return
	interact_prompt.text = "按住 F 使用钥匙开门：%s" % key_name
	interact_prompt.visible = true
	if Input.is_key_pressed(KEY_F):
		locked_door_hold_time = min(LOCKED_DOOR_HOLD_SECONDS, locked_door_hold_time + delta)
		_update_locked_door_progress(locked_door_hold_time / LOCKED_DOOR_HOLD_SECONDS)
		if locked_door_hold_time >= LOCKED_DOOR_HOLD_SECONDS:
			_open_locked_door(door, key_item)
	else:
		_reset_locked_door_hold(false)


func _get_nearby_locked_door() -> Dictionary:
	for door: Dictionary in locked_doors:
		var door_id: String = String(door.get("id", ""))
		if opened_locked_doors.has(door_id):
			continue
		var rect: Rect2 = door.get("rect", Rect2())
		if rect.grow(42.0).has_point(player.global_position) or rect.get_center().distance_to(player.global_position) <= 64.0:
			return door
	return {}


func _open_locked_door(door: Dictionary, key_item: Dictionary) -> void:
	var door_id: String = String(door.get("id", ""))
	if door_id.is_empty():
		return
	if opening_locked_doors.has(door_id):
		return
	opening_locked_doors[door_id] = true
	var cost: int = _key_cost_for_mode()
	_consume_key_durability(String(key_item.get("id", "")), cost)
	var door_sprite: Sprite2D = _find_locked_door_sprite(door_id)
	if door_sprite != null:
		_shake_camera(3.5, 0.12)
		var closed_scale: Vector2 = door_sprite.get_meta("closed_scale", door_sprite.scale)
		var closed_position: Vector2 = door_sprite.position
		var slide_direction: Vector2 = Vector2.RIGHT.rotated(door_sprite.rotation)
		var tween := create_tween()
		tween.set_parallel(true)
		tween.tween_property(door_sprite, "scale", Vector2(closed_scale.x * 0.16, closed_scale.y * 1.02), 0.22).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		tween.tween_property(door_sprite, "position", closed_position + slide_direction * 10.0, 0.22).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		tween.tween_property(door_sprite, "modulate", Color(1.0, 0.94, 0.76, 0.10), 0.22).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		await tween.finished
	opened_locked_doors[door_id] = true
	opening_locked_doors.erase(door_id)
	_rebuild_layout_blockers()
	_reset_locked_door_hold()
	interact_prompt.text = "密门已打开"
	interact_prompt.visible = true
	_append_log("使用钥匙打开密门：%s。" % String(door.get("name", door_id)))


func _find_locked_door_sprite(door_id: String) -> Sprite2D:
	var layout_node := get_node_or_null("GeneratedMapLayout")
	if layout_node == null:
		return null
	for child: Node in layout_node.get_children():
		if child is Sprite2D and child.name == "PasswordDoor" and String(child.get_meta("door_id", "")) == door_id:
			return child as Sprite2D
	return null


func _reset_locked_door_hold(hide_progress: bool = true) -> void:
	locked_door_hold_time = 0.0
	active_locked_door = {}
	if locked_door_progress != null and is_instance_valid(locked_door_progress):
		if hide_progress:
			locked_door_progress.visible = false
		elif locked_door_progress.has_method("set_progress"):
			locked_door_progress.call("set_progress", 0.0, "F")


func _update_locked_door_progress(progress: float) -> void:
	var ui_layer := get_node_or_null("UILayer")
	if ui_layer == null:
		return
	if locked_door_progress == null or not is_instance_valid(locked_door_progress):
		locked_door_progress = RADIAL_PROGRESS_SCRIPT.new()
		locked_door_progress.name = "LockedDoorProgress"
		locked_door_progress.mouse_filter = Control.MOUSE_FILTER_IGNORE
		locked_door_progress.offset_left = 610.0
		locked_door_progress.offset_top = 520.0
		locked_door_progress.offset_right = 686.0
		locked_door_progress.offset_bottom = 596.0
		locked_door_progress.z_index = 30
		ui_layer.add_child(locked_door_progress)
	locked_door_progress.visible = true
	if locked_door_progress.has_method("set_progress"):
		locked_door_progress.call("set_progress", progress, "F")


func _find_run_key_item(key_name: String) -> Dictionary:
	for item: Dictionary in run_keycase_items:
		if String(item.get("category", "")) != "钥匙":
			continue
		var keycase_matches_name: bool = String(item.get("name", "")) == key_name
		var keycase_matches_id: bool = String(item.get("key_id", "")) == key_name
		if (keycase_matches_name or keycase_matches_id) and int(item.get("durability", item.get("max_durability", 20))) > 0:
			return item
	for item: Dictionary in run_backpack_items:
		if String(item.get("category", "")) != "钥匙":
			continue
		var matches_name: bool = String(item.get("name", "")) == key_name
		var matches_id: bool = String(item.get("key_id", "")) == key_name
		if (matches_name or matches_id) and int(item.get("durability", item.get("max_durability", 20))) > 0:
			return item
	return {}


func _consume_key_durability(key_item_id: String, cost: int) -> void:
	if key_item_id.is_empty():
		return
	for index: int in range(run_backpack_items.size()):
		var item: Dictionary = run_backpack_items[index]
		if String(item.get("id", "")) != key_item_id:
			continue
		var max_durability: int = max(1, int(item.get("max_durability", 20)))
		var durability: int = clampi(int(item.get("durability", max_durability)) - cost, 0, max_durability)
		item["max_durability"] = max_durability
		item["durability"] = durability
		if durability <= 0:
			run_backpack_items.remove_at(index)
			_append_log("钥匙耐久耗尽，已损坏。")
		_refresh_carry_stats()
		_refresh_search_panel()
		return
	for index: int in range(run_keycase_items.size()):
		var item: Dictionary = run_keycase_items[index]
		if String(item.get("id", "")) != key_item_id:
			continue
		var result: Dictionary = SaveManager.consume_keycase_key_durability(key_item_id, cost)
		if bool(result.get("ok", false)):
			if bool(result.get("removed", false)):
				run_keycase_items.remove_at(index)
				_append_log("钥匙卡包内钥匙耐久耗尽，已损坏。")
			else:
				item["durability"] = int(result.get("durability", item.get("durability", 0)))
		_refresh_search_panel()
		return


func _key_cost_for_mode() -> int:
	match SaveManager.selected_mode:
		"天陵", "澶╅櫟":
			return 4
		"秘陵", "绉橀櫟":
			return 2
		_:
			return 1


func _rebuild_layout_blockers() -> void:
	if current_map_layout.is_empty():
		return
	blocker_rects = _read_layout_rects(current_map_layout.get("blockers", []))
	blocker_polygons = _read_layout_polygons(current_map_layout.get("blocker_polygons", []))
	locked_doors = _read_locked_doors(current_map_layout.get("room_blueprints", []))
	for door: Dictionary in locked_doors:
		var door_id: String = String(door.get("id", ""))
		var door_rect: Rect2 = door.get("rect", Rect2())
		if not opened_locked_doors.has(door_id) and door_rect.size.x > 0.0 and door_rect.size.y > 0.0:
			blocker_rects.append(door_rect)
	if String(current_map_layout.get("visual_style", "")) == "blueprint_first":
		_rebuild_blueprint_visual_layer()
	if map_radar != null and is_instance_valid(map_radar) and map_radar.has_method("configure"):
		map_radar.call("configure", current_map_layout, player)
	_refresh_full_map_page()


func _update_extraction_countdown(delta: float) -> void:
	if extraction_point.is_empty() or run_finished or settlement_open:
		extraction_hold_time = 0.0
		return
	if popup_panel.visible or search_panel.visible or _is_full_map_page_open() or (battle_page != null and battle_page.visible):
		extraction_hold_time = 0.0
		return
	var extract_position: Vector2 = _read_position(extraction_point.get("position", [0, 0]))
	var radius: float = float(extraction_point.get("radius", 70.0))
	if player.global_position.distance_to(extract_position) <= radius:
		extraction_hold_time = min(EXTRACT_HOLD_SECONDS, extraction_hold_time + delta)
		var remain: float = max(0.0, EXTRACT_HOLD_SECONDS - extraction_hold_time)
		interact_prompt.text = "撤离准备中：%0.1f 秒" % remain
		interact_prompt.visible = true
		if extraction_hold_time >= EXTRACT_HOLD_SECONDS:
			_resolve_extract()
	else:
		if extraction_hold_time > 0.0:
			interact_prompt.visible = false
		extraction_hold_time = 0.0


func _create_search_page_background() -> void:
	if search_page_background != null and is_instance_valid(search_page_background):
		return
	search_page_background = ColorRect.new()
	search_page_background.name = "SearchPageBackground"
	search_page_background.color = Color(0.035, 0.055, 0.058, 1.0)
	search_page_background.mouse_filter = Control.MOUSE_FILTER_STOP
	search_page_background.visible = false
	search_page_background.z_index = search_panel.z_index - 1
	search_page_background.set_anchors_preset(Control.PRESET_FULL_RECT)
	search_page_background.offset_left = 0.0
	search_page_background.offset_top = 0.0
	search_page_background.offset_right = 0.0
	search_page_background.offset_bottom = 0.0
	var ui_layer: Node = search_panel.get_parent()
	ui_layer.add_child(search_page_background)
	ui_layer.move_child(search_page_background, search_panel.get_index())


func _set_search_page_visible(is_visible: bool) -> void:
	search_panel.visible = is_visible
	if search_page_background != null and is_instance_valid(search_page_background):
		search_page_background.visible = is_visible
	if is_visible:
		interact_prompt.visible = false


func _create_battle_page() -> void:
	if battle_page != null and is_instance_valid(battle_page):
		return
	var ui_layer: Node = popup_panel.get_parent()

	battle_page_background = ColorRect.new()
	battle_page_background.name = "BattlePageBackground"
	battle_page_background.color = Color(0.025, 0.034, 0.035, 1.0)
	battle_page_background.mouse_filter = Control.MOUSE_FILTER_STOP
	battle_page_background.visible = false
	battle_page_background.z_index = 39
	battle_page_background.set_anchors_preset(Control.PRESET_FULL_RECT)
	ui_layer.add_child(battle_page_background)

	battle_page = PanelContainer.new()
	battle_page.name = "BattlePage"
	battle_page.visible = false
	battle_page.z_index = 40
	battle_page.theme = UiArt.shared_theme()
	battle_page.offset_left = 24.0
	battle_page.offset_top = 24.0
	battle_page.offset_right = 1256.0
	battle_page.offset_bottom = 696.0
	battle_page.add_theme_stylebox_override("panel", _make_panel_style(Color(0.055, 0.070, 0.066, 1.0), Color(0.20, 0.30, 0.25, 1.0), 3, 12))
	ui_layer.add_child(battle_page)

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 20)
	margin.add_theme_constant_override("margin_top", 18)
	margin.add_theme_constant_override("margin_right", 20)
	margin.add_theme_constant_override("margin_bottom", 18)
	battle_page.add_child(margin)

	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 14)
	margin.add_child(root)

	var top_row := HBoxContainer.new()
	top_row.add_theme_constant_override("separation", 14)
	root.add_child(top_row)

	battle_title_label = Label.new()
	battle_title_label.text = "墓室遭遇战"
	battle_title_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	battle_title_label.add_theme_font_size_override("font_size", 30)
	top_row.add_child(battle_title_label)

	battle_phase_label = Label.new()
	battle_phase_label.custom_minimum_size = Vector2(240, 42)
	battle_phase_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	battle_phase_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	battle_phase_label.add_theme_font_size_override("font_size", 22)
	top_row.add_child(battle_phase_label)

	var body := HBoxContainer.new()
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 18)
	root.add_child(body)

	battle_player_card = _create_battle_actor_card("摸金者", true)
	body.add_child(battle_player_card)

	var center_panel := PanelContainer.new()
	center_panel.custom_minimum_size = Vector2(360, 0)
	center_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	center_panel.add_theme_stylebox_override("panel", _make_panel_style(Color(0.045, 0.054, 0.052, 1.0), Color(0.16, 0.23, 0.20, 1.0), 2, 10))
	body.add_child(center_panel)

	var center_margin := MarginContainer.new()
	center_margin.add_theme_constant_override("margin_left", 16)
	center_margin.add_theme_constant_override("margin_top", 16)
	center_margin.add_theme_constant_override("margin_right", 16)
	center_margin.add_theme_constant_override("margin_bottom", 16)
	center_panel.add_child(center_margin)

	var center_vbox := VBoxContainer.new()
	center_vbox.add_theme_constant_override("separation", 12)
	center_margin.add_child(center_vbox)

	battle_hint_label = Label.new()
	battle_hint_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	battle_hint_label.custom_minimum_size = Vector2(0, 58)
	battle_hint_label.add_theme_font_size_override("font_size", 18)
	center_vbox.add_child(battle_hint_label)

	var action_title := Label.new()
	action_title.text = "行动指令"
	action_title.add_theme_font_size_override("font_size", 22)
	center_vbox.add_child(action_title)

	battle_action_grid = GridContainer.new()
	battle_action_grid.columns = 2
	battle_action_grid.add_theme_constant_override("h_separation", 10)
	battle_action_grid.add_theme_constant_override("v_separation", 10)
	center_vbox.add_child(battle_action_grid)

	var log_title := Label.new()
	log_title.text = "战斗记录"
	log_title.add_theme_font_size_override("font_size", 22)
	center_vbox.add_child(log_title)

	battle_log_text = RichTextLabel.new()
	battle_log_text.bbcode_enabled = false
	battle_log_text.scroll_following = true
	battle_log_text.size_flags_vertical = Control.SIZE_EXPAND_FILL
	battle_log_text.custom_minimum_size = Vector2(0, 170)
	center_vbox.add_child(battle_log_text)

	battle_enemy_card = _create_battle_actor_card("守墓敌人", false)
	body.add_child(battle_enemy_card)


func _create_battle_actor_card(actor_name: String, is_player_actor: bool) -> PanelContainer:
	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(300, 0)
	card.add_theme_stylebox_override("panel", _make_panel_style(Color(0.062, 0.072, 0.069, 1.0), Color(0.16, 0.25, 0.22, 1.0), 2, 10))

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 16)
	margin.add_theme_constant_override("margin_top", 16)
	margin.add_theme_constant_override("margin_right", 16)
	margin.add_theme_constant_override("margin_bottom", 16)
	card.add_child(margin)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 12)
	margin.add_child(vbox)

	var name_label := Label.new()
	name_label.text = actor_name
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_label.add_theme_font_size_override("font_size", 26)
	vbox.add_child(name_label)

	var stage := PanelContainer.new()
	stage.custom_minimum_size = Vector2(0, 250)
	stage.size_flags_vertical = Control.SIZE_EXPAND_FILL
	stage.add_theme_stylebox_override("panel", _make_panel_style(Color(0.034, 0.043, 0.041, 1.0), Color(0.10, 0.15, 0.13, 1.0), 1, 8))
	vbox.add_child(stage)

	var stage_label := Label.new()
	stage_label.text = "摸金者\n持械对峙" if is_player_actor else "守墓者\n压迫逼近"
	stage_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	stage_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	stage_label.add_theme_font_size_override("font_size", 24)
	stage.add_child(stage_label)

	var hp_label := Label.new()
	hp_label.text = "血量"
	vbox.add_child(hp_label)
	var hp_bar := _create_battle_bar(Color(0.72, 0.18, 0.16, 1.0))
	vbox.add_child(hp_bar)

	var armor_label := Label.new()
	armor_label.text = "护甲"
	vbox.add_child(armor_label)
	var armor_bar := _create_battle_bar(Color(0.28, 0.55, 0.86, 1.0))
	vbox.add_child(armor_bar)

	var stats_label := Label.new()
	stats_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	stats_label.add_theme_font_size_override("font_size", 18)
	vbox.add_child(stats_label)

	if is_player_actor:
		battle_player_name = name_label
		battle_player_hp_bar = hp_bar
		battle_player_armor_bar = armor_bar
		battle_player_stats_text = stats_label
	else:
		battle_enemy_name = name_label
		battle_enemy_hp_bar = hp_bar
		battle_enemy_armor_bar = armor_bar
		battle_enemy_stats_text = stats_label
	return card


func _create_battle_bar(fill_color: Color) -> ProgressBar:
	var bar := ProgressBar.new()
	bar.custom_minimum_size = Vector2(0, 24)
	bar.show_percentage = false
	var background := StyleBoxFlat.new()
	background.bg_color = Color(0.025, 0.030, 0.030, 1.0)
	background.corner_radius_top_left = 4
	background.corner_radius_top_right = 4
	background.corner_radius_bottom_left = 4
	background.corner_radius_bottom_right = 4
	var fill := StyleBoxFlat.new()
	fill.bg_color = fill_color
	fill.corner_radius_top_left = 4
	fill.corner_radius_top_right = 4
	fill.corner_radius_bottom_left = 4
	fill.corner_radius_bottom_right = 4
	bar.add_theme_stylebox_override("background", background)
	bar.add_theme_stylebox_override("fill", fill)
	return bar


func _make_panel_style(background: Color, border: Color, border_width: int = 1, radius: int = 8) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = background
	style.border_color = border
	style.border_width_left = border_width
	style.border_width_top = border_width
	style.border_width_right = border_width
	style.border_width_bottom = border_width
	style.corner_radius_top_left = radius
	style.corner_radius_top_right = radius
	style.corner_radius_bottom_left = radius
	style.corner_radius_bottom_right = radius
	return style


func _set_battle_page_visible(is_visible: bool) -> void:
	if battle_page_background != null and is_instance_valid(battle_page_background):
		battle_page_background.visible = is_visible
	if battle_page != null and is_instance_valid(battle_page):
		battle_page.visible = is_visible
	if is_visible:
		popup_panel.visible = false
		loot_grid.visible = false
		search_panel.visible = false
		if search_page_background != null and is_instance_valid(search_page_background):
			search_page_background.visible = false
		interact_prompt.visible = false


func _connect_event_point(event_point: Node) -> void:
	var point_area := event_point as Area2D
	if point_area != null and event_point.has_method("_on_body_entered"):
		var body_entered_callable := Callable(event_point, "_on_body_entered")
		if not point_area.body_entered.is_connected(body_entered_callable):
			point_area.body_entered.connect(body_entered_callable)
	if point_area != null and event_point.has_method("_on_body_exited"):
		var body_exited_callable := Callable(event_point, "_on_body_exited")
		if not point_area.body_exited.is_connected(body_exited_callable):
			point_area.body_exited.connect(body_exited_callable)
	if event_point.has_signal("event_triggered") and not event_point.event_triggered.is_connected(_on_event_triggered):
		event_point.event_triggered.connect(_on_event_triggered)
	if event_point.has_signal("player_entered") and not event_point.player_entered.is_connected(_on_event_point_player_entered):
		event_point.player_entered.connect(_on_event_point_player_entered)
	if event_point.has_signal("player_exited") and not event_point.player_exited.is_connected(_on_event_point_player_exited):
		event_point.player_exited.connect(_on_event_point_player_exited)


func _show_interact_prompt(point: Area2D) -> void:
	var action_text: String = "互动"
	match String(point.event_type):
		"loot":
			action_text = "搜索"
		"enemy":
			action_text = "遭遇"
		"extract":
			action_text = "撤离"
	interact_prompt.text = "按 F %s：%s" % [action_text, String(point.event_title)]
	interact_prompt.visible = true


func _build_configured_event_points() -> void:
	var configured_events: Array[Dictionary] = DataManager.get_map_events(SaveManager.selected_map, SaveManager.selected_mode)
	var blueprint_events: Array[Dictionary] = _generate_events_from_room_blueprint()
	if not blueprint_events.is_empty():
		configured_events = blueprint_events
	if configured_events.is_empty():
		return
	for event_point: Node in get_tree().get_nodes_in_group("event_point"):
		event_point.queue_free()
	for raid_enemy: Node in get_tree().get_nodes_in_group("raid_enemy"):
		raid_enemy.queue_free()
	for event_data: Dictionary in configured_events:
		if String(event_data.get("type", "")) == "enemy" and bool(event_data.get("enemy_entity", false)):
			_create_raid_enemy(event_data)
		else:
			_create_event_point(event_data)


func _generate_events_from_room_blueprint() -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	var rooms_value: Variant = current_map_layout.get("room_blueprints", [])
	if not rooms_value is Array:
		return result
	var active_room_ids: Dictionary = _get_active_room_ids()
	for room_value: Variant in rooms_value as Array:
		if not room_value is Dictionary:
			continue
		var room: Dictionary = room_value as Dictionary
		var room_id: String = String(room.get("id", ""))
		if not active_room_ids.is_empty() and not active_room_ids.has(room_id):
			continue
		var room_type: String = String(room.get("type", "normal"))
		var room_bounds: Rect2 = _read_layout_rect(room.get("bounds", []))
		var containers_value: Variant = room.get("container_slots", [])
		if containers_value is Array:
			for index: int in range((containers_value as Array).size()):
				var slot_value: Variant = (containers_value as Array)[index]
				if not slot_value is Dictionary:
					continue
				var slot: Dictionary = slot_value as Dictionary
				var container_name: String = String(slot.get("container", "陶瓮"))
				result.append({
					"name": "%sContainer%d" % [String(room.get("id", "room")), index],
					"type": "loot",
					"title": String(slot.get("title", container_name)),
					"description": String(slot.get("description", "这个容器看起来还没有被打开。")),
					"position": _position_to_array(_read_position(slot.get("position", room_bounds.get_center()))),
					"loot_container": container_name,
				})
		var enemies_value: Variant = room.get("enemy_slots", [])
		if enemies_value is Array:
			for index: int in range((enemies_value as Array).size()):
				var slot_value: Variant = (enemies_value as Array)[index]
				if not slot_value is Dictionary:
					continue
				var slot: Dictionary = slot_value as Dictionary
				var spawn_chance: float = float(slot.get("spawn_chance", 1.0 if room_type == "boss" else 0.0))
				if room_type != "boss" and randf() > spawn_chance:
					continue
				var enemy_position: Vector2 = _read_position(slot.get("position", room_bounds.get_center()))
				var enemy_event: Dictionary = {
					"name": String(slot.get("name", "%sEnemy%d" % [String(room.get("id", "room")), index])),
					"type": "enemy",
					"title": String(slot.get("title", "守墓敌人")),
					"description": String(slot.get("description", "敌人在房间内巡逻。")),
					"position": _position_to_array(enemy_position),
					"enemy_entity": true,
					"sprite": String(slot.get("sprite", DEFAULT_TOMB_GUARDIAN_SPRITE if room_type == "boss" else DEFAULT_WET_CORPSE_SPRITE)),
					"sprite_scale": float(slot.get("sprite_scale", 0.078 if room_type == "boss" else 0.07)),
					"sprite_y": float(slot.get("sprite_y", -58 if room_type == "boss" else -54)),
					"elite": room_type == "boss" or bool(slot.get("elite", false)),
					"patrol_speed": float(slot.get("patrol_speed", 48 if room_type == "boss" else 52)),
					"chase_speed": float(slot.get("chase_speed", 118 if room_type == "boss" else 96)),
					"aggro_radius": float(slot.get("aggro_radius", 165 if room_type == "boss" else 0)),
					"leash_radius": float(slot.get("leash_radius", 285 if room_type == "boss" else 180)),
					"movement_bounds": _rect_to_array(room_bounds),
					"enemy_profile": slot.get("enemy_profile", {
						"name": String(slot.get("title", "守墓敌人")),
						"hp": 86 if room_type == "boss" else 55,
						"armor": 34 if room_type == "boss" else 18,
						"speed": 11 if room_type == "boss" else 8,
						"attack": 20 if room_type == "boss" else 12,
					}),
				}
				var patrol_value: Variant = slot.get("patrol_points", [])
				if patrol_value is Array and not (patrol_value as Array).is_empty():
					enemy_event["patrol_points"] = patrol_value
				else:
					enemy_event["patrol_points"] = _default_room_patrol_points(room_bounds)
				result.append(enemy_event)
	return result


func _build_configured_map_layout() -> void:
	var layout: Dictionary = DataManager.get_map_layout(SaveManager.selected_map, SaveManager.selected_mode)
	if layout.is_empty():
		current_map_layout = {}
		walkable_rects = []
		walkable_polygons = []
		blocker_rects = []
		blocker_polygons = []
		event_anchors = []
		return
	current_map_layout = layout
	_apply_auto_map_size(current_map_layout)
	_apply_map_world_bounds(current_map_layout)
	walkable_rects = _read_layout_rects(current_map_layout.get("walkable_rects", []))
	walkable_polygons = _read_layout_polygons(current_map_layout.get("walkable_polygons", []))
	if walkable_rects.is_empty() and walkable_polygons.is_empty():
		walkable_rects.append_array(_read_layout_rects(current_map_layout.get("paths", [])))
		walkable_rects.append_array(_read_layout_rects(current_map_layout.get("rooms", [])))
	blocker_rects = _read_layout_rects(current_map_layout.get("blockers", []))
	blocker_polygons = _read_layout_polygons(current_map_layout.get("blocker_polygons", []))
	locked_doors = _read_locked_doors(current_map_layout.get("room_blueprints", []))
	for door: Dictionary in locked_doors:
		var door_id: String = String(door.get("id", ""))
		var door_rect: Rect2 = door.get("rect", Rect2())
		if not opened_locked_doors.has(door_id) and door_rect.size.x > 0.0 and door_rect.size.y > 0.0:
			blocker_rects.append(door_rect)
	var extraction_value: Variant = current_map_layout.get("extraction_point", {})
	extraction_point = (extraction_value as Dictionary).duplicate(true) if extraction_value is Dictionary else {}
	event_anchors = _read_event_anchors(current_map_layout.get("event_anchors", []))
	var spawn_position: Vector2 = _read_position(current_map_layout.get("spawn", player.global_position))
	if _is_map_position_walkable(spawn_position):
		if player.has_method("set_valid_position"):
			player.set_valid_position(spawn_position)
		else:
			player.global_position = spawn_position
	for node_name: String in ["PathStripeA", "PathStripeB"]:
		var stripe: Node = get_node_or_null(node_name)
		if stripe is CanvasItem:
			(stripe as CanvasItem).visible = false
	var old_layer: Node = get_node_or_null("GeneratedMapLayout")
	if old_layer != null:
		old_layer.queue_free()
	var old_art_layer: Node = get_node_or_null("GeneratedMapArt")
	if old_art_layer != null:
		old_art_layer.queue_free()
	var old_depth_layer: Node = get_node_or_null("GeneratedDepthSprites")
	if old_depth_layer != null:
		old_depth_layer.queue_free()
	var old_occlusion_layer: Node = get_node_or_null("GeneratedMapOcclusion")
	if old_occlusion_layer != null:
		old_occlusion_layer.queue_free()

	var layer := Node2D.new()
	layer.name = "GeneratedMapLayout"
	layer.z_index = -20
	add_child(layer)
	if String(current_map_layout.get("visual_style", "")) == "blueprint_first":
		_build_blueprint_first_layout(layer, current_map_layout)
	else:
		_build_layout_rects(layer, current_map_layout.get("paths", []), false)
		_build_layout_rects(layer, current_map_layout.get("rooms", []), true)
	_build_modular_art_layers(current_map_layout)
	_build_depth_sprites(current_map_layout)
	var occlusion_layer := Node2D.new()
	occlusion_layer.name = "GeneratedMapOcclusion"
	occlusion_layer.z_index = 8
	add_child(occlusion_layer)
	if String(current_map_layout.get("visual_style", "")) != "blueprint_first":
		_build_occlusion_rects(occlusion_layer, current_map_layout.get("occluders", []))


func _build_blueprint_first_layout(parent: Node, layout: Dictionary) -> void:
	var ground := get_node_or_null("Ground") as ColorRect
	if ground != null:
		ground.z_index = -100
		ground.color = Color(0.025, 0.030, 0.030, 1.0)
	_build_blueprint_rects(parent, layout.get("paths", []), Color(0.18, 0.24, 0.22, 1.0), false)
	_build_blueprint_rects(parent, layout.get("rooms", []), Color(0.15, 0.20, 0.18, 1.0), false)
	_build_blueprint_room_overlays(parent, layout.get("room_blueprints", []))
	_build_blueprint_blockers(parent, layout.get("blockers", []))
	_build_blueprint_locked_doors(parent)
	_build_blueprint_extract_marker(parent)


func _apply_map_world_bounds(layout: Dictionary) -> void:
	var size_value: Variant = layout.get("map_size", [1280, 720])
	var world_size := Vector2(1280.0, 720.0)
	if size_value is Array and (size_value as Array).size() >= 2:
		world_size = Vector2(float((size_value as Array)[0]), float((size_value as Array)[1]))
	var ground := get_node_or_null("Ground") as ColorRect
	if ground != null:
		ground.z_index = -100
		ground.offset_right = world_size.x
		ground.offset_bottom = world_size.y
	var camera := player.get_node_or_null("PlayerCamera") as Camera2D
	if camera != null:
		var camera_bounds: Rect2 = _read_layout_rect(layout.get("camera_bounds", []))
		if camera_bounds.size.x <= 0.0 or camera_bounds.size.y <= 0.0:
			camera_bounds = Rect2(Vector2.ZERO, world_size)
		camera.limit_left = int(camera_bounds.position.x)
		camera.limit_top = int(camera_bounds.position.y)
		camera.limit_right = int(camera_bounds.end.x)
		camera.limit_bottom = int(camera_bounds.end.y)
		if String(layout.get("visual_style", "")) == "blueprint_first":
			camera.zoom = BLUEPRINT_CAMERA_ZOOM


func _apply_auto_map_size(layout: Dictionary) -> void:
	if not bool(layout.get("auto_map_size", false)):
		return
	var inferred_size: Vector2 = _infer_layout_map_size(layout)
	if inferred_size.x <= 0.0 or inferred_size.y <= 0.0:
		return
	layout["map_size"] = [ceil(inferred_size.x), ceil(inferred_size.y)]


func _infer_layout_map_size(layout: Dictionary) -> Vector2:
	var bounds: Dictionary = {"has": false, "min": Vector2.ZERO, "max": Vector2.ZERO}
	_include_layout_rects_in_bounds(bounds, layout.get("paths", []))
	_include_layout_rects_in_bounds(bounds, layout.get("rooms", []))
	_include_layout_rects_in_bounds(bounds, layout.get("blockers", []))
	_include_layout_points_in_bounds(bounds, layout.get("event_anchors", []), 96.0)
	_include_extraction_in_bounds(bounds, layout.get("extraction_point", {}))
	_include_point_in_bounds(bounds, _read_position(layout.get("spawn", Vector2.ZERO)), 128.0)
	_include_blueprint_rooms_in_bounds(bounds, layout.get("room_blueprints", []))
	if not bool(bounds.get("has", false)):
		return Vector2(1280.0, 720.0)
	var margin: float = float(layout.get("map_margin", 220.0))
	var max_point: Vector2 = bounds.get("max", Vector2(1280.0, 720.0)) as Vector2
	return max_point + Vector2(margin, margin)


func _include_layout_rects_in_bounds(bounds: Dictionary, rects_value: Variant) -> void:
	if not rects_value is Array:
		return
	for entry_value: Variant in rects_value as Array:
		var rect: Rect2 = Rect2()
		if entry_value is Dictionary:
			rect = _read_layout_rect((entry_value as Dictionary).get("rect", []))
		else:
			rect = _read_layout_rect(entry_value)
		_include_rect_in_bounds(bounds, rect)


func _include_layout_points_in_bounds(bounds: Dictionary, points_value: Variant, padding: float = 0.0) -> void:
	if not points_value is Array:
		return
	for entry_value: Variant in points_value as Array:
		if entry_value is Dictionary:
			_include_point_in_bounds(bounds, _read_position((entry_value as Dictionary).get("position", Vector2.ZERO)), padding)
		else:
			_include_point_in_bounds(bounds, _read_position(entry_value), padding)


func _include_extraction_in_bounds(bounds: Dictionary, extraction_value: Variant) -> void:
	if not extraction_value is Dictionary:
		return
	var extraction: Dictionary = extraction_value as Dictionary
	_include_point_in_bounds(bounds, _read_position(extraction.get("position", Vector2.ZERO)), float(extraction.get("radius", 0.0)))


func _include_blueprint_rooms_in_bounds(bounds: Dictionary, rooms_value: Variant) -> void:
	if not rooms_value is Array:
		return
	for room_value: Variant in rooms_value as Array:
		if not room_value is Dictionary:
			continue
		var room: Dictionary = room_value as Dictionary
		_include_rect_in_bounds(bounds, _read_layout_rect(room.get("bounds", [])))
		_include_layout_rects_in_bounds(bounds, room.get("doors", []))
		_include_blueprint_slots_in_bounds(bounds, room.get("container_slots", []), 96.0)
		_include_blueprint_slots_in_bounds(bounds, room.get("enemy_slots", []), 112.0)


func _include_blueprint_slots_in_bounds(bounds: Dictionary, slots_value: Variant, padding: float = 0.0) -> void:
	if not slots_value is Array:
		return
	for slot_value: Variant in slots_value as Array:
		if not slot_value is Dictionary:
			continue
		var slot: Dictionary = slot_value as Dictionary
		_include_point_in_bounds(bounds, _read_position(slot.get("position", Vector2.ZERO)), padding)
		_include_layout_points_in_bounds(bounds, slot.get("patrol_points", []), padding)


func _include_rect_in_bounds(bounds: Dictionary, rect: Rect2) -> void:
	if rect.size.x <= 0.0 or rect.size.y <= 0.0:
		return
	_include_point_in_bounds(bounds, rect.position)
	_include_point_in_bounds(bounds, rect.end)


func _include_point_in_bounds(bounds: Dictionary, point: Vector2, padding: float = 0.0) -> void:
	var min_point: Vector2 = point - Vector2(padding, padding)
	var max_point: Vector2 = point + Vector2(padding, padding)
	if not bool(bounds.get("has", false)):
		bounds["has"] = true
		bounds["min"] = min_point
		bounds["max"] = max_point
		return
	var current_min: Vector2 = bounds.get("min", min_point) as Vector2
	var current_max: Vector2 = bounds.get("max", max_point) as Vector2
	bounds["min"] = Vector2(minf(current_min.x, min_point.x), minf(current_min.y, min_point.y))
	bounds["max"] = Vector2(maxf(current_max.x, max_point.x), maxf(current_max.y, max_point.y))


func _rebuild_blueprint_visual_layer() -> void:
	var old_layer: Node = get_node_or_null("GeneratedMapLayout")
	if old_layer != null:
		old_layer.name = "GeneratedMapLayoutOld"
		old_layer.queue_free()
	var layer := Node2D.new()
	layer.name = "GeneratedMapLayout"
	layer.z_index = -20
	add_child(layer)
	_build_blueprint_first_layout(layer, current_map_layout)


func _build_blueprint_rects(parent: Node, rects_value: Variant, color: Color, with_label: bool) -> void:
	if not rects_value is Array:
		return
	for entry_value: Variant in rects_value as Array:
		if not entry_value is Dictionary:
			continue
		var entry: Dictionary = entry_value as Dictionary
		var rect: Rect2 = _read_layout_rect(entry.get("rect", []))
		if rect.size.x <= 0.0 or rect.size.y <= 0.0:
			continue
		_add_world_rect(parent, rect, color, -8)
		_add_rect_trim(parent, rect, Color(0.47, 0.39, 0.24, 0.52), -7)
		_add_floor_grid(parent, rect)
		if with_label:
			_add_world_label(parent, rect, String(entry.get("name", "")))


func _build_blueprint_room_overlays(parent: Node, rooms_value: Variant) -> void:
	if not rooms_value is Array:
		return
	for room_value: Variant in rooms_value as Array:
		if not room_value is Dictionary:
			continue
		var room: Dictionary = room_value as Dictionary
		var rect: Rect2 = _read_layout_rect(room.get("bounds", []))
		if rect.size.x <= 0.0 or rect.size.y <= 0.0:
			continue
		var room_type: String = String(room.get("role", room.get("type", "normal")))
		var tint: Color = Color(0.16, 0.28, 0.22, 0.28)
		match room_type:
			"safe":
				tint = Color(0.14, 0.25, 0.23, 0.34)
			"plaza":
				tint = Color(0.24, 0.30, 0.22, 0.34)
			"locked":
				tint = Color(0.22, 0.24, 0.42, 0.34)
			"elite":
				tint = Color(0.45, 0.30, 0.16, 0.34)
			"boss":
				tint = Color(0.42, 0.17, 0.16, 0.34)
		_add_world_rect(parent, rect, tint, -6)
		_add_rect_trim(parent, rect, Color(0.66, 0.52, 0.24, 0.74), -5)


func _build_blueprint_blockers(parent: Node, blockers_value: Variant) -> void:
	if not blockers_value is Array:
		return
	for entry_value: Variant in blockers_value as Array:
		var rect: Rect2 = Rect2()
		if entry_value is Dictionary:
			var entry: Dictionary = entry_value as Dictionary
			rect = _read_layout_rect(entry.get("rect", []))
		else:
			rect = _read_layout_rect(entry_value)
		if rect.size.x <= 0.0 or rect.size.y <= 0.0:
			continue
		_add_world_rect(parent, rect, Color(0.055, 0.058, 0.054, 1.0), -4)
		_add_rect_trim(parent, rect, Color(0.34, 0.29, 0.18, 0.92), -3)


func _build_blueprint_locked_doors(parent: Node) -> void:
	var door_texture: Texture2D = _load_image_texture(PASSWORD_DOOR_TEXTURE)
	for door: Dictionary in locked_doors:
		var rect: Rect2 = door.get("rect", Rect2())
		if rect.size.x <= 0.0 or rect.size.y <= 0.0:
			continue
		var door_id: String = String(door.get("id", ""))
		if opened_locked_doors.has(door_id):
			continue
		if door_texture != null:
			_add_locked_door_sprite(parent, rect, door_texture, door_id)
		else:
			_add_world_rect(parent, rect, Color(0.52, 0.39, 0.15, 0.82), 28)
			_add_rect_trim(parent, rect, Color(0.88, 0.68, 0.24, 0.96), 29)


func _add_locked_door_sprite(parent: Node, rect: Rect2, texture: Texture2D, door_id: String = "") -> Sprite2D:
	var sprite := Sprite2D.new()
	sprite.name = "PasswordDoor"
	sprite.texture = texture
	sprite.centered = true
	sprite.position = rect.get_center()
	sprite.z_index = _depth_z_from_y(rect.end.y, 8)
	sprite.set_meta("door_id", door_id)
	var texture_size: Vector2 = texture.get_size()
	if texture_size.x > 0.0 and texture_size.y > 0.0:
		if rect.size.x > rect.size.y:
			sprite.rotation = PI * 0.5
			sprite.scale = Vector2(rect.size.y / texture_size.x, rect.size.x / texture_size.y)
		else:
			sprite.scale = Vector2(rect.size.x / texture_size.x, rect.size.y / texture_size.y)
	sprite.set_meta("closed_scale", sprite.scale)
	_add_locked_door_shadow(sprite, texture_size)
	parent.add_child(sprite)
	return sprite


func _add_locked_door_shadow(sprite: Sprite2D, texture_size: Vector2) -> void:
	if texture_size.x <= 0.0 or texture_size.y <= 0.0:
		return
	var shadow := Polygon2D.new()
	shadow.name = "DoorShadow"
	shadow.z_index = -2
	shadow.position = Vector2(0.0, texture_size.y * 0.34)
	shadow.color = Color(0.0, 0.0, 0.0, 0.24)
	var half_width: float = texture_size.x * 0.34
	var half_height: float = texture_size.y * 0.050
	shadow.polygon = PackedVector2Array([
		Vector2(-half_width, 0.0),
		Vector2(-half_width * 0.72, half_height),
		Vector2(half_width * 0.72, half_height),
		Vector2(half_width, 0.0),
		Vector2(half_width * 0.72, -half_height),
		Vector2(-half_width * 0.72, -half_height),
	])
	sprite.add_child(shadow)


func _build_blueprint_extract_marker(parent: Node) -> void:
	if extraction_point.is_empty():
		return
	var position: Vector2 = _read_position(extraction_point.get("position", [0, 0]))
	var radius: float = float(extraction_point.get("radius", 70.0))
	var rect := Rect2(position - Vector2(radius, radius) * 0.5, Vector2(radius, radius))
	_add_world_rect(parent, rect, Color(0.12, 0.48, 0.28, 0.62), 28)
	_add_rect_trim(parent, rect, Color(0.35, 0.95, 0.48, 0.90), 29)


func _build_modular_art_layers(layout: Dictionary) -> void:
	var layers_value: Variant = layout.get("art_layers", [])
	if not layers_value is Array or (layers_value as Array).is_empty():
		return
	var art_layer := Node2D.new()
	art_layer.name = "GeneratedMapArt"
	art_layer.z_index = 0
	add_child(art_layer)
	for layer_value: Variant in layers_value as Array:
		if not layer_value is Dictionary:
			continue
		_add_modular_art_sprite(art_layer, layer_value as Dictionary)


func _add_modular_art_sprite(parent: Node, layer: Dictionary) -> void:
	var texture_path: String = String(layer.get("path", ""))
	var texture: Texture2D = _load_image_texture(texture_path)
	if texture == null:
		return
	var sprite := Sprite2D.new()
	sprite.name = String(layer.get("name", "ModularArtLayer"))
	sprite.centered = false
	sprite.texture = texture
	sprite.position = _read_position(layer.get("position", Vector2.ZERO))
	sprite.z_index = int(layer.get("z_index", -16))
	sprite.modulate = Color(1, 1, 1, float(layer.get("alpha", 1.0)))
	parent.add_child(sprite)


func _build_depth_sprites(layout: Dictionary) -> void:
	var sprites_value: Variant = layout.get("depth_sprites", [])
	if not sprites_value is Array or (sprites_value as Array).is_empty():
		return
	var depth_layer := Node2D.new()
	depth_layer.name = "GeneratedDepthSprites"
	add_child(depth_layer)
	for sprite_value: Variant in sprites_value as Array:
		if not sprite_value is Dictionary:
			continue
		_add_depth_sprite(depth_layer, sprite_value as Dictionary)


func _add_depth_sprite(parent: Node, config: Dictionary) -> void:
	var texture_path: String = String(config.get("path", ""))
	var texture: Texture2D = _load_image_texture(texture_path)
	if texture == null:
		return
	var wrapper := Node2D.new()
	wrapper.name = String(config.get("name", "DepthSprite"))
	wrapper.position = _read_position(config.get("sort_position", config.get("position", Vector2.ZERO)))
	wrapper.z_index = _depth_z_from_y(wrapper.position.y, int(config.get("z_offset", 0)))
	parent.add_child(wrapper)

	var sprite := Sprite2D.new()
	sprite.name = "Sprite"
	sprite.centered = false
	sprite.texture = texture
	sprite.position = _read_position(config.get("position", Vector2.ZERO)) - wrapper.position
	sprite.modulate = Color(1, 1, 1, float(config.get("alpha", 1.0)))
	wrapper.add_child(sprite)


func _add_world_rect(parent: Node, rect: Rect2, color: Color, z: int) -> ColorRect:
	var block := ColorRect.new()
	block.offset_left = rect.position.x
	block.offset_top = rect.position.y
	block.offset_right = rect.position.x + rect.size.x
	block.offset_bottom = rect.position.y + rect.size.y
	block.color = color
	block.z_index = z
	parent.add_child(block)
	return block


func _add_rect_trim(parent: Node, rect: Rect2, color: Color, z: int, thickness: float = 3.0) -> void:
	_add_world_rect(parent, Rect2(rect.position, Vector2(rect.size.x, thickness)), color, z)
	_add_world_rect(parent, Rect2(rect.position + Vector2(0.0, rect.size.y - thickness), Vector2(rect.size.x, thickness)), color, z)
	_add_world_rect(parent, Rect2(rect.position, Vector2(thickness, rect.size.y)), color, z)
	_add_world_rect(parent, Rect2(rect.position + Vector2(rect.size.x - thickness, 0.0), Vector2(thickness, rect.size.y)), color, z)


func _add_floor_grid(parent: Node, rect: Rect2) -> void:
	var step: float = 32.0
	var line_color := Color(0.36, 0.34, 0.25, 0.12)
	var x: float = rect.position.x + step
	while x < rect.end.x - 2.0:
		_add_world_rect(parent, Rect2(Vector2(x, rect.position.y + 4.0), Vector2(1.0, rect.size.y - 8.0)), line_color, -6)
		x += step
	var y: float = rect.position.y + step
	while y < rect.end.y - 2.0:
		_add_world_rect(parent, Rect2(Vector2(rect.position.x + 4.0, y), Vector2(rect.size.x - 8.0, 1.0)), line_color, -6)
		y += step


func _add_world_label(parent: Node, rect: Rect2, text: String, font_size: int = 13, color: Color = Color(0.82, 0.88, 0.82, 0.76), z: int = -4) -> void:
	if text.is_empty():
		return
	var label := Label.new()
	label.text = text
	label.offset_left = rect.position.x + 8.0
	label.offset_top = rect.position.y + 6.0
	label.offset_right = rect.position.x + rect.size.x - 8.0
	label.offset_bottom = rect.position.y + 28.0
	label.add_theme_font_size_override("font_size", font_size)
	label.modulate = color
	label.z_index = z
	parent.add_child(label)


func _build_layout_rects(parent: Node, rects_value: Variant, with_label: bool) -> void:
	if not rects_value is Array:
		return
	for entry_value: Variant in rects_value as Array:
		if not entry_value is Dictionary:
			continue
		var entry: Dictionary = entry_value as Dictionary
		var rect: Rect2 = _read_layout_rect(entry.get("rect", []))
		if rect.size.x <= 0 or rect.size.y <= 0:
			continue
		var block := ColorRect.new()
		block.offset_left = rect.position.x
		block.offset_top = rect.position.y
		block.offset_right = rect.position.x + rect.size.x
		block.offset_bottom = rect.position.y + rect.size.y
		block.color = Color(String(entry.get("color", "1a2420")))
		block.z_index = -8
		parent.add_child(block)
		if with_label:
			var label := Label.new()
			label.text = String(entry.get("name", "墓室"))
			label.offset_left = rect.position.x + 10.0
			label.offset_top = rect.position.y + 8.0
			label.offset_right = rect.position.x + rect.size.x - 10.0
			label.offset_bottom = rect.position.y + 36.0
			label.add_theme_font_size_override("font_size", 16)
			label.modulate = Color(0.82, 0.88, 0.82, 0.86)
			label.z_index = -7
			parent.add_child(label)


func _build_occlusion_rects(parent: Node, rects_value: Variant) -> void:
	if not rects_value is Array:
		return
	for entry_value: Variant in rects_value as Array:
		if not entry_value is Dictionary:
			continue
		var entry: Dictionary = entry_value as Dictionary
		var rect: Rect2 = _read_layout_rect(entry.get("rect", []))
		if rect.size.x <= 0 or rect.size.y <= 0:
			continue
		var block := ColorRect.new()
		block.offset_left = rect.position.x
		block.offset_top = rect.position.y
		block.offset_right = rect.position.x + rect.size.x
		block.offset_bottom = rect.position.y + rect.size.y
		block.color = Color(String(entry.get("color", "050807aa")))
		block.z_index = 8
		parent.add_child(block)


func _read_layout_rect(rect_value: Variant) -> Rect2:
	if rect_value is Array and rect_value.size() >= 4:
		return Rect2(
			float(rect_value[0]),
			float(rect_value[1]),
			float(rect_value[2]),
			float(rect_value[3])
		)
	return Rect2()


func _read_layout_rects(rects_value: Variant) -> Array[Rect2]:
	var result: Array[Rect2] = []
	if not rects_value is Array:
		return result
	for entry_value: Variant in rects_value as Array:
		var rect: Rect2 = Rect2()
		if entry_value is Dictionary:
			rect = _read_layout_rect((entry_value as Dictionary).get("rect", []))
		else:
			rect = _read_layout_rect(entry_value)
		if rect.size.x > 0 and rect.size.y > 0:
			result.append(rect)
	return result


func _read_locked_doors(rooms_value: Variant) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	if not rooms_value is Array:
		return result
	var active_room_ids: Dictionary = _get_active_room_ids()
	for room_value: Variant in rooms_value as Array:
		if not room_value is Dictionary:
			continue
		var room: Dictionary = room_value as Dictionary
		var room_id: String = String(room.get("id", ""))
		if not active_room_ids.is_empty() and not active_room_ids.has(room_id):
			continue
		var doors_value: Variant = room.get("doors", [])
		if not doors_value is Array:
			continue
		for door_value: Variant in doors_value as Array:
			if not door_value is Dictionary:
				continue
			var door: Dictionary = (door_value as Dictionary).duplicate(true)
			if not bool(door.get("locked", false)):
				continue
			var rect: Rect2 = _read_layout_rect(door.get("rect", []))
			if rect.size.x <= 0.0 or rect.size.y <= 0.0:
				continue
			door["rect"] = rect
			door["room_id"] = room_id
			if String(door.get("id", "")).is_empty():
				door["id"] = "%s_door_%d" % [String(room.get("id", "room")), result.size()]
			result.append(door)
	return result


func _get_active_room_ids() -> Dictionary:
	var result: Dictionary = {}
	var room_ids_value: Variant = current_map_layout.get("active_room_ids", [])
	if not room_ids_value is Array:
		return result
	for room_id_value: Variant in room_ids_value as Array:
		var room_id: String = String(room_id_value)
		if not room_id.is_empty():
			result[room_id] = true
	return result


func _read_layout_polygon(points_value: Variant) -> PackedVector2Array:
	var result := PackedVector2Array()
	if not points_value is Array:
		return result
	for point_value: Variant in points_value as Array:
		if point_value is Array and point_value.size() >= 2:
			result.append(Vector2(float(point_value[0]), float(point_value[1])))
		elif point_value is Dictionary:
			var point_dict: Dictionary = point_value as Dictionary
			result.append(Vector2(float(point_dict.get("x", 0.0)), float(point_dict.get("y", 0.0))))
	return result


func _read_layout_polygons(polygons_value: Variant) -> Array[PackedVector2Array]:
	var result: Array[PackedVector2Array] = []
	if not polygons_value is Array:
		return result
	for entry_value: Variant in polygons_value as Array:
		var polygon := PackedVector2Array()
		if entry_value is Dictionary:
			polygon = _read_layout_polygon((entry_value as Dictionary).get("points", []))
		else:
			polygon = _read_layout_polygon(entry_value)
		if polygon.size() >= 3:
			result.append(polygon)
	return result


func _is_point_in_any_polygon(point: Vector2, polygons: Array[PackedVector2Array]) -> bool:
	for polygon: PackedVector2Array in polygons:
		if Geometry2D.is_point_in_polygon(point, polygon):
			return true
	return false


func _polygon_center(polygon: PackedVector2Array) -> Vector2:
	if polygon.is_empty():
		return Vector2.ZERO
	var total := Vector2.ZERO
	for point: Vector2 in polygon:
		total += point
	return total / float(polygon.size())


func _position_to_array(position: Vector2) -> Array[float]:
	return [position.x, position.y]


func _rect_to_array(rect: Rect2) -> Array[float]:
	return [rect.position.x, rect.position.y, rect.size.x, rect.size.y]


func _default_room_patrol_points(rect: Rect2) -> Array[Array]:
	if rect.size.x <= 0.0 or rect.size.y <= 0.0:
		return []
	var margin: float = 32.0
	return [
		[rect.position.x + margin, rect.get_center().y],
		[rect.position.x + rect.size.x - margin, rect.get_center().y],
	]


func _read_event_anchors(anchors_value: Variant) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	if not anchors_value is Array:
		return result
	for anchor_value: Variant in anchors_value as Array:
		if not anchor_value is Dictionary:
			continue
		var anchor: Dictionary = (anchor_value as Dictionary).duplicate(true)
		anchor["position"] = _read_position(anchor.get("position", [640, 360]))
		result.append(anchor)
	return result


func _is_map_position_walkable(point: Vector2) -> bool:
	if walkable_rects.is_empty() and walkable_polygons.is_empty():
		return true
	var inside_walkable: bool = false
	for rect: Rect2 in walkable_rects:
		if rect.has_point(point):
			inside_walkable = true
			break
	if not inside_walkable:
		inside_walkable = _is_point_in_any_polygon(point, walkable_polygons)
	if not inside_walkable:
		return false
	for blocker: Rect2 in blocker_rects:
		if blocker.has_point(point):
			return false
	if _is_point_in_any_polygon(point, blocker_polygons):
		return false
	return true


func _safe_event_position(raw_position: Vector2, event_data: Dictionary) -> Vector2:
	if _is_map_position_walkable(raw_position):
		return raw_position
	var event_type: String = String(event_data.get("type", ""))
	var best_position: Vector2 = raw_position
	var best_distance: float = INF
	for anchor: Dictionary in event_anchors:
		if String(anchor.get("type", "")) != event_type:
			continue
		var anchor_position: Vector2 = _read_position(anchor.get("position", raw_position))
		if not _is_map_position_walkable(anchor_position):
			continue
		var distance: float = raw_position.distance_to(anchor_position)
		if distance < best_distance:
			best_position = anchor_position
			best_distance = distance
	if best_distance < INF:
		return best_position
	for rect: Rect2 in walkable_rects:
		var center: Vector2 = rect.get_center()
		if _is_map_position_walkable(center):
			return center
	for polygon: PackedVector2Array in walkable_polygons:
		var center: Vector2 = _polygon_center(polygon)
		if _is_map_position_walkable(center):
			return center
	return raw_position


func _create_event_point(event_data: Dictionary) -> void:
	var event_point := Area2D.new()
	event_point.name = String(event_data.get("name", "%sPoint" % String(event_data.get("type", "Event")).capitalize()))
	event_point.script = EVENT_POINT_SCRIPT
	event_point.event_type = String(event_data.get("type", "loot"))
	event_point.event_title = String(event_data.get("title", "遭遇事件"))
	event_point.description = String(event_data.get("description", "这里似乎有值得关注的东西。"))
	event_point.event_payload = event_data.duplicate(true)
	event_point.position = _safe_event_position(_read_position(event_data.get("position", [640, 360])), event_data)
	event_point.add_to_group("event_point")

	var shape := CollisionShape2D.new()
	var rect_shape := RectangleShape2D.new()
	rect_shape.size = Vector2(88, 88)
	shape.shape = rect_shape
	event_point.add_child(shape)

	var marker := ColorRect.new()
	marker.name = "Marker"
	marker.offset_left = -18.0
	marker.offset_top = -18.0
	marker.offset_right = 18.0
	marker.offset_bottom = 18.0
	marker.color = _event_marker_color(event_point.event_type, event_data)
	event_point.add_child(marker)

	var marker_icon := Sprite2D.new()
	marker_icon.name = "MarkerIcon"
	marker_icon.centered = true
	marker_icon.position = Vector2.ZERO
	marker_icon.visible = false
	event_point.add_child(marker_icon)

	add_child(event_point)
	_connect_event_point(event_point)


func _create_raid_enemy(event_data: Dictionary) -> void:
	var enemy := Area2D.new()
	enemy.name = String(event_data.get("name", "RaidEnemy"))
	enemy.script = RAID_ENEMY_SCRIPT
	enemy.position = _safe_event_position(_read_position(event_data.get("position", [640, 360])), event_data)
	enemy.z_index = 4
	enemy.add_to_group("raid_enemy")

	var shape := CollisionShape2D.new()
	var rect_shape := RectangleShape2D.new()
	rect_shape.size = ENEMY_COLLISION_SIZE
	shape.shape = rect_shape
	enemy.add_child(shape)

	var shadow := Polygon2D.new()
	shadow.name = "Shadow"
	shadow.z_index = -2
	shadow.color = Color(0, 0, 0, 0.34)
	shadow.polygon = PackedVector2Array([
		Vector2(-18, 2),
		Vector2(-14, 10),
		Vector2(-6, 14),
		Vector2(5, 14),
		Vector2(15, 9),
		Vector2(19, 2),
		Vector2(14, -3),
		Vector2(5, -6),
		Vector2(-7, -5),
		Vector2(-16, -2),
	])
	enemy.add_child(shadow)

	var sprite := Sprite2D.new()
	sprite.name = "Sprite"
	sprite.centered = true
	sprite.texture = _load_image_texture(String(event_data.get("sprite", _default_enemy_sprite_path(event_data))))
	sprite.position = Vector2(0, float(event_data.get("sprite_y", -56.0)) * ENEMY_VISUAL_SCALE_RATIO)
	var sprite_scale: float = float(event_data.get("sprite_scale", 0.075)) * ENEMY_VISUAL_SCALE_RATIO
	sprite.scale = Vector2(sprite_scale, sprite_scale)
	enemy.add_child(sprite)

	add_child(enemy)
	enemy.call("configure", event_data, player, Callable(self, "_is_map_position_walkable"))
	enemy.connect("enemy_contacted", _on_raid_enemy_contacted)


func _default_enemy_sprite_path(event_data: Dictionary) -> String:
	if bool(event_data.get("elite", false)) or float(event_data.get("aggro_radius", 0.0)) > 0.0:
		return DEFAULT_TOMB_GUARDIAN_SPRITE
	return DEFAULT_WET_CORPSE_SPRITE


func _load_image_texture(path: String) -> Texture2D:
	if path.is_empty() or not FileAccess.file_exists(path):
		return null
	var image := Image.new()
	if image.load(path) != OK:
		return null
	return ImageTexture.create_from_image(image)


func _read_position(position_value: Variant) -> Vector2:
	if position_value is Vector2:
		return position_value
	if position_value is Array and position_value.size() >= 2:
		return Vector2(float(position_value[0]), float(position_value[1]))
	if position_value is Dictionary:
		var position_dict: Dictionary = position_value as Dictionary
		return Vector2(float(position_dict.get("x", 640)), float(position_dict.get("y", 360)))
	return Vector2(640, 360)


func _event_marker_color(event_type: String, event_data: Dictionary = {}) -> Color:
	match event_type:
		"loot":
			var profile: Dictionary = DataManager.get_loot_container(String(event_data.get("loot_container", "")))
			match String(profile.get("tier", "low")):
				"medium":
					return Color(0.392, 0.760, 0.820, 1.0)
				"high":
					return Color(0.945, 0.604, 0.247, 1.0)
				"ultimate":
					return Color(0.910, 0.369, 0.282, 1.0)
				_:
					return Color(0.929, 0.796, 0.404, 1.0)
		"enemy":
			return Color(0.824, 0.353, 0.345, 1.0)
		"extract":
			return Color(0.439, 0.827, 0.565, 1.0)
		_:
			return Color(0.7, 0.75, 0.78, 1.0)


func _show_event(event_data: Dictionary) -> void:
	popup_panel.visible = true
	loot_grid.visible = false
	popup_title.text = event_data.get("title", "遭遇事件")
	popup_text.text = _build_event_description(event_data)

	for child in popup_buttons.get_children():
		child.queue_free()

	match event_data.get("type", ""):
		"loot":
			_start_loot_search()
		"enemy":
			_add_popup_button("进入回合战斗", _start_enemy_battle)
			_add_popup_button("谨慎撤开", _resolve_enemy_retreat)
		"extract":
			_add_popup_button("执行撤离", _resolve_extract)
			_add_popup_button("继续探索", _close_popup)
		_:
			_add_popup_button("关闭", _close_popup)


func _build_event_description(event_data: Dictionary) -> String:
	var base_text: String = String(event_data.get("description", ""))
	if String(event_data.get("type", "")) != "loot":
		return base_text
	var container_profile: Dictionary = _get_current_loot_container_profile(event_data)
	if container_profile.is_empty():
		return base_text
	var lines: Array[String] = []
	if not base_text.is_empty():
		lines.append(base_text)
	lines.append("物资点：%s（%s）" % [
		String(container_profile.get("name", "未知容器")),
		String(container_profile.get("category_name", container_profile.get("display_name", "物资点"))),
	])
	var profile_description: String = String(container_profile.get("description", ""))
	if not profile_description.is_empty():
		lines.append(profile_description)
	return "\n".join(lines)


func _add_popup_button(button_text: String, callable_ref: Callable) -> void:
	var button := Button.new()
	button.text = button_text
	button.custom_minimum_size = Vector2(0, 46)
	if callable_ref.is_valid():
		button.pressed.connect(callable_ref)
	popup_buttons.add_child(button)


func _add_disabled_popup_button(button_text: String) -> void:
	var button := Button.new()
	button.text = button_text
	button.custom_minimum_size = Vector2(0, 46)
	button.disabled = true
	popup_buttons.add_child(button)


func _start_loot_search() -> void:
	loot_identify_token += 1
	identifying_loot = false
	var source: Node = _get_current_event_source()
	if source != null and bool(source.get("searched")):
		loot_items = _duplicate_item_array(source.get("stored_loot_items"))
		if loot_items.is_empty():
			_show_loot_state("这个物资点已经被搜空，但容器仍保留在地图上。")
			return
		_show_loot_state("重新打开已搜索过的容器。这里保留着上次未取走或放回的物品。")
	else:
		if source != null and source.has_method("play_open_feedback"):
			source.call("play_open_feedback")
		_shake_camera(2.0, 0.08)
		loot_items = _generate_loot_items()
		_save_loot_items_to_source()
		_show_loot_state("容器已打开。物资会按当前地图难度与容器爆率生成；现在只能看到黑色轮廓，系统会从第一个物资开始逐个鉴定。")
	if _has_unidentified_loot():
		_identify_loot_sequence(loot_identify_token)


func _start_enemy_battle() -> void:
	popup_panel.visible = false
	battle_enemy = _make_enemy_stats()
	battle_round = 1
	battle_log_entries = []
	active_skill_used = false
	battle_skill_uses = {}
	battle_skill_cooldowns = {}
	_apply_battle_start_passives()
	battle_player_turn = int(run_stats.get("speed", 10)) >= int(battle_enemy.get("speed", 8))
	_append_log("进入回合战斗：%s。" % String(battle_enemy.get("name", "敌人")))
	if battle_player_turn:
		_show_battle_state("你速度更高，获得先手。")
	else:
		_show_battle_state("敌人速度更高，敌方先手。")
		_enemy_turn()


func _resolve_enemy_retreat() -> void:
	var source: Node = _get_current_event_source()
	if source != null and source.is_in_group("raid_enemy"):
		if source.has_method("retreat_from_player"):
			source.call("retreat_from_player", player.global_position)
		_finish_event("你选择绕开敌人，节奏更稳但错过了正面收益。", false, false)
		return
	_finish_event("你选择绕开敌人，节奏更稳但错过了正面收益。", false, true)


func _resolve_extract() -> void:
	run_finished = true
	extraction_ready = true
	var settled: Dictionary = _settle_run_success()
	_release_event_source(false, true)
	_show_settlement("撤离成功", _build_success_settlement_text(settled))


func _close_popup() -> void:
	loot_identify_token += 1
	identifying_loot = false
	_release_event_source(true)
	_set_battle_page_visible(false)
	popup_panel.visible = false
	loot_grid.visible = false
	_set_search_page_visible(false)
	search_panel_mode = ""
	search_right_panel.visible = true
	player.set_physics_process(true)
	_set_raid_enemies_active(true)


func _finish_event(message: String, consume_source: bool, reset_source: bool) -> void:
	loot_identify_token += 1
	identifying_loot = false
	_append_log(message)
	_release_event_source(reset_source, consume_source)
	_set_battle_page_visible(false)
	popup_panel.visible = false
	loot_grid.visible = false
	_set_search_page_visible(false)
	search_panel_mode = ""
	search_right_panel.visible = true
	player.set_physics_process(true)
	_set_raid_enemies_active(true)


func _release_event_source(reset_source: bool, consume_source: bool = false) -> void:
	if not current_event.has("source"):
		return

	var source: Node = current_event["source"]
	if consume_source:
		source.consume()
	elif reset_source:
		source.reset_point()
	current_event = {}


func _set_raid_enemies_active(active: bool) -> void:
	for node: Node in get_tree().get_nodes_in_group("raid_enemy"):
		if node != null and is_instance_valid(node):
			node.set_physics_process(active)


func _append_log(message: String) -> void:
	run_log.append_text("%s\n" % message)
	if battle_page != null and (battle_page.visible or battle_round > 0):
		_push_battle_log(message)


func _push_battle_log(message: String) -> void:
	var trimmed_message: String = message.strip_edges()
	if trimmed_message.is_empty():
		return
	battle_log_entries.append(trimmed_message)
	if battle_log_entries.size() > 40:
		battle_log_entries = battle_log_entries.slice(battle_log_entries.size() - 40)
	_refresh_battle_log()


func _on_leave_run_pressed() -> void:
	run_finished = true
	if not extraction_ready:
		var settled: Dictionary = _settle_run_failure()
		_show_settlement("主动离开", _build_failure_settlement_text(settled, "你没有从撤离点离开，本局视为撤离失败。"))
		return
	get_tree().change_scene_to_file("res://scenes/main_hub.tscn")


func _show_hint(message: String) -> void:
	hint_dialog.dialog_text = message
	hint_dialog.popup_centered()


func _on_run_grid_item_selected(item: Dictionary, container_name: String) -> void:
	selected_run_item = item.duplicate(true)
	selected_run_container = container_name
	_show_run_item_actions()


func _on_run_grid_item_moved(item_id: String, grid_x: int, grid_y: int, container_name: String) -> void:
	if item_id.is_empty():
		return
	var items: Array[Dictionary] = run_insurance_items if container_name == "保险" else run_backpack_items
	var grid_size: Vector2i = insurance_grid_size if container_name == "保险" else backpack_grid_size
	var moved: bool = _move_run_item_inside_container(items, item_id, grid_x, grid_y, grid_size)
	_refresh_carry_stats()
	if not moved:
		_show_hint("目标位置放不下。")


func _on_run_grid_item_dropped(item: Dictionary, global_position: Vector2, source_container_name: String) -> void:
	var item_id: String = String(item.get("id", ""))
	if item_id.is_empty():
		return
	var moved: bool = false
	if _is_global_position_inside(search_discard_zone, global_position):
		_discard_run_item_by_id(item_id, source_container_name)
		return
	var target_backpack_grid: WarehouseGrid = _get_target_backpack_grid(global_position)
	var target_insurance_grid: WarehouseGrid = _get_target_insurance_grid(global_position)
	var target_loot_grid: WarehouseGrid = _get_target_loot_grid(global_position)
	if target_backpack_grid != null:
		var target_cell: Vector2i = target_backpack_grid.get_cell_at_global(global_position)
		moved = _move_run_item_to_container(item_id, source_container_name, "背包", target_cell.x, target_cell.y)
	elif target_insurance_grid != null:
		var target_cell: Vector2i = target_insurance_grid.get_cell_at_global(global_position)
		moved = _move_run_item_to_container(item_id, source_container_name, "保险", target_cell.x, target_cell.y)
	elif target_loot_grid != null:
		var target_cell: Vector2i = target_loot_grid.get_cell_at_global(global_position)
		moved = _move_run_item_to_loot_container(item_id, source_container_name, target_cell.x, target_cell.y)
	else:
		_show_hint("请把物品拖到背包、保险、物资点或丢弃区。")
		return
	_refresh_carry_stats()
	_refresh_search_panel()
	if not moved:
		_show_hint("目标位置放不下。")


func _show_run_item_actions() -> void:
	if selected_run_item.is_empty():
		return
	player.set_physics_process(false)
	popup_panel.visible = true
	popup_title.text = "携带物品"
	popup_text.text = "%s物品：%s\n品质：%s\n类别：%s\n尺寸：%dx%d" % [
		selected_run_container,
		String(selected_run_item.get("name", "物品")),
		String(selected_run_item.get("quality", "白")),
		String(selected_run_item.get("category", "杂物")),
		_get_item_w(selected_run_item),
		_get_item_h(selected_run_item),
	]
	_clear_popup_buttons()
	if selected_run_container == "背包" and String(selected_run_item.get("category", "")) == "药品":
		_add_popup_button("使用药品", _use_selected_run_medicine)
	_add_popup_button("丢弃物品", _discard_selected_run_item)
	_add_popup_button("关闭", _close_run_item_actions)


func _use_selected_run_medicine() -> void:
	if selected_run_item.is_empty():
		return
	var item_id: String = String(selected_run_item.get("id", ""))
	var medicine: Dictionary = _remove_run_item_by_id(run_backpack_items, item_id)
	if medicine.is_empty():
		_show_hint("药品不存在或已经被移除。")
		_close_run_item_actions()
		return
	var heal_amount: int = int(medicine.get("heal", 0))
	if heal_amount <= 0:
		heal_amount = 30
	_heal_player(heal_amount)
	_refresh_carry_stats()
	_append_log("使用 %s，恢复 %d 点血量。" % [String(medicine.get("name", "药品")), heal_amount])
	_close_run_item_actions()


func _discard_selected_run_item() -> void:
	if selected_run_item.is_empty():
		return
	var item_id: String = String(selected_run_item.get("id", ""))
	_discard_run_item_by_id(item_id, selected_run_container)
	_close_run_item_actions()


func _discard_run_item_by_id(item_id: String, container_name: String) -> void:
	var removed: Dictionary = {}
	if container_name == "保险":
		removed = _remove_run_item_by_id(run_insurance_items, item_id)
	else:
		removed = _remove_run_item_by_id(run_backpack_items, item_id)
	if removed.is_empty():
		_show_hint("物品不存在或已经被移除。")
		return
	_append_log("已丢弃：%s。" % String(removed.get("name", "物品")))
	_refresh_carry_stats()
	_refresh_search_panel()


func _close_run_item_actions() -> void:
	selected_run_item = {}
	selected_run_container = ""
	popup_panel.visible = false
	if current_event.is_empty():
		player.set_physics_process(true)


func _remove_run_item_by_id(items: Array[Dictionary], item_id: String) -> Dictionary:
	for index: int in range(items.size()):
		if String(items[index].get("id", "")) == item_id:
			var removed: Dictionary = items[index].duplicate(true)
			items.remove_at(index)
			return removed
	return {}


func _show_settlement(title_text: String, body_text: String) -> void:
	settlement_open = true
	player.set_physics_process(false)
	_set_battle_page_visible(false)
	_set_search_page_visible(false)
	popup_panel.visible = true
	loot_grid.visible = false
	popup_title.text = title_text
	popup_text.text = body_text
	_clear_popup_buttons()
	_add_popup_button("返回主界面", _return_to_hub_from_settlement)


func _return_to_hub_from_settlement() -> void:
	get_tree().change_scene_to_file("res://scenes/main_hub.tscn")


func _build_success_settlement_text(settled: Dictionary) -> String:
	var lines: Array[String] = [
		"你已成功撤离。",
		"",
		"带回物品：%d 件" % int(settled.get("stored", 0)),
		"仓库放入失败：%d 件" % int(settled.get("failed", 0)),
		"背包和保险内的物品已结算进仓库。",
	]
	var armor_summary: String = _get_run_armor_settlement_text()
	if not armor_summary.is_empty():
		lines.append(armor_summary)
	var item_summary: String = _format_settlement_items(settled.get("stored_names", []))
	if not item_summary.is_empty():
		lines.append("")
		lines.append("本局带回：")
		lines.append(item_summary)
	return "\n".join(lines)


func _build_failure_settlement_text(settled: Dictionary, reason: String) -> String:
	var lines: Array[String] = [
		reason,
		"",
		"保险带回：%d 件" % int(settled.get("stored", 0)),
		"背包丢失：%d 件" % int(settled.get("lost", 0)),
		"仓库放入失败：%d 件" % int(settled.get("failed", 0)),
	]
	var armor_summary: String = _get_run_armor_settlement_text()
	if not armor_summary.is_empty():
		lines.append(armor_summary)
	var stored_summary: String = _format_settlement_items(settled.get("stored_names", []))
	if not stored_summary.is_empty():
		lines.append("")
		lines.append("保险带回：")
		lines.append(stored_summary)
	var lost_summary: String = _format_settlement_items(settled.get("lost_names", []))
	if not lost_summary.is_empty():
		lines.append("")
		lines.append("背包丢失：")
		lines.append(lost_summary)
	return "\n".join(lines)


func _format_settlement_items(items_value: Variant) -> String:
	if not items_value is Array:
		return ""
	var names: Array[String] = []
	var items: Array = items_value as Array
	for item_name: Variant in items:
		names.append("· %s" % String(item_name))
	return "\n".join(names)


func _refresh_player_stats() -> void:
	if player_stats_label != null:
		player_stats_label.visible = false
	_refresh_search_panel()


func _refresh_carry_stats() -> void:
	if carry_stats_label != null:
		carry_stats_label.visible = false
	backpack_grid.set_items(run_backpack_items)
	insurance_grid.set_items(run_insurance_items)
	if search_backpack_grid != null:
		search_backpack_grid.set_items(run_backpack_items)
	if search_insurance_grid != null:
		search_insurance_grid.set_items(run_insurance_items)
	_refresh_search_panel()


func _make_enemy_stats() -> Dictionary:
	var event_profile_value: Variant = current_event.get("enemy_profile", {})
	if event_profile_value is Dictionary and not (event_profile_value as Dictionary).is_empty():
		var event_profile: Dictionary = event_profile_value as Dictionary
		var event_armor: int = int(event_profile.get("armor", 0))
		var event_hp: int = int(event_profile.get("hp", 55))
		return {
			"name": String(event_profile.get("name", current_event.get("title", "敌人"))),
			"hp": event_hp,
			"max_hp": int(event_profile.get("max_hp", event_hp)),
			"armor": event_armor,
			"max_armor": int(event_profile.get("max_armor", event_armor)),
			"speed": int(event_profile.get("speed", 8)),
			"attack": int(event_profile.get("attack", 12)),
		}
	var profile: Dictionary = DataManager.get_enemy_profile(SaveManager.selected_map, SaveManager.selected_mode)
	if not profile.is_empty():
		var configured_armor: int = int(profile.get("armor", 0))
		var configured_hp: int = int(profile.get("hp", 55))
		return {
			"name": String(profile.get("name", "敌人")),
			"hp": configured_hp,
			"max_hp": int(profile.get("max_hp", configured_hp)),
			"armor": configured_armor,
			"max_armor": int(profile.get("max_armor", configured_armor)),
			"speed": int(profile.get("speed", 8)),
			"attack": int(profile.get("attack", 12)),
		}
	return {
		"name": "敌对巡逻兵",
		"hp": 55,
		"max_hp": 55,
		"armor": 18,
		"max_armor": 18,
		"speed": 8,
		"attack": 12,
	}


func _show_battle_state(extra_text: String = "") -> void:
	_set_battle_page_visible(true)
	_refresh_battle_page(extra_text)
	_clear_battle_actions()
	if battle_player_turn:
		_add_battle_action_button("普通攻击", "基础攻击\n造成攻击力等值伤害。", _player_normal_attack)
		_add_battle_skill_button(_get_weapon_skill(), "weapon")
		_add_battle_skill_button(_get_character_active_skill(), "character_active")
		if SaveManager.get_selected_special_skill_id() != "none":
			_add_battle_skill_button(_get_selected_special_skill(), "special")
		if _has_backpack_medicine():
			_add_battle_action_button("使用药品", "消耗背包中的一件药品。", _player_use_medicine)
		_add_battle_action_button("尝试撤退", "放弃本次战斗，成功率受速度影响。", _player_escape_battle)
	else:
		_add_battle_action_button("继续", "敌人即将行动。", _enemy_turn)


func _refresh_battle_page(extra_text: String = "") -> void:
	if battle_page == null or not is_instance_valid(battle_page):
		return
	var enemy_name: String = String(battle_enemy.get("name", "敌人"))
	battle_title_label.text = "墓室遭遇战：%s" % enemy_name
	battle_phase_label.text = "第 %d 回合 · %s" % [battle_round, "我方行动" if battle_player_turn else "敌方行动"]
	battle_hint_label.text = extra_text if not extra_text.is_empty() else ("选择一个行动指令。" if battle_player_turn else "敌人正在寻找破绽。")

	var max_hp: int = max(1, int(run_stats.get("max_hp", 100)))
	var player_hp: int = clampi(int(run_stats.get("hp", 0)), 0, max_hp)
	var max_armor: int = max(1, int(run_stats.get("max_armor", 0)))
	var player_armor: int = clampi(int(run_stats.get("armor", 0)), 0, max_armor)
	var enemy_max_hp: int = max(1, int(battle_enemy.get("max_hp", battle_enemy.get("hp", 1))))
	var enemy_hp: int = clampi(int(battle_enemy.get("hp", 0)), 0, enemy_max_hp)
	var enemy_max_armor: int = max(1, int(battle_enemy.get("max_armor", battle_enemy.get("armor", 0))))
	var enemy_armor: int = clampi(int(battle_enemy.get("armor", 0)), 0, enemy_max_armor)

	battle_player_name.text = String(SaveManager.active_save.get("slot_name", "摸金者"))
	battle_enemy_name.text = enemy_name
	_set_battle_bar(battle_player_hp_bar, player_hp, max_hp)
	_set_battle_bar(battle_player_armor_bar, player_armor, max_armor)
	_set_battle_bar(battle_enemy_hp_bar, enemy_hp, enemy_max_hp)
	_set_battle_bar(battle_enemy_armor_bar, enemy_armor, enemy_max_armor)
	battle_player_stats_text.text = "血量 %d/%d\n护甲 %d/%d\n速度 %d    攻击 %d\n本局价值 %d" % [
		player_hp,
		max_hp,
		player_armor,
		int(run_stats.get("max_armor", 0)),
		int(run_stats.get("speed", 10)),
		int(run_stats.get("attack", 10)),
		_get_current_run_found_value(),
	]
	battle_enemy_stats_text.text = "血量 %d/%d\n护甲 %d/%d\n速度 %d    攻击 %d" % [
		enemy_hp,
		enemy_max_hp,
		enemy_armor,
		int(battle_enemy.get("max_armor", 0)),
		int(battle_enemy.get("speed", 0)),
		int(battle_enemy.get("attack", 0)),
	]
	_refresh_battle_log()


func _set_battle_bar(bar: ProgressBar, current_value: int, max_value: int) -> void:
	if bar == null:
		return
	bar.max_value = max(1, max_value)
	bar.value = clampi(current_value, 0, max(1, max_value))


func _clear_battle_actions() -> void:
	for child: Node in battle_action_grid.get_children():
		child.queue_free()


func _add_battle_action_button(button_text: String, description: String, callable_ref: Callable, disabled: bool = false) -> void:
	var button := Button.new()
	button.text = "%s\n%s" % [button_text, description]
	button.custom_minimum_size = Vector2(0, 72)
	button.disabled = disabled
	button.focus_mode = Control.FOCUS_NONE
	if callable_ref.is_valid() and not disabled:
		button.pressed.connect(callable_ref)
	battle_action_grid.add_child(button)


func _add_battle_disabled_button(button_text: String, description: String = "") -> void:
	_add_battle_action_button(button_text, description, Callable(), true)


func _refresh_battle_log() -> void:
	if battle_log_text == null:
		return
	var start_index: int = max(0, battle_log_entries.size() - 8)
	battle_log_text.text = "\n".join(battle_log_entries.slice(start_index))


func _player_normal_attack() -> void:
	_player_attack_enemy(int(run_stats.get("attack", 10)), "普通攻击")


func _add_battle_skill_button(skill: Dictionary, skill_id: String) -> void:
	if skill.is_empty():
		_add_battle_disabled_button("%s：待配置" % _skill_fallback_name(skill_id), "等待后续内容文档填充。")
		return
	var skill_name: String = String(skill.get("name", _skill_fallback_name(skill_id)))
	if not _can_use_battle_skill(skill, skill_id):
		var reason: String = _battle_skill_unavailable_reason(skill, skill_id)
		_add_battle_disabled_button("%s（%s）" % [skill_name, reason], _battle_skill_description(skill))
		return
	var callable_ref: Callable = _player_weapon_skill
	if skill_id == "character_active":
		callable_ref = _player_active_skill
	elif skill_id == "special":
		callable_ref = _player_special_skill
	_add_battle_action_button(skill_name, _battle_skill_description(skill), callable_ref)


func _battle_skill_description(skill: Dictionary) -> String:
	var description: String = String(skill.get("description", "")).strip_edges()
	if description.is_empty():
		description = "技能效果待配置。"
	var cooldown: int = int(skill.get("cooldown", 0))
	var uses: int = int(skill.get("uses_per_battle", 1))
	if cooldown > 0 or uses > 0:
		description += "\n"
		if uses > 0:
			description += "次数 %d  " % uses
		if cooldown > 0:
			description += "冷却 %d 回合" % cooldown
	return description


func _get_weapon_skill() -> Dictionary:
	var weapon: Dictionary = SaveManager.get_equipment_item("weapon")
	if weapon.is_empty():
		return {}
	var skill_variant: Variant = weapon.get("skill", {})
	if skill_variant is Dictionary and not (skill_variant as Dictionary).is_empty():
		return (skill_variant as Dictionary).duplicate(true)
	var skill_damage: int = int(weapon.get("skill_damage", 0))
	if skill_damage > 0:
		return {
			"name": "武器技能",
			"description": "旧版武器伤害接口。",
			"uses_per_battle": 999,
			"cooldown": 0,
			"effects": [{"type": "damage", "value": skill_damage, "scale_attack": true}]
		}
	return {}


func _get_character_active_skill() -> Dictionary:
	var character: Dictionary = DataManager.get_character(_get_active_character_id())
	var skill_variant: Variant = character.get("active_skill", {})
	if skill_variant is Dictionary:
		return (skill_variant as Dictionary).duplicate(true)
	return {}


func _get_character_passive_skill() -> Dictionary:
	var character: Dictionary = DataManager.get_character(_get_active_character_id())
	var skill_variant: Variant = character.get("passive_skill", {})
	if skill_variant is Dictionary:
		return (skill_variant as Dictionary).duplicate(true)
	return {}


func _get_selected_special_skill() -> Dictionary:
	var skill_id: String = SaveManager.get_selected_special_skill_id()
	if skill_id == "none" or skill_id.is_empty():
		return {}
	return DataManager.get_special_skill(skill_id)


func _apply_battle_start_passives() -> void:
	var passive_skill: Dictionary = _get_character_passive_skill()
	if passive_skill.is_empty():
		return
	if _read_skill_effects(passive_skill).is_empty():
		return
	var timing: String = String(passive_skill.get("timing", "battle_start"))
	if timing != "battle_start":
		return
	var messages: Array[String] = _apply_skill_effects(passive_skill, String(passive_skill.get("name", "角色被动技能")))
	if not messages.is_empty():
		_append_log("角色被动生效：%s" % " ".join(messages))


func _execute_player_skill(skill: Dictionary, skill_id: String) -> void:
	if skill.is_empty():
		_show_battle_state("%s接口已预留，具体效果待配置。" % _skill_fallback_name(skill_id))
		return
	if _read_skill_effects(skill).is_empty():
		_show_battle_state("%s尚未配置具体效果。" % String(skill.get("name", _skill_fallback_name(skill_id))))
		return
	if not _can_use_battle_skill(skill, skill_id):
		_show_battle_state("%s暂时无法使用：%s。" % [String(skill.get("name", _skill_fallback_name(skill_id))), _battle_skill_unavailable_reason(skill, skill_id)])
		return
	_register_battle_skill_use(skill, skill_id)
	if skill_id == "character_active":
		active_skill_used = true
	var messages: Array[String] = _apply_skill_effects(skill, String(skill.get("name", _skill_fallback_name(skill_id))))
	_tick_battle_skill_cooldowns()
	_refresh_player_stats()
	if int(battle_enemy.get("hp", 1)) <= 0:
		_finish_battle(true, "敌人被击倒。")
		return
	battle_player_turn = false
	_show_battle_state("%s 敌人准备反击。" % " ".join(messages))


func _apply_skill_effects(skill: Dictionary, action_name: String) -> Array[String]:
	var messages: Array[String] = []
	var effects: Array = _read_skill_effects(skill)
	if effects.is_empty():
		messages.append("%s没有配置效果。" % action_name)
		_append_log("第 %d 回合：%s" % [battle_round, messages[0]])
		return messages
	for effect_variant: Variant in effects:
		if not effect_variant is Dictionary:
			continue
		var effect: Dictionary = effect_variant as Dictionary
		var effect_type: String = String(effect.get("type", ""))
		var value: int = int(effect.get("value", 0))
		match effect_type:
			"damage":
				var damage: int = value
				if bool(effect.get("scale_attack", false)):
					damage += int(run_stats.get("attack", 10))
				_apply_damage_to_enemy(damage)
				messages.append("%s造成 %d 伤害。" % [action_name, damage])
			"true_damage":
				battle_enemy["hp"] = max(0, int(battle_enemy.get("hp", 0)) - value)
				messages.append("%s造成 %d 真实伤害。" % [action_name, value])
			"heal":
				_heal_player(value)
				messages.append("%s恢复 %d 血量。" % [action_name, value])
			"armor":
				run_stats["armor"] = min(int(run_stats.get("max_armor", 0)), int(run_stats.get("armor", 0)) + value)
				messages.append("%s恢复 %d 护甲。" % [action_name, value])
			"enemy_armor_damage":
				battle_enemy["armor"] = max(0, int(battle_enemy.get("armor", 0)) - value)
				messages.append("%s削减敌人 %d 护甲。" % [action_name, value])
			"buff":
				var stat_name: String = String(effect.get("stat", ""))
				if not stat_name.is_empty():
					run_stats[stat_name] = int(run_stats.get(stat_name, 0)) + value
					messages.append("%s使%s %+d。" % [action_name, _stat_display_name(stat_name), value])
			"enemy_debuff":
				var enemy_stat: String = String(effect.get("stat", ""))
				if not enemy_stat.is_empty():
					battle_enemy[enemy_stat] = int(battle_enemy.get(enemy_stat, 0)) + value
					messages.append("%s使敌人%s %+d。" % [action_name, _stat_display_name(enemy_stat), value])
			_:
				messages.append("%s触发未识别效果：%s。" % [action_name, effect_type])
	var log_text: String = " ".join(messages)
	_append_log("第 %d 回合：%s 敌人剩余血量 %d，护甲 %d；你剩余血量 %d，护甲 %d。" % [
		battle_round,
		log_text,
		int(battle_enemy.get("hp", 0)),
		int(battle_enemy.get("armor", 0)),
		int(run_stats.get("hp", 0)),
		int(run_stats.get("armor", 0)),
	])
	return messages


func _apply_damage_to_enemy(damage: int) -> void:
	var enemy_state: Dictionary = _apply_damage(
		int(battle_enemy.get("hp", 0)),
		int(battle_enemy.get("armor", 0)),
		damage,
		int(battle_enemy.get("max_armor", battle_enemy.get("armor", 0)))
	)
	battle_enemy["hp"] = int(enemy_state["hp"])
	battle_enemy["armor"] = int(enemy_state["armor"])
	_flash_current_enemy(0.10, 0.44)
	_shake_camera(1.8, 0.07)


func _read_skill_effects(skill: Dictionary) -> Array:
	var effects_variant: Variant = skill.get("effects", [])
	if effects_variant is Array:
		return effects_variant as Array
	return []


func _can_use_battle_skill(skill: Dictionary, skill_id: String) -> bool:
	if skill_id == "character_active" and active_skill_used:
		return false
	var uses_per_battle: int = int(skill.get("uses_per_battle", 1))
	if uses_per_battle > 0 and int(battle_skill_uses.get(skill_id, 0)) >= uses_per_battle:
		return false
	return int(battle_skill_cooldowns.get(skill_id, 0)) <= 0


func _battle_skill_unavailable_reason(skill: Dictionary, skill_id: String) -> String:
	if skill_id == "character_active" and active_skill_used:
		return "本战斗已使用"
	var cooldown_left: int = int(battle_skill_cooldowns.get(skill_id, 0))
	if cooldown_left > 0:
		return "冷却%d回合" % cooldown_left
	var uses_per_battle: int = int(skill.get("uses_per_battle", 1))
	if uses_per_battle > 0 and int(battle_skill_uses.get(skill_id, 0)) >= uses_per_battle:
		return "次数用尽"
	return "不可用"


func _register_battle_skill_use(skill: Dictionary, skill_id: String) -> void:
	battle_skill_uses[skill_id] = int(battle_skill_uses.get(skill_id, 0)) + 1
	var cooldown: int = int(skill.get("cooldown", 0))
	if cooldown > 0:
		battle_skill_cooldowns[skill_id] = cooldown + 1


func _tick_battle_skill_cooldowns() -> void:
	for key: Variant in battle_skill_cooldowns.keys():
		var skill_id: String = String(key)
		battle_skill_cooldowns[skill_id] = max(0, int(battle_skill_cooldowns[skill_id]) - 1)


func _skill_fallback_name(skill_id: String) -> String:
	match skill_id:
		"weapon":
			return "武器技能"
		"character_active":
			return "角色主动技能"
		"character_passive":
			return "角色被动技能"
		"special":
			return "特殊技能"
		_:
			return "技能"


func _stat_display_name(stat_name: String) -> String:
	match stat_name:
		"hp":
			return "血量"
		"armor":
			return "护甲"
		"speed":
			return "速度"
		"attack":
			return "攻击"
		_:
			return stat_name


func _player_weapon_skill() -> void:
	_execute_player_skill(_get_weapon_skill(), "weapon")


func _player_active_skill() -> void:
	_execute_player_skill(_get_character_active_skill(), "character_active")


func _player_special_skill() -> void:
	_execute_player_skill(_get_selected_special_skill(), "special")


func _player_use_medicine() -> void:
	var medicine: Dictionary = _take_first_backpack_medicine()
	if medicine.is_empty():
		_show_battle_state("背包里没有可用药品。")
		return

	var heal_amount: int = int(medicine.get("heal", 30))
	_heal_player(heal_amount)
	_refresh_carry_stats()
	_append_log("第 %d 回合：使用 %s，恢复 %d 点血量。" % [
		battle_round,
		String(medicine.get("name", "药品")),
		heal_amount,
	])
	_tick_battle_skill_cooldowns()
	battle_player_turn = false
	_show_battle_state("你使用药品稳住状态，敌人准备反击。")


func _player_attack_enemy(damage: int, action_name: String) -> void:
	var enemy_state: Dictionary = _apply_damage(
		int(battle_enemy.get("hp", 0)),
		int(battle_enemy.get("armor", 0)),
		damage,
		int(battle_enemy.get("max_armor", battle_enemy.get("armor", 0)))
	)
	battle_enemy["hp"] = int(enemy_state["hp"])
	battle_enemy["armor"] = int(enemy_state["armor"])
	_flash_current_enemy(0.10, 0.44)
	_shake_camera(1.8, 0.07)
	var message: String = "%s造成 %d 伤害。" % [action_name, damage]
	_append_log("第 %d 回合：%s 敌人剩余血量 %d，护甲 %d。" % [
		battle_round,
		message,
		int(battle_enemy.get("hp", 0)),
		int(battle_enemy.get("armor", 0)),
	])
	if int(battle_enemy.get("hp", 0)) <= 0:
		_finish_battle(true, "敌人被击倒。")
		return
	_tick_battle_skill_cooldowns()
	battle_player_turn = false
	_show_battle_state("%s 敌人准备反击。" % message)


func _enemy_turn() -> void:
	if battle_enemy.is_empty():
		return
	var damage: int = int(battle_enemy.get("attack", 10))
	var player_state: Dictionary = _apply_damage(
		int(run_stats.get("hp", 100)),
		int(run_stats.get("armor", 0)),
		damage,
		int(run_stats.get("max_armor", run_stats.get("armor", 0)))
	)
	run_stats["hp"] = int(player_state["hp"])
	run_stats["armor"] = int(player_state["armor"])
	_refresh_player_stats()
	if player != null and player.has_method("flash_hit"):
		player.call("flash_hit", 0.08)
	_shake_camera(2.2, 0.08)
	_append_log("第 %d 回合：敌人造成 %d 伤害，你剩余血量 %d，护甲 %d。" % [
		battle_round,
		damage,
		int(run_stats.get("hp", 0)),
		int(run_stats.get("armor", 0)),
	])
	if int(run_stats.get("hp", 0)) <= 0:
		_finish_battle(false, "你被敌人击倒。")
		return
	battle_round += 1
	battle_player_turn = true
	_show_battle_state("敌人行动结束，轮到你行动。")


func _player_escape_battle() -> void:
	var escape_chance: float = 0.45 + max(0.0, float(int(run_stats.get("speed", 10)) - int(battle_enemy.get("speed", 8))) * 0.04)
	if randf() <= min(0.85, escape_chance):
		battle_enemy = {}
		battle_round = 0
		_resolve_enemy_retreat()
		return
	_append_log("撤退失败，敌人抓住机会攻击。")
	battle_player_turn = false
	_enemy_turn()


func _finish_battle(win: bool, message: String) -> void:
	battle_enemy = {}
	battle_round = 0
	_set_battle_page_visible(false)
	if win:
		var reward_message: String = _grant_enemy_reward()
		SaveManager.level_up()
		_finish_event("%s 你成功击退敌人，等级提升。%s" % [message, reward_message], true, false)
	else:
		run_finished = true
		var settled: Dictionary = _settle_run_failure()
		_release_event_source(false, true)
		_show_settlement("撤离失败", _build_failure_settlement_text(settled, message))


func _flash_current_enemy(duration: float = 0.10, boost: float = 0.42) -> void:
	var source: Node = _get_current_event_source()
	if source == null or not source.is_in_group("raid_enemy"):
		return
	if source.has_method("flash_hit"):
		source.call("flash_hit", duration, boost)
	elif source.has_method("flash_contact"):
		source.call("flash_contact")


func _generate_loot_items() -> Array[Dictionary]:
	var pool: Array[Dictionary] = DataManager.get_loot_pool("search_loot")
	if pool.is_empty():
		return []
	var container_profile: Dictionary = _get_current_loot_container_profile(current_event)
	var min_count: int = max(1, int(container_profile.get("search_count_min", loot_rules.get("search_count_min", 2))))
	var max_count: int = max(min_count, int(container_profile.get("search_count_max", loot_rules.get("search_count_max", 4))))
	var count: int = min_count + randi() % (max_count - min_count + 1)
	var result: Array[Dictionary] = []
	for i: int in range(count):
		var item_template: Dictionary = {}
		if i == 0 and String(container_profile.get("guaranteed_quality", "")).strip_edges() != "":
			item_template = _pick_loot_at_least_quality(pool, String(container_profile.get("guaranteed_quality", "紫")))
		else:
			item_template = _pick_loot_from_pool(pool, int(container_profile.get("search_roll_bonus", 0)))
		var item: Dictionary = _prepare_loot_item(item_template.duplicate(true))
		item["identified"] = false
		result.append(item)
	result.sort_custom(_sort_run_items_larger_first)
	_normalize_run_container_positions(result, loot_grid_size)
	return _get_placed_run_items(result)


func _prepare_loot_item(item: Dictionary) -> Dictionary:
	if not item.has("id") or String(item.get("id", "")).is_empty():
		item["id"] = "loot_%d_%d" % [int(Time.get_unix_time_from_system()), randi()]
	var quality: String = String(item.get("quality", "白"))
	item["quality_color"] = String(item.get("quality_color", SaveManager.QUALITY_COLORS.get(quality, SaveManager.QUALITY_COLORS["白"])))
	_apply_item_size_fields(item)
	if not item.has("value") and item.has("price"):
		item["value"] = int(item.get("price", 0))
	if not item.has("sell_value"):
		item["sell_value"] = int(item.get("value", item.get("price", 0)))
	return item


func _grant_enemy_reward() -> String:
	var reward: Dictionary = _generate_enemy_reward()
	reward["run_found"] = true
	var target_name: String = ""
	if _add_run_item_to_container(reward, "backpack"):
		target_name = "背包"
	elif _add_run_item_to_container(reward, "insurance"):
		target_name = "保险"

	if target_name.is_empty():
		var lost_message: String = "敌人掉落了%s，但背包和保险都放不下。" % String(reward.get("name", "战利品"))
		_append_log(lost_message)
		return lost_message

	_refresh_carry_stats()
	var message: String = "获得战利品：%s，已放入%s。" % [String(reward.get("name", "战利品")), target_name]
	_append_log(message)
	return message


func _generate_enemy_reward() -> Dictionary:
	var reward_pool: Array[Dictionary] = DataManager.get_loot_pool("enemy_rewards")
	if reward_pool.is_empty():
		return {"name": "战利品模板", "category": "收集品", "quality": "白", "price": 0, "size": [1, 1]}
	var roll: int = randi() % 100 + int(loot_rules.get("enemy_reward_roll_bonus", 0))
	return _pick_loot_by_quality_roll(reward_pool, roll)


func _get_current_loot_container_profile(event_data: Dictionary) -> Dictionary:
	var container_name: String = String(event_data.get("loot_container", event_data.get("container", ""))).strip_edges()
	if container_name.is_empty():
		return DataManager.get_default_loot_container()
	var profile: Dictionary = DataManager.get_loot_container(container_name)
	if profile.is_empty():
		return DataManager.get_default_loot_container()
	return profile


func _pick_loot_from_pool(pool: Array[Dictionary], extra_roll_bonus: int = 0) -> Dictionary:
	if pool.is_empty():
		return {}
	var roll: int = randi() % 100 + int(loot_rules.get("search_roll_bonus", 0)) + extra_roll_bonus
	return _pick_loot_by_quality_roll(pool, roll)


func _pick_loot_at_least_quality(pool: Array[Dictionary], minimum_quality: String) -> Dictionary:
	var quality_order: Array[String] = ["白", "绿", "蓝", "紫", "金", "红"]
	var minimum_index: int = max(0, quality_order.find(minimum_quality))
	var candidates: Array[Dictionary] = []
	for item: Dictionary in pool:
		var item_index: int = quality_order.find(String(item.get("quality", "白")))
		if item_index >= minimum_index:
			candidates.append(item)
	if candidates.is_empty():
		return _pick_loot_from_pool(pool)
	return candidates[randi() % candidates.size()].duplicate(true)


func _pick_loot_by_quality_roll(pool: Array[Dictionary], roll: int) -> Dictionary:
	var quality_order: Array[String] = ["白", "绿", "蓝", "紫", "金", "红"]
	var target_quality: String = "白"
	if roll >= 98:
		target_quality = "红"
	elif roll >= 92:
		target_quality = "金"
	elif roll >= 82:
		target_quality = "紫"
	elif roll >= 62:
		target_quality = "蓝"
	elif roll >= 35:
		target_quality = "绿"

	var target_index: int = quality_order.find(target_quality)
	for quality_index: int in range(target_index, -1, -1):
		var candidates: Array[Dictionary] = _filter_loot_by_quality(pool, quality_order[quality_index])
		if not candidates.is_empty():
			return candidates[randi() % candidates.size()].duplicate(true)

	for quality_index: int in range(target_index + 1, quality_order.size()):
		var candidates: Array[Dictionary] = _filter_loot_by_quality(pool, quality_order[quality_index])
		if not candidates.is_empty():
			return candidates[randi() % candidates.size()].duplicate(true)

	return pool[randi() % pool.size()].duplicate(true)


func _filter_loot_by_quality(pool: Array[Dictionary], quality: String) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for item: Dictionary in pool:
		if String(item.get("quality", "白")) == quality:
			result.append(item)
	return result


func _show_loot_state(extra_text: String = "") -> void:
	popup_panel.visible = false
	loot_grid.visible = false
	_set_search_page_visible(true)
	search_panel_mode = "search"
	search_right_panel.visible = true
	var container_profile: Dictionary = _get_current_loot_container_profile(current_event)
	var container_name: String = String(container_profile.get("name", current_event.get("loot_container", current_event.get("title", "物资点"))))
	search_title.text = "搜索：%s" % container_name
	_update_search_container_icon(container_name, true)
	var lines: Array[String] = []
	if not extra_text.is_empty():
		lines.append(extra_text)
		lines.append("")
	lines.append("操作：鉴定完成后，可把右侧物资拖入中间背包或左侧保险；背包物品可拖到下方丢弃区。")
	lines.append("")

	for index: int in range(loot_items.size()):
		var item: Dictionary = loot_items[index]
		var size: Array = _read_item_size_array(item.get("size", [1, 1]))
		if bool(item.get("identified", false)):
			lines.append("%d. %s品质  %s  %sx%s  价值 %d" % [
				index + 1,
				String(item.get("quality", "白")),
				String(item.get("name", "未知物品")),
				size[0],
				size[1],
				int(item.get("price", 0)),
			])
		elif bool(item.get("identifying", false)):
			lines.append("%d. 正在鉴定黑色轮廓  体量：%sx%s" % [index + 1, size[0], size[1]])
		else:
			lines.append("%d. 黑色轮廓  体量：%sx%s" % [index + 1, size[0], size[1]])

	search_status.text = "\n".join(lines)
	search_loot_grid.set_items(loot_items)
	_refresh_search_panel()


func _identify_next_loot() -> void:
	if identifying_loot:
		return
	for index: int in range(loot_items.size()):
		if not bool(loot_items[index].get("identified", false)):
			await _begin_identify_loot(index, loot_identify_token)
			return
	_show_loot_state("所有物品都已经鉴定完成。")


func _identify_loot_sequence(token: int) -> void:
	while token == loot_identify_token and _has_unidentified_loot():
		if token != loot_identify_token:
			return
		var target_index: int = _find_first_unidentified_loot_index()
		if target_index < 0:
			break
		await _begin_identify_loot(target_index, token)
	if token == loot_identify_token:
		_show_loot_state("容器内所有物资已经鉴定完成。")


func _on_loot_grid_item_selected(item: Dictionary) -> void:
	if identifying_loot:
		return
	var item_id: String = String(item.get("id", ""))
	if item_id.is_empty():
		return
	if bool(item.get("identified", false)):
		_show_loot_state("已鉴定：%s。可拖到右侧背包或保险。" % String(item.get("name", "物品")))
		return
	for index: int in range(loot_items.size()):
		if String(loot_items[index].get("id", "")) == item_id:
			await _begin_identify_loot(index, loot_identify_token)
			return


func _begin_identify_loot(index: int, token: int = -1) -> void:
	if index < 0 or index >= loot_items.size():
		return
	if token < 0:
		token = loot_identify_token
	identifying_loot = true
	var item: Dictionary = loot_items[index]
	var identify_time: float = _get_identify_time(item)
	loot_items[index]["identifying"] = true
	loot_items[index]["identify_started_at"] = Time.get_ticks_msec() / 1000.0
	loot_items[index]["identify_duration"] = identify_time
	loot_items[index]["identify_rotations"] = identify_time
	_show_loot_state("正在鉴定：未知 %dx%d，预计 %.1f 秒。" % [_get_item_w(item), _get_item_h(item), identify_time])
	await get_tree().create_timer(identify_time).timeout
	if token != loot_identify_token:
		identifying_loot = false
		return
	if index >= loot_items.size():
		identifying_loot = false
		_show_loot_state("鉴定目标已经被移除。")
		return
	loot_items[index]["identifying"] = false
	loot_items[index].erase("identify_started_at")
	loot_items[index].erase("identify_duration")
	loot_items[index].erase("identify_rotations")
	loot_items[index]["identified"] = true
	identifying_loot = false
	_save_loot_items_to_source()
	var identified_item: Dictionary = loot_items[index]
	_show_loot_state("鉴定完成：%s品质 %s。" % [String(identified_item.get("quality", "白")), String(identified_item.get("name", "物品"))])


func _get_identify_time(item: Dictionary) -> float:
	var quality: String = String(item.get("quality", "白"))
	match quality:
		"白", "绿":
			return 0.5
		"蓝":
			return 1.0
		"紫":
			return 1.5
		"金":
			return 2.0
		"红":
			return 3.0
		_:
			return 0.5


func _on_loot_grid_item_dropped(item: Dictionary, global_position: Vector2) -> void:
	var item_id: String = String(item.get("id", ""))
	if item_id.is_empty():
		return
	if not bool(item.get("identified", false)):
		_show_hint("黑色轮廓还不能放入背包，请等待鉴定完成。")
		return
	var target_loot_grid: WarehouseGrid = _get_target_loot_grid(global_position)
	if target_loot_grid != null:
		var target_cell: Vector2i = target_loot_grid.get_cell_at_global(global_position)
		if _move_loot_item_inside_container(item_id, target_cell.x, target_cell.y):
			_show_loot_state("已调整物资点内物品位置。")
		else:
			_show_hint("目标位置放不下。")
		return
	var container_name: String = ""
	if _get_target_backpack_grid(global_position) != null:
		container_name = "backpack"
	elif _get_target_insurance_grid(global_position) != null:
		container_name = "insurance"
	else:
		_show_hint("请把物品拖到中间背包或左侧保险格子。")
		return
	_take_loot_item_to_container(item_id, container_name)


func _take_identified_to_backpack() -> void:
	_take_identified_to_container("backpack")


func _take_identified_to_insurance() -> void:
	_take_identified_to_container("insurance")


func _take_identified_to_container(container_name: String) -> void:
	var taken_count: int = 0
	var failed_count: int = 0
	var remaining: Array[Dictionary] = []
	for item: Dictionary in loot_items:
		if bool(item.get("identified", false)):
			item["run_found"] = true
			if _add_run_item_to_container(item, container_name):
				taken_count += 1
			else:
				failed_count += 1
				remaining.append(item)
		else:
			remaining.append(item)

	loot_items = remaining
	_save_loot_items_to_source()
	_refresh_carry_stats()
	var target_name: String = "背包" if container_name == "backpack" else "保险"
	var message: String = "已放入%s %d 件物品。" % [target_name, taken_count]
	if failed_count > 0:
		message += " %s空间不足，%d 件未能放入。" % [target_name, failed_count]
	if loot_items.is_empty():
		_show_loot_state("%s 容器已空，可返回。" % message)
	else:
		_show_loot_state(message)


func _take_loot_item_to_container(item_id: String, container_name: String) -> void:
	for index: int in range(loot_items.size()):
		var item: Dictionary = loot_items[index]
		if String(item.get("id", "")) != item_id:
			continue
		if not bool(item.get("identified", false)):
			_show_hint("未鉴定物品不能放入背包。")
			return
		var target_name: String = "背包" if container_name == "backpack" else "保险"
		item["run_found"] = true
		if not _add_run_item_to_container(item, container_name):
			_show_hint("%s空间不足。" % target_name)
			return
		var item_name: String = String(item.get("name", "物品"))
		loot_items.remove_at(index)
		_save_loot_items_to_source()
		_refresh_carry_stats()
		if loot_items.is_empty():
			_show_loot_state("已将 %s 放入%s，容器已空，可返回。" % [item_name, target_name])
		else:
			_show_loot_state("已将 %s 放入%s。" % [item_name, target_name])
		return
	_show_hint("物品不存在或已经被拿走。")


func _move_loot_item_inside_container(item_id: String, grid_x: int, grid_y: int) -> bool:
	var moved: bool = _move_run_item_inside_container(loot_items, item_id, grid_x, grid_y, loot_grid_size)
	if moved:
		_save_loot_items_to_source()
	return moved


func _move_run_item_to_loot_container(item_id: String, source_container_name: String, grid_x: int, grid_y: int) -> bool:
	if not search_panel.visible or search_panel_mode != "search":
		return false
	var source_items: Array[Dictionary] = run_insurance_items if source_container_name == "保险" else run_backpack_items
	for index: int in range(source_items.size()):
		var item: Dictionary = source_items[index]
		if String(item.get("id", "")) != item_id:
			continue
		var item_w: int = _get_item_w(item)
		var item_h: int = _get_item_h(item)
		if not _can_place_run_item(loot_items, grid_x, grid_y, item_w, item_h, loot_grid_size):
			return false
		var moved_item: Dictionary = item.duplicate(true)
		moved_item["x"] = grid_x
		moved_item["y"] = grid_y
		moved_item["w"] = item_w
		moved_item["h"] = item_h
		moved_item["identified"] = true
		moved_item.erase("run_found")
		source_items.remove_at(index)
		loot_items.append(moved_item)
		_save_loot_items_to_source()
		_show_loot_state("已将 %s 放回物资点。" % String(moved_item.get("name", "物品")))
		return true
	return false


func _get_current_event_source() -> Node:
	if not current_event.has("source"):
		return null
	var source: Node = current_event["source"]
	if source == null or not is_instance_valid(source):
		return null
	return source


func _save_loot_items_to_source() -> void:
	var source: Node = _get_current_event_source()
	if source == null:
		return
	if source.has_method("set_searched"):
		source.call("set_searched", true)
	else:
		source.set("searched", true)
	source.set("stored_loot_items", _duplicate_item_array(loot_items))


func _duplicate_item_array(items_value: Variant) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	if not items_value is Array:
		return result
	for item_value: Variant in items_value as Array:
		if item_value is Dictionary:
			result.append((item_value as Dictionary).duplicate(true))
	return result


func _refresh_search_panel() -> void:
	if search_panel == null or not search_panel.visible:
		return
	search_backpack_grid.set_items(run_backpack_items)
	search_insurance_grid.set_items(run_insurance_items)
	if search_panel_mode == "search":
		search_loot_grid.set_items(loot_items)
	search_run_value.text = "价值：%d" % _get_current_run_found_value()
	search_equipment_info.text = _build_search_equipment_text()


func _update_search_container_icon(container_name: String, opened: bool = false) -> void:
	if search_container_icon == null:
		return
	search_container_icon.custom_minimum_size = Vector2(72.0, 72.0)
	search_container_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	search_container_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	search_container_icon.clip_contents = true
	var texture: Texture2D = CONTAINER_ICON_REGISTRY.get_icon(container_name, opened)
	search_container_icon.texture = texture
	search_container_icon.visible = texture != null


func _build_search_equipment_text() -> String:
	var weapon: Dictionary = SaveManager.get_equipment_item("weapon")
	var armor: Dictionary = SaveManager.get_equipment_item("armor")
	var accessory: Dictionary = SaveManager.get_equipment_item("accessory")
	var backpack: Dictionary = SaveManager.get_equipment_item("backpack")
	var safe: Dictionary = SaveManager.get_equipment_item("safe")
	var total_seconds: int = int(ceil(run_time_left))
	var minutes: int = total_seconds / 60
	var seconds: int = total_seconds % 60
	var lines: Array[String] = [
		"[b]本局状态[/b]",
		"地图：%s" % SaveManager.selected_map,
		"模式：%s" % SaveManager.selected_mode,
		"剩余时间：%02d:%02d" % [minutes, seconds],
		"血量：%d/%d" % [int(run_stats.get("hp", 100)), int(run_stats.get("max_hp", 100))],
		"护甲：%d/%d" % [int(run_stats.get("armor", 0)), int(run_stats.get("max_armor", 0))],
		"速度：%d    攻击：%d" % [int(run_stats.get("speed", 10)), int(run_stats.get("attack", 10))],
		"背包：%d/%d    保险：%d/%d" % [
			_get_items_area(run_backpack_items),
			backpack_capacity,
			_get_items_area(run_insurance_items),
			insurance_capacity,
		],
		"钥匙卡包：%d/%d" % [_get_items_area(run_keycase_items), SaveManager.get_keycase_capacity()],
		"当局价值：%d" % _get_current_run_found_value(),
		"",
		"[b]本局携带[/b]",
		"武器：%s" % _equipment_name_or_empty(weapon),
		"盔甲：%s" % _equipment_name_or_empty(armor),
		"饰品：%s" % _equipment_name_or_empty(accessory),
		"背包：%s（%d 格）" % [_equipment_name_or_empty(backpack), backpack_capacity],
		"保险：%s（%d 格）" % [_equipment_name_or_empty(safe), insurance_capacity],
	]
	return "\n".join(lines)


func _equipment_name_or_empty(item: Dictionary) -> String:
	if item.is_empty():
		return "未携带"
	return String(item.get("name", "未命名装备"))


func _leave_loot_search() -> void:
	if search_panel_mode == "inventory":
		_close_inventory_panel()
		return
	loot_identify_token += 1
	identifying_loot = false
	_save_loot_items_to_source()
	loot_grid.visible = false
	_set_search_page_visible(false)
	search_panel_mode = ""
	search_right_panel.visible = true
	_finish_event("你结束搜索，离开容器。", false, true)


func _has_unidentified_loot() -> bool:
	for item: Dictionary in loot_items:
		if not bool(item.get("identified", false)):
			return true
	return false


func _find_first_unidentified_loot_index() -> int:
	for index: int in range(loot_items.size()):
		if not bool(loot_items[index].get("identified", false)):
			return index
	return -1


func _has_identified_loot() -> bool:
	for item: Dictionary in loot_items:
		if bool(item.get("identified", false)):
			return true
	return false


func _get_current_run_found_value() -> int:
	return _get_run_found_value(run_backpack_items) + _get_run_found_value(run_insurance_items)


func _get_run_found_value(items: Array[Dictionary]) -> int:
	var total: int = 0
	for item: Dictionary in items:
		if bool(item.get("run_found", false)):
			total += int(item.get("value", item.get("price", 0)))
	return total


func _has_backpack_medicine() -> bool:
	for item: Dictionary in run_backpack_items:
		if String(item.get("category", "")) == "药品":
			return true
	return false


func _take_first_backpack_medicine() -> Dictionary:
	for index: int in range(run_backpack_items.size()):
		var item: Dictionary = run_backpack_items[index]
		if String(item.get("category", "")) == "药品":
			run_backpack_items.remove_at(index)
			return item
	return {}


func _heal_player(amount: int) -> void:
	var max_hp: int = int(run_stats.get("max_hp", run_stats.get("hp", 100)))
	run_stats["hp"] = min(max_hp, int(run_stats.get("hp", 0)) + amount)
	_refresh_player_stats()


func _read_item_size_array(size_value: Variant) -> Array:
	if size_value is Array and size_value.size() >= 2:
		return [int(size_value[0]), int(size_value[1])]
	if size_value is Vector2i:
		return [int(size_value.x), int(size_value.y)]
	if size_value is Vector2:
		return [int(size_value.x), int(size_value.y)]
	return [1, 1]


func _apply_damage(hp: int, armor: int, damage: int, max_armor: int = 0) -> Dictionary:
	var remaining_damage: int = damage
	if armor > 0 and max_armor > 0:
		var durability_ratio: float = float(armor) / float(max_armor)
		var armor_share: float = 0.2
		if durability_ratio >= 0.75:
			armor_share = 0.8
		elif durability_ratio >= 0.4:
			armor_share = 0.5
		var absorbed: int = min(armor, int(ceil(float(damage) * armor_share)))
		armor -= absorbed
		remaining_damage -= absorbed
	hp -= max(0, remaining_damage)
	return {
		"hp": max(0, hp),
		"armor": max(0, armor),
	}


func _clear_popup_buttons() -> void:
	for child: Node in popup_buttons.get_children():
		child.queue_free()


func _get_run_time_limit() -> int:
	var configured_limits: Dictionary = DataManager.get_setting_dictionary("run_time_limits")
	if configured_limits.has(SaveManager.selected_mode):
		return int(configured_limits[SaveManager.selected_mode])
	match SaveManager.selected_mode:
		"秘陵":
			return 240
		"天陵":
			return 180
		_:
			return 300


func _refresh_timer_label() -> void:
	var total_seconds: int = int(ceil(run_time_left))
	var minutes: int = total_seconds / 60
	var seconds: int = total_seconds % 60
	timer_label.text = "剩余 %02d:%02d" % [minutes, seconds]
	if search_panel != null and search_panel.visible:
		_refresh_search_panel()


func _fail_run_by_timeout() -> void:
	if run_finished:
		return
	run_finished = true
	player.set_physics_process(false)
	var settled: Dictionary = _settle_run_failure()
	_append_log("行动时间耗尽，撤离失败。")
	_show_settlement("行动超时", _build_failure_settlement_text(settled, "行动时间耗尽，撤离失败。"))


func _add_run_item_to_container(item: Dictionary, container_name: String) -> bool:
	if container_name == "insurance":
		var insurance_item: Dictionary = item.duplicate(true)
		var insurance_position: Vector2i = _find_run_container_space(run_insurance_items, insurance_grid_size, _get_item_w(insurance_item), _get_item_h(insurance_item))
		if insurance_position.x < 0:
			return false
		insurance_item["x"] = insurance_position.x
		insurance_item["y"] = insurance_position.y
		_apply_item_size_fields(insurance_item)
		run_insurance_items.append(insurance_item)
		return true

	var backpack_item: Dictionary = item.duplicate(true)
	var backpack_position: Vector2i = _find_run_container_space(run_backpack_items, backpack_grid_size, _get_item_w(backpack_item), _get_item_h(backpack_item))
	if backpack_position.x < 0:
		return false
	backpack_item["x"] = backpack_position.x
	backpack_item["y"] = backpack_position.y
	_apply_item_size_fields(backpack_item)
	run_backpack_items.append(backpack_item)
	return true


func _settle_run_success() -> Dictionary:
	_persist_armor_durability(true)
	var stored_count: int = 0
	var failed_count: int = 0
	var stored_names: Array[String] = []
	for item: Dictionary in run_insurance_items:
		var added_count: int = SaveManager.add_inventory_item(String(item.get("name", "物品")), 1, item)
		if added_count > 0:
			stored_count += 1
			stored_names.append(String(item.get("name", "物品")))
		else:
			failed_count += 1
	for item: Dictionary in run_backpack_items:
		var added_count: int = SaveManager.add_inventory_item(String(item.get("name", "物品")), 1, item)
		if added_count > 0:
			stored_count += 1
			stored_names.append(String(item.get("name", "物品")))
		else:
			failed_count += 1
	run_insurance_items = []
	run_backpack_items = []
	_refresh_carry_stats()
	return {"stored": stored_count, "failed": failed_count, "stored_names": stored_names}


func _settle_run_failure() -> Dictionary:
	_persist_armor_durability(false)
	var stored_count: int = 0
	var failed_count: int = 0
	var stored_names: Array[String] = []
	var lost_names: Array[String] = []
	for item: Dictionary in run_insurance_items:
		var added_count: int = SaveManager.add_inventory_item(String(item.get("name", "物品")), 1, item)
		if added_count > 0:
			stored_count += 1
			stored_names.append(String(item.get("name", "物品")))
		else:
			failed_count += 1
	var lost_count: int = run_backpack_items.size()
	for item: Dictionary in run_backpack_items:
		lost_names.append(String(item.get("name", "物品")))
	run_insurance_items = []
	run_backpack_items = []
	_refresh_carry_stats()
	_append_log("撤离失败：保险带回 %d 件，背包丢失 %d 件。" % [stored_count, lost_count])
	return {"stored": stored_count, "failed": failed_count, "lost": lost_count, "stored_names": stored_names, "lost_names": lost_names}


func _apply_equipped_armor_durability_to_run_stats() -> void:
	if run_armor_item.is_empty():
		return
	var max_durability: int = int(run_armor_item.get("max_durability", 0))
	if max_durability <= 0:
		return
	var durability: int = clampi(int(run_armor_item.get("durability", max_durability)), 0, max_durability)
	run_stats["armor"] = durability
	run_stats["max_armor"] = max_durability


func _persist_armor_durability(success: bool) -> void:
	if armor_persisted or run_armor_item.is_empty():
		return
	armor_persisted = true
	var should_persist: bool = DataManager.get_setting_bool("persist_armor_damage_on_extract", true) if success else DataManager.get_setting_bool("persist_armor_damage_on_failure", true)
	if not should_persist:
		return
	var max_durability: int = int(run_armor_item.get("max_durability", 0))
	if max_durability <= 0:
		return
	var current_durability: int = clampi(int(run_stats.get("armor", 0)), 0, max_durability)
	if current_durability <= 0 and DataManager.get_setting_bool("remove_broken_armor", true):
		SaveManager.remove_equipment_item("armor")
		run_armor_item = {}
		_append_log("盔甲耐久耗尽，已从装备栏移除。")
		return
	run_armor_item["durability"] = current_durability
	run_armor_item["max_durability"] = max_durability
	SaveManager.update_equipment_item("armor", run_armor_item)


func _get_run_armor_settlement_text() -> String:
	var max_durability: int = int(run_stats.get("max_armor", 0))
	if max_durability <= 0:
		return ""
	var durability: int = clampi(int(run_stats.get("armor", 0)), 0, max_durability)
	return "盔甲耐久：%d/%d（%s）" % [durability, max_durability, _get_armor_state_name(durability, max_durability)]


func _get_armor_state_name(durability: int, max_durability: int) -> String:
	if max_durability <= 0:
		return "无"
	if durability <= 0:
		return "报废"
	var ratio: float = float(durability) / float(max_durability)
	if ratio >= 0.75:
		return "全新"
	if ratio >= 0.4:
		return "能用"
	return "破损"


func _get_backpack_capacity() -> int:
	var backpack: Dictionary = SaveManager.get_equipment_item("backpack")
	return _get_equipment_capacity(backpack, 6)


func _get_insurance_capacity() -> int:
	var safe: Dictionary = SaveManager.get_equipment_item("safe")
	return _get_equipment_capacity(safe, 2)


func _get_equipment_capacity(item: Dictionary, default_capacity: int) -> int:
	if item.is_empty():
		return default_capacity
	var explicit_capacity: int = int(item.get("capacity", 0))
	if explicit_capacity > 0:
		return explicit_capacity
	var item_name: String = String(item.get("name", ""))
	if item_name.contains("2"):
		return 18 if default_capacity >= 6 else 6
	return 12 if default_capacity >= 6 else 4


func _get_items_area(items: Array[Dictionary]) -> int:
	var total: int = 0
	for item: Dictionary in items:
		total += _get_item_area(item)
	return total


func _get_item_area(item: Dictionary) -> int:
	return _get_item_w(item) * _get_item_h(item)


func _get_item_w(item: Dictionary) -> int:
	var size: Array = _read_item_size_array(item.get("size", [int(item.get("w", 1)), int(item.get("h", 1))]))
	return max(1, int(size[0]))


func _get_item_h(item: Dictionary) -> int:
	var size: Array = _read_item_size_array(item.get("size", [int(item.get("w", 1)), int(item.get("h", 1))]))
	return max(1, int(size[1]))


func _apply_item_size_fields(item: Dictionary) -> void:
	item["w"] = _get_item_w(item)
	item["h"] = _get_item_h(item)


func _grid_size_from_capacity(capacity: int) -> Vector2i:
	if capacity <= 2:
		return Vector2i(2, 1)
	if capacity <= 4:
		return Vector2i(2, 2)
	if capacity <= 6:
		return Vector2i(3, 2)
	if capacity <= 12:
		return Vector2i(4, 3)
	if capacity <= 18:
		return Vector2i(6, 3)
	var columns: int = int(ceil(sqrt(float(capacity))))
	var rows: int = int(ceil(float(capacity) / float(columns)))
	return Vector2i(columns, rows)


func _normalize_run_container_positions(items: Array[Dictionary], grid_size: Vector2i) -> void:
	var placed_items: Array[Dictionary] = []
	for item: Dictionary in items:
		_apply_item_size_fields(item)
		var item_x: int = int(item.get("x", -1))
		var item_y: int = int(item.get("y", -1))
		if item_x >= 0 and item_y >= 0 and _can_place_run_item(placed_items, item_x, item_y, _get_item_w(item), _get_item_h(item), grid_size):
			placed_items.append(item)
			continue
		var position: Vector2i = _find_run_container_space(placed_items, grid_size, _get_item_w(item), _get_item_h(item))
		item["x"] = position.x
		item["y"] = position.y
		if position.x >= 0:
			placed_items.append(item)


func _get_placed_run_items(source_items: Array[Dictionary]) -> Array[Dictionary]:
	var placed_items: Array[Dictionary] = []
	for item: Dictionary in source_items:
		if int(item.get("x", -1)) < 0 or int(item.get("y", -1)) < 0:
			continue
		placed_items.append(item)
	return placed_items


func _sort_run_items_larger_first(first_item: Dictionary, second_item: Dictionary) -> bool:
	var first_area: int = _get_item_w(first_item) * _get_item_h(first_item)
	var second_area: int = _get_item_w(second_item) * _get_item_h(second_item)
	if first_area == second_area:
		return int(first_item.get("value", first_item.get("price", 0))) > int(second_item.get("value", second_item.get("price", 0)))
	return first_area > second_area


func _move_run_item_inside_container(items: Array[Dictionary], item_id: String, grid_x: int, grid_y: int, grid_size: Vector2i) -> bool:
	for item: Dictionary in items:
		if String(item.get("id", "")) != item_id:
			continue
		var item_w: int = _get_item_w(item)
		var item_h: int = _get_item_h(item)
		if not _can_place_run_item_except(items, item_id, grid_x, grid_y, item_w, item_h, grid_size):
			return false
		item["x"] = grid_x
		item["y"] = grid_y
		item["w"] = item_w
		item["h"] = item_h
		return true
	return false


func _move_run_item_to_container(item_id: String, source_container_name: String, target_container_name: String, grid_x: int, grid_y: int) -> bool:
	if source_container_name == target_container_name:
		var same_items: Array[Dictionary] = run_insurance_items if target_container_name == "保险" else run_backpack_items
		var same_grid_size: Vector2i = insurance_grid_size if target_container_name == "保险" else backpack_grid_size
		return _move_run_item_inside_container(same_items, item_id, grid_x, grid_y, same_grid_size)

	var source_items: Array[Dictionary] = run_insurance_items if source_container_name == "保险" else run_backpack_items
	var target_items: Array[Dictionary] = run_insurance_items if target_container_name == "保险" else run_backpack_items
	var target_grid_size: Vector2i = insurance_grid_size if target_container_name == "保险" else backpack_grid_size
	for index: int in range(source_items.size()):
		var item: Dictionary = source_items[index]
		if String(item.get("id", "")) != item_id:
			continue
		var item_w: int = _get_item_w(item)
		var item_h: int = _get_item_h(item)
		if not _can_place_run_item(target_items, grid_x, grid_y, item_w, item_h, target_grid_size):
			return false
		var moved_item: Dictionary = item.duplicate(true)
		moved_item["x"] = grid_x
		moved_item["y"] = grid_y
		moved_item["w"] = item_w
		moved_item["h"] = item_h
		source_items.remove_at(index)
		target_items.append(moved_item)
		return true
	return false


func _find_run_container_space(items: Array[Dictionary], grid_size: Vector2i, item_w: int, item_h: int) -> Vector2i:
	for y: int in range(grid_size.y - item_h + 1):
		for x: int in range(grid_size.x - item_w + 1):
			if _can_place_run_item(items, x, y, item_w, item_h, grid_size):
				return Vector2i(x, y)
	return Vector2i(-1, -1)


func _can_place_run_item(items: Array[Dictionary], grid_x: int, grid_y: int, item_w: int, item_h: int, grid_size: Vector2i) -> bool:
	return _can_place_run_item_except(items, "", grid_x, grid_y, item_w, item_h, grid_size)


func _can_place_run_item_except(items: Array[Dictionary], ignored_item_id: String, grid_x: int, grid_y: int, item_w: int, item_h: int, grid_size: Vector2i) -> bool:
	if grid_x < 0 or grid_y < 0 or grid_x + item_w > grid_size.x or grid_y + item_h > grid_size.y:
		return false
	for item: Dictionary in items:
		if not ignored_item_id.is_empty() and String(item.get("id", "")) == ignored_item_id:
			continue
		var other_x: int = int(item.get("x", -1))
		var other_y: int = int(item.get("y", -1))
		if other_x < 0 or other_y < 0:
			continue
		var other_w: int = _get_item_w(item)
		var other_h: int = _get_item_h(item)
		var separated: bool = grid_x + item_w <= other_x or other_x + other_w <= grid_x or grid_y + item_h <= other_y or other_y + other_h <= grid_y
		if not separated:
			return false
	return true


func _is_global_position_inside(control: Control, global_position: Vector2) -> bool:
	if control == null or not is_instance_valid(control) or not control.is_visible_in_tree():
		return false
	return control.get_global_rect().has_point(global_position)


func _get_target_backpack_grid(global_position: Vector2) -> WarehouseGrid:
	if _is_global_position_inside(search_backpack_grid, global_position):
		return search_backpack_grid
	if _is_global_position_inside(backpack_grid, global_position):
		return backpack_grid
	return null


func _get_target_insurance_grid(global_position: Vector2) -> WarehouseGrid:
	if _is_global_position_inside(search_insurance_grid, global_position):
		return search_insurance_grid
	if _is_global_position_inside(insurance_grid, global_position):
		return insurance_grid
	return null


func _get_target_loot_grid(global_position: Vector2) -> WarehouseGrid:
	if _is_global_position_inside(search_loot_grid, global_position):
		return search_loot_grid
	return null


func _get_active_character_id() -> String:
	return String(SaveManager.active_save.get("character_id", "role_1"))
