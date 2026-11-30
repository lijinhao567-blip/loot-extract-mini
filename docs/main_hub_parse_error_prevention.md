# MainHub 脚本报错预防说明

这份文档用于记录一次已经真实出现过的主界面故障，并给出后续修改时的预防规则。

## 故障现象

当 `scripts/main_hub.gd` 出现语法损坏或编码损坏时，游戏可能表现为：

- 进入主界面后，角色区退回场景默认状态
- 左侧显示“当前角色：基础火柴人模型”
- 角色立绘不出现，只剩火柴人占位
- 商城、收藏、仓库等主界面逻辑部分失效或表现异常

注意：这类现象不一定是角色资源丢失，很多时候是 `main_hub.gd` 根本没有成功加载。

## 这次问题的根因

本次故障的真实根因是：

- `scripts/main_hub.gd` 中有多处字符串被破坏
- 常见表现是字符串缺少结尾引号 `"`
- 连带造成数组、字典、函数调用、`if` 条件等语法全部被截断
- Godot 因为脚本 `Parse Error` 无法正确加载 `main_hub.gd`

一旦 `main_hub.gd` 解析失败，场景就会退回 `.tscn` 里原始占位内容，所以会看起来像“主界面角色丢了”。

## 高风险触发方式

以下操作最容易再次引发同类问题：

- 在已经存在乱码的 `.gd` 文件上直接做大段文本替换
- 用不明确编码的编辑器保存 GDScript 文件
- 复制粘贴被转码过的中文字符串到脚本里
- 一次性改太多字符串常量、提示文案、数组文本
- 修改完 `main_hub.gd` 后没有先做脚本编译检查就直接进游戏

## 必须遵守的预防规则

1. 所有脚本文件统一使用 `UTF-8` 保存。
2. 对已经出现乱码的 GDScript 文件，不要做整段“批量替换中文”的操作。
3. 涉及 `main_hub.gd` 的改动，优先做小范围、可回退的改动。
4. 修改字符串密集区域时，改完一小段就先做一次编译检查。
5. 不要把“主界面显示异常”先当成资源问题，先查脚本解析错误。

## 修改前建议

在改这些文件前，优先提高警惕：

- `scripts/main_hub.gd`
- `scripts/start_menu.gd`
- `scripts/warehouse_grid.gd`
- `scripts/item_drag_preview.gd`
- 任何包含大量中文文案的 `.gd` / `.json` 文件

如果只是为了接视觉资源，尽量：

- 少改现有中文文案
- 少改已有长数组和长格式化字符串
- 能复用现有函数就不要重写一大片 UI 逻辑

## 每次改完后的必做检查

### 1. 先做 headless 脚本编译检查

如果本机 Godot 可执行文件路径是：

`D:\Desktop\Godot_v4.6.2-stable_win64.exe`

可以运行：

```powershell
& 'D:\Desktop\Godot_v4.6.2-stable_win64.exe' --headless --path 'D:\Desktop\loot-extract-mini' --quit
```

如果只想验证某个脚本，建议临时写一个最小检查脚本去 `load("res://scripts/main_hub.gd")`，确认没有 `Parse Error` 后再删掉。

### 2. 再看 Godot 日志

优先看：

`user://logs/godot.log`

在当前机器上，对应示例路径是：

`C:\Users\lenovo\AppData\Roaming\Godot\app_userdata\龙脉古墓：九州摸金\logs\godot.log`

重点搜索：

- `Parse Error`
- `Compilation failed`
- `Failed to load script`
- `res://scripts/main_hub.gd`

### 3. 最后再打开主界面人工确认

至少确认这几项：

- 主界面角色立绘正常显示
- 不再显示“基础火柴人模型”占位状态
- 商城、仓库、收藏页能正常打开
- 控制台没有新的 `main_hub.gd` 解析错误

## 如果再次出现同类 bug，排查顺序

1. 先看日志里是否有 `main_hub.gd` 的 `Parse Error`
2. 如果有，先修语法，不要先怀疑贴图资源
3. 重点检查最近改动过的字符串、数组、字典和格式化语句
4. 修一处就重新做一次 headless 编译检查
5. 编译通过后，再回到 Godot 主界面确认显示

## 经验结论

这类 bug 的本质不是“主界面 UI 坏了”，而是：

`main_hub.gd` 没有成功编译，主界面退回了场景默认内容。

以后只要再次看到：

- 火柴人占位重新出现
- “当前角色：基础火柴人模型”重新出现

第一反应就应该是：

先查 `scripts/main_hub.gd` 是否出现了解析错误或编码损坏。
