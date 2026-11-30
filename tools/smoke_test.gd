extends Node

const ITEM_DRAG_PREVIEW_SCRIPT := preload("res://scripts/item_drag_preview.gd")
const EVENT_POINT_SCRIPT := preload("res://scripts/event_point.gd")
const RAID_ENEMY_SCRIPT := preload("res://scripts/raid_enemy.gd")

var errors: Array[String] = []
var smoke_enemy_contact_count: int = 0


func _ready() -> void:
	await run_smoke_tests()
	print("")
	print("功能烟测完成：%d 个错误。" % errors.size())
	for error: String in errors:
		printerr("[烟测错误] %s" % error)
	_cleanup_temp_save()
	get_tree().quit(1 if errors.size() > 0 else 0)


func run_smoke_tests() -> void:
	_setup_temp_save()
	_test_save_and_inventory_flow()
	_test_equipment_flow()
	_test_key_carry_flow()
	_test_lower_left_vertical_slice_data()
	_test_grid_hit_testing()
	_test_drag_preview_size()
	await _test_event_point_container_visual_feedback()
	await _test_raid_enemy_proximity_contact()
	await _test_raid_battle_page_flow()


func _setup_temp_save() -> void:
	SaveManager.active_save = {
		"slot_name": "CodexSmokeTest",
		"level": 1,
		"player_id": "SZ-SMOKE",
		"created_at": "smoke-test",
		"created_unix": 0,
		"file_path": "user://saves/codex_smoke_test.json",
		"inventory": [],
		"credits": 0,
		"collection": [],
		"avatar_color": "#B2E870",
		"character_id": "role_1",
		"selected_special_skill": "none",
		"warehouse_items": [],
		"backpack_items": [],
		"insurance_items": [],
		"keycase_tier": "basic",
		"keycase_items": [],
		"equipment": {
			"armor": {},
			"accessory": {},
			"backpack": {},
			"weapon": {},
			"safe": {},
		},
	}
	SaveManager.save_active()


func _cleanup_temp_save() -> void:
	SaveManager.delete_save("user://saves/codex_smoke_test.json")


func _test_save_and_inventory_flow() -> void:
	var collect_item: Dictionary = _first_shop_item("收集品")
	_assert(not collect_item.is_empty(), "商城收集品至少应有一个测试物品。")
	if collect_item.is_empty():
		return
	var added_count: int = SaveManager.add_inventory_item(String(collect_item.get("name", "测试物品")), 1, collect_item)
	_assert(added_count == 1, "购买/入库流程应能放入一个收集品。")
	_assert(SaveManager.get_warehouse_items().size() == 1, "入库后仓库应有 1 个物品。")


func _test_equipment_flow() -> void:
	var weapon: Dictionary = _first_shop_item("武器")
	_assert(not weapon.is_empty(), "商城武器至少应有一个测试物品。")
	if weapon.is_empty():
		return
	var added_count: int = SaveManager.add_inventory_item(String(weapon.get("name", "测试武器")), 1, weapon)
	_assert(added_count == 1, "武器应能加入仓库。")
	var weapon_id: String = _find_warehouse_item_id_by_category("武器")
	_assert(not weapon_id.is_empty(), "仓库中应能找到刚加入的武器。")
	if weapon_id.is_empty():
		return
	var equip_result: Dictionary = SaveManager.equip_warehouse_item(weapon_id)
	_assert(bool(equip_result.get("ok", false)), "武器应能装备：%s" % String(equip_result.get("message", "")))
	_assert(not SaveManager.get_equipment_item("weapon").is_empty(), "装备后 weapon 槽位不应为空。")
	var unequip_result: Dictionary = SaveManager.unequip_item("weapon")
	_assert(bool(unequip_result.get("ok", false)), "武器应能卸下：%s" % String(unequip_result.get("message", "")))
	_assert(SaveManager.get_equipment_item("weapon").is_empty(), "卸下后 weapon 槽位应为空。")


