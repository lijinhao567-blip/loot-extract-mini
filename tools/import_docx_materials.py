from __future__ import annotations

import json
import re
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]
EXTRACTED_TEXT = ROOT / "docs" / "material_list_extracted.txt"
RARE_EXTRACTED_TEXT = ROOT / "docs" / "material_list_rare_extracted.txt"
SHOP_ITEMS = ROOT / "data" / "shop_items.json"
LOOT_POOLS = ROOT / "data" / "loot_pools.json"
GAME_SETTINGS = ROOT / "data" / "game_settings.json"
LOOT_RULES = ROOT / "data" / "loot_rules.json"
MAP_EVENTS = ROOT / "data" / "map_events.json"
ENEMY_PROFILES = ROOT / "data" / "enemy_profiles.json"

COLLECTION_GROUPS: dict[str, list[str]] = {
    "棺椁陪葬类": [
        "锈蚀铁钉",
        "粗铁棺钉",
        "旧布残片",
        "麻布长条",
        "青铜铁钉",
        "青铜长条棺钉",
        "麻布残幅",
        "织锦长条幅",
        "青铜棺钉套装",
        "青铜纹饰环扣",
        "青铜剑穗扣",
        "青铜剑鞘残件",
        "青铜车马饰件",
    ],
    "墓室器物类": [
        "残破陶片",
        "长条陶片",
        "粗陶烟壶",
        "土陶油灯",
        "陶制灯座残件",
        "陶制祭祀盘残件",
        "完整陶碗",
        "青瓷烟壶",
        "青瓷油灯",
        "青瓷长条瓶残件",
        "青瓷灯盏",
        "青铜祭祀盘",
        "青釉刻花陶瓶",
        "白瓷描金烟壶",
        "白瓷描金油灯",
        "青铜小鼎",
        "青花缠枝莲瓷瓶",
        "白瓷梅瓶",
        "陶制镇墓兽摆件",
        "彩绘陶俑残件",
        "彩绘陶俑半身像",
        "陶制编钟残件",
    ],
    "玉器珍宝类": [
        "碎石玉屑",
        "玉渣团",
        "玉料碎块",
        "玉饰残件",
        "完整玉料",
        "玉佩挂件",
        "古玉扳指",
        "玉璧挂件",
        "古玉手镯",
        "和田玉碎块",
    ],
    "文书典籍类": [
        "残破竹简",
        "完整竹简",
        "竹简残卷",
        "竹简长卷",
    ],
    "金属礼器类": [
        "锈蚀铜环",
        "锈蚀铜片堆",
        "青铜环扣",
        "青铜戈残件",
        "青铜香炉",
        "鎏金铜镜",
    ],
    "织物服饰类": [
        "旧布残片",
        "麻布长条",
        "麻布残幅",
        "织锦长条幅",
        "织锦挂毯残件",
        "织锦残幅",
        "云锦残幅",
    ],
    "古币类": [
        "普通古铜钱",
        "制式古铜钱",
        "鎏金古铜钱",
    ],
}


def read_json(path: Path) -> dict:
    return json.loads(path.read_text(encoding="utf-8"))


def write_json(path: Path, data: dict) -> None:
    path.write_text(json.dumps(data, ensure_ascii=False, indent="\t") + "\n", encoding="utf-8")


def parse_materials_from_file(path: Path) -> list[dict]:
    text = path.read_text(encoding="utf-8")
    quality = "白"
    items: list[dict] = []
    block: list[str] = []
    in_block = False

    for raw_line in text.splitlines():
        line = raw_line.strip()
        if "白色收集品" in line:
            quality = "白"
        elif "绿色收集品" in line:
            quality = "绿"
        elif "蓝色收集品" in line:
            quality = "蓝"
        elif "紫色收集品" in line:
            quality = "紫"
        elif "金色收集品" in line:
            quality = "金"
        elif "红色收集品" in line:
            quality = "红"

        if line == "```text":
            block = []
            in_block = True
            continue

        if line == "```" and in_block:
            fields: dict[str, str] = {}
            for item_line in block:
                if "：" in item_line:
                    key, value = item_line.split("：", 1)
                    fields[key.strip()] = value.strip()
            name = fields.get("名称", "").strip()
            if name:
                price_match = re.search(r"\d+", fields.get("价格", "0"))
                size_match = re.search(r"(\d+)\s*[×xX]\s*(\d+)", fields.get("尺寸", "1x1"))
                price = int(price_match.group(0)) if price_match else 0
                width = int(size_match.group(1)) if size_match else 1
                height = int(size_match.group(2)) if size_match else 1
                items.append(
                    {
                        "name": name,
                        "category": "收集品",
                        "subtype": fields.get("类别", ""),
                        "collection_group": fields.get("分类", ""),
                        "quality": quality,
                        "price": price,
                        "value": price,
                        "sell_value": price,
                        "size": [width, height],
                        "description": fields.get("备注", ""),
                    }
                )
            in_block = False
            continue

        if in_block:
            block.append(raw_line)

    return items


