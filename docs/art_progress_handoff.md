# 美工进度交接文档

本文用于新建对话时快速告诉大模型：当前项目美术做到哪里、哪些资源已经接入、下一步应该继续做什么。

## 项目状态

- 当前主实现是 `Godot 4.6` 方向，根目录 `index.html / styles.css / app.js` 是旧网页原型，不再是主要实现。
- Godot 场景入口和核心美术挂点在：
  - `scenes/start_menu.tscn`
  - `scenes/main_hub.tscn`
  - `scenes/run_prep.tscn`
  - `scenes/raid_map.tscn`
  - `scripts/ui_art.gd`
- 当前美术策略是：先用高质量静态 2D 贴图铺满关键界面，再用轻量 2.5D 动效提升质感，不急着做全 3D。

## 已完成的美术资产

### 局内地图

已生成并接入正式版黄河地下墓局内地图：

- `assets/maps/huanghe_tomb_base_v2.png`
  - 原始生成图，约 `1672x941`
- `assets/maps/huanghe_tomb_base_v2_1280.png`
  - 规范化后的游戏用图，`1280x720`
  - 已接入 `scenes/raid_map.tscn`
  - 已在 `scripts/ui_art.gd` 中作为黄河墓地图路径使用

相关修改：

- `scripts/ui_art.gd`
  - `HUANGHE_TOMB_MAP_PATH` 指向 `res://assets/maps/huanghe_tomb_base_v2_1280.png`
- `scenes/raid_map.tscn`
  - `MapTexture` 使用新地图
  - 旧的 `PathStripeA / PathStripeB` 占位路线已隐藏

### 左下泥水甬道纵切美术基准

已生成并接入左下纵切 v3 分层贴图，覆盖左下泥水甬道区、淤泥封仓密码房、临时撤离点，以及通往核心区入口的一段路线：

- `assets/maps/huanghe_modular/huanghe_muddy_corridor_floor_v3.png`
- `assets/maps/huanghe_modular/huanghe_muddy_corridor_walls_v3.png`
- `assets/maps/huanghe_modular/huanghe_muddy_corridor_props_v3.png`
- `assets/maps/huanghe_modular/huanghe_muddy_corridor_foreground_v3.png`
- `assets/maps/huanghe_modular/huanghe_muddy_corridor_preview_v3.png`

相关修改：

- `data/map_layouts.json`
  - `art_layers` 已改为使用 v3 四层贴图
  - 分层原点仍为 `[40, 1600]`
- `tools/generate_lower_left_art_v3.ps1`
  - 可重新生成 v3 分层贴图

注意：

- 容器、敌人、撤离点、密门交互仍保持数据驱动，不画死进底图。
- 当前 v3 是左下美术基准版，用于确认读图规则和分层接入，不代表最终全图统一美术已经完成。

### 局内事件图标

已生成并接入三类事件图标，均为透明 PNG，`256x256`：

- `assets/icons/event_loot_v2.png`
  - 物资点，箱子图标
- `assets/icons/event_enemy_v2.png`
  - 敌人点，面具和双刀图标
- `assets/icons/event_extract_v2.png`
  - 撤离点，绿色墓门图标

相关修改：

- `scripts/event_point.gd`
  - `ICON_PATHS` 已指向以上 v2 图标
  - 事件点图标增加轻微呼吸缩放和亮度变化

### 入局准备背景

已生成并接入入局准备页背景：

- `assets/backgrounds/run_prep_hero.png`
  - 内容为墓室准备桌、地图、罗盘、背包、灯具、道具
  - 已接入 `RunPrep`

相关修改：

- `scripts/ui_art.gd`
  - `RUN_PREP_BACKGROUND_PATH` 指向 `res://assets/backgrounds/run_prep_hero.png`
- `scenes/run_prep.tscn`
  - 新增 `BackgroundTexture` 节点
  - 背景贴图已真正挂到场景里

### 物品类别图标

已生成一张 4x2 类别图标图集：

- `assets/items/item_category_icons_atlas.png`
  - 尺寸：`1024x512`
  - 透明 PNG
  - 顺序为：
    1. 武器
    2. 护甲
    3. 饰品
    4. 背包
    5. 保险箱
    6. 药品
    7. 收藏品/器物
    8. 钥匙

相关修改：

- `scripts/warehouse_grid.gd`
  - 加载 `item_category_icons_atlas.png`
  - 按物品字段自动判断类别并绘制图标
- `scripts/item_drag_preview.gd`
  - 拖拽物品时也显示同样的类别图标

当前是“类别级图标”，不是每个物品的专属图标。这样能快速覆盖大量已有物品。

### 稀有收集品专属图标

已新增一批稀有/高价值收集品专属图标，并接入仓库格子与拖拽预览优先显示：

- `assets/items/imperial_coffin_ornament.png`
  - 覆盖：`鎏金棺饰`、`皇室青铜棺环`、`纯金棺饰`、`赤金棺椁至尊饰`
- `assets/items/sheep_fat_jade_pendant.png`
  - 覆盖：`和田玉玉佩`、`羊脂玉龙凤玉佩`
- `assets/items/dragon_vein_warding_pendant.png`
  - 覆盖：`龙脉镇邪佩`