func _test_key_carry_flow() -> void:
	var key_item: Dictionary = _first_shop_item("钥匙")
	_assert(not key_item.is_empty(), "商城钥匙至少应有一个测试物品。")
	if key_item.is_empty():
		return
	var expected_key_id: String = String(key_item.get("key_id", key_item.get("name", "")))
	var added_count: int = SaveManager.add_inventory_item(String(key_item.get("name", "测试钥匙")), 1, key_item)
	_assert(added_count == 1, "钥匙应能加入仓库。")
	var key_item_id: String = _find_warehouse_item_id_by_category("钥匙")
	_assert(not key_item_id.is_empty(), "仓库中应能找到刚加入的钥匙。")
	if key_item_id.is_empty():
		return
	var stored_key: Dictionary = _find_warehouse_item_by_id(key_item_id)
	_assert(String(stored_key.get("key_id", "")) == expected_key_id, "入库钥匙应保留 key_id。")
	var carry_result: Dictionary = SaveManager.move_warehouse_item_to_run_backpack(key_item_id)
	_assert(bool(carry_result.get("ok", false)), "钥匙应能带入本局背包：%s" % String(carry_result.get("message", "")))
	var carried_key: Dictionary = _find_run_backpack_item_by_id(key_item_id)
	_assert(not carried_key.is_empty(), "入局背包中应能找到刚带入的钥匙。")
	_assert(String(carried_key.get("key_id", "")) == expected_key_id, "带入后的钥匙应保留 key_id 用于密门匹配。")
	SaveManager.move_all_run_backpack_items_to_warehouse()
	var added_keycase_count: int = SaveManager.add_inventory_item(String(key_item.get("name", "测试钥匙")), 1, key_item)
	_assert(added_keycase_count == 1, "第二把钥匙应能加入仓库用于钥匙卡包测试。")
	var keycase_item_id: String = _find_warehouse_item_id_by_category("钥匙")
	var keycase_result: Dictionary = SaveManager.move_warehouse_item_to_keycase(keycase_item_id)
	_assert(bool(keycase_result.get("ok", false)), "钥匙应能放入钥匙卡包：%s" % String(keycase_result.get("message", "")))
	_assert(SaveManager.get_keycase_items().size() > 0, "钥匙卡包中应能找到刚放入的钥匙。")
	_assert(SaveManager.get_keycase_capacity() == 3, "默认初等钥匙卡包应为 3 格。")
	var collect_item: Dictionary = _first_shop_item("收集品")
	var added_collect_count: int = SaveManager.add_inventory_item(String(collect_item.get("name", "测试收集品")), 1, collect_item)
	_assert(added_collect_count == 1, "收集品应能加入仓库用于保险箱测试。")
	var collect_item_id: String = _find_warehouse_item_id_by_category("收集品")
	var insurance_result: Dictionary = SaveManager.move_warehouse_item_to_run_insurance(collect_item_id)
	_assert(bool(insurance_result.get("ok", false)), "非武器物品应能放入本局保险箱：%s" % String(insurance_result.get("message", "")))
	_assert(SaveManager.get_run_insurance_items().size() > 0, "本局保险箱应显示预携带物品。")
	var weapon_id: String = _find_warehouse_item_id_by_category("武器")
	if not weapon_id.is_empty():
		var weapon_insurance_result: Dictionary = SaveManager.move_warehouse_item_to_run_insurance(weapon_id)
		_assert(not bool(weapon_insurance_result.get("ok", false)), "武器不应能放入本局保险箱。")
		var weapon_backpack_result: Dictionary = SaveManager.move_warehouse_item_to_run_backpack(weapon_id)
		_assert(bool(weapon_backpack_result.get("ok", false)), "背包应能携带任意物品，包括武器：%s" % String(weapon_backpack_result.get("message", "")))


