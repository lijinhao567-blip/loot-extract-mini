extends Control

const COLLECTION_SHOWCASE_REGISTRY := preload("res://scripts/collection_showcase_registry.gd")
const CONTAINER_ICON_REGISTRY := preload("res://scripts/container_icon_registry.gd")
const ENEMY_ICON_REGISTRY := preload("res://scripts/enemy_icon_registry.gd")
const ITEM_ICON_REGISTRY := preload("res://scripts/item_icon_registry.gd")
const SHOP_ITEM_CARD_SCRIPT := preload("res://scripts/shop_item_card.gd")
const MAPS: Array[String] = ["黄河地下陵寝", "秦岭龙脉皇陵", "苗疆蛊墓", "沙漠楼兰废陵", "昆仑仙墟地宫"]
const CHARACTER_HERO_PATHS: Dictionary = {
	"role_1": "res://assets/characters/mjk_mojin_default.png",
	"role_2": "res://assets/characters/fqtg_faqiu_default.png",
	"role_3": "res://assets/characters/bsds_banshan_default.png",
	"role_4": "res://assets/characters/xlls_xieling_default.png",
}
const CHARACTER_SELECT_BACKGROUND_PATH := "res://assets/backgrounds/character_select_bg.png"
const CHARACTER_CLASS_BADGES_ATLAS_PATH := "res://assets/ui/character_class_badges_atlas.png"
const CHARACTER_SKILL_ICONS_ATLAS_PATH := "res://assets/ui/skill_icons_atlas.png"
const CHARACTER_CARD_TEXTURE_PATH := "res://assets/ui/character_card_texture.png"
const EQUIPMENT_SLOT_ICONS_ATLAS_PATH := "res://assets/ui/equipment_slot_icons_atlas.png"
const CHARACTER_HEAD_CROP_RECTS: Dictionary = {
	"role_1": Rect2(0.30, 0.00, 0.38, 0.22),
	"role_2": Rect2(0.31, 0.00, 0.37, 0.21),
	"role_3": Rect2(0.26, 0.00, 0.39, 0.21),
	"role_4": Rect2(0.32, 0.00, 0.37, 0.21),
}
const MAP_ANGLES: Dictionary = {
	"黄河地下陵寝": -90.0,
	"秦岭龙脉皇陵": -18.0,
	"苗疆蛊墓": 54.0,
	"沙漠楼兰废陵": 126.0,
	"昆仑仙墟地宫": 198.0,
}
const AVATAR_COLORS: Array[String] = ["#B2E870", "#70C8FF", "#FFCB74", "#FF836B", "#C8A7FF", "#F4FBFF"]
const COLLECTION_GROUP_ORDER: Array[String] = [
	"全部",
	"棺椁陪葬类",
	"墓室器物类",
	"玉器珍宝类",
	"文书典籍类",
	"金属礼器类",
	"织物服饰类",
	"古币类",
]

@onready var player_name: Label = %PlayerName
@onready var player_level: Label = %PlayerLevel
@onready var player_id: Label = %PlayerId
@onready var player_coins: Label = %PlayerCoins
@onready var avatar_frame: PanelContainer = %AvatarFrame
@onready var map_wheel: MapWheel = %MapWheel
@onready var player_card: PanelContainer = $RootMargin/RootVBox/TopBar/PlayerCard
@onready var player_badge: Label = $RootMargin/RootVBox/TopBar/PlayerCard/PlayerMargin/PlayerVBox/PlayerBadge
@onready var left_stage: PanelContainer = $RootMargin/RootVBox/BodyRow/LeftStage
@onready var right_panel: PanelContainer = $RootMargin/RootVBox/BodyRow/RightPanel
@onready var bottom_dock: PanelContainer = $RootMargin/RootVBox/BottomDock
@onready var wheel_frame: PanelContainer = $RootMargin/RootVBox/BodyRow/RightPanel/RightMargin/RightVBox/WheelFrame
@onready var selected_map_card: PanelContainer = $RootMargin/RootVBox/BodyRow/RightPanel/RightMargin/RightVBox/SelectedMapCard
@onready var mode_card: PanelContainer = $RootMargin/RootVBox/BodyRow/RightPanel/RightMargin/RightVBox/ModeCard
@onready var character_plate: PanelContainer = $RootMargin/RootVBox/BodyRow/LeftStage/StageMargin/StageVBox/CharacterCenter/StickmanArea/CharacterPlate
@onready var character_glow: PanelContainer = $RootMargin/RootVBox/BodyRow/LeftStage/StageMargin/StageVBox/CharacterCenter/StickmanArea/CharacterGlow
@onready var character_shadow: PanelContainer = $RootMargin/RootVBox/BodyRow/LeftStage/StageMargin/StageVBox/CharacterCenter/StickmanArea/CharacterShadow
@onready var character_sprite: TextureRect = $RootMargin/RootVBox/BodyRow/LeftStage/StageMargin/StageVBox/CharacterCenter/StickmanArea/CharacterSprite
@onready var stickman_title: Label = $RootMargin/RootVBox/BodyRow/LeftStage/StageMargin/StageVBox/StickmanTitle
@onready var stickman_head: ColorRect = $RootMargin/RootVBox/BodyRow/LeftStage/StageMargin/StageVBox/CharacterCenter/StickmanArea/Head
@onready var stickman_body: ColorRect = $RootMargin/RootVBox/BodyRow/LeftStage/StageMargin/StageVBox/CharacterCenter/StickmanArea/Body
@onready var stickman_arm_left: ColorRect = $RootMargin/RootVBox/BodyRow/LeftStage/StageMargin/StageVBox/CharacterCenter/StickmanArea/ArmLeft
@onready var stickman_arm_right: ColorRect = $RootMargin/RootVBox/BodyRow/LeftStage/StageMargin/StageVBox/CharacterCenter/StickmanArea/ArmRight
@onready var stickman_leg_left: ColorRect = $RootMargin/RootVBox/BodyRow/LeftStage/StageMargin/StageVBox/CharacterCenter/StickmanArea/LegLeft
@onready var stickman_leg_right: ColorRect = $RootMargin/RootVBox/BodyRow/LeftStage/StageMargin/StageVBox/CharacterCenter/StickmanArea/LegRight
@onready var map_label: Label = $RootMargin/RootVBox/BodyRow/RightPanel/RightMargin/RightVBox/MapLabel
@onready var mode_label_title: Label = $RootMargin/RootVBox/BodyRow/RightPanel/RightMargin/RightVBox/ModeCard/ModeMargin/ModeVBox/ModeLabel
@onready var stage_note_label: Label = %StageNote
@onready var switch_character_button: Button = %SwitchCharacterButton
@onready var body_row: HBoxContainer = $RootMargin/RootVBox/BodyRow
@onready var mode_buttons: HBoxContainer = %ModeButtons
@onready var selected_map_label: Label = %SelectedMap
@onready var map_desc_label: Label = %MapDescription
@onready var hint_dialog: AcceptDialog = %HintDialog
@onready var root_margin: MarginContainer = $RootMargin
@onready var page_layer: Control = %PageLayer
@onready var page_title: Label = %PageTitle
@onready var settings_page: PanelContainer = %SettingsPage
@onready var warehouse_page: HBoxContainer = %WarehousePage
@onready var equipment_panel: PanelContainer = $PageLayer/PageMargin/PageVBox/WarehousePage/EquipmentPanel
@onready var storage_panel: PanelContainer = $PageLayer/PageMargin/PageVBox/WarehousePage/StoragePanel
@onready var storage_title_label: Label = $PageLayer/PageMargin/PageVBox/WarehousePage/StoragePanel/StorageMargin/StorageVBox/StorageTitle
@onready var shop_page: HBoxContainer = %ShopPage
@onready var character_page: VBoxContainer = %CharacterPage
@onready var collection_page: PanelContainer = %CollectionPage
@onready var placeholder_page: PanelContainer = %PlaceholderPage
@onready var placeholder_label: Label = %PlaceholderLabel
@onready var collection_nav_list: VBoxContainer = %CollectionNavList
@onready var collection_gallery_summary: Label = %CollectionGallerySummary
@onready var collection_gallery_grid: GridContainer = %CollectionGalleryGrid
@onready var name_edit: LineEdit = %NameEdit
@onready var avatar_options: HBoxContainer = %AvatarOptions
@onready var shop_category_list: VBoxContainer = %ShopCategoryList
@onready var shop_goods_grid: GridContainer = %ShopGoodsGrid
@onready var buy_dialog: Window = %BuyDialog
@onready var buy_item_name: Label = %BuyItemName
@onready var buy_item_price: Label = %BuyItemPrice
@onready var buy_item_description: Label = %BuyItemDescription
@onready var buy_quantity_spin: SpinBox = %BuyQuantitySpin
@onready var item_dialog: Window = %ItemDialog
@onready var item_detail_name: Label = %ItemDetailName
@onready var item_detail_showcase: TextureRect = %ItemDetailShowcase
@onready var item_detail_info: Label = %ItemDetailInfo
@onready var item_detail_price: Label = %ItemDetailPrice
@onready var equip_item_button: Button = %EquipItemButton
@onready var unequip_item_button: Button = %UnequipItemButton
@onready var carry_item_button: Button = %CarryItemButton
@onready var collect_item_button: Button = %CollectItemButton
@onready var sell_item_button: Button = %SellItemButton
@onready var discard_item_button: Button = %DiscardItemButton
@onready var stage_note: Label = %StageNote
@onready var character_preview_name: Label = %CharacterPreviewName
@onready var character_preview_box: PanelContainer = %CharacterPreviewBox
@onready var character_preview_panel: PanelContainer = $PageLayer/PageMargin/PageVBox/CharacterPage/CharacterTop/CharacterPreviewPanel
@onready var character_preview_stage: Control = %CharacterPreviewStage
@onready var character_preview_sprite: TextureRect = %CharacterPreviewSprite
@onready var character_preview_glow: PanelContainer = %CharacterPreviewGlow
@onready var character_preview_shadow: PanelContainer = %CharacterPreviewShadow
@onready var character_preview_label: Label = %CharacterPreviewLabel
@onready var skill_panel: PanelContainer = $PageLayer/PageMargin/PageVBox/CharacterPage/CharacterTop/SkillPanel
@onready var skill_title_label: Label = $PageLayer/PageMargin/PageVBox/CharacterPage/CharacterTop/SkillPanel/SkillMargin/SkillVBox/SkillTitle
@onready var active_skill_icon: PanelContainer = $PageLayer/PageMargin/PageVBox/CharacterPage/CharacterTop/SkillPanel/SkillMargin/SkillVBox/ActiveSkillRow/ActiveSkillIcon
@onready var active_skill_icon_label: Label = $PageLayer/PageMargin/PageVBox/CharacterPage/CharacterTop/SkillPanel/SkillMargin/SkillVBox/ActiveSkillRow/ActiveSkillIcon/ActiveSkillIconLabel
@onready var active_skill_text: Label = %ActiveSkillText
@onready var passive_skill_icon: PanelContainer = $PageLayer/PageMargin/PageVBox/CharacterPage/CharacterTop/SkillPanel/SkillMargin/SkillVBox/PassiveSkillRow/PassiveSkillIcon
@onready var passive_skill_icon_label: Label = $PageLayer/PageMargin/PageVBox/CharacterPage/CharacterTop/SkillPanel/SkillMargin/SkillVBox/PassiveSkillRow/PassiveSkillIcon/PassiveSkillIconLabel
@onready var passive_skill_text: Label = %PassiveSkillText
@onready var character_scroll: ScrollContainer = $PageLayer/PageMargin/PageVBox/CharacterPage/CharacterBottom/CharacterScroll
@onready var character_list: HBoxContainer = %CharacterList
@onready var select_character_button: Button = %SelectCharacterButton
@onready var back_to_hub_button: Button = %BackToHubButton
@onready var mode_normal_button: Button = %ModeNormalButton
@onready var mode_secret_button: Button = %ModeSecretButton
@onready var mode_top_secret_button: Button = %ModeTopSecretButton
@onready var mode_locked_label: Label = %ModeLockedLabel
@onready var storage_grid: WarehouseGrid = $PageLayer/PageMargin/PageVBox/WarehousePage/StoragePanel/StorageMargin/StorageVBox/StorageGrid
@onready var equipment_value: Label = $PageLayer/PageMargin/PageVBox/WarehousePage/EquipmentPanel/EquipmentMargin/EquipmentLayer/EquipmentValue
@onready var combat_stats_label: Label = $PageLayer/PageMargin/PageVBox/WarehousePage/EquipmentPanel/EquipmentMargin/EquipmentLayer/CombatStats
@onready var warehouse_stickman: Control = $PageLayer/PageMargin/PageVBox/WarehousePage/EquipmentPanel/EquipmentMargin/EquipmentLayer/WarehouseStickman
@onready var armor_slot: PanelContainer = $PageLayer/PageMargin/PageVBox/WarehousePage/EquipmentPanel/EquipmentMargin/EquipmentLayer/ArmorSlot
@onready var armor_label: Label = $PageLayer/PageMargin/PageVBox/WarehousePage/EquipmentPanel/EquipmentMargin/EquipmentLayer/ArmorSlot/ArmorLabel
@onready var accessory_slot: PanelContainer = $PageLayer/PageMargin/PageVBox/WarehousePage/EquipmentPanel/EquipmentMargin/EquipmentLayer/AccessorySlot
@onready var accessory_label: Label = $PageLayer/PageMargin/PageVBox/WarehousePage/EquipmentPanel/EquipmentMargin/EquipmentLayer/AccessorySlot/AccessoryLabel
@onready var backpack_slot: PanelContainer = $PageLayer/PageMargin/PageVBox/WarehousePage/EquipmentPanel/EquipmentMargin/EquipmentLayer/BackpackSlot
@onready var backpack_label: Label = $PageLayer/PageMargin/PageVBox/WarehousePage/EquipmentPanel/EquipmentMargin/EquipmentLayer/BackpackSlot/BackpackLabel
@onready var weapon_slot: PanelContainer = $PageLayer/PageMargin/PageVBox/WarehousePage/EquipmentPanel/EquipmentMargin/EquipmentLayer/WeaponSlot
@onready var weapon_label: Label = $PageLayer/PageMargin/PageVBox/WarehousePage/EquipmentPanel/EquipmentMargin/EquipmentLayer/WeaponSlot/WeaponLabel
@onready var safe_slot: PanelContainer = $PageLayer/PageMargin/PageVBox/WarehousePage/EquipmentPanel/EquipmentMargin/EquipmentLayer/SafeSlot
@onready var safe_label: Label = $PageLayer/PageMargin/PageVBox/WarehousePage/EquipmentPanel/EquipmentMargin/EquipmentLayer/SafeSlot/SafeLabel

