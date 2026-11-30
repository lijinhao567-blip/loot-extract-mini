# 数据配置说明

这个目录用于填写游戏内容。后续你给出文档后，可以优先改这里，不需要改核心脚本。

## 数据校验

填完或批量修改数据后，建议先运行校验脚本：

```powershell
& "D:\Desktop\Godot_v4.6.2-stable_win64.exe" --headless --path "d:\Desktop\loot-extract-mini" --script "res://tools/validate_data.gd"
```

校验会检查 JSON 格式、物品字段、品质/类别、技能效果、地图点位、敌人属性和规则数值。若显示 `0 个错误`，再进 Godot 测试会更稳。

## `shop_items.json`

商城商品配置。

- `categories`：商城左侧分类顺序。
- `items`：每个分类下的商品列表。
- `name`：显示名称。
- `category`：物品类别，建议与分类一致。可用类别包括 `武器`、`盔甲`、`饰品`、`背包`、`保险`、`药品`、`收集品`、`钥匙`。
- `subtype`：细分类，例如 `古陶器残件`、`玉石件（高阶）`，主要来自内容文档。
- `collection_group`：收集品主大类，例如 `棺椁陪葬类`、`墓室器物类`。
- `collection_groups`：收集品可属于多个大类时使用，例如织物既可属于棺椁陪葬，也可属于织物服饰。
- `description`：物品介绍，会显示在商城购买弹窗和仓库详情弹窗里。
- `quality`：品质，可填 `白`、`绿`、`蓝`、`紫`、`金`、`红`。
- `price`：商品价格。目前购买仍是测试阶段不扣金币，后续开启金币限制时会用到。
- `size`：物品占格，格式为 `[宽, 高]`。
- `stats`：装备属性加成，例如 `{"attack": 10, "speed": -1}`。可用字段暂定 `hp`、`armor`、`speed`、`attack`。
- `heal`：药品治疗量。
- `skill_damage`：武器技能伤害接口。具体枪械技能系统后续再扩展。
- `skill`：武器技能配置。推荐使用通用技能格式：`name`、`description`、`uses_per_battle`、`cooldown`、`effects`。
- `capacity`：容量接口，主要给背包和保险使用，表示可携带/保护的格数。
- `durability` / `max_durability`：装备耐久接口，主要给盔甲使用。盔甲在局内受击后会按剩余耐久回写到装备栏。

## `characters.json`

角色配置。

- `id`：角色唯一编号，存档会记录它。
- `name`：角色名称。
- `color`：当前占位头像/角色色块颜色。
- `active`：主动技能描述文本。
- `passive`：被动技能描述文本。
- `active_skill`：角色主动技能配置，使用通用技能格式。
- `passive_skill`：角色被动技能配置，使用通用技能格式；当前支持 `timing: "battle_start"` 在进入战斗时生效。

注意：目前角色技能只做通用效果接口，具体技能名称、数值和平衡内容后续按你的文档填写。

## 通用技能格式

武器技能、角色主动技能、角色被动技能、特殊技能都使用同一套格式，方便后期按文档填表。

- `name`：技能按钮或显示名称。
- `description`：技能说明文本。
- `uses_per_battle`：每场战斗可用次数。填 `999` 可近似表示不限次数。
- `cooldown`：使用后的冷却回合数。
- `effects`：效果数组，可以组合多个效果。
- `type: "damage"`：对敌人造成伤害，可配 `value`，`scale_attack: true` 表示加上玩家攻击力。
- `type: "true_damage"`：无视护甲直接扣血。
- `type: "heal"`：恢复玩家血量。
- `type: "armor"`：恢复玩家护甲。
- `type: "enemy_armor_damage"`：削减敌人护甲。
- `type: "buff"`：给玩家属性加成，需配 `stat` 和 `value`。
- `type: "enemy_debuff"`：给敌人属性变化，需配 `stat` 和 `value`。

## `special_skills.json`

入局前可选择的特殊技能配置。

- `id`：特殊技能唯一编号，存档会记录它。
- `name`：出发准备页和战斗按钮显示的名称。
- `description`：技能说明。
- `uses_per_battle`、`cooldown`、`effects`：同通用技能格式。
- `id: "none"` 表示不携带特殊技能。

## `loot_pools.json`

局内掉落配置。

- `search_loot`：搜索物资点时出现的物品池。
- `enemy_rewards`：击败敌人后的战利品池。

物品字段与商城物品基本一致：`name`、`category`、`quality`、`price`、`size`、`heal` 等。

红色 `收集品` 可从仓库放入收藏图鉴的“收藏室”页，用于点亮长期图鉴；同名藏品只会点亮一次。

## `loot_rules.json`

局内搜索和掉落规则配置。

- 顶层 `default` 是通用规则，具体地图名下面可按难度覆盖。
- `search_count_min` / `search_count_max`：每个物资点生成的物品数量范围。
- `search_roll_bonus`：搜索物资的稀有度加成，越高越容易抽到后面的高品质模板。
- `enemy_reward_roll_bonus`：敌人战利品的稀有度加成。
- `identify_time_by_quality`：不同品质的鉴定耗时，单位为秒。

## `loot_containers.json`

物资点容器配置，用于控制不同物资箱的爆率等级和搜索数量。

- 顶层分类目前包括 `低爆率物资点`、`中爆率物资点`、`高爆率物资点`、`终极爆率物资点`。
- `containers`：该分类下的具体容器名称，例如 `陶瓮`、`玉龛`、`陵主棺龛`。
- `search_count_min` / `search_count_max`：打开该类容器时生成的物品数量范围。
- `search_roll_bonus`：该类容器额外稀有度加成，会叠加地图难度加成。
- `guaranteed_quality`：可选，终极容器用于保底高品质，例如 `"紫"`。

## `map_events.json`

局内地图事件点配置。后续每张地图的物资点、敌人点、撤离点可以优先填这里。

- 顶层可写 `default`，也可写具体地图名，例如 `黄河地下陵寝`。
- 地图名下面可继续按难度写 `凡陵`、`秘陵`、`天陵`，也可写 `default` 作为该地图通用配置。
- `type`：事件类型，目前支持 `loot`、`enemy`、`extract`。
- `title`：触发事件时显示的标题。
- `description`：触发事件时显示的描述。
- `loot_container`：仅 `loot` 事件使用，填写 `loot_containers.json` 中的具体容器名称。
- `position`：地图上的坐标，格式为 `[x, y]`。

## `enemy_profiles.json`

局内敌人强度配置。后续每张地图、每种难度的敌人属性可以优先填这里。

- 顶层可写 `default`，也可写具体地图名。
- 地图名下面可按难度写 `凡陵`、`秘陵`、`天陵`，也可写 `default`。
- `name`：敌人显示名称。
- `hp`：敌人血量。
- `armor` / `max_armor`：敌人当前护甲和最大护甲。未填 `max_armor` 时默认等于 `armor`。
- `speed`：敌人速度，用于决定先手。
- `attack`：敌人攻击力。

## `game_settings.json`

全局开关配置。

- `purchase_cost_enabled`：是否启用商城金币扣费。当前为 `false`，方便测试时自由购买。改成 `true` 后，购买会检查金币并扣除价格。
- `persist_armor_damage_on_extract`：撤离成功后是否保存盔甲耐久损耗。
- `persist_armor_damage_on_failure`：撤离失败后是否保存盔甲耐久损耗。
- `remove_broken_armor`：盔甲耐久归零后是否自动从装备栏移除。
- `run_time_limits`：不同难度的局内时长，单位为秒，例如 `"凡陵": 300`。
