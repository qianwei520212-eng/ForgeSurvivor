# 发布前检查表

## GitHub 源码上传前

- [ ] 根目录存在 `project.godot`。
- [ ] `.gitignore` 已忽略 `.godot/`、`build/`、`*.exe`、`*.pck`、`*.zip`、`*.translation`。
- [ ] `README.md` 已说明项目功能、运行方式和 AI Agent 工作流。
- [ ] `localization/translations.csv` 已提交。
- [ ] `assets/fonts/NotoSansSC-Regular.ttf` 已提交，确保中文显示正常。
- [ ] `build/` 中的导出 exe 没有进入 Git 提交。
- [ ] 没有上传个人隐私、账号凭据或本地绝对路径敏感信息。

## Godot 运行检查

- [ ] 主场景是 `res://scenes/main/Main.tscn`。
- [ ] 编辑器内运行游戏不报错。
- [ ] UI 显示中文，不显示 `UI_WAVE_FORMAT` 等 key。
- [ ] 玩家移动、敌人生成、自动武器、升级面板、商店面板均可使用。
- [ ] 中文字体没有显示成方块或空白。

## Windows exe 导出检查

- [ ] 已安装 Godot Export Templates。
- [ ] Windows Desktop 预设存在。
- [ ] 导出路径为 `build/windows/ForgeSurvivor.exe`。
- [ ] `Embed PCK` 已开启，方便分发单文件 exe。
- [ ] 导出时没有勾选 Debug，除非是测试版本。
- [ ] 导出后的 exe 能在本机独立运行。
- [ ] 若用于分享，压缩为 `ForgeSurvivor_v0.1.zip` 后再发送。

## GitHub Release 检查

- [ ] 源码仓库已 push 到 GitHub。
- [ ] Release tag 使用 `v0.1.0` 等版本号。
- [ ] Release 附件上传压缩包，而不是单独散落文件。
- [ ] Release 说明中写明玩法、操作方式和已知问题。
