from __future__ import annotations

import json
import re
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]
EXTRACTED_TEXT = ROOT / "docs" / "equipment_extracted.txt"
SHOP_ITEMS = ROOT / "data" / "shop_items.json"

QUALITY_MAP = {
    "白色": "白",
    "绿色": "绿",
    "蓝色": "蓝",
    "紫色": "紫",
    "金色": "金",
    "红色": "红",
}


def parse_int(text: str, default: int = 0) -> int:
    match = re.search(r"-?\d+", text)
    return int(match.group(0)) if match else default


def parse_size(text: str, default: list[int] | None = None) -> list[int]:
    if default is None:
        default = [1, 1]
    match = re.search(r"(\d+)\s*[×xX*]\s*(\d+)", text)
    if not match:
        return default
    return [int(match.group(1)), int(match.group(2))]


def quality(text: str) -> str:
    return QUALITY_MAP.get(text.strip(), text.strip().replace("色", ""))


def parse_stat_bonus(text: str) -> dict:
    stats: dict[str, int] = {}
    stat_patterns = {
        "hp": ["血量", "气血", "生命"],
        "armor": ["护甲", "防御"],
        "speed": ["速度"],
        "attack": ["攻击"],
    }
    for stat_name, labels in stat_patterns.items():
        for label in labels:
            pattern = rf"{label}\s*[＋+]\s*(\d+)|{label}\s*-\s*(\d+)"
            for match in re.finditer(pattern, text):
                if match.group(1):
                    stats[stat_name] = stats.get(stat_name, 0) + int(match.group(1))
                elif match.group(2):
                    stats[stat_name] = stats.get(stat_name, 0) - int(match.group(2))
    return stats


def make_weapon(fields: dict[str, str]) -> dict:
    skill_text = fields.get("武器技能", "")
    skill_name = skill_text.split("：", 1)[0] if "：" in skill_text else "武器技能"
    damage = parse_int(skill_text)
    return {
        "name": fields["name"],
        "category": "武器",
        "quality": quality(fields.get("品质", "白色")),
        "price": parse_int(fields.get("购买价格", "0")),
        "size": parse_size(fields.get("占地", "1x1")),
        "description": skill_text,
        "skill_damage": damage,
        "skill": {
            "name": skill_name,
            "description": skill_text,
            "uses_per_battle": 999,
            "cooldown": 0,
            "effects": [{"type": "damage", "value": damage, "scale_attack": False}],
        },
    }


def make_armor(fields: dict[str, str]) -> dict:
    armor = parse_int(fields.get("护甲值", "0"))
    return {
        "name": fields["name"],
        "category": "盔甲",
        "quality": quality(fields.get("品质", "白色")),
        "price": parse_int(fields.get("购买价格", "0")),
        "size": parse_size(fields.get("占地", "2x2")),
        "description": f"护甲值：{armor}",
        "stats": {"armor": armor},
        "durability": armor,
        "max_durability": armor,
    }


def make_backpack(fields: dict[str, str]) -> dict:
    capacity_size = parse_size(fields.get("容量", "3x3"), [3, 3])
    return {
        "name": fields["name"],
        "category": "背包",
        "quality": quality(fields.get("品质", "白色")),
        "price": parse_int(fields.get("购买价格", "0")),
        "size": parse_size(fields.get("占地", "2x2")),
        "description": "容量：%dx%d" % (capacity_size[0], capacity_size[1]),
        "capacity": capacity_size[0] * capacity_size[1],
        "capacity_size": capacity_size,
    }


def make_accessory(fields: dict[str, str]) -> dict:
    bonus_text = fields.get("饰品加成", "")
    stats = parse_stat_bonus(bonus_text)
    return {
        "name": fields["name"],
        "category": "饰品",
        "quality": quality(fields.get("品质", "白色")),
        "price": parse_int(fields.get("购买价格", "0")),
        "size": parse_size(fields.get("占地", "1x1")),
        "description": bonus_text,
        "stats": stats,
    }


def make_safe(fields: dict[str, str]) -> dict:
    capacity_size = parse_size(fields.get("容量", "1x2"), [1, 2])
    return {
        "name": fields["name"],
        "category": "保险",
        "quality": quality(fields.get("品质", "蓝色")),
        "price": parse_int(fields.get("购买价格", "0")),
        "size": capacity_size,
        "description": fields.get("获取方式", "后续按进度解锁。"),
        "capacity": capacity_size[0] * capacity_size[1],
        "capacity_size": capacity_size,
    }


def parse_equipment() -> dict[str, list[dict]]:
    result = {"武器": [], "盔甲": [], "饰品": [], "背包": [], "保险": []}
    current_type = ""
    fields: dict[str, str] = {}

    def flush() -> None:
        nonlocal fields, current_type
        if not current_type or not fields.get("name"):
            fields = {}
            return
        makers = {
            "武器": make_weapon,
            "盔甲": make_armor,
            "饰品": make_accessory,
            "背包": make_backpack,
            "保险": make_safe,
        }
        result[current_type].append(makers[current_type](fields))
        fields = {}

    for raw_line in EXTRACTED_TEXT.read_text(encoding="utf-8").splitlines():
        line = raw_line.strip()
        if not line:
            continue
        matched_new = False
        for item_type in result.keys():
            if line.startswith(item_type + "："):
                flush()
                current_type = item_type
                fields = {"name": line.split("：", 1)[1].strip()}
                matched_new = True
                break
        if matched_new:
            continue
        if "：" in line:
            key, value = line.split("：", 1)
        elif ":" in line:
            key, value = line.split(":", 1)
        else:
            if current_type == "饰品" and fields.get("饰品加成"):
                fields["饰品加成"] += "\n" + line
            continue
        key = key.strip()
        value = value.strip()
        if key == "速度" and current_type == "饰品":
            fields["饰品加成"] = fields.get("饰品加成", "") + "\n速度" + value
        else:
            fields[key] = value
    flush()
    return result


def main() -> None:
    parsed = parse_equipment()
    shop_data = json.loads(SHOP_ITEMS.read_text(encoding="utf-8"))
    items_by_category = shop_data.setdefault("items", {})
    for category, items in parsed.items():
        if items:
            items_by_category[category] = items
    SHOP_ITEMS.write_text(json.dumps(shop_data, ensure_ascii=False, indent="\t") + "\n", encoding="utf-8")
    for category, items in parsed.items():
        print(f"{category}: {len(items)}")


if __name__ == "__main__":
    main()
