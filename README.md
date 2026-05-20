# Forge Survivor

Forge Survivor 是一个使用 **Godot 4** 和 **GDScript** 开发的 2D 俯视角肉鸽生存游戏原型。项目主题为“双激光锻打生存”：玩家控制移动打印核心，通过红色激光、蓝色冲击和应力场等自动武器抵御不断增强的缺陷怪物。

本项目使用 **ChatGPT + Codex** 辅助完成了需求拆解、玩法规划、Godot 项目结构搭建、代码迭代、中文本地化、贴图资源接入和 Windows 导出准备。

## 当前功能

- 玩家 WASD 移动
- 敌人生成、追踪与波次成长
- Red Laser、Blue Shock、Stress Field 三类自动武器
- 经验掉落、拾取与升级三选一
- Common / Rare / Epic / Legendary 稀有度体系
- 多种敌人数据配置与 Boss 波次基础结构
- 战斗反馈：命中特效、死亡爆裂、伤害数字、受击反馈
- 中文本地化：`localization/translations.csv`
- 中文字体：`assets/fonts/NotoSansSC-Regular.ttf`
- Windows 导出预设：`export_presets.cfg`

## 操作方式

- `W / A / S / D`：移动
- 鼠标：选择升级、商店按钮或界面按钮
- `Esc`：暂停

## 开发环境

- Godot 4.x
- GDScript
- Git / GitHub
- ChatGPT / Codex

## 本地运行

1. 安装 Godot 4。
2. 克隆或下载本仓库。
3. 使用 Godot 打开根目录下的 `project.godot`。
4. 点击运行项目。

## Windows 导出

项目已经包含 Windows 导出预设。导出前请确认已安装对应 Godot 版本的 Export Templates。

推荐路径：

```text
Project → Export → Windows Desktop → Export Project
```

建议开启 `Embed PCK`，这样可以生成更适合试玩分发的单个 `ForgeSurvivor.exe`。

导出的 `build/` 文件夹不会提交到 GitHub；如果需要给别人下载试玩版，建议使用 GitHub Releases 上传压缩包。

## AI Agent 工作流

本项目采用“人类提出目标 → ChatGPT 拆解方案 → Codex 修改工程 → Godot 运行验证 → 根据截图/报错继续修复”的闭环方式构建。具体说明见：

- `docs/AI_AGENT_WORKFLOW.md`
- `docs/GITHUB_UPLOAD_STEPS.md`
- `docs/RELEASE_CHECKLIST.md`

## 目录结构

```text
assets/          美术、字体和音频资源
assets/art/      玩家和敌人的 SVG 贴图资源
assets/fonts/    中文字体资源
data/            敌人等数据配置
docs/            设计文档、发布检查表和 Agent 工作流说明
localization/    多语言 CSV 翻译表
scenes/          Godot 场景文件
scripts/         GDScript 源码
themes/          UI 主题
```

## 说明

当前版本仍属于可玩原型，不是完整商业游戏。后续计划继续完善随机商店、精英怪词缀、Boss 技能、更多武器、音效和正式 UI。