var selected_map: String = "黄河地下陵寝"
var selected_mode: String = "凡陵"
var selected_avatar_color: String = "#B2E870"
var selected_shop_category: String = "武器"
var selected_shop_collection_group: String = "全部"
var selected_collection_tab: String = "容器"
var selected_shop_item: Dictionary = {}
var selected_warehouse_item: Dictionary = {}
var selected_equipment_slot: String = ""
var selected_character_id: String = "role_1"
var equipment_drag_slot: String = ""
var equipment_drag_start: Vector2 = Vector2.ZERO
var equipment_drag_started: bool = false
var equipment_drag_preview: PanelContainer
var equipment_drag_preview_label: Label
var warehouse_context_menu: PopupMenu
var context_warehouse_item: Dictionary = {}
var context_equipment_slot: String = ""
var context_loadout_item: Dictionary = {}
var context_loadout_container: String = ""
var character_idle_tween: Tween
var character_sprite_base_position: Vector2 = Vector2.ZERO
var character_glow_base_position: Vector2 = Vector2.ZERO
var character_shadow_base_position: Vector2 = Vector2.ZERO
var character_preview_idle_tween: Tween
var character_preview_sprite_base_position: Vector2 = Vector2.ZERO
var character_preview_glow_base_position: Vector2 = Vector2.ZERO
var character_preview_shadow_base_position: Vector2 = Vector2.ZERO
var warehouse_character_idle_tween: Tween
var warehouse_character_sprite_base_position: Vector2 = Vector2.ZERO
var warehouse_character_glow_base_position: Vector2 = Vector2.ZERO
var warehouse_character_shadow_base_position: Vector2 = Vector2.ZERO
var _character_option_buttons: Dictionary = {}
var _character_option_labels: Dictionary = {}
var _character_option_icons: Dictionary = {}
var _character_option_badges: Dictionary = {}
var _class_badge_textures: Dictionary = {}
var _skill_icon_textures: Dictionary = {}
var _equipment_slot_icon_textures: Dictionary = {}
var _character_card_texture: Texture2D
var loadout_panel: PanelContainer
var loadout_vbox: VBoxContainer
var loadout_title_label: Label
var loadout_backpack_panel: PanelContainer
var loadout_insurance_panel: PanelContainer
var keycase_panel: PanelContainer
var loadout_backpack_grid: WarehouseGrid
var loadout_insurance_grid: WarehouseGrid
var keycase_grid: WarehouseGrid
var loadout_backpack_summary: Label
var loadout_insurance_summary: Label
var keycase_summary: Label


func _ready() -> void:
	UiArt.apply_scene(self)
	if SaveManager.active_save.is_empty():
		get_tree().call_deferred("change_scene_to_file", "res://scenes/start_menu.tscn")
		return

	%WarehouseButton.pressed.connect(_open_warehouse_page)
	%ShopButton.pressed.connect(_open_shop_page)
	%CollectionButton.pressed.connect(_open_collection_page)
	%SettingsButton.pressed.connect(_open_settings_page)
	%SwitchCharacterButton.pressed.connect(_open_character_page)
	map_wheel.map_chosen.connect(_select_map)
	map_wheel.center_pressed.connect(_on_start_run_button_pressed)
	mode_normal_button.pressed.connect(_select_mode.bind("凡陵"))
	mode_secret_button.pressed.connect(_select_mode.bind("秘陵"))
	mode_top_secret_button.pressed.connect(_select_mode.bind("天陵"))
	storage_grid.item_selected.connect(_on_storage_item_left_clicked)
	storage_grid.item_dropped.connect(_on_storage_item_dropped)
	storage_grid.item_context_requested.connect(_on_storage_item_context_requested)
	buy_dialog.close_requested.connect(_on_close_buy_pressed)
	item_dialog.close_requested.connect(_on_close_item_pressed)
	_setup_warehouse_context_menu()
	_connect_equipment_slot_inputs()
	page_layer.visible = false
	buy_dialog.visible = false
	item_dialog.visible = false
	_build_avatar_options()
	_build_shop_categories()
	_load_character_select_art()
	_build_character_list()
	_refresh_player_card()
	_setup_character_hero()
	_setup_character_preview_hero()
	_refresh_character_from_save()
	_style_hub_hero()
	_style_character_page()
	_style_warehouse_page()
	_select_map(selected_map)


func _input(event: InputEvent) -> void:
	if equipment_drag_slot.is_empty():
		return
	if event is InputEventMouseMotion:
		if equipment_drag_start.distance_to(get_global_mouse_position()) >= 8.0:
			equipment_drag_started = true
			_update_equipment_drag_preview()
	elif event is InputEventMouseButton:
		var mouse_event: InputEventMouseButton = event
		if mouse_event.button_index == MOUSE_BUTTON_LEFT and not mouse_event.pressed:
			_handle_equipment_drag_release(get_global_mouse_position())


func _refresh_player_card() -> void:
	player_name.text = SaveManager.active_save.get("slot_name", "未命名行动者")
	player_level.text = "等级：%s" % SaveManager.active_save.get("level", 1)
	player_id.text = "ID：%s" % SaveManager.active_save.get("player_id", "--")
	player_coins.text = "金币：%d" % SaveManager.get_credits()
	selected_avatar_color = String(SaveManager.active_save.get("avatar_color", AVATAR_COLORS[0]))
	_apply_avatar_color(selected_avatar_color)


func _style_hub_hero() -> void:
	body_row.add_theme_constant_override("separation", 14)
	_apply_hero_panel(player_card, Color(0.026, 0.034, 0.033, 0.48), Color(0.28, 0.33, 0.29, 0.40), 8, 14)
	_apply_hero_panel(left_stage, Color(0.024, 0.032, 0.031, 0.22), Color(0.22, 0.28, 0.25, 0.24), 5, 16)
	_apply_hero_panel(right_panel, Color(0.024, 0.032, 0.031, 0.18), Color(0.22, 0.28, 0.25, 0.22), 5, 16)
	_apply_hero_panel(bottom_dock, Color(0.030, 0.024, 0.016, 0.18), Color(0.38, 0.29, 0.14, 0.24), 3, 12)
	_apply_hero_panel(wheel_frame, Color(0.036, 0.028, 0.018, 0.22), Color(0.48, 0.36, 0.16, 0.34), 4, 12)
	_apply_hero_panel(selected_map_card, Color(0.036, 0.028, 0.018, 0.20), Color(0.46, 0.35, 0.16, 0.30), 4, 12)
	_apply_hero_panel(mode_card, Color(0.036, 0.028, 0.018, 0.20), Color(0.46, 0.35, 0.16, 0.30), 4, 12)
	_apply_hero_panel(character_plate, Color(0.05, 0.08, 0.07, 0.22), Color(0.28, 0.42, 0.34, 0.18), 8, 72)
	_apply_hero_glow(character_glow, Color(0.18, 0.30, 0.26, 0.08), Color(0.18, 0.30, 0.26, 0.0), 44)
	_apply_hero_glow(character_shadow, Color(0.01, 0.02, 0.02, 0.42), Color(0.01, 0.02, 0.02, 0.0), 44)
	_style_hub_labels()
	_apply_button_pair(%QuitGameButton, Color(0.08, 0.09, 0.09, 0.58), Color(0.56, 0.46, 0.22, 0.76), Color(0.11, 0.12, 0.10, 0.72), Color(0.80, 0.66, 0.30, 0.96))
	_apply_bottom_plaque_button(%WarehouseButton)
	_apply_bottom_plaque_button(%ShopButton)
	_apply_bottom_plaque_button(%CollectionButton)
	_apply_bottom_plaque_button(%SettingsButton)
	_apply_button_pair(switch_character_button, Color(0.06, 0.08, 0.08, 0.20), Color(0.40, 0.34, 0.18, 0.28), Color(0.08, 0.10, 0.09, 0.38), Color(0.74, 0.60, 0.26, 0.68))
	_style_stickman_hero()


func _apply_hero_panel(panel: PanelContainer, fill: Color, border: Color, shadow_size: int, radius: int) -> void:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = border
	style.border_width_left = 1
	style.border_width_top = 1
	style.border_width_right = 1
	style.border_width_bottom = 1
	style.corner_radius_top_left = radius
	style.corner_radius_top_right = radius
	style.corner_radius_bottom_left = radius
	style.corner_radius_bottom_right = radius
	style.shadow_color = Color(0, 0, 0, 0.34)
	style.shadow_size = shadow_size
	panel.add_theme_stylebox_override("panel", style)