- `assets/items/ancient_fengshui_secret_scroll.png`
  - 覆盖：`上古风水秘卷`
- `assets/items/imperial_fengshui_secret_scroll.png`
  - 覆盖：`皇室风水秘卷`
- `assets/items/imperial_gold_ingot.png`
  - 覆盖：`金饼`、`纯金饼`
- `assets/items/royal_brocade_tapestry.png`
  - 覆盖：`云锦残幅`、`皇室云锦残幅`、`皇室织锦挂毯`
- `assets/items/gilded_cloud_brocade_tapestry.png`
  - 覆盖：`鎏金云锦挂毯`
- `assets/items/imperial_gilded_dragon_banner.png`
  - 覆盖：`皇室鎏金织锦龙旗`
- `assets/items/ruby_jade_thumb_ring.png`
  - 覆盖：`龙凤玉扳指`、`赤金镶宝石玉扳指`
- `assets/items/gilded_white_porcelain_lamp.png`
  - 覆盖：`鎏金白瓷灯`、`纯金白瓷灯`
- `assets/items/scarlet_gilt_ritual_lamp.png`
  - 覆盖：`赤金鎏金祭祀灯`
- `assets/items/gilded_chariot_ornament_set.png`
  - 覆盖：`鎏金车马饰套装`、`纯金车马饰套装`
- `assets/items/imperial_chariot_regalia_set.png`
  - 覆盖：`纯金车马仪仗套装`
- `assets/items/tomb_lord_autograph_manuscript_scroll.png`
  - 覆盖：`陵主亲笔手记`

相关修改：

- `scripts/item_icon_registry.gd`
  - 为以上名称新增专属图标映射
  - 现有玉印、手记、玉璧、青铜鼎、青花瓶、青铜剑映射仍保留
- `tmp/imagegen/`
  - 保留了本轮 14 张生成源图，便于后续改版或重抠透明底

## 已完成的动效

### 局内地图氛围

新增：

- `scripts/raid_atmosphere.gd`

已接入：

- `scenes/raid_map.tscn`
  - 新增 `Atmosphere` 节点

效果：

- 地图暗角
- 缓慢漂移的雾带
- 水面微光
- 不参与碰撞
- 层级在地图上方、玩家和事件点下方

### 通用场景背景动效

新增：

- `scripts/scene_atmosphere.gd`

已接入：

- `scripts/ui_art.gd`
  - 在 `UiArt.apply_scene()` 中自动给场景添加 `SceneAtmosphere`

会生效的页面：

- `StartMenu`
- `MainHub`
- `RunPrep`

效果：

- 背景雾气横移
- 灯光呼吸
- 暗角
- `mouse_filter = IGNORE`，不会阻挡 UI 点击

### 角色展示动效

相关修改：

- `scripts/main_hub.gd`

已完成：

- 主界面角色立绘刷新时淡入
- 主界面角色上下轻微浮动
- 角色脚下光圈和阴影呼吸
- 角色选择预览页角色淡入
- 角色选择预览页显示呼吸光圈
- 仓库角色展示新增脚下光圈和轻微 idle

### 地图轮盘动效

相关修改：

- `scripts/map_wheel.gd`

已完成：

- 选中地图扇区轻微外扩
- 切换地图时短暂闪光
- 选中扇区外沿呼吸光边
- 轮盘内缓慢转动轨道线
- 中心“开始游戏”按钮轻微呼吸缩放和亮度变化
- 原有 hover 和按压反馈保留

## 已检查过但暂不重做的资产

以下资源目前质量可用，暂时不需要优先重做：

- `assets/ui/inventory_grid_texture.png`
- `assets/ui/equipment_slot_icons_atlas.png`
- `assets/ui/character_card_texture.png`
- `assets/ui/skill_icons_atlas.png`
- `assets/ui/wheel_center_button.png`
- 主界面背景 `assets/backgrounds/main_hub_hero.png`
- 开始页背景 `assets/backgrounds/start_menu_hero.png`

## 注意事项

1. 项目里很多中文在当前环境里显示为乱码，但文件逻辑仍然能运行。后续如要整理文案，应统一检查编码并保存为 UTF-8。
2. 当前命令行环境找不到 `godot` 可执行程序，所以之前所有检查都是静态检查和图片目视检查，没有跑 Godot 实机预览。
3. 新生成图片的中间源文件部分保存在 `tmp/imagegen/`，例如透明抠图源文件和 alpha 中间文件。
4. 本项目不是 Git 仓库，无法用 `git status` 管理变更。
5. 新增/修改的美术资源主要在：
   - `assets/maps/`
   - `assets/icons/`
   - `assets/backgrounds/`
   - `assets/items/`
   - `scripts/`
   - `scenes/`

## 下一步推荐

优先级从高到低：

1. **实机打开 Godot 预览**
   - 检查新地图、事件图标、雾效、轮盘动效是否过亮或遮挡 UI。
   - 尤其要看 `raid_map.tscn` 和 `main_hub.tscn`。

2. **给稀有物品做专属图标**
   - 当前已经有一批高价值收藏品专属图标，但覆盖还不全。
   - 下一批优先可补：大型棺椁器件、灯具和礼器的更高阶差分款，以及剩余仍在共图里的高阶织物。