func _test_lower_left_vertical_slice_data() -> void:
	var layout: Dictionary = DataManager.get_map_layout("黄河地下陵寝", "凡陵")
	_assert(not layout.is_empty(), "黄河地下陵寝应提供可用地图布局。")
	if layout.is_empty():
		return
	var rooms_value: Variant = layout.get("room_blueprints", [])
	_assert(rooms_value is Array, "地图布局应包含 room_blueprints。")
	if not rooms_value is Array:
		return
	var rooms: Array = rooms_value as Array
	var required_room_ids: Array[String] = [
		"lb_a_safe",
		"lb_b_canal",
		"lb_d_side",
		"lb_c_silt",
		"lb_e_gate",
		"lb_f_locked",
	]
	for room_id: String in required_room_ids:
		_assert(not _find_room_blueprint(rooms, room_id).is_empty(), "左下纵切应包含房间：%s。" % room_id)
	var active_room_ids_value: Variant = layout.get("active_room_ids", [])
	_assert(active_room_ids_value is Array, "left lower slice should define active_room_ids.")
	if active_room_ids_value is Array:
		var active_room_ids: Array = active_room_ids_value as Array
		for room_id: String in required_room_ids:
			_assert(active_room_ids.has(room_id), "active_room_ids should keep current slice room: %s." % room_id)
		_assert(not active_room_ids.has("core_a_plaza"), "active_room_ids should not unlock the full core map before matching art exists.")

	var camera_bounds: Rect2 = _read_test_rect(layout.get("camera_bounds", []))
	_assert(camera_bounds.position == Vector2(40, 1600) and camera_bounds.size == Vector2(2200, 1760), "left lower slice camera_bounds should match the current art canvas.")

	var walkable_rects_value: Variant = layout.get("walkable_rects", [])
	_assert(walkable_rects_value is Array and (walkable_rects_value as Array).size() >= 15, "left lower slice should use explicit walkable_rects instead of full-map fallback paths.")
	if walkable_rects_value is Array:
		var walkable_entries: Array = walkable_rects_value as Array
		_assert(not _find_layout_entry_by_name(walkable_entries, "lb_core_lower_entry").is_empty(), "left lower slice should keep the lower core-entry threshold walkable.")
		_assert(not _find_layout_entry_by_name(walkable_entries, "lb_core_upper_entry").is_empty(), "left lower slice should keep the upper core-entry threshold walkable.")

	var safe_room: Dictionary = _find_room_blueprint(rooms, "lb_a_safe")
	_assert(_variant_array_size(safe_room.get("container_slots", [])) == 0, "左下出生安全房不应刷物资。")
	_assert(_variant_array_size(safe_room.get("enemy_slots", [])) == 0, "左下出生安全房不应刷敌人。")

	var left_loot_count: int = 0
	var guaranteed_enemy_count: int = 0
	var has_muddy_key_door: bool = false
	var has_locked_reward: bool = false
	for room_value: Variant in rooms:
		if not room_value is Dictionary:
			continue
		var room: Dictionary = room_value as Dictionary
		if String(room.get("zone", "")) != "左下·泥水甬道区":
			continue
		var containers_value: Variant = room.get("container_slots", [])
		if containers_value is Array:
			left_loot_count += (containers_value as Array).size()
			for container_value: Variant in containers_value as Array:
				if container_value is Dictionary and bool((container_value as Dictionary).get("high_value", false)):
					has_locked_reward = has_locked_reward or String(room.get("type", "")) == "locked"
		var enemies_value: Variant = room.get("enemy_slots", [])
		if enemies_value is Array:
			for enemy_value: Variant in enemies_value as Array:
				if enemy_value is Dictionary and float((enemy_value as Dictionary).get("spawn_chance", 0.0)) >= 1.0:
					guaranteed_enemy_count += 1
		var doors_value: Variant = room.get("doors", [])
		if doors_value is Array:
			for door_value: Variant in doors_value as Array:
				if door_value is Dictionary and String((door_value as Dictionary).get("key_name", "")) == "泥水封仓钥匙":
					has_muddy_key_door = true
	_assert(left_loot_count >= 5, "左下纵切应至少提供 5 个可搜索容器。")
	_assert(guaranteed_enemy_count >= 1, "左下纵切主路线应稳定刷出至少 1 个敌人。")
	_assert(has_muddy_key_door, "左下密码房应绑定泥水封仓钥匙。")
	_assert(has_locked_reward, "左下密码房应提供高价值容器作为钥匙收益。")

	var extraction_value: Variant = layout.get("extraction_point", {})
	_assert(extraction_value is Dictionary, "左下纵切应配置临时撤离点。")
	if extraction_value is Dictionary:
		var extraction: Dictionary = extraction_value as Dictionary
		var spawn_position: Vector2 = _read_test_position(layout.get("spawn", []))
		var extraction_position: Vector2 = _read_test_position(extraction.get("position", []))
		var extraction_radius: float = float(extraction.get("radius", 0.0))
		_assert(String(extraction.get("id", "")) == "lower_left_safe_winched_exit", "当前 P1 默认撤离点应指向左下临时撤离点。")
		_assert(spawn_position.distance_to(extraction_position) > extraction_radius, "左下临时撤离点不应覆盖出生点，避免开局自动撤离。")
		_assert(_test_point_in_rect(extraction_position, _read_test_rect(safe_room.get("bounds", []))), "左下临时撤离点应位于出生安全房内。")

	var guide_markers_value: Variant = layout.get("guide_markers", [])
	_assert(not (guide_markers_value is Array) or (guide_markers_value as Array).is_empty(), "游玩场景不应配置场内文字引导标记，地图信息应放到 M 键地图页。")
	var blockers_value: Variant = layout.get("blockers", [])
	if blockers_value is Array:
		var silt_blocker: Dictionary = _find_layout_entry_by_name(blockers_value as Array, "左下淤泥塌口")
		var silt_rect: Rect2 = _read_test_rect(silt_blocker.get("rect", []))
		_assert(not silt_rect.intersects(Rect2(730, 2050, 1250, 120)), "左下淤泥塌口不应压住下环主通道。")

	if blockers_value is Array:
		var lower_seal: Dictionary = _find_layout_entry_by_name(blockers_value as Array, "left_lower_core_lower_sealed_edge")
		var upper_seal: Dictionary = _find_layout_entry_by_name(blockers_value as Array, "left_lower_core_upper_sealed_edge")
		_assert(_read_test_rect(lower_seal.get("rect", [])).size.x > 0.0, "lower sealed edge blocker should exist.")
		_assert(_read_test_rect(upper_seal.get("rect", [])).size.x > 0.0, "upper sealed edge blocker should exist.")

	var art_layers_value: Variant = layout.get("art_layers", [])
	var muddy_layer_count: int = 0
	var muddy_v22_layer_count: int = 0
	var wide_muddy_layer_count: int = 0
	if art_layers_value is Array:
		for layer_value: Variant in art_layers_value as Array:
			if not layer_value is Dictionary:
				continue
			var layer_path: String = String((layer_value as Dictionary).get("path", ""))
			if layer_path.contains("huanghe_modular/huanghe_muddy_corridor") and FileAccess.file_exists(layer_path):
				muddy_layer_count += 1
				if layer_path.contains("_v22.png"):
					muddy_v22_layer_count += 1
				var image := Image.new()
				if image.load(layer_path) == OK and image.get_width() >= 2200 and image.get_height() >= 1760:
					wide_muddy_layer_count += 1
	_assert(muddy_layer_count >= 4, "左下泥水甬道应挂载 4 层模块化美术贴图。")
	_assert(muddy_v22_layer_count >= 4, "left lower muddy corridor should use the v22 corridor-depth art layers.")
	_assert(wide_muddy_layer_count >= 4, "left lower v22 art layers should cover the core-entry threshold route.")
	_assert(FileAccess.file_exists("res://assets/maps/huanghe_modular/huanghe_password_door_v2.png"), "password door should remain an independent v2 door texture.")