func _hero_button_style(fill: Color, border: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = border
	style.border_width_left = 1
	style.border_width_top = 1
	style.border_width_right = 1
	style.border_width_bottom = 1
	style.corner_radius_top_left = 8
	style.corner_radius_top_right = 8
	style.corner_radius_bottom_left = 8
	style.corner_radius_bottom_right = 8
	style.shadow_color = Color(0, 0, 0, 0.24)
	style.shadow_size = 8
	return style


func _bottom_plaque_button_style(fill: Color, border: Color, shadow_alpha: float) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = border
	style.border_width_left = 1
	style.border_width_top = 1
	style.border_width_right = 1
	style.border_width_bottom = 1
	style.corner_radius_top_left = 10
	style.corner_radius_top_right = 10
	style.corner_radius_bottom_left = 10
	style.corner_radius_bottom_right = 10
	style.shadow_color = Color(0.0, 0.0, 0.0, shadow_alpha)
	style.shadow_size = 6
	style.content_margin_left = 8
	style.content_margin_top = 2
	style.content_margin_right = 8
	style.content_margin_bottom = 1
	return style


func _apply_hero_glow(panel: PanelContainer, fill: Color, border: Color, radius: int) -> void:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = border
	style.border_width_left = 1
	style.border_width_top = 1
	style.border_width_right = 1
	style.border_width_bottom = 1
	style.corner_radius_top_left = radius
	style.corner_radius_top_right = radius
	style.corner_radius_bottom_left = radius
	style.corner_radius_bottom_right = radius
	panel.add_theme_stylebox_override("panel", style)


func _apply_button_pair(button: Button, normal_fill: Color, normal_border: Color, hover_fill: Color, hover_border: Color) -> void:
	button.add_theme_stylebox_override("normal", _hero_button_style(normal_fill, normal_border))
	button.add_theme_stylebox_override("hover", _hero_button_style(hover_fill, hover_border))
	button.add_theme_stylebox_override("pressed", _hero_button_style(hover_fill.darkened(0.08), hover_border))


func _apply_bottom_plaque_button(button: Button) -> void:
	button.add_theme_stylebox_override("normal", _bottom_plaque_button_style(
		Color(0.115, 0.090, 0.055, 0.74),
		Color(0.56, 0.42, 0.20, 0.70),
		0.26
	))
	button.add_theme_stylebox_override("hover", _bottom_plaque_button_style(
		Color(0.155, 0.118, 0.070, 0.88),
		Color(0.78, 0.62, 0.30, 0.94),
		0.34
	))
	button.add_theme_stylebox_override("pressed", _bottom_plaque_button_style(
		Color(0.085, 0.066, 0.040, 0.94),
		Color(0.66, 0.52, 0.25, 0.90),
		0.20
	))
	button.add_theme_font_size_override("font_size", 16)
	button.add_theme_color_override("font_color", Color(0.93, 0.90, 0.82, 0.96))
	button.add_theme_color_override("font_hover_color", Color(0.98, 0.95, 0.88, 1.0))
	button.add_theme_color_override("font_pressed_color", Color(0.86, 0.83, 0.76, 0.98))
	button.add_theme_constant_override("h_separation", 8)


func _style_hub_labels() -> void:
	for label: Label in [stickman_title, map_label, mode_label_title]:
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		label.add_theme_color_override("font_color", Color(0.92, 0.86, 0.70, 0.96))
		label.add_theme_font_size_override("font_size", 20)
	player_badge.add_theme_color_override("font_color", Color(0.86, 0.82, 0.68, 0.88))
	player_badge.add_theme_font_size_override("font_size", 14)
	player_name.add_theme_font_size_override("font_size", 18)
	player_level.add_theme_color_override("font_color", Color(0.80, 0.83, 0.79, 0.82))
	player_id.add_theme_color_override("font_color", Color(0.80, 0.83, 0.79, 0.82))
	player_coins.add_theme_color_override("font_color", Color(0.90, 0.87, 0.74, 0.90))
	stage_note_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	stage_note_label.add_theme_color_override("font_color", Color(0.82, 0.84, 0.80, 0.78))
	map_desc_label.add_theme_color_override("font_color", Color(0.82, 0.84, 0.80, 0.90))
	map_desc_label.add_theme_font_size_override("font_size", 14)
	selected_map_label.add_theme_font_size_override("font_size", 22)
	selected_map_label.clip_text = true
	selected_map_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	map_desc_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	mode_locked_label.add_theme_color_override("font_color", Color(0.86, 0.82, 0.72, 0.92))
	mode_locked_label.add_theme_font_size_override("font_size", 15)
	mode_locked_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT


func _style_character_page() -> void:
	_apply_hero_panel(character_preview_panel, Color(0.030, 0.026, 0.018, 0.30), Color(0.42, 0.33, 0.16, 0.26), 5, 14)
	_apply_hero_panel(character_preview_box, Color(0.030, 0.028, 0.020, 0.46), Color(0.50, 0.39, 0.18, 0.30), 6, 16)
	_apply_hero_panel(skill_panel, Color(0.030, 0.026, 0.018, 0.30), Color(0.42, 0.33, 0.16, 0.26), 5, 14)
	_apply_hero_glow(character_preview_glow, Color(0.18, 0.30, 0.26, 0.08), Color(0.18, 0.30, 0.26, 0.0), 44)
	_apply_hero_glow(character_preview_shadow, Color(0.00, 0.00, 0.00, 0.28), Color(0, 0, 0, 0), 24)
	_apply_hero_panel(active_skill_icon, Color(0.050, 0.060, 0.046, 0.72), Color(0.58, 0.70, 0.36, 0.42), 7, 13)
	_apply_hero_panel(passive_skill_icon, Color(0.048, 0.054, 0.046, 0.70), Color(0.50, 0.68, 0.48, 0.34), 7, 13)
	active_skill_icon.custom_minimum_size = Vector2(72, 66)
	passive_skill_icon.custom_minimum_size = Vector2(72, 66)
	_apply_button_pair(back_to_hub_button, Color(0.08, 0.09, 0.09, 0.58), Color(0.56, 0.46, 0.22, 0.76), Color(0.11, 0.12, 0.10, 0.72), Color(0.80, 0.66, 0.30, 0.96))
	_apply_bottom_plaque_button(select_character_button)
	page_title.add_theme_color_override("font_color", Color(0.96, 0.91, 0.82, 0.98))
	page_title.add_theme_font_size_override("font_size", 30)
	character_preview_name.add_theme_color_override("font_color", Color(0.95, 0.90, 0.80, 0.98))
	character_preview_name.add_theme_font_size_override("font_size", 28)
	skill_title_label.add_theme_color_override("font_color", Color(0.95, 0.90, 0.80, 0.98))
	skill_title_label.add_theme_font_size_override("font_size", 24)
	active_skill_icon_label.add_theme_font_size_override("font_size", 17)
	passive_skill_icon_label.add_theme_font_size_override("font_size", 17)
	active_skill_icon_label.add_theme_color_override("font_color", Color(0.95, 0.95, 0.90, 0.95))
	passive_skill_icon_label.add_theme_color_override("font_color", Color(0.95, 0.95, 0.90, 0.95))
	active_skill_text.add_theme_color_override("font_color", Color(0.88, 0.87, 0.82, 0.94))
	passive_skill_text.add_theme_color_override("font_color", Color(0.88, 0.87, 0.82, 0.94))
	active_skill_text.add_theme_font_size_override("font_size", 18)
	passive_skill_text.add_theme_font_size_override("font_size", 18)
	active_skill_text.add_theme_constant_override("line_spacing", 6)
	passive_skill_text.add_theme_constant_override("line_spacing", 6)
	var scroll_style := StyleBoxFlat.new()
	scroll_style.bg_color = Color(0.030, 0.026, 0.018, 0.18)
	scroll_style.border_color = Color(0.42, 0.33, 0.16, 0.20)
	scroll_style.border_width_left = 1
	scroll_style.border_width_top = 1
	scroll_style.border_width_right = 1
	scroll_style.border_width_bottom = 1
	scroll_style.corner_radius_top_left = 14
	scroll_style.corner_radius_top_right = 14
	scroll_style.corner_radius_bottom_left = 14
	scroll_style.corner_radius_bottom_right = 14
	character_scroll.add_theme_stylebox_override("panel", scroll_style)
	character_preview_label.add_theme_color_override("font_color", Color(0.86, 0.84, 0.78, 0.64))
	character_preview_label.add_theme_font_size_override("font_size", 24)
	back_to_hub_button.custom_minimum_size = Vector2(144, 52)
	select_character_button.custom_minimum_size = Vector2(168, 56)
	_apply_skill_icon_art(active_skill_icon, _skill_icon_textures.get("active"))
	_apply_skill_icon_art(passive_skill_icon, _skill_icon_textures.get("passive"))


func _style_warehouse_page() -> void:
	warehouse_page.add_theme_constant_override("separation", 14)
	equipment_panel.custom_minimum_size = Vector2(390, 0)
	storage_panel.custom_minimum_size = Vector2(492, 0)
	_apply_hero_panel(equipment_panel, Color(0.028, 0.026, 0.020, 0.38), Color(0.48, 0.38, 0.18, 0.30), 7, 14)
	_apply_hero_panel(storage_panel, Color(0.026, 0.030, 0.028, 0.34), Color(0.46, 0.36, 0.17, 0.28), 7, 14)
	equipment_value.position = Vector2(4, 4)
	equipment_value.size = Vector2(250, 34)
	combat_stats_label.position = Vector2(4, 40)
	combat_stats_label.size = Vector2(318, 76)
	armor_slot.position = Vector2(18, 130)
	armor_slot.size = Vector2(116, 218)
	warehouse_stickman.position = Vector2(124, 112)
	warehouse_stickman.size = Vector2(136, 254)
	accessory_slot.position = Vector2(260, 112)
	accessory_slot.size = Vector2(86, 72)
	backpack_slot.position = Vector2(260, 204)
	backpack_slot.size = Vector2(86, 126)
	weapon_slot.position = Vector2(30, 376)
	weapon_slot.size = Vector2(210, 68)
	safe_slot.position = Vector2(260, 376)
	safe_slot.size = Vector2(86, 68)
	equipment_value.add_theme_color_override("font_color", Color(0.96, 0.90, 0.76, 0.98))
	equipment_value.add_theme_font_size_override("font_size", 20)
	combat_stats_label.add_theme_color_override("font_color", Color(0.78, 0.83, 0.76, 0.88))
	combat_stats_label.add_theme_font_size_override("font_size", 15)
	combat_stats_label.add_theme_constant_override("line_spacing", 3)
	storage_title_label.add_theme_color_override("font_color", Color(0.95, 0.90, 0.78, 0.98))
	storage_title_label.add_theme_font_size_override("font_size", 24)
	_apply_equipment_slot_art(armor_slot, armor_label, "armor", Vector2(20, 28), Vector2(68, 68))
	_apply_equipment_slot_art(accessory_slot, accessory_label, "accessory", Vector2(25, 8), Vector2(36, 36))
	_apply_equipment_slot_art(backpack_slot, backpack_label, "backpack", Vector2(18, 22), Vector2(50, 50))
	_apply_equipment_slot_art(weapon_slot, weapon_label, "weapon", Vector2(80, 6), Vector2(48, 48))
	_apply_equipment_slot_art(safe_slot, safe_label, "safe", Vector2(25, 8), Vector2(34, 34))
	_setup_warehouse_character_stand()
	_setup_warehouse_loadout_preview()
	_style_item_dialog()


func _setup_warehouse_loadout_preview() -> void:
	if loadout_panel != null:
		return
	loadout_panel = PanelContainer.new()
	loadout_panel.name = "LoadoutPanel"
	loadout_panel.custom_minimum_size = Vector2(300, 0)
	loadout_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_apply_hero_panel(loadout_panel, Color(0.026, 0.030, 0.028, 0.42), Color(0.50, 0.40, 0.19, 0.36), 7, 14)

	var margin := MarginContainer.new()
	margin.name = "LoadoutMargin"
	margin.add_theme_constant_override("margin_left", 14)
	margin.add_theme_constant_override("margin_top", 14)
	margin.add_theme_constant_override("margin_right", 14)
	margin.add_theme_constant_override("margin_bottom", 14)
	loadout_vbox = VBoxContainer.new()
	loadout_vbox.name = "LoadoutVBox"
	loadout_vbox.add_theme_constant_override("separation", 10)
	loadout_title_label = Label.new()
	loadout_title_label.name = "LoadoutTitle"
	loadout_title_label.text = "本局携带"
	loadout_title_label.add_theme_color_override("font_color", Color(0.95, 0.90, 0.78, 0.98))
	loadout_title_label.add_theme_font_size_override("font_size", 22)
	loadout_vbox.add_child(loadout_title_label)
	margin.add_child(loadout_vbox)
	loadout_panel.add_child(margin)
	warehouse_page.add_child(loadout_panel)
	warehouse_page.move_child(loadout_panel, storage_panel.get_index())

	keycase_panel = _create_loadout_preview_panel("KeycasePreview", "钥匙卡包")
	keycase_summary = keycase_panel.get_node("PreviewMargin/PreviewVBox/Summary") as Label
	keycase_grid = _create_loadout_grid(keycase_panel, "KeycaseGrid", "keycase")

	loadout_backpack_panel = _create_loadout_preview_panel("BackpackPreview", "本局背包")
	loadout_backpack_summary = loadout_backpack_panel.get_node("PreviewMargin/PreviewVBox/Summary") as Label
	loadout_backpack_grid = _create_loadout_grid(loadout_backpack_panel, "BackpackGrid", "backpack")

	loadout_insurance_panel = _create_loadout_preview_panel("InsurancePreview", "本局保险箱")
	loadout_insurance_summary = loadout_insurance_panel.get_node("PreviewMargin/PreviewVBox/Summary") as Label
	loadout_insurance_grid = _create_loadout_grid(loadout_insurance_panel, "InsuranceGrid", "insurance")


func _create_loadout_preview_panel(panel_name: String, title_text: String) -> PanelContainer:
	var panel := PanelContainer.new()
	panel.name = panel_name
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_apply_hero_panel(panel, Color(0.030, 0.032, 0.027, 0.70), Color(0.52, 0.42, 0.20, 0.46), 4, 8)
	var margin := MarginContainer.new()
	margin.name = "PreviewMargin"
	margin.add_theme_constant_override("margin_left", 10)
	margin.add_theme_constant_override("margin_top", 8)
	margin.add_theme_constant_override("margin_right", 10)
	margin.add_theme_constant_override("margin_bottom", 10)
	var vbox := VBoxContainer.new()
	vbox.name = "PreviewVBox"
	vbox.add_theme_constant_override("separation", 5)
	var title := Label.new()
	title.name = "Title"
	title.text = title_text
	title.add_theme_color_override("font_color", Color(0.95, 0.88, 0.68, 0.98))
	title.add_theme_font_size_override("font_size", 16)
	var summary := Label.new()
	summary.name = "Summary"
	summary.add_theme_color_override("font_color", Color(0.74, 0.78, 0.70, 0.92))
	summary.add_theme_font_size_override("font_size", 12)
	vbox.add_child(title)
	vbox.add_child(summary)
	margin.add_child(vbox)
	panel.add_child(margin)
	loadout_vbox.add_child(panel)
	return panel


func _create_loadout_grid(panel: PanelContainer, grid_name: String, container_name: String) -> WarehouseGrid:
	var grid := WarehouseGrid.new()
	grid.name = grid_name
	grid.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	grid.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	grid.item_selected.connect(_on_loadout_grid_item_selected.bind(container_name))
	grid.item_dropped.connect(_on_loadout_grid_item_dropped.bind(container_name))
	grid.item_context_requested.connect(_on_loadout_grid_context_requested.bind(container_name))
	var vbox := panel.get_node("PreviewMargin/PreviewVBox") as VBoxContainer
	vbox.add_child(grid)
	return grid


func _apply_equipment_slot_art(slot: PanelContainer, label: Label, slot_name: String, icon_position: Vector2, icon_size: Vector2) -> void:
	var texture := _equipment_slot_icon_textures.get(slot_name) as Texture2D
	var border := Color(0.55, 0.43, 0.22, 0.48)
	var fill := Color(0.040, 0.036, 0.028, 0.64)
	_apply_hero_panel(slot, fill, border, 5, 10)
	var icon := slot.get_node_or_null("SlotIcon") as TextureRect
	if icon == null:
		icon = TextureRect.new()
		icon.name = "SlotIcon"
		icon.layout_mode = 0
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		slot.add_child(icon)
		slot.move_child(icon, 0)
	icon.position = icon_position
	icon.size = icon_size
	icon.texture = texture
	icon.modulate = Color(1, 1, 1, 0.16)
	label.add_theme_color_override("font_color", Color(0.94, 0.90, 0.80, 0.94))
	label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.78))
	label.add_theme_constant_override("shadow_offset_x", 1)
	label.add_theme_constant_override("shadow_offset_y", 1)


func _setup_warehouse_character_stand() -> void:
	for child: Node in warehouse_stickman.get_children():
		if child is ColorRect:
			(child as ColorRect).visible = false
	var glow := warehouse_stickman.get_node_or_null("WarehouseCharacterGlow") as PanelContainer
	if glow == null:
		glow = PanelContainer.new()
		glow.name = "WarehouseCharacterGlow"
		glow.layout_mode = 0
		warehouse_stickman.add_child(glow)
		warehouse_stickman.move_child(glow, 0)
	_apply_hero_glow(glow, Color(0.42, 0.76, 0.55, 0.16), Color(0, 0, 0, 0), 26)
	glow.position = Vector2(-36, 224)
	glow.size = Vector2(232, 44)
	var shadow := warehouse_stickman.get_node_or_null("WarehouseCharacterShadow") as PanelContainer
	if shadow == null:
		shadow = PanelContainer.new()
		shadow.name = "WarehouseCharacterShadow"
		shadow.layout_mode = 0
		warehouse_stickman.add_child(shadow)
		warehouse_stickman.move_child(shadow, 0)
	_apply_hero_glow(shadow, Color(0, 0, 0, 0.34), Color(0, 0, 0, 0), 18)
	shadow.position = Vector2(24, 238)
	shadow.size = Vector2(110, 18)
	var sprite := warehouse_stickman.get_node_or_null("WarehouseCharacterSprite") as TextureRect
	if sprite == null:
		sprite = TextureRect.new()
		sprite.name = "WarehouseCharacterSprite"
		sprite.layout_mode = 0
		sprite.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		sprite.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		sprite.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		sprite.mouse_filter = Control.MOUSE_FILTER_IGNORE
		warehouse_stickman.add_child(sprite)
	sprite.position = Vector2(-48, -34)
	sprite.size = Vector2(250, 314)
	sprite.modulate = Color(0.92, 0.90, 0.84, 0.86)
	warehouse_character_sprite_base_position = sprite.position
	warehouse_character_glow_base_position = glow.position
	warehouse_character_shadow_base_position = shadow.position
	_refresh_warehouse_character_stand()


func _refresh_warehouse_character_stand() -> void:
	if not is_node_ready() or warehouse_stickman == null:
		return
	var sprite := warehouse_stickman.get_node_or_null("WarehouseCharacterSprite") as TextureRect
	if sprite == null:
		return
	sprite.texture = _load_texture_from_path(_get_character_hero_path(selected_character_id))
	sprite.modulate = Color(0.92, 0.90, 0.84, 0.0)
	_fade_in_canvas_item(sprite, Color(0.92, 0.90, 0.84, 0.86), 0.22)
	_start_warehouse_character_idle_motion()


func _start_warehouse_character_idle_motion() -> void:
	if warehouse_character_idle_tween != null and warehouse_character_idle_tween.is_valid():
		warehouse_character_idle_tween.kill()
	var sprite := warehouse_stickman.get_node_or_null("WarehouseCharacterSprite") as TextureRect
	var glow := warehouse_stickman.get_node_or_null("WarehouseCharacterGlow") as PanelContainer
	var shadow := warehouse_stickman.get_node_or_null("WarehouseCharacterShadow") as PanelContainer
	if sprite == null or glow == null or shadow == null:
		return
	sprite.position = warehouse_character_sprite_base_position
	glow.position = warehouse_character_glow_base_position
	shadow.position = warehouse_character_shadow_base_position
	warehouse_character_idle_tween = create_tween()
	warehouse_character_idle_tween.set_loops()
	warehouse_character_idle_tween.set_parallel(true)
	warehouse_character_idle_tween.tween_property(sprite, "position", warehouse_character_sprite_base_position + Vector2(0, -5), 2.4).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	warehouse_character_idle_tween.tween_property(glow, "modulate", Color(1, 1, 1, 0.98), 2.4).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	warehouse_character_idle_tween.tween_property(shadow, "modulate", Color(1, 1, 1, 0.64), 2.4).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	warehouse_character_idle_tween.chain().set_parallel(true)
	warehouse_character_idle_tween.tween_property(sprite, "position", warehouse_character_sprite_base_position, 2.4).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	warehouse_character_idle_tween.tween_property(glow, "modulate", Color(1, 1, 1, 0.72), 2.4).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	warehouse_character_idle_tween.tween_property(shadow, "modulate", Color(1, 1, 1, 0.86), 2.4).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


func _style_item_dialog() -> void:
	item_detail_name.add_theme_color_override("font_color", Color(0.96, 0.90, 0.76, 0.98))
	item_detail_name.add_theme_font_size_override("font_size", 24)
	item_detail_info.add_theme_color_override("font_color", Color(0.84, 0.84, 0.78, 0.94))
	item_detail_info.add_theme_font_size_override("font_size", 16)
	item_detail_info.add_theme_constant_override("line_spacing", 4)
	item_detail_price.add_theme_color_override("font_color", Color(0.92, 0.78, 0.42, 0.96))
	for button: Button in [equip_item_button, unequip_item_button, carry_item_button, collect_item_button, sell_item_button]:
		_apply_bottom_plaque_button(button)
	_apply_button_pair(discard_item_button, Color(0.12, 0.045, 0.036, 0.74), Color(0.64, 0.22, 0.16, 0.78), Color(0.18, 0.06, 0.046, 0.86), Color(0.86, 0.34, 0.22, 0.94))