3. **做局内玩家小人/角色 sprite**
   - 当前已经有一张局内玩家小人 sprite，但还只有单帧。
   - 下一步更适合补行走帧、受击反馈，或给不同角色职业做差异化小人。

4. **做局内搜索容器图标**
   - 当前已经覆盖一批基础容器图标，但覆盖还不完整。
   - 下一步可补：石龛、铁箱、玉龛、秘囊、车马陪葬箱等更稀有容器，并继续和搜索界面联动。

5. **做高价值收藏品展示图**
   - 用在收藏馆/物品详情页。
   - 可以从“玉器、青铜器、竹简、古币、陶器”几大类开始。

6. **整理 UI 文案乱码**
   - 这不是美术本身，但会强烈影响界面观感。
   - 建议单独开任务修复。

## 新对话可直接使用的提示词

如果新开对话，可以把下面这段发给大模型：

```text
这是一个 Godot 4.6 的 2D 单机摸金/古墓探索项目，当前在做美术和动效。根目录 index.html 是旧网页原型，不是主实现。

已经完成：
- 黄河地下墓局内地图：assets/maps/huanghe_tomb_base_v2_1280.png，已接入 raid_map.tscn 和 ui_art.gd。
- 三个局内事件图标：event_loot_v2.png、event_enemy_v2.png、event_extract_v2.png，已接入 event_point.gd，并有呼吸动效。
- 入局准备背景：assets/backgrounds/run_prep_hero.png，已接入 run_prep.tscn 和 ui_art.gd。
- 物品类别图标图集：assets/items/item_category_icons_atlas.png，4x2，已接入 warehouse_grid.gd 和 item_drag_preview.gd。
- 稀有收集品专属图标：assets/items/dragon_vein_jade_seal.png、tomb_lord_manuscript_scroll.png、tomb_lord_autograph_manuscript_scroll.png、ancient_fengshui_secret_scroll.png、imperial_fengshui_secret_scroll.png、supreme_dragon_jade_bi.png、gilded_bronze_ding.png、imperial_kiln_blue_white_vase.png、ancient_gilded_bronze_sword.png、imperial_coffin_ornament.png、sheep_fat_jade_pendant.png、dragon_vein_warding_pendant.png、imperial_gold_ingot.png、royal_brocade_tapestry.png、gilded_cloud_brocade_tapestry.png、imperial_gilded_dragon_banner.png、ruby_jade_thumb_ring.png、gilded_white_porcelain_lamp.png、scarlet_gilt_ritual_lamp.png、gilded_chariot_ornament_set.png、imperial_chariot_regalia_set.png，已通过 item_icon_registry.gd 接入 warehouse_grid.gd 和 item_drag_preview.gd，并优先于类别图标显示。
  - 当前已从共图里拆出来的细分款包括：
    - 龙脉镇邪佩：dragon_vein_warding_pendant.png
    - 陵主亲笔手记：tomb_lord_autograph_manuscript_scroll.png
    - 上古风水秘卷：ancient_fengshui_secret_scroll.png
    - 皇室风水秘卷：imperial_fengshui_secret_scroll.png
    - 鎏金云锦挂毯：gilded_cloud_brocade_tapestry.png
    - 皇室鎏金织锦龙旗：imperial_gilded_dragon_banner.png
- 局内玩家小人 sprite：assets/characters/raid_player_scout.png，已接入 raid_map.tscn 的 Player 节点；player.gd 现在会驱动阴影、脚下光圈、呼吸浮动、轻微转向和移动压缩反馈。
- 搜索容器图标：assets/icons/containers/container_pottery_jar.png、container_cloth_pouch.png、container_wooden_casket.png、container_bronze_ding.png、container_tomb_lord_coffin_niche.png，已通过 container_icon_registry.gd 接入 raid_map.gd，并显示在搜索页标题左侧。
- 收藏品展示图：assets/showcase/collection_showcase_jade_treasures.png、collection_showcase_bronze_rituals.png、collection_showcase_manuscripts.png、collection_showcase_ancient_coins.png、collection_showcase_tomb_artifacts.png、collection_showcase_burial_companions.png、collection_showcase_textile_relics.png，已通过 collection_showcase_registry.gd 接入 main_hub.gd；当前用于收藏馆红色藏品卡片和物品详情弹窗展示。
  - 收藏馆“容器图鉴”页签已开始使用 container_icon_registry.gd 的容器图标
  - 收藏馆“敌人图鉴”页签已改为使用 enemy_icon_registry.gd 的敌人专属图标
- 敌人图鉴专属图标：assets/icons/enemies/enemy_tomb_guardian_corpse.png、enemy_wet_tomb_corpse.png、enemy_mechanism_puppet.png、enemy_gu_corpse_guard.png、enemy_stone_warrior_guard.png、enemy_loulan_wraith_guard.png，已通过 enemy_icon_registry.gd 接入 main_hub.gd。
  - 当前已覆盖名称：`守墓古尸`、`精锐守墓者`、`湿尸巡墓者`、`陵寝镇墓尸`、`高危机关傀儡`、`昆仑机关傀儡`、`蛊尸守卫`、`石俑守卫`、`楼兰怨卫`
- 局内动态氛围：scripts/raid_atmosphere.gd，已挂到 raid_map.tscn。
- 通用场景动态氛围：scripts/scene_atmosphere.gd，已在 UiArt.apply_scene() 自动挂到 StartMenu/MainHub/RunPrep。
- 角色展示动效：main_hub.gd 已有角色淡入、呼吸、脚下光圈、仓库角色 idle。
- 地图轮盘动效：map_wheel.gd 已有选中外扩、闪光、光边、轨道线、中心按钮呼吸。

当前建议下一步：
1. 优先实机打开 Godot 预览，检查亮度、遮挡、性能。
2. 如果继续做美术，当前最顺的下一步是继续扩充大型棺椁器件、灯具/礼器更高阶差分款、剩余高阶织物、搜索容器图标、收藏品展示图和敌人专属图标的覆盖范围。
3. 并视情况把这些视觉资源进一步接到更多收藏页签或战斗页。
4. 另有一个独立问题：项目内很多中文显示为乱码，后续应单独修编码/文案。
```
## 2026-05-17 update

