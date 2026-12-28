# 星港巡逻队 — Godot 回合制 RPG 完整游戏开发题

中等级 B2 完整游戏开发题（引擎 Godot 4.2.2），一单交一题。
交付含：原始需求、起始工程/素材、运行环境、参考成品、验收材料、来源及授权说明。
授权覆盖 AI 模型训练与评测，并允许改写加工（见 `来源及授权说明.md`）。

## 运行环境（唯一启动路径）
- Godot **4.2.2 标准版**（GDScript，不用 C#、不需 .NET 版、不用导出模板）
- 参考成品：用 Godot 导入 `reference/project.godot`，按 **F5** 运行，点击按钮战斗，6 场全胜通关
- 起始工程：导入 `starter/project.godot`，F5 能启动，待实现模块在 `starter/battle/`
- 验收脚本：Node（任意现行 LTS 均可，自检环境为 Node v24.22.1）运行 `node acceptance/run.mjs`
- 无头自检：`godot --headless --path reference -- --autotest`（自动打完 6 场）

## 文件清单
- `docs/原始需求.md` — 原始需求逐项
- `docs/规格表.md` — 数值规格表
- `docs/需求-验收对照表.md` — 需求与验收逐项对应
- `starter/` — 起始工程（能启动，`battle/turn_manager.gd`、`battle/damage.gd` 留空待补）
- `reference/` — 参考成品（完整可玩）
- `acceptance/run.mjs` — 可执行测试（五用例）
- `acceptance/rubric.md` — Agent 试玩评审 rubric
- `acceptance/自检记录.md` — 真实命令与原始输出
- `来源及授权说明.md` — 来源、授权范围与合规自查
- 数据表：`reference/data/` 与 `starter/data/` 下 `characters.csv`、`enemies.csv`、`skills.csv`

素材为自制占位图标与程序化界面，无第三方素材、无真实数据。