func _load_character_select_art() -> void:
	_character_card_texture = _load_texture_from_path(CHARACTER_CARD_TEXTURE_PATH)
	_class_badge_textures = {
		"role_1": _load_atlas_region(CHARACTER_CLASS_BADGES_ATLAS_PATH, 4, 0),
		"role_2": _load_atlas_region(CHARACTER_CLASS_BADGES_ATLAS_PATH, 4, 1),
		"role_3": _load_atlas_region(CHARACTER_CLASS_BADGES_ATLAS_PATH, 4, 2),
		"role_4": _load_atlas_region(CHARACTER_CLASS_BADGES_ATLAS_PATH, 4, 3),
	}
	_skill_icon_textures = {
		"active": _load_atlas_region(CHARACTER_SKILL_ICONS_ATLAS_PATH, 2, 0),
		"passive": _load_atlas_region(CHARACTER_SKILL_ICONS_ATLAS_PATH, 2, 1),
	}
	_equipment_slot_icon_textures = {
		"armor": _load_atlas_region(EQUIPMENT_SLOT_ICONS_ATLAS_PATH, 5, 0),
		"weapon": _load_atlas_region(EQUIPMENT_SLOT_ICONS_ATLAS_PATH, 5, 1),
		"backpack": _load_atlas_region(EQUIPMENT_SLOT_ICONS_ATLAS_PATH, 5, 2),
		"accessory": _load_atlas_region(EQUIPMENT_SLOT_ICONS_ATLAS_PATH, 5, 3),
		"safe": _load_atlas_region(EQUIPMENT_SLOT_ICONS_ATLAS_PATH, 5, 4),
	}


func _load_atlas_region(path: String, columns: int, index: int) -> Texture2D:
	var atlas: Texture2D = _load_texture_from_path(path)
	if atlas == null or columns <= 0:
		return null
	var cell_width := float(atlas.get_width()) / float(columns)
	var texture := AtlasTexture.new()
	texture.atlas = atlas
	texture.region = Rect2(cell_width * float(index), 0.0, cell_width, float(atlas.get_height()))
	return texture


func _apply_skill_icon_art(panel: PanelContainer, texture: Texture2D) -> void:
	if texture == null:
		return
	var art := panel.get_node_or_null("SkillIconArt") as TextureRect
	if art == null:
		art = TextureRect.new()
		art.name = "SkillIconArt"
		art.set_anchors_preset(Control.PRESET_FULL_RECT)
		art.offset_left = 8
		art.offset_top = 6
		art.offset_right = -8
		art.offset_bottom = -6
		art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		art.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		art.mouse_filter = Control.MOUSE_FILTER_IGNORE
		panel.add_child(art)
		panel.move_child(art, 0)
	art.texture = texture
	art.modulate = Color(1, 1, 1, 0.58)


func _setup_character_preview_hero() -> void:
	character_preview_stage.clip_contents = true
	_ensure_character_preview_backdrop()
	character_preview_sprite_base_position = character_preview_sprite.position
	character_preview_glow_base_position = character_preview_glow.position
	character_preview_shadow_base_position = character_preview_shadow.position
	character_preview_sprite.mouse_filter = Control.MOUSE_FILTER_IGNORE
	character_preview_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	character_preview_sprite.visible = false
	character_preview_glow.visible = false
	character_preview_shadow.visible = false


func _style_stickman_hero() -> void:
	stickman_head.color = Color(0.64, 0.82, 0.44, 0.92)
	for limb: ColorRect in [stickman_body, stickman_arm_left, stickman_arm_right, stickman_leg_left, stickman_leg_right]:
		limb.color = Color(0.88, 0.93, 0.92, 0.92)


func _setup_character_hero() -> void:
	character_sprite_base_position = character_sprite.position
	character_glow_base_position = character_glow.position
	character_shadow_base_position = character_shadow.position
	character_sprite.mouse_filter = Control.MOUSE_FILTER_IGNORE
	character_sprite.material = null
	_refresh_active_character_hero()


func _refresh_active_character_hero() -> void:
	var hero_texture: Texture2D = _load_texture_from_path(_get_character_hero_path(selected_character_id))
	if hero_texture == null:
		_set_stickman_visible(true)
		character_sprite.visible = false
		character_glow.visible = false
		character_shadow.visible = false
		return
	character_sprite.texture = hero_texture
	character_sprite.visible = true
	character_glow.visible = true
	character_shadow.visible = true
	character_sprite.modulate = Color(1, 1, 1, 0.0)
	character_glow.modulate = Color(1, 1, 1, 0.72)
	character_shadow.modulate = Color(1, 1, 1, 0.84)
	_set_stickman_visible(false)
	_fade_in_canvas_item(character_sprite, Color(1, 1, 1, 1.0), 0.24)
	_start_character_idle_motion()


func _load_texture_from_path(path: String) -> Texture2D:
	if not FileAccess.file_exists(path):
		return null
	var image := Image.new()
	var err := image.load(path)
	if err != OK:
		return null
	return ImageTexture.create_from_image(image)


func _fade_in_canvas_item(item: CanvasItem, target_modulate: Color, duration: float) -> void:
	if item == null:
		return
	var tween := create_tween()
	tween.tween_property(item, "modulate", target_modulate, duration).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)


func _get_character_hero_path(character_id: String) -> String:
	return String(CHARACTER_HERO_PATHS.get(character_id, CHARACTER_HERO_PATHS.get("role_1", "")))


func _apply_character_cutout_material() -> void:
	var shader := Shader.new()
	shader.code = """
shader_type canvas_item;

void fragment() {
	vec4 tex = texture(TEXTURE, UV);
	float max_channel = max(max(tex.r, tex.g), tex.b);
	float min_channel = min(min(tex.r, tex.g), tex.b);
	float saturation = max_channel - min_channel;
	float brightness = dot(tex.rgb, vec3(0.299, 0.587, 0.114));
	float white_bg = smoothstep(0.62, 0.96, brightness) * (1.0 - smoothstep(0.015, 0.22, saturation));
	float alpha = tex.a * (1.0 - white_bg);
	alpha = smoothstep(0.08, 0.96, alpha);
	if (alpha < 0.02) {
		discard;
	}
	vec3 edge_fixed = mix(tex.rgb, tex.rgb * 0.58, white_bg * 0.88);
	COLOR = vec4(edge_fixed, alpha);
}
"""
	var material := ShaderMaterial.new()
	material.shader = shader
	character_sprite.material = material


func _set_stickman_visible(is_visible: bool) -> void:
	for node: CanvasItem in [stickman_head, stickman_body, stickman_arm_left, stickman_arm_right, stickman_leg_left, stickman_leg_right]:
		node.visible = is_visible


func _start_character_idle_motion() -> void:
	if character_idle_tween != null and character_idle_tween.is_valid():
		character_idle_tween.kill()
	character_sprite.position = character_sprite_base_position
	character_glow.position = character_glow_base_position
	character_shadow.position = character_shadow_base_position
	character_idle_tween = create_tween()
	character_idle_tween.set_loops()
	character_idle_tween.set_parallel(true)
	character_idle_tween.tween_property(character_sprite, "position", character_sprite_base_position + Vector2(0, -6), 2.2).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	character_idle_tween.tween_property(character_glow, "position", character_glow_base_position + Vector2(0, -3), 2.2).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	character_idle_tween.tween_property(character_shadow, "position", character_shadow_base_position + Vector2(0, -2), 2.2).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	character_idle_tween.tween_property(character_glow, "modulate", Color(1, 1, 1, 0.98), 2.2).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	character_idle_tween.tween_property(character_shadow, "modulate", Color(1, 1, 1, 0.62), 2.2).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	character_idle_tween.chain().set_parallel(true)
	character_idle_tween.tween_property(character_sprite, "position", character_sprite_base_position, 2.2).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	character_idle_tween.tween_property(character_glow, "position", character_glow_base_position, 2.2).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	character_idle_tween.tween_property(character_shadow, "position", character_shadow_base_position, 2.2).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	character_idle_tween.tween_property(character_glow, "modulate", Color(1, 1, 1, 0.72), 2.2).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	character_idle_tween.tween_property(character_shadow, "modulate", Color(1, 1, 1, 0.84), 2.2).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


func _refresh_character_from_save() -> void:
	selected_character_id = String(SaveManager.active_save.get("character_id", "role_1"))
	var character: Dictionary = _get_character(selected_character_id)
	stage_note.text = "当前角色：%s" % String(character.get("name", "角色模板 1"))
	_refresh_active_character_hero()
	_refresh_warehouse_character_stand()


func _build_avatar_options() -> void:
	for child: Node in avatar_options.get_children():
		child.queue_free()

	for color_hex: String in AVATAR_COLORS:
		var button: Button = Button.new()
		button.custom_minimum_size = Vector2(48, 42)
		button.tooltip_text = color_hex
		button.pressed.connect(_select_avatar_color.bind(color_hex))
		avatar_options.add_child(button)
		_apply_panel_color(button, Color(color_hex))


func _open_settings_page() -> void:
	name_edit.text = String(SaveManager.active_save.get("slot_name", "未命名行动者"))
	selected_avatar_color = String(SaveManager.active_save.get("avatar_color", AVATAR_COLORS[0]))
	_apply_avatar_color(selected_avatar_color)
	_open_page("设置", settings_page)


func _open_warehouse_page() -> void:
	_refresh_warehouse_page()
	_open_page("仓库", warehouse_page)


func _open_shop_page() -> void:
	_open_page("商城", shop_page)
	if selected_shop_category.is_empty():
		var categories: Array[String] = DataManager.get_shop_categories()
		if not categories.is_empty():
			selected_shop_category = categories[0]
	_select_shop_category(selected_shop_category)


func _open_character_page() -> void:
	selected_character_id = String(SaveManager.active_save.get("character_id", "role_1"))
	_refresh_character_preview()
	_open_page("角色选择", character_page)


func _open_collection_page() -> void:
	_refresh_collection_page()
	_open_page("收藏图鉴", collection_page)


func _open_placeholder_page(page_name: String) -> void:
	placeholder_label.text = "%s功能暂未开放。" % page_name
	_open_page(page_name, placeholder_page)


func _open_page(title_text: String, page: Control) -> void:
	page_title.text = title_text
	root_margin.visible = false
	settings_page.visible = page == settings_page
	warehouse_page.visible = page == warehouse_page
	shop_page.visible = page == shop_page
	character_page.visible = page == character_page
	collection_page.visible = page == collection_page
	placeholder_page.visible = page == placeholder_page
	page_layer.visible = true


func _on_back_to_hub_pressed() -> void:
	buy_dialog.visible = false
	item_dialog.visible = false
	page_layer.visible = false
	root_margin.visible = true


func _select_avatar_color(color_hex: String) -> void:
	selected_avatar_color = color_hex
	_apply_avatar_color(selected_avatar_color)


func _on_save_profile_pressed() -> void:
	var trimmed_name: String = name_edit.text.strip_edges()
	if trimmed_name.is_empty():
		_show_hint("玩家名称不能为空。")
		return
	SaveManager.update_profile(trimmed_name, selected_avatar_color)
	_refresh_player_card()
	_on_back_to_hub_pressed()


func _build_shop_categories() -> void:
	for child: Node in shop_category_list.get_children():
		child.queue_free()

	for category: String in DataManager.get_shop_categories():
		var button: Button = Button.new()
		button.text = category if category != selected_shop_category else "[%s]" % category
		button.custom_minimum_size = Vector2(0, 54)
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.pressed.connect(_select_shop_category.bind(category))
		shop_category_list.add_child(button)
		if category == "收集品" and selected_shop_category == "收集品":
			_build_shop_collection_group_buttons()


func _build_shop_collection_group_buttons() -> void:
	var available_groups: Array[String] = _get_available_shop_collection_groups()
	for group_name: String in COLLECTION_GROUP_ORDER:
		if group_name != "全部" and not available_groups.has(group_name):
			continue
		var button: Button = Button.new()
		button.text = "  - %s" % group_name if group_name != selected_shop_collection_group else "  - [%s]" % group_name
		button.custom_minimum_size = Vector2(0, 42)
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.pressed.connect(_select_shop_collection_group.bind(group_name))
		shop_category_list.add_child(button)


func _select_shop_category(category: String) -> void:
	selected_shop_category = category
	if selected_shop_category != "收集品":
		selected_shop_collection_group = "全部"
	elif selected_shop_collection_group.is_empty():
		selected_shop_collection_group = "全部"
	_build_shop_categories()
	_refresh_shop_goods()


func _select_shop_collection_group(group_name: String) -> void:
	selected_shop_category = "收集品"
	selected_shop_collection_group = group_name
	_build_shop_categories()
	_refresh_shop_goods()


func _refresh_shop_goods() -> void:
	for child: Node in shop_goods_grid.get_children():
		child.queue_free()

	for item: Dictionary in DataManager.get_shop_items(selected_shop_category):
		if selected_shop_category == "收集品" and not _shop_item_matches_collection_group(item):
			continue
		shop_goods_grid.add_child(_build_shop_item_card(item))


func _build_shop_item_card(item: Dictionary) -> Button:
	var button: Button = SHOP_ITEM_CARD_SCRIPT.new()
	var group_text: String = String(item.get("collection_group", "")).strip_edges()
	button.configure(item, not group_text.is_empty() and selected_shop_category == "收集品")
	button.pressed.connect(_open_buy_dialog.bind(item))
	return button


func _get_available_shop_collection_groups() -> Array[String]:
	var result: Array[String] = []
	for item: Dictionary in DataManager.get_shop_items("收集品"):
		for group_name: String in _read_item_collection_groups(item):
			if not result.has(group_name):
				result.append(group_name)
	return result


func _shop_item_matches_collection_group(item: Dictionary) -> bool:
	if selected_shop_collection_group == "全部":
		return true
	return _read_item_collection_groups(item).has(selected_shop_collection_group)


func _open_buy_dialog(item: Dictionary) -> void:
	selected_shop_item = item.duplicate(true)
	buy_item_name.text = String(selected_shop_item.get("name", "未命名商品"))
	if DataManager.get_setting_bool("purchase_cost_enabled", false):
		buy_item_price.text = "单价：%d    当前金币：%d" % [int(selected_shop_item.get("price", 0)), SaveManager.get_credits()]
	else:
		buy_item_price.text = "价格：%d（测试阶段不扣金币）" % int(selected_shop_item.get("price", 0))
	var description_text: String = _format_item_lore(selected_shop_item)
	buy_item_description.text = description_text
	buy_item_description.visible = not description_text.is_empty()
	buy_quantity_spin.value = 1.0
	buy_dialog.popup_centered()


func _on_close_buy_pressed() -> void:
	buy_dialog.visible = false


func _on_confirm_buy_pressed() -> void:
	if selected_shop_item.is_empty():
		return
	var quantity: int = int(buy_quantity_spin.value)
	var item_name: String = String(selected_shop_item.get("name", "未命名商品"))
	var total_price: int = int(selected_shop_item.get("price", 0)) * quantity
	if DataManager.get_setting_bool("purchase_cost_enabled", false):
		if not SaveManager.spend_credits(total_price):
			_show_hint("金币不足，无法购买。")
			return
	var added_count: int = SaveManager.add_inventory_item(item_name, quantity, selected_shop_item)
	if DataManager.get_setting_bool("purchase_cost_enabled", false) and added_count < quantity:
		var refund: int = int(selected_shop_item.get("price", 0)) * (quantity - added_count)
		SaveManager.add_credits(refund)
	_refresh_warehouse_page()
	_refresh_player_card()
	buy_dialog.visible = false
	if added_count == quantity:
		_show_hint("购买成功，已加入仓库。")
	elif added_count > 0:
		_show_hint("仓库空间不足，只放入了 %d 件。" % added_count)
	else:
		_show_hint("仓库空间不足，购买未放入。")