- Added `scripts/shop_item_card.gd` for shop item cards.
- `scripts/main_hub.gd` now only does minimal wiring through `SHOP_ITEM_CARD_SCRIPT`.
- Shop cards now show item images using the category icon atlas: `assets/items/item_category_icons_atlas.png`.
- Shop cards currently use category icons only. Specific rare item icons are still shown in warehouse grid and drag preview through `scripts/item_icon_registry.gd`.
- This was intentionally implemented outside `main_hub.gd` to avoid repeating the previous `Parse Error` issue caused by broken Chinese string literals in the already-mojibake main hub script.
- Before future edits to `scripts/main_hub.gd`, read `docs/main_hub_parse_error_prevention.md` and run a Godot headless check.
- Verified with Godot 4.6.2 headless loading of `res://scenes/main_hub.tscn` and a separate load check for `scripts/shop_item_card.gd`.

## 2026-05-17 raid map template and HUD update

- Huanghe underground tomb is now the first mixed exploration map template.
- `data/map_layouts.json` defines Huanghe `spawn`, `walkable_rects`, `blockers`, `occluders`, and `event_anchors`.
- `data/map_events.json` uses clean map/mode keys for Huanghe and has enemy entity configs for patrol and chase enemies.
- `scripts/player.gd` validates player movement against the map walkable area.
- `scripts/raid_enemy.gd` drives patrol/chase enemy entities; contact with the player still enters the existing turn-based battle page.
- Enemy sprites were generated and saved under `assets/characters/enemies/`:
  - `enemy_wet_corpse_sprite.png`
  - `enemy_tomb_guardian_sprite.png`
- Raid-map permanent HUD is intentionally lightweight:
  - upper-left: small map name and mode text only;
  - top-center: small remaining-time text only;
  - upper-right: small `返回` button only.
- Do not add large permanent panels on `raid_map.tscn`; backpack, insurance, HP, armor, speed, attack, carry capacity, and current run value belong in the Tab inventory/search page.
- `CarryGridPanel` and `LogPanel` are no longer permanent visible map overlays. Battle log remains inside the battle page.
- Verified with Godot 4.6.2 headless loading of `res://scenes/raid_map.tscn`; image-loading export warnings are acceptable, but script parse/load errors are blockers.

## 2026-05-18 lower-left art style trial

- Added an AI-generated material plate for the lower-left muddy corridor art direction:
  - `assets/maps/huanghe_modular/huanghe_muddy_corridor_ai_material_plate_v1.png`
- Added a deterministic compositor for the first production-style slice:
  - `tools/generate_lower_left_art_v5.ps1`
- Generated and wired v5 layered art for the lower-left muddy corridor slice:
  - `assets/maps/huanghe_modular/huanghe_muddy_corridor_floor_v5.png`
  - `assets/maps/huanghe_modular/huanghe_muddy_corridor_walls_v5.png`
  - `assets/maps/huanghe_modular/huanghe_muddy_corridor_props_v5.png`
  - `assets/maps/huanghe_modular/huanghe_muddy_corridor_foreground_v5.png`
  - `assets/maps/huanghe_modular/huanghe_muddy_corridor_preview_v5.png`
- `data/map_layouts.json` now points the Huanghe `art_layers` entries at the v5 assets.
- The v5 slice uses AI art as a material source only. Room bounds, doors, password logic, extraction, containers, blockers, and collision remain data-driven.
- This is the first final-style test slice, not the full-map final art pass. Use it to judge whether the target direction matches the character/equipment art before expanding the same standard to other zones.

## 2026-05-18 lower-left v6 polish

- Generated and wired v6 layered art for the lower-left slice after in-game review showed that v5 felt too much like hard-pasted material-board pieces:
  - `assets/maps/huanghe_modular/huanghe_muddy_corridor_floor_v6.png`
  - `assets/maps/huanghe_modular/huanghe_muddy_corridor_walls_v6.png`
  - `assets/maps/huanghe_modular/huanghe_muddy_corridor_props_v6.png`
  - `assets/maps/huanghe_modular/huanghe_muddy_corridor_foreground_v6.png`
  - `assets/maps/huanghe_modular/huanghe_muddy_corridor_preview_v6.png`
