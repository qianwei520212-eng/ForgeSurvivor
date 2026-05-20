# GitHub 上传步骤

## 1. 检查项目根目录

请在包含 `project.godot` 的文件夹执行 Git 命令。不要在 `build/windows` 文件夹内初始化仓库。

推荐上传的文件和目录：

```text
project.godot
scenes/
scripts/
assets/
data/
docs/
localization/translations.csv
themes/
export_presets.cfg
README.md
.gitignore
.gitattributes
```

不建议上传：

```text
.godot/
build/
*.exe
*.pck
*.zip
*.translation
```

## 2. 在 GitHub 网页创建仓库

1. 打开 GitHub。
2. 点击右上角 `+`。
3. 选择 `New repository`。
4. 仓库名建议：`ForgeSurvivor`。
5. Public / Private 按需要选择。
6. 不要勾选自动创建 README、.gitignore 或 License，避免和本地文件冲突。

## 3. 本地初始化并上传

在 PowerShell 或 Git Bash 中执行：

```bash
cd "你的Godot项目根目录"
git init
git add .
git commit -m "Initial Godot project"
git branch -M main
git remote add origin https://github.com/你的用户名/ForgeSurvivor.git
git push -u origin main
```

如果已经有远程仓库，只需要：

```bash
git add .
git commit -m "Prepare project for GitHub"
git push
```

## 4. 上传试玩版

不要把 exe 直接提交到源码仓库。推荐使用 GitHub Releases：

1. 打开仓库页面。
2. 进入 `Releases`。
3. 点击 `Draft a new release`。
4. Tag 填 `v0.1.0`。
5. 上传 `ForgeSurvivor_v0.1.zip`。
6. 发布 Release。

## 5. 每次修改后的常用命令

```bash
git status
git add .
git commit -m "Update gameplay systems"
git push
```

推荐提交信息：

```text
Fix Chinese localization
Add enemy sprites
Improve upgrade randomness
Add boss wave system
Prepare Windows release
```