func _refresh_warehouse_page() -> void:
	storage_grid.set_items(SaveManager.get_warehouse_items())
	equipment_value.text = "装备价值：%d" % SaveManager.get_equipment_value()
	_refresh_combat_stats()
	_refresh_equipment_labels()
	_refresh_loadout_preview()


func _refresh_loadout_preview() -> void:
	if loadout_backpack_grid == null or loadout_insurance_grid == null or keycase_grid == null:
		return
	var backpack_items: Array[Dictionary] = SaveManager.get_run_backpack_items()
	var insurance_items: Array[Dictionary] = SaveManager.get_run_insurance_items()
	var keycase_items: Array[Dictionary] = SaveManager.get_keycase_items()
	var backpack_capacity: int = SaveManager.get_run_backpack_capacity()
	var insurance_capacity: int = SaveManager.get_run_insurance_capacity()
	var keycase_capacity: int = SaveManager.get_keycase_capacity()
	var backpack_size: Vector2i = _grid_size_from_capacity(backpack_capacity)
	var insurance_size: Vector2i = _grid_size_from_capacity(insurance_capacity)
	var keycase_size := Vector2i(keycase_capacity, 1)
	loadout_backpack_grid.configure_grid(backpack_size.x, backpack_size.y, _preview_cell_size(backpack_capacity))
	loadout_insurance_grid.configure_grid(insurance_size.x, insurance_size.y, _preview_cell_size(insurance_capacity))
	keycase_grid.configure_grid(keycase_size.x, keycase_size.y, 32)
	loadout_backpack_grid.set_items(backpack_items)
	loadout_insurance_grid.set_items(insurance_items)
	keycase_grid.set_items(keycase_items)
	loadout_backpack_summary.text = "%d/%d 格，可携带任意物品" % [SaveManager.get_items_area(backpack_items), backpack_capacity]
	loadout_insurance_summary.text = "%d/%d 格，不能放武器" % [SaveManager.get_items_area(insurance_items), insurance_capacity]
	keycase_summary.text = "%s：%d/%d，死亡不掉" % [SaveManager.get_keycase_tier_display(), SaveManager.get_items_area(keycase_items), keycase_capacity]


func _on_storage_item_left_clicked(_item: Dictionary) -> void:
	pass


func _on_storage_item_dropped(item: Dictionary, global_position: Vector2) -> void:
	var item_id: String = String(item.get("id", ""))
	if item_id.is_empty():
		return
	var result: Dictionary = {}
	var target_slot: String = _get_equipment_slot_at_global(global_position)
	if not target_slot.is_empty():
		result = SaveManager.equip_warehouse_item_to_slot(item_id, target_slot)
	elif keycase_grid != null and _is_global_position_inside(keycase_grid, global_position):
		result = SaveManager.move_warehouse_item_to_keycase(item_id)
	elif loadout_insurance_grid != null and _is_global_position_inside(loadout_insurance_grid, global_position):
		result = SaveManager.move_warehouse_item_to_run_insurance(item_id)
	elif loadout_backpack_grid != null and _is_global_position_inside(loadout_backpack_grid, global_position):
		result = SaveManager.move_warehouse_item_to_run_backpack(item_id)
	elif _is_global_position_inside(storage_grid, global_position):
		var target_cell: Vector2i = storage_grid.get_cell_at_global(global_position)
		result = SaveManager.move_warehouse_item_to_position(item_id, target_cell.x, target_cell.y)
	else:
		result = {"ok": false, "message": "请把物品拖到仓库格子、装备槽、背包、保险箱或钥匙卡包。"}
	_refresh_warehouse_page()
	if not bool(result.get("ok", false)):
		_show_hint(String(result.get("message", "目标位置放不下。")))


func _on_loadout_grid_item_selected(item: Dictionary, container_name: String) -> void:
	_open_readonly_item_dialog(item, _loadout_container_display(container_name))


func _on_loadout_grid_context_requested(item: Dictionary, global_position: Vector2, container_name: String) -> void:
	context_warehouse_item = {}
	context_equipment_slot = ""
	context_loadout_item = item.duplicate(true)
	context_loadout_container = container_name
	warehouse_context_menu.clear()
	warehouse_context_menu.add_item("移回仓库", 8)
	warehouse_context_menu.add_item("详情", 9)
	warehouse_context_menu.position = Vector2i(int(global_position.x), int(global_position.y))
	warehouse_context_menu.popup()


func _on_loadout_grid_item_dropped(item: Dictionary, global_position: Vector2, source_container: String) -> void:
	var item_id: String = String(item.get("id", ""))
	if item_id.is_empty():
		return
	var result: Dictionary = {}
	if _is_global_position_inside(storage_grid, global_position):
		result = _move_loadout_item_to_warehouse(item_id, source_container)
	elif source_container == "keycase":
		if _is_global_position_inside(keycase_grid, global_position):
			var keycase_cell: Vector2i = keycase_grid.get_cell_at_global(global_position)
			result = SaveManager.move_keycase_item_to_position(item_id, keycase_cell.x, keycase_cell.y)
		else:
			result = {"ok": false, "message": "钥匙卡包中的钥匙可拖回仓库或在卡包内移动。"}
	else:
		var target_container: String = ""
		var target_cell := Vector2i(-1, -1)
		if _is_global_position_inside(loadout_backpack_grid, global_position):
			target_container = "backpack"
			target_cell = loadout_backpack_grid.get_cell_at_global(global_position)
		elif _is_global_position_inside(loadout_insurance_grid, global_position):
			target_container = "insurance"
			target_cell = loadout_insurance_grid.get_cell_at_global(global_position)
		if target_container.is_empty():
			result = {"ok": false, "message": "请把物品拖到背包、保险箱或仓库。"}
		else:
			result = SaveManager.move_loadout_item_between_containers(item_id, source_container, target_container, target_cell.x, target_cell.y)
	_refresh_warehouse_page()
	if not bool(result.get("ok", false)):
		_show_hint(String(result.get("message", "目标位置放不下。")))


func _move_loadout_item_to_warehouse(item_id: String, container_name: String) -> Dictionary:
	match container_name:
		"insurance":
			return SaveManager.move_run_insurance_item_to_warehouse(item_id)
		"keycase":
			return SaveManager.move_keycase_item_to_warehouse(item_id)
		_:
			return SaveManager.move_run_backpack_item_to_warehouse(item_id)


func _loadout_container_display(container_name: String) -> String:
	match container_name:
		"insurance":
			return "本局保险箱"
		"keycase":
			return "钥匙卡包"
		_:
			return "本局背包"


func _refresh_collection_page() -> void:
	_build_collection_nav()
	_refresh_collection_gallery()


func _build_collection_nav() -> void:
	for child: Node in collection_nav_list.get_children():
		child.queue_free()

	var title: Label = Label.new()
	title.text = "收藏图鉴"
	title.theme_type_variation = &"HeaderSmall"
	title.add_theme_font_size_override("font_size", 26)
	collection_nav_list.add_child(title)

	for tab_name: String in ["容器", "敌人", "收藏室"]:
		var button: Button = Button.new()
		button.text = tab_name if tab_name != selected_collection_tab else "[%s]" % tab_name
		button.custom_minimum_size = Vector2(0, 64)
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.pressed.connect(_select_collection_tab.bind(tab_name))
		collection_nav_list.add_child(button)


func _select_collection_tab(tab_name: String) -> void:
	selected_collection_tab = tab_name
	_refresh_collection_page()


func _refresh_collection_gallery() -> void:
	for child: Node in collection_gallery_grid.get_children():
		child.queue_free()

	match selected_collection_tab:
		"容器":
			_refresh_container_gallery()
		"敌人":
			_refresh_enemy_gallery()
		_:
			_refresh_red_collection_gallery()


func _refresh_container_gallery() -> void:
	collection_gallery_summary.text = "容器图鉴：介绍不同物资点的爆率等级、搜索数量和出现容器。"
	for category: Dictionary in DataManager.get_loot_container_categories():
		var containers: Array = []
		var containers_value: Variant = category.get("containers", [])
		if containers_value is Array:
			containers = containers_value as Array
		for container_name: Variant in containers:
			var body_text: String = "%s\n数量：%d-%d 件\n稀有加成：%+d\n%s" % [
				String(category.get("category_name", category.get("display_name", "物资点"))),
				int(category.get("search_count_min", 1)),
				int(category.get("search_count_max", 1)),
				int(category.get("search_roll_bonus", 0)),
				String(category.get("description", "")),
			]
			var guaranteed_quality: String = String(category.get("guaranteed_quality", ""))
			if not guaranteed_quality.is_empty():
				body_text += "\n保底品质：%s 及以上" % guaranteed_quality
			var container_icon: Texture2D = CONTAINER_ICON_REGISTRY.get_icon(String(container_name))
			collection_gallery_grid.add_child(_build_gallery_card(String(container_name), body_text, false, Color("2f4148"), container_icon, false))


func _refresh_enemy_gallery() -> void:
	var enemies: Array[Dictionary] = DataManager.get_enemy_gallery_entries()
	collection_gallery_summary.text = "敌人图鉴：当前已配置 %d 类敌人难度模板。" % enemies.size()
	for enemy: Dictionary in enemies:
		var enemy_name: String = String(enemy.get("name", "敌人"))
		var enemy_icon: Texture2D = ENEMY_ICON_REGISTRY.get_icon(enemy_name)
		var context_text: String = _format_enemy_context(enemy)
		var body_text: String = "%s\n血量：%d  护甲：%d\n速度：%d  攻击：%d" % [
			context_text,
			int(enemy.get("hp", 0)),
			int(enemy.get("armor", 0)),
			int(enemy.get("speed", 0)),
			int(enemy.get("attack", 0)),
		]
		collection_gallery_grid.add_child(_build_gallery_card(enemy_name, body_text, false, Color("463536"), enemy_icon, false))


func _refresh_red_collection_gallery() -> void:
	var collected_names: Dictionary = {}
	for item: Dictionary in SaveManager.get_collection_items():
		collected_names[String(item.get("name", ""))] = true
	var red_items: Array[Dictionary] = []
	for item: Dictionary in DataManager.get_shop_items("收集品"):
		if String(item.get("quality", "")) == "红":
			red_items.append(item)
	collection_gallery_summary.text = "收藏室：带出的红色收集品可在仓库中放入这里点亮。已点亮 %d / %d。" % [collected_names.size(), red_items.size()]
	for item: Dictionary in red_items:
		var item_name: String = String(item.get("name", "红色藏品"))
		var lit: bool = bool(collected_names.get(item_name, false))
		var body_text: String = "状态：%s\n大类：%s\n价值：%d\n%s" % [
			"已点亮" if lit else "未点亮",
			String(item.get("collection_group", "收集品")),
			int(item.get("value", item.get("price", 0))),
			String(item.get("description", ""))
		]
		var showcase_texture: Texture2D = ITEM_ICON_REGISTRY.get_specific_icon(item) if lit else COLLECTION_SHOWCASE_REGISTRY.get_texture_for_item(item)
		collection_gallery_grid.add_child(_build_gallery_card(item_name if lit else "未解锁", body_text, not lit, Color("55272a") if lit else Color("23282b"), showcase_texture, true))


func _build_gallery_card(title_text: String, body_text: String, locked: bool, color: Color, showcase_texture: Texture2D = null, art_cover: bool = true) -> PanelContainer:
	var card: PanelContainer = PanelContainer.new()
	card.custom_minimum_size = Vector2(240, 264 if showcase_texture != null else 190)
	var style: StyleBoxFlat = StyleBoxFlat.new()
	style.bg_color = color.darkened(0.35 if locked else 0.05)
	style.border_color = color.lightened(0.22)
	style.border_width_left = 1
	style.border_width_top = 1
	style.border_width_right = 1
	style.border_width_bottom = 1
	style.corner_radius_top_left = 4
	style.corner_radius_top_right = 4
	style.corner_radius_bottom_left = 4
	style.corner_radius_bottom_right = 4
	card.add_theme_stylebox_override("panel", style)

	var margin: MarginContainer = MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 14)
	margin.add_theme_constant_override("margin_top", 12)
	margin.add_theme_constant_override("margin_right", 14)
	margin.add_theme_constant_override("margin_bottom", 12)
	var vbox: VBoxContainer = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 8)
	if showcase_texture != null:
		var art_frame := PanelContainer.new()
		art_frame.custom_minimum_size = Vector2(0, 112)
		var art_style := StyleBoxFlat.new()
		art_style.bg_color = Color(0.03, 0.04, 0.045, 0.96)
		art_style.border_color = color.lightened(0.12)
		art_style.border_width_left = 1
		art_style.border_width_top = 1
		art_style.border_width_right = 1
		art_style.border_width_bottom = 1
		art_style.corner_radius_top_left = 4
		art_style.corner_radius_top_right = 4
		art_style.corner_radius_bottom_left = 4
		art_style.corner_radius_bottom_right = 4
		art_frame.add_theme_stylebox_override("panel", art_style)
		var art_texture := TextureRect.new()
		art_texture.texture = showcase_texture
		art_texture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		art_texture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED if art_cover else TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		art_texture.mouse_filter = Control.MOUSE_FILTER_IGNORE
		art_texture.modulate = Color(0.42, 0.44, 0.46, 0.55) if locked else Color(1, 1, 1, 1)
		art_texture.set_anchors_preset(Control.PRESET_FULL_RECT)
		art_texture.offset_left = 0
		art_texture.offset_top = 0
		art_texture.offset_right = 0
		art_texture.offset_bottom = 0
		art_frame.add_child(art_texture)
		var art_shade := ColorRect.new()
		art_shade.color = Color(0, 0, 0, 0.14 if locked else 0.08)
		art_shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
		art_shade.set_anchors_preset(Control.PRESET_FULL_RECT)
		art_shade.offset_left = 0
		art_shade.offset_top = 0
		art_shade.offset_right = 0
		art_shade.offset_bottom = 0
		art_frame.add_child(art_shade)
		vbox.add_child(art_frame)
	var title: Label = Label.new()
	title.text = title_text
	title.add_theme_font_size_override("font_size", 20)
	title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var body: Label = Label.new()
	body.text = body_text
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.modulate = Color(0.72, 0.78, 0.78, 1.0) if locked else Color.WHITE
	vbox.add_child(title)
	vbox.add_child(body)
	margin.add_child(vbox)
	card.add_child(margin)
	return card


func _format_enemy_context(enemy: Dictionary) -> String:
	var map_name: String = String(enemy.get("map_name", "default"))
	var mode_name: String = String(enemy.get("mode_name", "default"))
	if map_name == "default":
		return "通用模板：%s" % mode_name
	if mode_name == "default":
		return "地图：%s" % map_name
	return "%s - %s" % [map_name, mode_name]