- Added `tools/generate_lower_left_art_v6.ps1`.
- v6 reduces the bright password-door block, weakens room outline highlights, uses floor material as blended room/corridor surfaces instead of repeating tile stamps, and softens foreground shadows.
- `data/map_layouts.json` now points the Huanghe `art_layers` entries at v6 assets.

## 2026-05-18 lower-left v7 polish

- Generated and wired v7 layered art after the in-game v6 pass still showed a stretched, blurry right-side corridor and an overly bright password-door slab:
  - `assets/maps/huanghe_modular/huanghe_muddy_corridor_floor_v7.png`
  - `assets/maps/huanghe_modular/huanghe_muddy_corridor_walls_v7.png`
  - `assets/maps/huanghe_modular/huanghe_muddy_corridor_props_v7.png`
  - `assets/maps/huanghe_modular/huanghe_muddy_corridor_foreground_v7.png`
  - `assets/maps/huanghe_modular/huanghe_muddy_corridor_preview_v7.png`
- Added `tools/generate_lower_left_art_v7.ps1`.
- v7 keeps room surfaces blended, breaks long corridors into varied material segments, and tones the password door down into a readable bronze seal instead of a UI-like yellow block.
- `data/map_layouts.json` now points the Huanghe `art_layers` entries at v7 assets.

## 2026-05-18 lower-left v10 tile pipeline

- Reworked the lower-left slice after review showed that large material-board stones made the player feel tiny, while the v9 program-brick floor did not match the character/equipment art direction.
- Current pipeline:
  - corridors use a reusable, non-stretched material tile;
  - room floors use separate material tiles by room/zone tone;
  - password doors are independent runtime objects, not painted into the map art layer;
  - collision, blockers, key requirements, extraction, enemies, and containers remain data-driven.
- Added/reworked:
  - `tools/generate_lower_left_art_v10.ps1`
  - `assets/maps/huanghe_modular/huanghe_tile_muddy_corridor_v2.png`
  - `assets/maps/huanghe_modular/huanghe_tile_muddy_room_v2.png`
  - `assets/maps/huanghe_modular/huanghe_tile_wet_room_v2.png`
  - `assets/maps/huanghe_modular/huanghe_tile_safe_room_v2.png`
  - `assets/maps/huanghe_modular/huanghe_tile_locked_room_v2.png`
  - `assets/maps/huanghe_modular/huanghe_muddy_corridor_floor_v10.png`
  - `assets/maps/huanghe_modular/huanghe_muddy_corridor_walls_v10.png`
  - `assets/maps/huanghe_modular/huanghe_muddy_corridor_props_v10.png`
  - `assets/maps/huanghe_modular/huanghe_muddy_corridor_foreground_v10.png`
  - `assets/maps/huanghe_modular/huanghe_muddy_corridor_preview_v10.png`
  - `assets/maps/huanghe_modular/huanghe_password_door_v1.png`
- `scripts/raid_map.gd` now draws locked password doors from `huanghe_password_door_v1.png` and hides the door visual after it is opened.
- `data/map_layouts.json` now points the Huanghe `art_layers` entries at v10 assets.

## 2026-05-18 art quality correction

- A follow-up procedural decal pass was rejected by the user because it looked fake and below the bar for a Steam-shippable indie game.
- Rejected files:
  - `assets/maps/huanghe_modular/huanghe_muddy_corridor_decals_v1.png`
  - `assets/maps/huanghe_modular/huanghe_muddy_corridor_preview_v10_details_v1.png`
  - `tools/generate_lower_left_decals_v1.ps1`
- These files must not be wired into `data/map_layouts.json` `art_layers`.
- Do not use that decal script as a template for future production art.
- Future tomb detail should come from proper art assets: AI/source material plates, artist-made transparent decals, curated texture sheets, or hand-authored painted detail that has been visually reviewed in-game.
- Programmatic generation is still allowed for technical compositing, tile repetition, masks, cropping, previews, and other layout helpers. It is not acceptable for crude final-looking details such as simple puddle ellipses, fake footprints, line scratches, triangle shards, or UI-like marks.
- Every new playable map art layer must pass a visual quality gate before being wired:
  - matches the player, enemy, equipment, container, and item art direction;
  - respects believable real-world scale, especially stone/brick size relative to the character;
  - uses repeatable corridor tiles instead of stretched textures;
  - keeps room/corridor readability and does not hide gameplay objects;
  - avoids noisy, blurry, flat, or obviously synthetic detail;
  - keeps password doors, containers, enemies, extraction markers, and other interactives as separate objects.
- If a visual pass is rejected, immediately remove it from `art_layers`, keep movement/collision data unchanged, and document the rejection here so later work does not repeat it.

## 2026-05-18 lower-left v11 cleanup