func _test_grid_hit_testing() -> void:
	var grid := WarehouseGrid.new()
	grid.configure_grid(4, 4, 40)
	grid.set_items([
		{"id": "hidden_big", "name": "隐藏大件", "x": -1, "y": -1, "w": 3, "h": 2, "quality": "红", "quality_color": "#FF6666"},
		{"id": "visible_small", "name": "可见小件", "x": 0, "y": 0, "w": 1, "h": 1, "quality": "红", "quality_color": "#FF6666"},
	])
	var hit_item: Dictionary = grid._get_item_at(Vector2(10, 10))
	_assert(String(hit_item.get("id", "")) == "visible_small", "格子命中应跳过无效坐标物品，不能拖出隐藏大件。")
	grid.queue_free()


func _test_drag_preview_size() -> void:
	var preview: Control = ITEM_DRAG_PREVIEW_SCRIPT.new()
	preview.set_preview_item({"name": "一格红", "w": 1, "h": 1, "quality_color": "#FF6666"}, 58)
	_assert(preview.size == Vector2(58, 58), "1x1 物品拖拽预览尺寸应保持 1 格。")
	preview.set_preview_item({"name": "大件红", "w": 2, "h": 3, "quality_color": "#FF6666"}, 58)
	_assert(preview.size == Vector2(116, 174), "2x3 物品拖拽预览尺寸应保持 2x3。")
	preview.queue_free()