func _open_item_dialog(item: Dictionary) -> void:
	selected_warehouse_item = item.duplicate(true)
	selected_equipment_slot = ""
	var item_name: String = String(selected_warehouse_item.get("name", "未命名物品"))
	var quality: String = String(selected_warehouse_item.get("quality", "白"))
	var category: String = String(selected_warehouse_item.get("category", "杂物"))
	var item_w: int = int(selected_warehouse_item.get("w", 1))
	var item_h: int = int(selected_warehouse_item.get("h", 1))
	var sell_value: int = int(selected_warehouse_item.get("sell_value", selected_warehouse_item.get("value", 0)))
	item_detail_name.text = item_name
	_apply_item_detail_showcase(selected_warehouse_item)
	item_detail_info.text = _build_item_detail_text(selected_warehouse_item, "品质：%s\n类别：%s\n尺寸：%dx%d" % [quality, category, item_w, item_h])
	item_detail_price.text = "出售可获得金币：%d" % sell_value
	equip_item_button.text = "穿戴"
	equip_item_button.visible = SaveManager.can_equip_category(category)
	carry_item_button.visible = _can_carry_item_to_run(selected_warehouse_item)
	collect_item_button.visible = category == "收集品" and quality == "红"
	unequip_item_button.visible = false
	sell_item_button.visible = true
	discard_item_button.visible = true
	item_dialog.popup_centered()


func _open_readonly_item_dialog(item: Dictionary, location_name: String) -> void:
	selected_warehouse_item = {}
	selected_equipment_slot = ""
	var item_name: String = String(item.get("name", "未命名物品"))
	var quality: String = String(item.get("quality", "白"))
	var category: String = String(item.get("category", "杂物"))
	var item_w: int = int(item.get("w", 1))
	var item_h: int = int(item.get("h", 1))
	item_detail_name.text = item_name
	_apply_item_detail_showcase(item)
	item_detail_info.text = _build_item_detail_text(item, "当前位置：%s\n品质：%s\n类别：%s\n尺寸：%dx%d" % [location_name, quality, category, item_w, item_h])
	item_detail_price.text = "可拖回仓库，或在携带格子内调整位置。"
	equip_item_button.visible = false
	carry_item_button.visible = false
	collect_item_button.visible = false
	unequip_item_button.visible = false
	sell_item_button.visible = false
	discard_item_button.visible = false
	item_dialog.popup_centered()


func _can_carry_item_to_run(item: Dictionary) -> bool:
	return not item.is_empty()


func _can_move_item_to_insurance(item: Dictionary) -> bool:
	return not item.is_empty() and String(item.get("category", "")) != "武器"


func _can_move_item_to_keycase(item: Dictionary) -> bool:
	return String(item.get("category", "")) == "钥匙"


func _on_close_item_pressed() -> void:
	item_dialog.visible = false
	selected_equipment_slot = ""


func _setup_warehouse_context_menu() -> void:
	warehouse_context_menu = PopupMenu.new()
	warehouse_context_menu.name = "WarehouseContextMenu"
	warehouse_context_menu.id_pressed.connect(_on_warehouse_context_menu_id_pressed)
	add_child(warehouse_context_menu)


func _on_storage_item_context_requested(item: Dictionary, global_position: Vector2) -> void:
	context_warehouse_item = item.duplicate(true)
	context_equipment_slot = ""
	context_loadout_item = {}
	context_loadout_container = ""
	warehouse_context_menu.clear()
	if SaveManager.can_equip_category(String(item.get("category", ""))):
		warehouse_context_menu.add_item("穿戴", 1)
	if _can_carry_item_to_run(item):
		warehouse_context_menu.add_item("带入背包", 5)
	if _can_move_item_to_insurance(item):
		warehouse_context_menu.add_item("放入保险箱", 6)
	if _can_move_item_to_keycase(item):
		warehouse_context_menu.add_item("放入钥匙卡包", 7)
	warehouse_context_menu.add_item("详情", 2)
	warehouse_context_menu.position = Vector2i(int(global_position.x), int(global_position.y))
	warehouse_context_menu.popup()


func _open_equipment_context_menu(slot_name: String, global_position: Vector2) -> void:
	var item: Dictionary = SaveManager.get_equipment_item(slot_name)
	if item.is_empty():
		return
	context_warehouse_item = {}
	context_equipment_slot = slot_name
	context_loadout_item = {}
	context_loadout_container = ""
	warehouse_context_menu.clear()
	warehouse_context_menu.add_item("卸下", 3)
	warehouse_context_menu.add_item("详情", 4)
	warehouse_context_menu.position = Vector2i(int(global_position.x), int(global_position.y))
	warehouse_context_menu.popup()


func _on_warehouse_context_menu_id_pressed(id: int) -> void:
	match id:
		1:
			_equip_context_warehouse_item()
		2:
			if not context_warehouse_item.is_empty():
				_open_item_dialog(context_warehouse_item)
		3:
			_unequip_context_equipment()
		4:
			if not context_equipment_slot.is_empty():
				_open_equipment_dialog(context_equipment_slot)
		5:
			_carry_context_warehouse_item()
		6:
			_insure_context_warehouse_item()
		7:
			_keycase_context_warehouse_item()
		8:
			_move_context_loadout_item_to_warehouse()
		9:
			if not context_loadout_item.is_empty():
				_open_readonly_item_dialog(context_loadout_item, _loadout_container_display(context_loadout_container))


func _equip_context_warehouse_item() -> void:
	if context_warehouse_item.is_empty():
		return
	var result: Dictionary = SaveManager.equip_warehouse_item(String(context_warehouse_item.get("id", "")))
	context_warehouse_item = {}
	_refresh_warehouse_page()
	if not bool(result.get("ok", false)):
		_show_hint(String(result.get("message", "装备失败。")))


func _unequip_context_equipment() -> void:
	if context_equipment_slot.is_empty():
		return
	var result: Dictionary = SaveManager.unequip_item(context_equipment_slot)
	context_equipment_slot = ""
	_refresh_warehouse_page()
	if not bool(result.get("ok", false)):
		_show_hint(String(result.get("message", "卸下失败。")))


func _carry_context_warehouse_item() -> void:
	if context_warehouse_item.is_empty():
		return
	var result: Dictionary = SaveManager.move_warehouse_item_to_run_backpack(String(context_warehouse_item.get("id", "")))
	context_warehouse_item = {}
	_refresh_warehouse_page()
	if bool(result.get("ok", false)):
		_show_hint(String(result.get("message", "已放入本局背包。")))
	else:
		_show_hint(String(result.get("message", "放入失败。")))


func _insure_context_warehouse_item() -> void:
	if context_warehouse_item.is_empty():
		return
	var result: Dictionary = SaveManager.move_warehouse_item_to_run_insurance(String(context_warehouse_item.get("id", "")))
	context_warehouse_item = {}
	_refresh_warehouse_page()
	if bool(result.get("ok", false)):
		_show_hint(String(result.get("message", "已放入本局保险箱。")))
	else:
		_show_hint(String(result.get("message", "放入失败。")))


func _keycase_context_warehouse_item() -> void:
	if context_warehouse_item.is_empty():
		return
	var result: Dictionary = SaveManager.move_warehouse_item_to_keycase(String(context_warehouse_item.get("id", "")))
	context_warehouse_item = {}
	_refresh_warehouse_page()
	if bool(result.get("ok", false)):
		_show_hint(String(result.get("message", "已放入钥匙卡包。")))
	else:
		_show_hint(String(result.get("message", "放入失败。")))


func _move_context_loadout_item_to_warehouse() -> void:
	if context_loadout_item.is_empty():
		return
	var result: Dictionary = _move_loadout_item_to_warehouse(String(context_loadout_item.get("id", "")), context_loadout_container)
	context_loadout_item = {}
	context_loadout_container = ""
	_refresh_warehouse_page()
	if bool(result.get("ok", false)):
		_show_hint(String(result.get("message", "已移回仓库。")))
	else:
		_show_hint(String(result.get("message", "移回失败。")))


func _on_sell_item_pressed() -> void:
	if selected_warehouse_item.is_empty():
		return
	var item_id: String = String(selected_warehouse_item.get("id", ""))
	var gained_credits: int = SaveManager.sell_warehouse_item(item_id)
	selected_warehouse_item = {}
	item_dialog.visible = false
	_refresh_warehouse_page()
	_refresh_player_card()
	if gained_credits > 0:
		_show_hint("出售成功，获得 %d 金币。" % gained_credits)
	else:
		_show_hint("出售失败：物品不存在或价值为 0。")


func _on_discard_item_pressed() -> void:
	if selected_warehouse_item.is_empty():
		return
	var item_id: String = String(selected_warehouse_item.get("id", ""))
	var result: Dictionary = SaveManager.discard_warehouse_item(item_id)
	selected_warehouse_item = {}
	item_dialog.visible = false
	_refresh_warehouse_page()
	if bool(result.get("ok", false)):
		_show_hint(String(result.get("message", "已丢弃物品。")))
	else:
		_show_hint(String(result.get("message", "丢弃失败。")))


func _on_equip_item_pressed() -> void:
	if selected_warehouse_item.is_empty():
		return
	var item_id: String = String(selected_warehouse_item.get("id", ""))
	var result: Dictionary = SaveManager.equip_warehouse_item(item_id)
	selected_warehouse_item = {}
	item_dialog.visible = false
	_refresh_warehouse_page()
	if not bool(result.get("ok", false)):
		_show_hint(String(result.get("message", "装备失败。")))


func _on_carry_item_pressed() -> void:
	if selected_warehouse_item.is_empty():
		return
	var item_id: String = String(selected_warehouse_item.get("id", ""))
	var result: Dictionary = SaveManager.move_warehouse_item_to_run_backpack(item_id)
	selected_warehouse_item = {}
	item_dialog.visible = false
	_refresh_warehouse_page()
	if bool(result.get("ok", false)):
		_show_hint(String(result.get("message", "已放入本局背包。")))
	else:
		_show_hint(String(result.get("message", "放入失败。")))


func _on_collect_item_pressed() -> void:
	if selected_warehouse_item.is_empty():
		return
	var item_id: String = String(selected_warehouse_item.get("id", ""))
	var result: Dictionary = SaveManager.move_warehouse_item_to_collection(item_id)
	selected_warehouse_item = {}
	item_dialog.visible = false
	_refresh_warehouse_page()
	_refresh_collection_page()
	if bool(result.get("ok", false)):
		_show_hint(String(result.get("message", "已点亮收藏图鉴。")))
	else:
		_show_hint(String(result.get("message", "收藏失败。")))


func _open_equipment_dialog(slot_name: String) -> void:
	var item: Dictionary = SaveManager.get_equipment_item(slot_name)
	if item.is_empty():
		_show_hint("%s槽位还没有装备。" % _equipment_slot_display(slot_name))
		return
	selected_warehouse_item = item.duplicate(true)
	selected_equipment_slot = slot_name
	var item_name: String = String(item.get("name", "未命名装备"))
	var quality: String = String(item.get("quality", "白"))
	var category: String = String(item.get("category", "装备"))
	var item_w: int = int(item.get("w", 1))
	var item_h: int = int(item.get("h", 1))
	item_detail_name.text = item_name
	_apply_item_detail_showcase(item)
	item_detail_info.text = _build_item_detail_text(item, "已装备：%s\n品质：%s\n类别：%s\n尺寸：%dx%d" % [_equipment_slot_display(slot_name), quality, category, item_w, item_h])
	item_detail_price.text = "装备价值：%d" % int(item.get("value", 0))
	unequip_item_button.text = "卸下"
	equip_item_button.visible = false
	carry_item_button.visible = false
	collect_item_button.visible = false
	sell_item_button.visible = false
	discard_item_button.visible = false
	unequip_item_button.visible = true
	item_dialog.popup_centered()


func _on_unequip_item_pressed() -> void:
	if selected_equipment_slot.is_empty():
		return
	var result: Dictionary = SaveManager.unequip_item(selected_equipment_slot)
	selected_equipment_slot = ""
	selected_warehouse_item = {}
	item_dialog.visible = false
	_refresh_warehouse_page()
	if not bool(result.get("ok", false)):
		_show_hint(String(result.get("message", "卸下失败。")))


func _build_character_list() -> void:
	_character_option_buttons.clear()
	_character_option_labels.clear()
	_character_option_icons.clear()
	_character_option_badges.clear()
	for child: Node in character_list.get_children():
		child.queue_free()

	for character: Dictionary in DataManager.get_characters():
		var button: Button = Button.new()
		var character_id: String = String(character.get("id", "role_1"))
		var character_name: String = String(character.get("name", "瑙掕壊"))
		button.custom_minimum_size = Vector2(148, 108)
		button.text = ""
		button.clip_contents = true
		button.pressed.connect(_select_character_preview.bind(character_id))
		character_list.add_child(button)
		_character_option_buttons[character_id] = button
		if _character_card_texture != null:
			var card_texture := TextureRect.new()
			card_texture.name = "CardTexture"
			card_texture.set_anchors_preset(Control.PRESET_FULL_RECT)
			card_texture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			card_texture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
			card_texture.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
			card_texture.mouse_filter = Control.MOUSE_FILTER_IGNORE
			card_texture.texture = _character_card_texture
			card_texture.modulate = Color(1, 1, 1, 0.24)
			button.add_child(card_texture)
		var badge := TextureRect.new()
		badge.name = "ClassBadge"
		badge.anchor_left = 1.0
		badge.anchor_right = 1.0
		badge.anchor_top = 0.0
		badge.anchor_bottom = 0.0
		badge.offset_left = -42
		badge.offset_top = 7
		badge.offset_right = -8
		badge.offset_bottom = 41
		badge.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		badge.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		badge.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
		badge.texture = _class_badge_textures.get(character_id)
		button.add_child(badge)
		_character_option_badges[character_id] = badge
		var content := VBoxContainer.new()
		content.name = "OptionContent"
		content.set_anchors_preset(Control.PRESET_FULL_RECT)
		content.offset_left = 8
		content.offset_top = 7
		content.offset_right = -8
		content.offset_bottom = -7
		content.mouse_filter = Control.MOUSE_FILTER_IGNORE
		content.alignment = BoxContainer.ALIGNMENT_CENTER
		content.add_theme_constant_override("separation", 4)
		button.add_child(content)
		var portrait := TextureRect.new()
		portrait.name = "Portrait"
		portrait.custom_minimum_size = Vector2(0, 62)
		portrait.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		portrait.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE
		portrait.texture = _load_character_head_texture(character_id)
		content.add_child(portrait)
		var divider := ColorRect.new()
		divider.name = "Divider"
		divider.custom_minimum_size = Vector2(0, 1)
		divider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		divider.color = Color(0.74, 0.60, 0.30, 0.24)
		divider.mouse_filter = Control.MOUSE_FILTER_IGNORE
		content.add_child(divider)
		var name_label := Label.new()
		name_label.name = "NameLabel"
		name_label.text = character_name
		name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		name_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		name_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		name_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		content.add_child(name_label)
		_character_option_icons[character_id] = portrait
		_character_option_labels[character_id] = name_label
		button.move_child(badge, button.get_child_count() - 1)
		_apply_character_option_style(button, Color(String(character.get("color", "#B2E870"))), false)


func _select_character_preview(character_id: String) -> void:
	selected_character_id = character_id
	_refresh_character_preview()


func _refresh_character_preview() -> void:
	var character: Dictionary = _get_character(selected_character_id)
	var character_name: String = String(character.get("name", "瑙掕壊妯℃澘 1"))
	var character_color: String = String(character.get("color", "#B2E870"))
	character_preview_name.text = character_name
	character_preview_label.text = ""
	active_skill_text.text = _format_character_skill_card(character, "active", "active_skill", "主动技能")
	passive_skill_text.text = _format_character_skill_card(character, "passive", "passive_skill", "被动技能")
	_apply_character_preview_style(Color(character_color))
	_refresh_character_preview_sprite()
	_refresh_character_option_states()