def parse_materials() -> list[dict]:
    materials: list[dict] = []
    for path in [EXTRACTED_TEXT, RARE_EXTRACTED_TEXT]:
        if path.exists():
            materials.extend(parse_materials_from_file(path))
    return materials


def apply_collection_groups(item: dict) -> None:
    document_group = str(item.get("collection_group", "")).strip()
    if document_group:
        item["collection_group"] = document_group
        item["collection_groups"] = [document_group]
        return

    matched_groups = [
        group_name
        for group_name, item_names in COLLECTION_GROUPS.items()
        if item.get("name", "") in item_names
    ]
    if matched_groups:
        item["collection_group"] = matched_groups[0]
        item["collection_groups"] = matched_groups
    else:
        item["collection_group"] = "未分类"
        item["collection_groups"] = ["未分类"]


def update_item_data(materials: list[dict]) -> None:
    for material in materials:
        apply_collection_groups(material)

    shop_data = read_json(SHOP_ITEMS)
    shop_data.setdefault("items", {})["收集品"] = materials
    write_json(SHOP_ITEMS, shop_data)

    loot_data = read_json(LOOT_POOLS)
    loot_data["search_loot"] = materials
    loot_data["enemy_rewards"] = materials
    write_json(LOOT_POOLS, loot_data)