func _test_event_point_container_visual_feedback() -> void:
	var point: Area2D = EVENT_POINT_SCRIPT.new()
	point.name = "SmokeLootPoint"
	point.set("event_type", "loot")
	point.set("event_payload", {"loot_container": "陶瓮"})
	var marker := ColorRect.new()
	marker.name = "Marker"
	point.add_child(marker)
	var marker_icon := Sprite2D.new()
	marker_icon.name = "MarkerIcon"
	point.add_child(marker_icon)
	get_tree().root.add_child(point)
	await get_tree().process_frame
	var shadow: Polygon2D = point.get_node_or_null("Shadow") as Polygon2D
	_assert(marker_icon.texture != null, "loot event point should load a real container icon texture.")
	_assert(shadow != null and shadow.visible, "loot event point should keep a visible contact shadow.")
	var closed_texture: Texture2D = marker_icon.texture
	point.call("play_open_feedback")
	point.call("set_searched", true)
	await get_tree().process_frame
	await get_tree().process_frame
	_assert(point.get("searched") == true, "loot event point should remember searched/opened state.")
	_assert(marker_icon.texture != null and marker_icon.texture != closed_texture, "searched loot event point should switch to the opened container icon.")
	_assert(float(point.get("feedback_boost")) > 0.0 or float(point.get("searched_pose_strength")) > 0.0, "loot event point should expose visible open feedback state.")
	point.queue_free()


func _test_raid_enemy_proximity_contact() -> void:
	smoke_enemy_contact_count = 0
	var player := CharacterBody2D.new()
	player.name = "SmokePlayer"
	player.add_to_group("player")
	var enemy: Area2D = RAID_ENEMY_SCRIPT.new()
	enemy.name = "SmokeRaidEnemy"
	get_tree().root.add_child(player)
	get_tree().root.add_child(enemy)
	player.global_position = Vector2(100, 100)
	enemy.global_position = Vector2(138, 100)
	enemy.enemy_contacted.connect(_on_smoke_enemy_contacted)
	enemy.call("configure", {
		"title": "Smoke Enemy",
		"contact_radius": 44.0,
		"patrol_points": [[138, 100]],
	}, player, Callable())
	await get_tree().physics_frame
	await get_tree().physics_frame
	_assert(smoke_enemy_contact_count == 1, "巡逻敌人与玩家接近时应触发战斗遭遇接触事件。")
	enemy.call("consume")
	await get_tree().process_frame
	_assert(bool(enemy.get("disappearing")), "defeated raid enemy should start a short disappearance transition before freeing.")
	await get_tree().create_timer(0.35).timeout
	_assert(not is_instance_valid(enemy), "defeated raid enemy should free itself after the disappearance transition.")
	if is_instance_valid(enemy):
		enemy.queue_free()
	player.queue_free()


func _on_smoke_enemy_contacted(_enemy: Area2D, _event_data: Dictionary) -> void:
	smoke_enemy_contact_count += 1


func _test_raid_battle_page_flow() -> void:
	var raid_scene: PackedScene = load("res://scenes/raid_map.tscn")
	_assert(raid_scene != null, "应能加载 raid_map 场景。")
	if raid_scene == null:
		return
	var raid_node: Node = raid_scene.instantiate()
	get_tree().root.add_child.call_deferred(raid_node)
	await get_tree().process_frame
	await get_tree().process_frame
	await _test_full_map_page_flow(raid_node)
	await _test_raid_enemy_contact_opens_event_panel(raid_node)
	raid_node.call("_start_enemy_battle")
	await get_tree().process_frame
	var battle_page: Control = raid_node.get("battle_page")
	var battle_action_grid: GridContainer = raid_node.get("battle_action_grid")
	_assert(battle_page != null and battle_page.visible, "进入敌人战斗后应显示独立战斗页面。")
	_assert(battle_action_grid != null and battle_action_grid.get_child_count() > 0, "我方行动时战斗页面应生成行动按钮。")
	raid_node.call("_set_battle_page_visible", false)
	raid_node.queue_free()