func _on_select_character_pressed() -> void:
	SaveManager.update_character(selected_character_id)
	_refresh_character_from_save()
	_on_back_to_hub_pressed()


func _refresh_character_preview_sprite() -> void:
	var hero_texture: Texture2D = _load_texture_from_path(_get_character_hero_path(selected_character_id))
	if hero_texture == null:
		character_preview_sprite.visible = false
		character_preview_glow.visible = false
		character_preview_shadow.visible = false
		character_preview_label.text = "角色外观"
		return
	character_preview_sprite.texture = hero_texture
	character_preview_sprite.visible = true
	character_preview_glow.visible = true
	character_preview_shadow.visible = true
	character_preview_label.text = ""
	var preview_character := _get_character(selected_character_id)
	_apply_character_preview_layout(String(preview_character.get("id", "role_1")))
	character_preview_sprite.modulate = Color(1, 1, 1, 0.0)
	character_preview_glow.modulate = Color(1, 1, 1, 0.66)
	character_preview_shadow.modulate = Color(1, 1, 1, 0.86)
	_fade_in_canvas_item(character_preview_sprite, Color(1, 1, 1, 1.0), 0.24)
	_start_character_preview_idle_motion()


func _start_character_preview_idle_motion() -> void:
	if character_preview_idle_tween != null and character_preview_idle_tween.is_valid():
		character_preview_idle_tween.kill()
	character_preview_sprite.position = character_preview_sprite_base_position
	character_preview_glow.position = character_preview_glow_base_position
	character_preview_shadow.position = character_preview_shadow_base_position
	character_preview_idle_tween = create_tween()
	character_preview_idle_tween.set_loops()
	character_preview_idle_tween.set_parallel(true)
	character_preview_idle_tween.tween_property(character_preview_sprite, "position", character_preview_sprite_base_position + Vector2(0, -8), 2.6).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	character_preview_idle_tween.parallel().tween_property(character_preview_glow, "position", character_preview_glow_base_position + Vector2(0, -3), 2.6).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	character_preview_idle_tween.parallel().tween_property(character_preview_shadow, "position", character_preview_shadow_base_position + Vector2(0, -2), 2.6).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	character_preview_idle_tween.parallel().tween_property(character_preview_glow, "modulate", Color(1, 1, 1, 0.96), 2.6).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	character_preview_idle_tween.parallel().tween_property(character_preview_shadow, "modulate", Color(1, 1, 1, 0.62), 2.6).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	character_preview_idle_tween.tween_property(character_preview_sprite, "position", character_preview_sprite_base_position, 2.6).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	character_preview_idle_tween.parallel().tween_property(character_preview_glow, "position", character_preview_glow_base_position, 2.6).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	character_preview_idle_tween.parallel().tween_property(character_preview_shadow, "position", character_preview_shadow_base_position, 2.6).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	character_preview_idle_tween.parallel().tween_property(character_preview_glow, "modulate", Color(1, 1, 1, 0.66), 2.6).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	character_preview_idle_tween.parallel().tween_property(character_preview_shadow, "modulate", Color(1, 1, 1, 0.86), 2.6).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


func _apply_character_preview_style(base_color: Color) -> void:
	var frame_fill := Color(0.028, 0.026, 0.020, 0.48)
	var frame_border := base_color.lerp(Color(0.72, 0.60, 0.28, 1.0), 0.42)
	_apply_hero_panel(character_preview_box, frame_fill, frame_border, 6, 16)
	var preview_glow_color := base_color.darkened(0.2)
	preview_glow_color.a = 0.10
	_apply_hero_glow(character_preview_glow, preview_glow_color, Color(0, 0, 0, 0), 44)
	_apply_hero_glow(character_preview_shadow, Color(0.00, 0.00, 0.00, 0.30), Color(0, 0, 0, 0), 24)
	active_skill_icon.modulate = base_color.lerp(Color(0.80, 0.72, 0.46, 1.0), 0.22)
	passive_skill_icon.modulate = base_color.lerp(Color(0.70, 0.82, 0.74, 1.0), 0.18)
	_apply_character_preview_backdrop_tint(base_color)


func _refresh_character_option_states() -> void:
	for character_id: String in _character_option_buttons.keys():
		var button: Button = _character_option_buttons[character_id]
		var character: Dictionary = _get_character(character_id)
		_apply_character_option_style(
			button,
			Color(String(character.get("color", "#B2E870"))),
			character_id == selected_character_id
		)


func _apply_character_option_style(button: Button, accent: Color, selected: bool) -> void:
	var normal_fill := Color(0.055, 0.052, 0.042, 0.82)
	var normal_border := accent.lerp(Color(0.60, 0.48, 0.22, 1.0), 0.45)
	normal_border.a = 0.70
	var hover_fill := Color(0.095, 0.078, 0.050, 0.92)
	var hover_border := accent.lerp(Color(0.84, 0.68, 0.30, 1.0), 0.35)
	hover_border.a = 0.92
	var pressed_fill := Color(0.060, 0.050, 0.034, 0.96)
	var pressed_border := accent.lerp(Color(0.76, 0.60, 0.24, 1.0), 0.40)
	pressed_border.a = 0.90
	if selected:
		normal_fill = Color(0.13, 0.10, 0.055, 0.96)
		normal_border = accent.lerp(Color(0.92, 0.76, 0.32, 1.0), 0.30)
		normal_border.a = 0.96
		hover_fill = normal_fill
		hover_border = normal_border
		pressed_fill = Color(0.09, 0.08, 0.05, 0.98)
		pressed_border = normal_border
	button.add_theme_stylebox_override("normal", _bottom_plaque_button_style(normal_fill, normal_border, 0.28))
	button.add_theme_stylebox_override("hover", _bottom_plaque_button_style(hover_fill, hover_border, 0.34))
	button.add_theme_stylebox_override("pressed", _bottom_plaque_button_style(pressed_fill, pressed_border, 0.20))
	button.add_theme_color_override("font_color", Color(0.94, 0.91, 0.84, 0.98))
	button.add_theme_color_override("font_hover_color", Color(0.98, 0.95, 0.88, 1.0))
	button.add_theme_color_override("font_pressed_color", Color(0.86, 0.83, 0.76, 0.98))
	button.add_theme_constant_override("h_separation", 6)
	var character_id := ""
	for key: String in _character_option_buttons.keys():
		if _character_option_buttons[key] == button:
			character_id = key
			break
	if not character_id.is_empty():
		var label: Label = _character_option_labels.get(character_id)
		if label != null:
			label.add_theme_font_size_override("font_size", 17 if selected else 15)
			label.add_theme_color_override("font_color", Color(0.95, 0.92, 0.84, 0.98))
		var portrait: TextureRect = _character_option_icons.get(character_id)
		if portrait != null:
			portrait.modulate = Color(1, 1, 1, 1.0 if selected else 0.92)
		var card_texture := button.get_node_or_null("CardTexture") as TextureRect
		if card_texture != null:
			card_texture.modulate = Color(1, 1, 1, 0.34 if selected else 0.22)
		var badge := _character_option_badges.get(character_id) as TextureRect
		if badge != null:
			badge.modulate = Color(1, 1, 1, 0.96 if selected else 0.68)
		var divider := button.get_node_or_null("OptionContent/Divider") as ColorRect
		if divider != null:
			divider.color = accent.lerp(Color(0.88, 0.70, 0.32, 1.0), 0.36)
			divider.color.a = 0.54 if selected else 0.22


func _apply_character_preview_layout(character_id: String) -> void:
	character_preview_sprite.size = Vector2(425, 353)
	character_preview_glow.size = Vector2(380, 76)
	character_preview_shadow.size = Vector2(172, 20)
	match character_id:
		"role_2":
			character_preview_sprite.position = Vector2(74, 20)
			character_preview_glow.position = Vector2(142, 346)
			character_preview_shadow.position = Vector2(232, 374)
		"role_3":
			character_preview_sprite.position = Vector2(92, 22)
			character_preview_glow.position = Vector2(140, 348)
			character_preview_shadow.position = Vector2(222, 376)
		"role_4":
			character_preview_sprite.position = Vector2(76, 22)
			character_preview_glow.position = Vector2(148, 350)
			character_preview_shadow.position = Vector2(226, 376)
		_:
			character_preview_sprite.position = Vector2(76, 20)
			character_preview_glow.position = Vector2(140, 344)
			character_preview_shadow.position = Vector2(224, 374)
	character_preview_sprite_base_position = character_preview_sprite.position
	character_preview_glow_base_position = character_preview_glow.position
	character_preview_shadow_base_position = character_preview_shadow.position


func _ensure_character_preview_backdrop() -> void:
	if character_preview_stage.get_node_or_null("Backdrop") == null:
		var backdrop := TextureRect.new()
		backdrop.name = "Backdrop"
		backdrop.set_anchors_preset(Control.PRESET_FULL_RECT)
		backdrop.offset_left = 8
		backdrop.offset_top = 8
		backdrop.offset_right = -8
		backdrop.offset_bottom = -8
		backdrop.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		backdrop.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		backdrop.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		backdrop.mouse_filter = Control.MOUSE_FILTER_IGNORE
		backdrop.texture = _load_texture_from_path(CHARACTER_SELECT_BACKGROUND_PATH)
		backdrop.modulate = Color(1, 1, 1, 1)
		character_preview_stage.add_child(backdrop)
		character_preview_stage.move_child(backdrop, 0)
	if character_preview_stage.get_node_or_null("BackdropShade") == null:
		var shade := ColorRect.new()
		shade.name = "BackdropShade"
		shade.set_anchors_preset(Control.PRESET_FULL_RECT)
		shade.offset_left = 8
		shade.offset_top = 8
		shade.offset_right = -8
		shade.offset_bottom = -8
		shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
		shade.color = Color(0, 0, 0, 0)
		character_preview_stage.add_child(shade)
		character_preview_stage.move_child(shade, 1)


func _apply_character_preview_backdrop_tint(base_color: Color) -> void:
	var backdrop: TextureRect = character_preview_stage.get_node_or_null("Backdrop")
	if backdrop != null:
		backdrop.modulate = Color(1, 1, 1, 1)
	var shade: ColorRect = character_preview_stage.get_node_or_null("BackdropShade")
	if shade != null:
		shade.color = Color(0, 0, 0, 0)


func _load_character_head_texture(character_id: String) -> Texture2D:
	var path := _get_character_hero_path(character_id)
	if not FileAccess.file_exists(path):
		return null
	var image := Image.new()
	var err := image.load(path)
	if err != OK:
		return null
	var crop_rect: Rect2 = CHARACTER_HEAD_CROP_RECTS.get(character_id, Rect2(0.22, 0.02, 0.42, 0.26))
	var x := int(round(crop_rect.position.x * image.get_width()))
	var y := int(round(crop_rect.position.y * image.get_height()))
	var w := int(round(crop_rect.size.x * image.get_width()))
	var h := int(round(crop_rect.size.y * image.get_height()))
	x = clampi(x, 0, max(image.get_width() - 1, 0))
	y = clampi(y, 0, max(image.get_height() - 1, 0))
	w = clampi(w, 1, image.get_width() - x)
	h = clampi(h, 1, image.get_height() - y)
	var head := Image.create(w, h, false, image.get_format())
	head.blit_rect(image, Rect2i(x, y, w, h), Vector2i.ZERO)
	return ImageTexture.create_from_image(head)


func _format_character_skill_card(character: Dictionary, legacy_key: String, detail_key: String, fallback_title: String) -> String:
	var detail: Variant = character.get(detail_key, {})
	if detail is Dictionary:
		var detail_dict: Dictionary = detail
		var detail_name: String = String(detail_dict.get("name", "")).strip_edges()
		var detail_desc: String = String(detail_dict.get("description", "")).strip_edges()
		var normalized_name: String = detail_name.replace("待配置", "").strip_edges()
		var normalized_desc: String = detail_desc.replace("待配置", "").strip_edges()
		if not normalized_name.is_empty() and not normalized_desc.is_empty():
			return "%s\n%s" % [detail_name, detail_desc]
	var legacy_text: String = String(character.get(legacy_key, "")).strip_edges()
	if legacy_text.is_empty():
		return "%s：待补充。" % fallback_title
	return legacy_text


func _get_character(character_id: String) -> Dictionary:
	return DataManager.get_character(character_id)


func _apply_avatar_color(color_hex: String) -> void:
	_apply_panel_color(avatar_frame, Color(color_hex))


func _apply_panel_color(panel: Control, color: Color) -> void:
	var style: StyleBoxFlat = StyleBoxFlat.new()
	style.bg_color = color
	style.border_color = color.darkened(0.35)
	style.border_width_left = 2
	style.border_width_top = 2
	style.border_width_right = 2
	style.border_width_bottom = 2
	style.corner_radius_top_left = 4
	style.corner_radius_top_right = 4
	style.corner_radius_bottom_left = 4
	style.corner_radius_bottom_right = 4
	panel.add_theme_stylebox_override("panel", style)


func _select_map(map_name: String) -> void:
	selected_map = map_name
	selected_map_label.text = selected_map
	map_desc_label.text = SaveManager.get_map_description(selected_map)
	map_wheel.set_selected_map(selected_map)

	var modes: Array[String] = SaveManager.get_map_modes(selected_map)
	if modes.is_empty():
		selected_mode = ""
		_set_mode_availability([])
		return

	selected_mode = String(modes[0])
	_set_mode_availability(modes)
	_refresh_mode_button_states()


func _select_mode(mode_name: String) -> void:
	selected_mode = mode_name
	_refresh_mode_button_states()


func _set_mode_availability(modes: Array[String]) -> void:
	var has_normal: bool = modes.has("鍑￠櫟")
	var has_secret: bool = modes.has("绉橀櫟")
	var has_top_secret: bool = modes.has("澶╅櫟")

	mode_normal_button.visible = has_normal
	mode_secret_button.visible = has_secret
	mode_top_secret_button.visible = has_top_secret
	mode_locked_label.visible = modes.is_empty()


func _refresh_mode_button_states() -> void:
	mode_normal_button.button_pressed = selected_mode == "鍑￠櫟"
	mode_secret_button.button_pressed = selected_mode == "绉橀櫟"
	mode_top_secret_button.button_pressed = selected_mode == "澶╅櫟"


func _on_start_run_button_pressed() -> void:
	if selected_mode.is_empty():
		_show_hint("请先选择地图和模式。")
		return
	SaveManager.prepare_run(selected_map, selected_mode)
	get_tree().change_scene_to_file("res://scenes/run_prep.tscn")


func _on_quit_game_pressed() -> void:
	SaveManager.save_active()
	get_tree().change_scene_to_file("res://scenes/start_menu.tscn")


func _show_hint(message: String) -> void:
	hint_dialog.dialog_text = message
	hint_dialog.popup_centered()


func _refresh_equipment_labels() -> void:
	_set_equipment_label(armor_label, "盔甲", SaveManager.get_equipment_item("armor"))
	_set_equipment_label(accessory_label, "饰品", SaveManager.get_equipment_item("accessory"))
	_set_equipment_label(backpack_label, "背包", SaveManager.get_equipment_item("backpack"))
	_set_equipment_label(weapon_label, "武器", SaveManager.get_equipment_item("weapon"))
	_set_equipment_label(safe_label, "保险", SaveManager.get_equipment_item("safe"))


