from __future__ import annotations

import json
from collections import Counter, defaultdict
from pathlib import Path

from import_docx_materials import COLLECTION_GROUPS


ROOT = Path(__file__).resolve().parents[1]
LOOT_POOLS = ROOT / "data" / "loot_pools.json"


def main() -> None:
    data = json.loads(LOOT_POOLS.read_text(encoding="utf-8"))
    items = data.get("search_loot", [])
    item_names = {item.get("name", "") for item in items}
    name_counts = Counter(item.get("name", "") for item in items)
    name_to_groups: dict[str, list[str]] = defaultdict(list)
    for group_name, names in COLLECTION_GROUPS.items():
        for name in names:
            name_to_groups[name].append(group_name)

    unclassified = sorted(
        item.get("name", "")
        for item in items
        if not item.get("collection_groups") and not item.get("collection_group")
    )
    missing = sorted(name for name in set(name_to_groups.keys()) if name not in item_names)
    duplicated = {}
    for item in items:
        groups = item.get("collection_groups", [])
        if isinstance(groups, list) and len(groups) > 1:
            duplicated[item.get("name", "")] = groups

    print(f"当前收集品：{len(items)}")
    print(f"已匹配分类：{len(items) - len(unclassified)}")
    print(f"未分类物资：{len(unclassified)}")
    for name in unclassified:
        print(f"  - {name}")
    print(f"分类中写到但当前数据没有：{len(missing)}")
    for name in missing:
        print(f"  - {name}")
    print(f"多分类物资：{len(duplicated)}")
    for name, groups in duplicated.items():
        print(f"  - {name}: {' / '.join(groups)}")
    duplicate_names = sorted(name for name, count in name_counts.items() if count > 1)
    print(f"重名物资：{len(duplicate_names)}")
    for name in duplicate_names:
        qualities = [str(item.get("quality", "")) for item in items if item.get("name", "") == name]
        print(f"  - {name}: {' / '.join(qualities)}")


if __name__ == "__main__":
    main()