- Generated and wired v11 after in-game review showed that v10 still had strange halo-like ellipses and synthetic teal streaks baked into the floor layer.
- Added:
  - `tools/generate_lower_left_art_v11.ps1`
  - `assets/maps/huanghe_modular/huanghe_tile_muddy_corridor_v3.png`
  - `assets/maps/huanghe_modular/huanghe_tile_muddy_room_v3.png`
  - `assets/maps/huanghe_modular/huanghe_tile_wet_room_v3.png`
  - `assets/maps/huanghe_modular/huanghe_tile_safe_room_v3.png`
  - `assets/maps/huanghe_modular/huanghe_tile_locked_room_v3.png`
  - `assets/maps/huanghe_modular/huanghe_muddy_corridor_floor_v11.png`
  - `assets/maps/huanghe_modular/huanghe_muddy_corridor_walls_v11.png`
  - `assets/maps/huanghe_modular/huanghe_muddy_corridor_props_v11.png`
  - `assets/maps/huanghe_modular/huanghe_muddy_corridor_foreground_v11.png`
  - `assets/maps/huanghe_modular/huanghe_muddy_corridor_preview_v11.png`
- v11 removes the generated oval mud/water spots, teal water-glint streaks, extraction seal, core-entry line, random floating scratch lines, password-door prop marks, and rope circle from the baked art layers.
- `data/map_layouts.json` now points the Huanghe `art_layers` entries at v11 assets.
- Do not reuse the removed v10 spot/streak/marker generation logic in later production art passes. Gameplay markers must stay separate and data-driven.

## 2026-05-18 lower-left v12 2.5D presentation pass

- Added a first 2.5D presentation pass for the lower-left vertical slice without changing combat flow or migrating to TileMap.
- `data/map_layouts.json` now points the Huanghe lower-left `art_layers` entries at v12 assets and adds `depth_sprites` for room wall-face depth pieces.
- Added:
  - `tools/generate_lower_left_depth_v12.ps1`
  - `assets/maps/huanghe_modular/huanghe_muddy_corridor_floor_v12.png`
  - `assets/maps/huanghe_modular/huanghe_muddy_corridor_walls_v12.png`
  - `assets/maps/huanghe_modular/huanghe_muddy_corridor_props_v12.png`
  - `assets/maps/huanghe_modular/huanghe_muddy_corridor_foreground_v12.png`
  - `assets/maps/huanghe_modular/huanghe_depth_wall_*_v12.png`
- `scripts/raid_map.gd` reads optional `depth_sprites` entries. Each entry uses a texture path, world top-left position, sort position, alpha, and z offset. These are visual-only and do not change collision.
- `scripts/player.gd`, `scripts/raid_enemy.gd`, and `scripts/event_point.gd` now use Y-derived z ordering for raid entities.
- The raid player foot glow is hidden. Containers now have a grounded shadow and small open feedback. Password doors play a short Tween before their blocker is removed.
- `scripts/raid_camera_shake.gd` provides restrained camera shake for small interaction feedback.

## 2026-05-19 v12 depth sprite rollback

- In-game review showed the room-wide v12 wall-face `depth_sprites` rendered as large translucent bands covering rooms, containers, enemies, and the player.
- `data/map_layouts.json` no longer enables those `depth_sprites`; the lower-left slice stays on v12 `art_layers` and entity motion/depth feedback only.
- Keep the optional `depth_sprites` loader in `scripts/raid_map.gd`, but do not use broad semi-transparent room overlays again.
- Future depth occluders should be small, opaque, purpose-built assets such as pillar fronts, doorway lips, coffin fronts, wall caps, or short foreground ledges with tested sort positions.

## 2026-05-19 lower-left v13 wall-cap depth pass

- Added a smaller depth pass after the v12 room-wide overlay rollback.
- Added:
  - `tools/generate_lower_left_depth_caps_v13.ps1`
  - `assets/maps/huanghe_modular/huanghe_depth_cap_*_v13.png`
- `data/map_layouts.json` now enables only short south-wall-cap `depth_sprites` for lower-left rooms. These are opaque, narrow wall-lip assets intended to occlude feet near room edges without covering the whole room.
- This is the preferred depth-sprite pattern for now: small foreground pieces with explicit sort positions, not broad transparent bands.

## 2026-05-19 lower-left v14 subtle wall lips

- In-game review showed the v13 wall caps were still too bright, long, and decorative, reading like repeated gold bars.
- Added:
  - `tools/generate_lower_left_depth_lips_v14.ps1`
  - `assets/maps/huanghe_modular/huanghe_depth_lip_*_v14.png`
- `data/map_layouts.json` now uses v14 thin south-wall-lip `depth_sprites` instead of v13 caps.
- The v14 lips are darker, shorter, and lower-profile. They are intended only to create a small foreground edge near room bottoms, not to become visible decorative borders.

## 2026-05-19 lower-left v15 structural module pass

- Replaced the v12/v14 lower-left presentation wiring with a more controlled structural module pass:
  - `tools/generate_lower_left_art_v15.ps1`
  - `assets/maps/huanghe_modular/huanghe_tile_muddy_corridor_v4.png`
  - `assets/maps/huanghe_modular/huanghe_tile_muddy_room_v4.png`
  - `assets/maps/huanghe_modular/huanghe_tile_wet_room_v4.png`
  - `assets/maps/huanghe_modular/huanghe_tile_safe_room_v4.png`
  - `assets/maps/huanghe_modular/huanghe_tile_locked_room_v4.png`
  - `assets/maps/huanghe_modular/huanghe_muddy_corridor_floor_v15.png`
  - `assets/maps/huanghe_modular/huanghe_muddy_corridor_walls_v15.png`
  - `assets/maps/huanghe_modular/huanghe_muddy_corridor_props_v15.png`
  - `assets/maps/huanghe_modular/huanghe_muddy_corridor_foreground_v15.png`
  - `assets/maps/huanghe_modular/huanghe_depth_pier_*_v15.png`
  - `assets/maps/huanghe_modular/huanghe_muddy_corridor_preview_v15.png`
