# 项目上传前审查记录

## 已处理

- 已排除 `.godot/` 缓存目录。
- 已排除 `build/` 导出目录和 `ForgeSurvivor.exe`。
- 已保留 Godot 源工程、脚本、场景、贴图、字体、翻译表和数据表。
- 已更新 `.gitignore`，避免把导出文件和缓存文件提交到 GitHub。
- 已添加 `README.md`、`.gitattributes`、GitHub 上传步骤和发布检查表。

## 保留说明

- `export_presets.cfg` 已保留，方便后续继续导出 Windows 版本。
- `localization/translations.csv` 已保留，作为中文本地化源文件。
- `*.translation` 为 Godot 生成文件，已从 GitHub 准备包中排除。
- `assets/fonts/NotoSansSC-Regular.ttf` 已保留，用于保证中文字体显示。

## 建议

- 第一次 push 后，在 GitHub 页面检查文件结构是否完整。
- 如果仓库公开发布，建议后续补充正式 License。
- 如果上传试玩 exe，请使用 GitHub Releases，不要提交到源码目录。