def update_map_data() -> None:
    settings = read_json(GAME_SETTINGS)
    settings["run_time_limits"] = {
        "凡陵": 300,
        "秘陵": 240,
        "天陵": 180,
    }
    write_json(GAME_SETTINGS, settings)

    loot_rules = {
        "default": {
            "search_count_min": 2,
            "search_count_max": 4,
            "search_roll_bonus": 0,
            "enemy_reward_roll_bonus": 0,
            "identify_time_by_quality": {
                "白": 0.4,
                "绿": 0.7,
                "蓝": 1.0,
                "紫": 1.4,
                "金": 1.8,
                "红": 2.3,
            },
        },
        "黄河地下陵寝": {
            "凡陵": {"search_count_min": 2, "search_count_max": 4, "search_roll_bonus": 0, "enemy_reward_roll_bonus": 0},
            "秘陵": {"search_count_min": 3, "search_count_max": 5, "search_roll_bonus": 12, "enemy_reward_roll_bonus": 15},
        },
        "秦岭龙脉皇陵": {
            "凡陵": {"search_count_min": 2, "search_count_max": 4, "search_roll_bonus": 4, "enemy_reward_roll_bonus": 5},
            "秘陵": {"search_count_min": 3, "search_count_max": 5, "search_roll_bonus": 14, "enemy_reward_roll_bonus": 18},
        },
        "苗疆蛊墓": {
            "秘陵": {"search_count_min": 3, "search_count_max": 5, "search_roll_bonus": 18, "enemy_reward_roll_bonus": 22},
            "天陵": {"search_count_min": 4, "search_count_max": 6, "search_roll_bonus": 28, "enemy_reward_roll_bonus": 32},
        },
        "沙漠楼兰废陵": {
            "秘陵": {"search_count_min": 3, "search_count_max": 5, "search_roll_bonus": 20, "enemy_reward_roll_bonus": 24},
            "天陵": {"search_count_min": 4, "search_count_max": 6, "search_roll_bonus": 32, "enemy_reward_roll_bonus": 36},
        },
        "昆仑仙墟地宫": {
            "天陵": {"search_count_min": 4, "search_count_max": 7, "search_roll_bonus": 38, "enemy_reward_roll_bonus": 42},
        },
    }
    write_json(LOOT_RULES, loot_rules)

    event_sets = {
        "default": [
            {"type": "loot", "title": "散落陪葬箱", "description": "墓道角落有一只半开的陪葬箱，也许能摸到古物。", "position": [456, 201]},
            {"type": "enemy", "title": "守墓古尸", "description": "阴冷脚步声从黑暗里传来，守墓者已经靠近。", "position": [462, 478]},
            {"type": "extract", "title": "破阵出口", "description": "撤离阵门短暂开启，确认安全后即可离开。", "position": [1047, 196]},
        ],
        "黄河地下陵寝": [
            {"type": "loot", "title": "河泥陪葬箱", "description": "箱体被黄河淤泥包裹，里面可能有基础陪葬品。", "position": [456, 201]},
            {"type": "loot", "title": "塌陷耳室", "description": "碎砖下露出一角陶器和铜钱。", "position": [760, 334]},
            {"type": "enemy", "title": "湿尸巡墓者", "description": "一具湿冷古尸从墓道深处拖步而来。", "position": [462, 478]},
            {"type": "extract", "title": "黄河暗渠", "description": "暗渠水声渐近，这里可以撤回地面。", "position": [1047, 196]},
        ],
        "秦岭龙脉皇陵": [
            {"type": "loot", "title": "皇陵器物架", "description": "器物架保存较好，可能藏着更完整的陪葬品。", "position": [390, 238]},
            {"type": "enemy", "title": "石俑守卫", "description": "石俑关节发出摩擦声，挡住了你的去路。", "position": [650, 430]},
            {"type": "extract", "title": "山脉裂隙", "description": "裂隙通向山外，但停留太久会被封死。", "position": [1050, 520]},
        ],
        "苗疆蛊墓": [
            {"type": "loot", "title": "蛊坛供箱", "description": "供箱散发药草和腐木的气味，价值和风险都更高。", "position": [520, 176]},
            {"type": "enemy", "title": "蛊尸守卫", "description": "蛊虫在尸身缝隙间游动，对方已经锁定你。", "position": [628, 448]},
            {"type": "extract", "title": "藤蔓暗道", "description": "藤蔓后方露出撤离暗道，行动时间有限。", "position": [1070, 250]},
        ],
        "沙漠楼兰废陵": [
            {"type": "loot", "title": "沙封宝匣", "description": "宝匣半埋在流沙下，里面可能有保存完好的器物。", "position": [560, 210]},
            {"type": "enemy", "title": "楼兰怨卫", "description": "干枯甲胄里传来刀刃拖地声。", "position": [620, 455]},
            {"type": "extract", "title": "风蚀裂门", "description": "风沙短暂吹开裂门，错过就只能继续寻找机会。", "position": [1088, 516]},
        ],
        "昆仑仙墟地宫": [
            {"type": "loot", "title": "仙墟玉匣", "description": "玉匣泛着冷光，稀有陪葬物出现概率更高。", "position": [540, 190]},
            {"type": "enemy", "title": "昆仑机关傀儡", "description": "机关核心亮起蓝光，一具傀儡开始复苏。", "position": [640, 440]},
            {"type": "extract", "title": "天梯残阵", "description": "残阵连接地宫外缘，撤离窗口极短。", "position": [1080, 500]},
        ],
    }
    map_events = {"default": event_sets["default"]}
    for map_name, events in event_sets.items():
        if map_name != "default":
            map_events[map_name] = {"default": events}
    write_json(MAP_EVENTS, map_events)

    enemy_profiles = {
        "default": {
            "凡陵": {"name": "守墓古尸", "hp": 55, "armor": 18, "speed": 8, "attack": 12},
            "秘陵": {"name": "精锐守墓者", "hp": 75, "armor": 28, "speed": 11, "attack": 18},
            "天陵": {"name": "高危机关傀儡", "hp": 90, "armor": 34, "speed": 13, "attack": 22},
        },
        "黄河地下陵寝": {"default": {"name": "湿尸巡墓者", "hp": 55, "armor": 18, "speed": 8, "attack": 12}},
        "秦岭龙脉皇陵": {"default": {"name": "石俑守卫", "hp": 62, "armor": 20, "speed": 10, "attack": 14}},
        "苗疆蛊墓": {"default": {"name": "蛊尸守卫", "hp": 78, "armor": 30, "speed": 11, "attack": 18}},
        "沙漠楼兰废陵": {"default": {"name": "楼兰怨卫", "hp": 92, "armor": 36, "speed": 13, "attack": 23}},
        "昆仑仙墟地宫": {"default": {"name": "昆仑机关傀儡", "hp": 105, "armor": 42, "speed": 14, "attack": 26}},
    }
    write_json(ENEMY_PROFILES, enemy_profiles)


def main() -> None:
    materials = parse_materials()
    if not materials:
        raise SystemExit("No materials parsed from docs/material_list_extracted.txt")
    update_item_data(materials)
    update_map_data()
    print(f"Imported {len(materials)} materials.")


if __name__ == "__main__":
    main()