- `data/map_layouts.json` now points lower-left `art_layers` at v15.
- A first v15 attempt to replace v14 lips with small Y-sorted front-pier `depth_sprites` was disabled after in-game review because the piers read as translucent UI-like boxes at room corners.
- v15 deliberately avoids generated ovals, fake puddles, teal streaks, random scratches, fake footprints, and other rejected low-quality procedural decoration. It uses cropped source material plates, repeatable floor materials, structural wall frames, and small purpose-built foreground piers.
- This is still an internal art-direction pass, not the final shipped tomb art. The next visual milestone should be a proper artist/AI source-plate room kit with hand-reviewed floor, wall-top, wall-face, corner, doorway, and prop-detail modules before expanding to the full five-zone map.

## 2026-05-19 lower-left v16 roomkit source-plate pass

- Added a first proper roomkit source-plate workflow:
  - `assets/maps/huanghe_roomkit/huanghe_roomkit_source_plate_v1.png`
  - `assets/maps/huanghe_roomkit/huanghe_roomkit_source_plate_v2.png`
  - `tools/generate_huanghe_roomkit_v1.ps1`
  - `assets/maps/huanghe_roomkit/roomkit_*_v1.png`
- Added and wired the v16 lower-left composite:
  - `tools/generate_lower_left_art_v16_roomkit.ps1`
  - `assets/maps/huanghe_modular/huanghe_muddy_corridor_floor_v16.png`
  - `assets/maps/huanghe_modular/huanghe_muddy_corridor_walls_v16.png`
  - `assets/maps/huanghe_modular/huanghe_muddy_corridor_props_v16.png`
  - `assets/maps/huanghe_modular/huanghe_muddy_corridor_foreground_v16.png`
  - `assets/maps/huanghe_modular/huanghe_muddy_corridor_preview_v16.png`
  - `assets/maps/huanghe_modular/huanghe_password_door_v2.png`
- `data/map_layouts.json` now points lower-left `art_layers` at v16. `scripts/raid_map.gd` now uses `huanghe_password_door_v2.png` for locked password doors.
- v16 uses AI/source-plate crops for floor slabs, wall-top trim, wall-face trim, door frame, threshold, planks, and debris. The script only crops, tiles, tints, and composites source material; it does not generate fake puddle ellipses, random halos, line scratches, footprints, or other rejected procedural detail.
- Known follow-up: the right-side long corridors still show obvious tile repetition. The next art pass should add curated variant tiles or roomkit metadata for alternating corridor segments instead of stretching or adding random procedural marks.

## 2026-05-19 lower-left v17 roomkit readability polish

- Added:
  - `tools/generate_lower_left_art_v17_roomkit_polish.ps1`
  - `assets/maps/huanghe_modular/huanghe_muddy_corridor_floor_v17.png`
  - `assets/maps/huanghe_modular/huanghe_muddy_corridor_walls_v17.png`
  - `assets/maps/huanghe_modular/huanghe_muddy_corridor_props_v17.png`
  - `assets/maps/huanghe_modular/huanghe_muddy_corridor_foreground_v17.png`
  - `assets/maps/huanghe_modular/huanghe_muddy_corridor_preview_v17.png`
- `data/map_layouts.json` now points lower-left `art_layers` at v17.
- v17 responds to in-game v16 review: south wall-face bands were too thick and oppressive, long corridor repetition was too obvious, and floor slab scale was still slightly too large relative to the player.
- Changes: reduced room wall thickness, lowered south wall-face height/opacity, scaled floor material tiles down, and added deterministic corridor material variation with a dark unifying tint.
- Known follow-up: corridor variation still reads modular in long straight runs. Future pass should use a curated corridor-strip source plate or per-zone corridor module, not random marks.

## 2026-05-19 lower-left v18 side-wall correction

- Added:
  - `tools/generate_lower_left_art_v18_roomkit_unify.ps1`
  - `assets/maps/huanghe_modular/huanghe_muddy_corridor_floor_v18.png`
  - `assets/maps/huanghe_modular/huanghe_muddy_corridor_walls_v18.png`
  - `assets/maps/huanghe_modular/huanghe_muddy_corridor_props_v18.png`
  - `assets/maps/huanghe_modular/huanghe_muddy_corridor_foreground_v18.png`
  - `assets/maps/huanghe_modular/huanghe_muddy_corridor_preview_v18.png`
- `data/map_layouts.json` now points lower-left `art_layers` at v18.
- v18 responds to review that the up/down horizontal walls were acceptable but the left/right vertical walls looked strange. The side walls were reduced from thick dark strips to thinner, lower-opacity side edges with lighter outlines.
- This keeps the v17 direction and avoids changing the whole art style again.

## 2026-05-19 lower-left v19 tone and threshold pass