func _test_full_map_page_flow(raid_node: Node) -> void:
	raid_node.call("_open_full_map_page")
	await get_tree().process_frame
	var full_map_page: Control = raid_node.get("full_map_page")
	var full_map_canvas: Control = raid_node.get("full_map_canvas")
	var full_map_info: RichTextLabel = raid_node.get("full_map_info")
	_assert(full_map_page != null and full_map_page.visible, "按 M 打开的全屏地图页应可显示。")
	_assert(full_map_canvas != null and full_map_canvas.visible, "全屏地图页应包含地图画布。")
	_assert(full_map_info != null and full_map_info.text.contains("密码房") and full_map_info.text.contains("撤离点"), "全屏地图页应列出密码房和撤离点信息。")
	raid_node.call("_close_full_map_page")
	await get_tree().process_frame
	_assert(full_map_page != null and not full_map_page.visible, "全屏地图页应能关闭并回到探索。")
	var raid_player: Node2D = raid_node.get("player") as Node2D
	var camera: Camera2D = raid_player.get_node_or_null("PlayerCamera") as Camera2D if raid_player != null else null
	_assert(camera != null and camera.zoom.x <= 1.2 and camera.zoom.y <= 1.2, "局内相机视野应比旧版 1.75 更开阔。")


func _test_raid_enemy_contact_opens_event_panel(raid_node: Node) -> void:
	var raid_enemy: Area2D = null
	for node: Node in get_tree().get_nodes_in_group("raid_enemy"):
		if raid_node.is_ancestor_of(node):
			raid_enemy = node as Area2D
			break
	_assert(raid_enemy != null, "raid_map 应至少生成一个巡逻敌人用于遭遇测试。")
	if raid_enemy == null:
		return
	var raid_player: Node2D = raid_node.get("player") as Node2D
	_assert(raid_player != null, "raid_map 应持有玩家节点。")
	if raid_player == null:
		return
	if raid_player.has_method("set_valid_position"):
		raid_player.call("set_valid_position", raid_enemy.global_position)
	else:
		raid_player.global_position = raid_enemy.global_position
	await get_tree().physics_frame
	await get_tree().physics_frame
	var event_panel: Control = raid_node.get("popup_panel") as Control
	_assert(event_panel != null and event_panel.visible, "玩家靠近巡逻敌人后应打开敌人战斗事件面板。")
	if event_panel != null:
		raid_node.call("_resolve_enemy_retreat")
		await get_tree().physics_frame
		await get_tree().physics_frame
		_assert(not event_panel.visible, "点击谨慎撤开后应关闭敌人遭遇面板，不能立刻重新弹出。")


func _first_shop_item(category: String) -> Dictionary:
	var items: Array[Dictionary] = DataManager.get_shop_items(category)
	if items.is_empty():
		return {}
	return items[0].duplicate(true)


func _find_warehouse_item_id_by_category(category: String) -> String:
	for item: Dictionary in SaveManager.get_warehouse_items():
		if String(item.get("category", "")) == category:
			return String(item.get("id", ""))
	return ""


func _find_warehouse_item_by_id(item_id: String) -> Dictionary:
	for item: Dictionary in SaveManager.get_warehouse_items():
		if String(item.get("id", "")) == item_id:
			return item.duplicate(true)
	return {}


func _find_run_backpack_item_by_id(item_id: String) -> Dictionary:
	for item: Dictionary in SaveManager.get_run_backpack_items():
		if String(item.get("id", "")) == item_id:
			return item.duplicate(true)
	return {}


func _find_room_blueprint(rooms: Array, room_id: String) -> Dictionary:
	for room_value: Variant in rooms:
		if room_value is Dictionary and String((room_value as Dictionary).get("id", "")) == room_id:
			return (room_value as Dictionary).duplicate(true)
	return {}


func _find_layout_entry_by_name(entries: Array, entry_name: String) -> Dictionary:
	for entry_value: Variant in entries:
		if entry_value is Dictionary and String((entry_value as Dictionary).get("name", "")) == entry_name:
			return (entry_value as Dictionary).duplicate(true)
	return {}


func _variant_array_size(value: Variant) -> int:
	if value is Array:
		return (value as Array).size()
	return 0


func _read_test_position(value: Variant) -> Vector2:
	if value is Array and value.size() >= 2:
		return Vector2(float(value[0]), float(value[1]))
	if value is Dictionary:
		var dict: Dictionary = value as Dictionary
		return Vector2(float(dict.get("x", 0.0)), float(dict.get("y", 0.0)))
	return Vector2.ZERO


func _read_test_rect(value: Variant) -> Rect2:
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


func _test_point_in_rect(point: Vector2, rect: Rect2) -> bool:
	return rect.size.x > 0.0 and rect.size.y > 0.0 and rect.has_point(point)


func _assert(condition: bool, message: String) -> void:
	if not condition:
		errors.append(message)
