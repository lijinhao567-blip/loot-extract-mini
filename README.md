# loot-extract-mini

当前项目已切换为 `Godot 4.6` 的 2D 单机原型方向。

## 当前已实现

- 开机页：新游戏、读档、设置占位
- 本地存档：最多 6 个，保存在 `user://saves/`
- 主界面：玩家卡片、地图选择、模式选择、底部功能按钮占位
- 地图探索：2D 小人移动
- 事件点：补给箱、敌对巡逻队、撤离点
- 事件结算：搜刮、交战、撤离、日志记录

## 目录结构

- [project.godot](./project.godot)：Godot 项目入口
- [scenes/start_menu.tscn](./scenes/start_menu.tscn)：开机页
- [scenes/main_hub.tscn](./scenes/main_hub.tscn)：主界面
- [scenes/raid_map.tscn](./scenes/raid_map.tscn)：2D 地图探索场景
- [scripts/save_manager.gd](./scripts/save_manager.gd)：全局存档与地图规则
- [scripts/start_menu.gd](./scripts/start_menu.gd)：开机页逻辑
- [scripts/main_hub.gd](./scripts/main_hub.gd)：主界面逻辑
- [scripts/raid_map.gd](./scripts/raid_map.gd)：局内事件与结算
- [scripts/player.gd](./scripts/player.gd)：小人移动
- [scripts/event_point.gd](./scripts/event_point.gd)：事件点触发器

## 如何打开

1. 安装 `Godot 4.6`
2. 打开 Godot，选择 `Import`
3. 选中当前目录下的 [project.godot](./project.godot)
4. 导入后运行项目

## 操作说明

- 主界面选择地图和模式后点击 `开始游戏`
- 局内用 `WASD` 或方向键移动
- 触碰彩色方块触发事件
- 绿色点是撤离点，黄色点是资源点，红色点是敌人点

## 说明

- 目录里旧的 `index.html / styles.css / app.js` 是之前网页原型，当前不再作为主实现使用
- 项目配置已更新为 `Godot 4.6`
- 脚本里容易触发 `Variant` 推断报错的写法已按 `4.6` 的严格规则收紧