- Added:
  - `tools/generate_lower_left_art_v19_roomkit_tone.ps1`
  - `assets/maps/huanghe_modular/huanghe_muddy_corridor_floor_v19.png`
  - `assets/maps/huanghe_modular/huanghe_muddy_corridor_walls_v19.png`
  - `assets/maps/huanghe_modular/huanghe_muddy_corridor_props_v19.png`
  - `assets/maps/huanghe_modular/huanghe_muddy_corridor_foreground_v19.png`
  - `assets/maps/huanghe_modular/huanghe_muddy_corridor_preview_v19.png`
- `data/map_layouts.json` now points lower-left `art_layers` at v19.
- v19 keeps the v18 side-wall correction and focuses on quieter production polish: clamps high-value floor pixels to reduce bright speckles, applies tonal unification to room/corridor materials, and adds subtle threshold stones at room/corridor joins.
- Known follow-up: long straight corridors still repeat visibly. The best next fix is a dedicated corridor-strip source plate or authored long-corridor module, not random overlays.

## 2026-05-19 lower-left v20 corridor wall pass

- Added:
  - `tools/generate_lower_left_art_v20_corridor_walls.ps1`
  - `assets/maps/huanghe_modular/huanghe_muddy_corridor_floor_v20.png`
  - `assets/maps/huanghe_modular/huanghe_muddy_corridor_walls_v20.png`
  - `assets/maps/huanghe_modular/huanghe_muddy_corridor_props_v20.png`
  - `assets/maps/huanghe_modular/huanghe_muddy_corridor_foreground_v20.png`
  - `assets/maps/huanghe_modular/huanghe_muddy_corridor_preview_v20.png`
- `data/map_layouts.json` now points lower-left `art_layers` at v20.
- v20 responds to review that corridors lacked walls. It adds visual-only corridor wall tops, side edges, and subtle wall shadows in the walls layer. Collision remains unchanged and still comes from layout data.
- Keep future corridor wall work structural and quiet. Do not solve corridor depth by adding decorative bars, glow, puddles, or random overlays.

## 2026-05-20 lower-left v21 slice seal pass

- Added:
  - `tools/generate_lower_left_art_v21_slice_seal.ps1`
  - `assets/maps/huanghe_modular/huanghe_muddy_corridor_floor_v21.png`
  - `assets/maps/huanghe_modular/huanghe_muddy_corridor_walls_v21.png`
  - `assets/maps/huanghe_modular/huanghe_muddy_corridor_props_v21.png`
  - `assets/maps/huanghe_modular/huanghe_muddy_corridor_foreground_v21.png`
  - `assets/maps/huanghe_modular/huanghe_muddy_corridor_preview_v21.png`
- `data/map_layouts.json` now points lower-left `art_layers` at v21.
- v21 fixes slice-edge readability: it adds a very dark tiled stone substrate behind the playable rooms/corridors so the camera no longer exposes pure black voids, and adds subdued sealed ends at the unfinished core-entry corridor tips.
- Added matching data blockers for those sealed corridor tips. The current playable slice remains the lower-left room chain plus a short core-entry threshold; do not reopen full-map fallback walking until matching art exists.

## 2026-05-20 lower-left v22 corridor depth pass

- Added:
  - `tools/generate_lower_left_art_v22_corridor_depth.ps1`
  - `assets/maps/huanghe_modular/huanghe_muddy_corridor_floor_v22.png`
  - `assets/maps/huanghe_modular/huanghe_muddy_corridor_walls_v22.png`
  - `assets/maps/huanghe_modular/huanghe_muddy_corridor_props_v22.png`
  - `assets/maps/huanghe_modular/huanghe_muddy_corridor_foreground_v22.png`
  - `assets/maps/huanghe_modular/huanghe_muddy_corridor_preview_v22.png`
- `data/map_layouts.json` now points lower-left `art_layers` at v22.
- v22 keeps v21's dark substrate and sealed corridor tips, then strengthens structural depth for corridors and side walls using existing roomkit wall trims. It avoids random decals, glow, fake puddles, or procedural scratch marks.
- `tools/smoke_test.gd` now guards the current slice constraints: active lower-left rooms, camera bounds, explicit walkable rects, sealed blockers, v22 art layers, and independent v2 password-door texture.

## 2026-05-20 raid interaction presentation pass

- Updated `scripts/event_point.gd` so loot containers keep visible contact shadows, use real closed/opened container icons, and play a short squash/settle open feedback even while the event is triggered. The old simple `GPUParticles2D` dust burst was removed to avoid crude procedural effects.
- Updated `scripts/raid_map.gd` password doors with stored closed scale, a local contact shadow, and a slightly more physical short open tween with small side motion plus fade.
- Extended `tools/smoke_test.gd` to guard loot event point visuals: real container icon, visible shadow, opened-state icon swap, and exposed open-feedback state.

## 2026-05-20 raid combat feedback pass

- Updated `scripts/raid_enemy.gd` so defeated map enemies play a short flash/fade/settle disappearance transition instead of instantly queue-freeing.
- Connected battle damage in `scripts/raid_map.gd` to the existing lightweight map feedback: enemy flash on player attacks, player flash on enemy attacks, and small camera shake for both. This does not change the turn-based combat rules.
- Extended `tools/smoke_test.gd` to guard the enemy disappearance transition before the enemy frees itself.