func _set_equipment_label(label: Label, slot_title: String, item: Dictionary) -> void:
	label.clip_text = false
	label.autowrap_mode = TextServer.AUTOWRAP_OFF
	if item.is_empty():
		label.add_theme_color_override("font_color", Color("#F4F7F7"))
		label.text = slot_title
		_apply_equipment_slot_item_state(label, Color(0.55, 0.43, 0.22, 0.48), false)
		return
	var quality: String = String(item.get("quality", "白"))
	var quality_color: Color = SaveManager.get_quality_color(quality)
	label.add_theme_color_override("font_color", quality_color)
	_apply_equipment_slot_item_state(label, quality_color, true)
	var label_lines: Array[String] = [
		slot_title,
		_format_equipment_name_for_slot(String(item.get("name", "未命名装备")), slot_title),
	]
	if slot_title == "盔甲":
		var durability_text: String = _format_compact_durability(item)
		if not durability_text.is_empty():
			label_lines.append(durability_text)
	label.text = "\n".join(label_lines)


func _apply_equipment_slot_item_state(label: Label, color: Color, equipped: bool) -> void:
	var slot: PanelContainer = _get_equipment_slot_by_label(label)
	if slot == null:
		return
	var fill := Color(0.044, 0.038, 0.030, 0.72 if equipped else 0.58)
	var border := color
	border.a = 0.78 if equipped else 0.42
	_apply_hero_panel(slot, fill, border, 6 if equipped else 4, 10)
	var icon := slot.get_node_or_null("SlotIcon") as TextureRect
	if icon != null:
		icon.modulate = Color(1, 1, 1, 0.10 if equipped else 0.16)


func _get_equipment_slot_by_label(label: Label) -> PanelContainer:
	if label == armor_label:
		return armor_slot
	if label == accessory_label:
		return accessory_slot
	if label == backpack_label:
		return backpack_slot
	if label == weapon_label:
		return weapon_slot
	if label == safe_label:
		return safe_slot
	return null


func _format_equipment_name_for_slot(item_name: String, slot_title: String) -> String:
	var chars_per_line: int = _equipment_name_chars_per_line(slot_title)
	var max_chars: int = _equipment_name_max_chars(slot_title)
	var display_name: String = item_name
	if item_name.length() > max_chars:
		display_name = item_name.substr(0, max_chars) + "..."
	var lines: Array[String] = []
	var cursor: int = 0
	while cursor < display_name.length():
		lines.append(display_name.substr(cursor, chars_per_line))
		cursor += chars_per_line
	return "\n".join(lines)


func _equipment_name_chars_per_line(slot_title: String) -> int:
	match slot_title:
		"盔甲":
			return 4
		"武器":
			return 8
		_:
			return 5


func _equipment_name_max_chars(slot_title: String) -> int:
	match slot_title:
		"盔甲":
			return 10
		"武器":
			return 16
		_:
			return 10


func _format_compact_durability(item: Dictionary) -> String:
	if not item.has("durability") and not item.has("max_durability"):
		return ""
	var durability: int = int(item.get("durability", item.get("max_durability", 0)))
	var max_durability: int = int(item.get("max_durability", durability))
	if max_durability <= 0:
		return ""
	return "%d/%d" % [durability, max_durability]


func _connect_equipment_slot_inputs() -> void:
	$PageLayer/PageMargin/PageVBox/WarehousePage/EquipmentPanel/EquipmentMargin/EquipmentLayer/ArmorSlot.gui_input.connect(_on_equipment_slot_gui_input.bind("armor"))
	$PageLayer/PageMargin/PageVBox/WarehousePage/EquipmentPanel/EquipmentMargin/EquipmentLayer/AccessorySlot.gui_input.connect(_on_equipment_slot_gui_input.bind("accessory"))
	$PageLayer/PageMargin/PageVBox/WarehousePage/EquipmentPanel/EquipmentMargin/EquipmentLayer/BackpackSlot.gui_input.connect(_on_equipment_slot_gui_input.bind("backpack"))
	$PageLayer/PageMargin/PageVBox/WarehousePage/EquipmentPanel/EquipmentMargin/EquipmentLayer/WeaponSlot.gui_input.connect(_on_equipment_slot_gui_input.bind("weapon"))
	$PageLayer/PageMargin/PageVBox/WarehousePage/EquipmentPanel/EquipmentMargin/EquipmentLayer/SafeSlot.gui_input.connect(_on_equipment_slot_gui_input.bind("safe"))


func _on_equipment_slot_gui_input(event: InputEvent, slot_name: String) -> void:
	if event is InputEventMouseButton:
		var mouse_event: InputEventMouseButton = event
		if mouse_event.button_index == MOUSE_BUTTON_RIGHT and mouse_event.pressed:
			_open_equipment_context_menu(slot_name, get_global_mouse_position())
			return
		if mouse_event.button_index != MOUSE_BUTTON_LEFT:
			return
		if mouse_event.pressed:
			equipment_drag_slot = slot_name
			equipment_drag_start = get_global_mouse_position()
			equipment_drag_started = false
			return
		if equipment_drag_slot != slot_name:
			return
		_handle_equipment_drag_release(get_global_mouse_position())


func _handle_equipment_drag_release(release_position: Vector2) -> void:
	if equipment_drag_slot.is_empty():
		return
	var slot_name: String = equipment_drag_slot
	var dragged_far_enough: bool = equipment_drag_started or equipment_drag_start.distance_to(release_position) >= 8.0
	equipment_drag_slot = ""
	equipment_drag_started = false
	_clear_equipment_drag_preview()
	if dragged_far_enough and _is_global_position_inside(storage_grid, release_position):
		var result: Dictionary = SaveManager.unequip_item(slot_name)
		_refresh_warehouse_page()
		if not bool(result.get("ok", false)):
			_show_hint(String(result.get("message", "卸下失败。")))
		return


func _update_equipment_drag_preview() -> void:
	var item: Dictionary = SaveManager.get_equipment_item(equipment_drag_slot)
	if item.is_empty():
		return
	if equipment_drag_preview == null or not is_instance_valid(equipment_drag_preview):
		_create_equipment_drag_preview()
	var item_w: int = max(1, int(item.get("w", 1)))
	var item_h: int = max(1, int(item.get("h", 1)))
	var preview_size: Vector2 = Vector2(max(52, item_w * 38 - 4), max(52, item_h * 38 - 4))
	equipment_drag_preview.custom_minimum_size = preview_size
	equipment_drag_preview.size = preview_size
	equipment_drag_preview.position = get_viewport().get_mouse_position() - preview_size * 0.5
	equipment_drag_preview_label.text = _short_drag_name(String(item.get("name", _equipment_slot_display(equipment_drag_slot))))
	var quality_color: Color = SaveManager.get_quality_color(String(item.get("quality", "白")))
	var style := StyleBoxFlat.new()
	style.bg_color = quality_color.darkened(0.35)
	style.border_color = quality_color
	style.border_width_left = 2
	style.border_width_top = 2
	style.border_width_right = 2
	style.border_width_bottom = 2
	equipment_drag_preview.add_theme_stylebox_override("panel", style)


func _create_equipment_drag_preview() -> void:
	equipment_drag_preview = PanelContainer.new()
	equipment_drag_preview.mouse_filter = Control.MOUSE_FILTER_IGNORE
	equipment_drag_preview.z_index = 4096
	equipment_drag_preview_label = Label.new()
	equipment_drag_preview_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	equipment_drag_preview_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	equipment_drag_preview_label.add_theme_font_size_override("font_size", 14)
	equipment_drag_preview_label.add_theme_color_override("font_color", Color.WHITE)
	equipment_drag_preview.add_child(equipment_drag_preview_label)
	get_tree().root.add_child(equipment_drag_preview)


func _clear_equipment_drag_preview() -> void:
	if equipment_drag_preview != null and is_instance_valid(equipment_drag_preview):
		equipment_drag_preview.queue_free()
	equipment_drag_preview = null
	equipment_drag_preview_label = null


func _short_drag_name(item_name: String) -> String:
	if item_name.length() <= 6:
		return item_name
	return item_name.substr(0, 6)


func _get_equipment_slot_at_global(global_position: Vector2) -> String:
	for slot_name: String in ["armor", "accessory", "backpack", "weapon", "safe"]:
		var slot_control: Control = _get_equipment_slot_control(slot_name)
		if slot_control != null and _is_global_position_inside(slot_control, global_position):
			return slot_name
	return ""


func _get_equipment_slot_control(slot_name: String) -> Control:
	match slot_name:
		"armor":
			return $PageLayer/PageMargin/PageVBox/WarehousePage/EquipmentPanel/EquipmentMargin/EquipmentLayer/ArmorSlot
		"accessory":
			return $PageLayer/PageMargin/PageVBox/WarehousePage/EquipmentPanel/EquipmentMargin/EquipmentLayer/AccessorySlot
		"backpack":
			return $PageLayer/PageMargin/PageVBox/WarehousePage/EquipmentPanel/EquipmentMargin/EquipmentLayer/BackpackSlot
		"weapon":
			return $PageLayer/PageMargin/PageVBox/WarehousePage/EquipmentPanel/EquipmentMargin/EquipmentLayer/WeaponSlot
		"safe":
			return $PageLayer/PageMargin/PageVBox/WarehousePage/EquipmentPanel/EquipmentMargin/EquipmentLayer/SafeSlot
		_:
			return null


func _is_global_position_inside(control: Control, global_position: Vector2) -> bool:
	return control.get_global_rect().has_point(global_position)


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


func _preview_cell_size(capacity: int) -> int:
	if capacity <= 6:
		return 34
	if capacity <= 12:
		return 30
	return 28


func _equipment_slot_display(slot_name: String) -> String:
	match slot_name:
		"armor":
			return "盔甲"
		"accessory":
			return "饰品"
		"backpack":
			return "背包"
		"weapon":
			return "武器"
		"safe":
			return "保险"
		_:
			return "装备"


func _refresh_combat_stats() -> void:
	var stats: Dictionary = SaveManager.get_player_stats()
	combat_stats_label.text = "战斗属性\n血量：%d    护甲：%d\n速度：%d    攻击：%d" % [
		int(stats.get("hp", 0)),
		int(stats.get("armor", 0)),
		int(stats.get("speed", 0)),
		int(stats.get("attack", 0)),
	]


func _format_item_stats(item: Dictionary) -> String:
	var stats_variant: Variant = item.get("stats", {})
	var parts: Array[String] = []
	if stats_variant is Dictionary:
		var stats: Dictionary = stats_variant as Dictionary
		for key: String in ["hp", "armor", "speed", "attack"]:
			if stats.has(key):
				parts.append("%s%+d" % [_stat_display_name(key), int(stats[key])])
	if int(item.get("heal", 0)) > 0:
		parts.append("娌荤枟+%d" % int(item.get("heal", 0)))
	if int(item.get("skill_damage", 0)) > 0:
		parts.append("技能伤害+%d" % int(item.get("skill_damage", 0)))
	var skill_summary: String = _format_skill_summary(item.get("skill", {}))
	if not skill_summary.is_empty():
		parts.append(skill_summary)
	if int(item.get("capacity", 0)) > 0:
		parts.append("容量：%d 格" % int(item.get("capacity", 0)))
	var durability_text: String = _format_item_durability(item)
	if not durability_text.is_empty():
		parts.append(durability_text)
	if parts.is_empty():
		return "属性：无"
	return "属性：" + "  ".join(parts)


func _build_item_detail_text(item: Dictionary, base_text: String) -> String:
	var lines: Array[String] = [base_text]
	var lore_text: String = _format_item_lore(item)
	if not lore_text.is_empty():
		lines.append(lore_text)
	lines.append(_format_item_stats(item))
	return "\n".join(lines)


func _apply_item_detail_showcase(item: Dictionary) -> void:
	if item_detail_showcase == null:
		return
	var texture: Texture2D = ITEM_ICON_REGISTRY.get_specific_icon(item)
	if texture == null:
		texture = COLLECTION_SHOWCASE_REGISTRY.get_texture_for_item(item)
	item_detail_showcase.texture = texture
	item_detail_showcase.visible = texture != null


func _format_item_lore(item: Dictionary) -> String:
	var lines: Array[String] = []
	var collection_groups: Array[String] = _read_item_collection_groups(item)
	if not collection_groups.is_empty():
		lines.append("大类：%s" % " / ".join(collection_groups))
	var subtype: String = String(item.get("subtype", "")).strip_edges()
	var description: String = String(item.get("description", item.get("remark", ""))).strip_edges()
	if not subtype.is_empty():
		lines.append("细类：%s" % subtype)
	if not description.is_empty():
		lines.append("介绍：%s" % description)
	return "\n".join(lines)


func _read_item_collection_groups(item: Dictionary) -> Array[String]:
	var result: Array[String] = []
	var groups_value: Variant = item.get("collection_groups", [])
	if groups_value is Array:
		for group_value: Variant in groups_value as Array:
			var group_name: String = String(group_value).strip_edges()
			if not group_name.is_empty() and not result.has(group_name):
				result.append(group_name)
	var primary_group: String = String(item.get("collection_group", "")).strip_edges()
	if result.is_empty() and not primary_group.is_empty():
		result.append(primary_group)
	return result


func _format_character_skill_text(character: Dictionary, legacy_key: String, skill_key: String, fallback_name: String) -> String:
	var base_text: String = String(character.get(legacy_key, "%s：待填写。" % fallback_name))
	var skill_summary: String = _format_skill_summary(character.get(skill_key, {}))
	if skill_summary.is_empty():
		return base_text
	return "%s\n%s" % [base_text, skill_summary]


func _format_skill_summary(skill_value: Variant) -> String:
	if not skill_value is Dictionary:
		return ""
	var skill: Dictionary = skill_value as Dictionary
	if skill.is_empty():
		return ""
	var skill_name: String = String(skill.get("name", "技能待配置"))
	var description: String = String(skill.get("description", ""))
	var effects: Array = []
	var effects_value: Variant = skill.get("effects", [])
	if effects_value is Array:
		effects = effects_value as Array
	var usage_text: String = "次数：%s  冷却：%s" % [String(skill.get("uses_per_battle", "-")), String(skill.get("cooldown", 0))]
	var effect_text: String = "效果数：%d" % effects.size()
	if description.is_empty():
		return "%s：%s；%s" % [skill_name, usage_text, effect_text]
	return "%s：%s；%s；%s" % [skill_name, description, usage_text, effect_text]


func _format_item_durability(item: Dictionary) -> String:
	var max_durability: int = int(item.get("max_durability", 0))
	if max_durability <= 0:
		return ""
	var durability: int = clampi(int(item.get("durability", max_durability)), 0, max_durability)
	return "耐久：%d/%d（%s）" % [durability, max_durability, _get_durability_state(durability, max_durability)]


func _get_durability_state(durability: int, max_durability: int) -> String:
	if max_durability <= 0:
		return "无"
	if durability <= 0:
		return "报废"
	var ratio: float = float(durability) / float(max_durability)
	if ratio >= 0.75:
		return "全新"
	if ratio >= 0.4:
		return "可用"
	return "破损"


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

