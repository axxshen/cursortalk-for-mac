# 发布流程

这份文档说明 CursorTalk 当前推荐的本地发版方式，以及 Git tag 的具体操作。

## 当前推荐方案

当前最推荐的方案是：

- 在本地构建 `.dmg`
- 在本地把 `.dmg` 上传到 `GitHub Releases`

意思是：

- 打出来的 `.dmg` 上传到 GitHub Release
- macOS 应用后续可以去检查 GitHub 上最新的 release
- 用户通过 release asset 的下载链接安装更新

对目前这个项目阶段来说，这是最快也最稳妥的做法。

当前仓库不再依赖 GitHub Actions 远端构建 DMG。

## 默认约定

从现在开始，这个仓库的发版默认按下面这套方式执行：

- 开发在 `dev`
- 准备发布时先合并到 `main`
- 只从 `main` 发 release
- 只在本地构建 `.dmg`
- 只在本地上传 GitHub Release
- 默认使用 `cursortalk-macos/release-local.sh`

除非后面明确重新设计发版系统，否则都按这套流程执行。

## 版本号在哪里

原生 macOS 应用的版本信息定义在：

- `cursortalk-macos/Info.plist`

你主要会改两个字段：

- `CFBundleShortVersionString`
  给用户看的版本号，比如 `0.2.0`
- `CFBundleVersion`
  内部 build 号，比如 `2`

每次准备发版之前，都要先更新这两个值。

## Git Tag 是什么

Git tag 可以理解成“给某个版本打一个正式标签”。

推荐统一使用下面这种格式：

- `v0.2.0`
- `v0.2.1`
- `v1.0.0`

不要直接打 `0.2.0`，统一带 `v` 前缀，后面做 CI/CD 和版本检查会更清晰。

如果你要发测试版，推荐这样打：

- `v0.2.0-alpha.1`
- `v0.2.0-beta.1`
- `v0.2.0-rc.1`

本地发版脚本会把带有 `-alpha`、`-beta`、`-rc` 的 tag 自动当成 GitHub `pre-release`。

## 推荐发版流程

建议按照这个顺序来：

1. 完成准备发布的代码改动，并先合并到 `main`
2. 切到 `main`，同步远端并确认当前提交就是要发布的版本
3. 更新 `cursortalk-macos/Info.plist` 里的版本号
4. 提交版本号修改并推送到 `main`
5. 在本地运行发版脚本
6. 脚本本地构建 `.dmg`
7. 脚本推送 tag
8. 脚本把 `.dmg` 上传到 GitHub Releases

这里有一个重要规则：

- 正式版 tag 必须从 `main` 打
- beta / alpha / rc 也统一从 `main` 打

不要从 `dev` 直接打 release tag。

## 以后固定怎么做

以后每次发布，统一按这个顺序：

1. 在 `dev` 完成开发
2. 把 `dev` 合并到 `main`
3. 切到 `main` 并同步远端
4. 修改 `cursortalk-macos/Info.plist` 里的版本号
5. 提交并推送 `main`
6. 在本地执行 `cursortalk-macos/release-local.sh`
7. 让脚本完成本地构建、打 tag、推 tag、上传 release

这就是后续默认流程。

## Git Tag 的实际操作

下面以 `v0.2.0` 为例。

### 1. 切到 `main` 并同步远端

```bash
git checkout main
git pull origin main
```

### 2. 修改版本号

打开：

- `cursortalk-macos/Info.plist`

修改为：

- `CFBundleShortVersionString = 0.2.0`
- `CFBundleVersion = 2`

### 3. 提交版本号改动

```bash
git add cursortalk-macos/Info.plist
git commit -m "release: v0.2.0"
git push origin main
```

### 4. 运行本地发版脚本

```bash
bash cursortalk-macos/release-local.sh v0.2.0
```

如果是 beta：

```bash
bash cursortalk-macos/release-local.sh v0.2.0-beta.3
```

这条脚本会自动完成：

- 本地构建 `CursorTalk.dmg`
- 创建或复用本地 tag
- 推送 `main`
- 推送 tag
- 创建或更新 GitHub Release
- 上传 `CursorTalk.dmg`

## 正式规则

发版时统一遵循下面的规则：

- 开发可以在 `dev`
- 准备发版时，先把要发的内容合并到 `main`
- release tag 只能从 `main` 当前确认过的提交打出
- 不要从 `dev`、临时分支或本地未同步提交上直接打 tag
- 构建和上传 release 都在本地完成
- 发版优先走 `cursortalk-macos/release-local.sh`

这条规则同时适用于：

- 正式版
- alpha
- beta
- rc

## 怎么查看 tag

查看本地所有 tag：

```bash
git tag
```

按时间看最新几个 tag：

```bash
git tag --sort=-creatordate | head
```

查看远端 GitHub 上的 tag：

```bash
git ls-remote --tags origin
```

## tag 打错了怎么办

如果 tag 还没有推到 GitHub：

```bash
git tag -d v0.2.0
```

如果已经推到 GitHub 了：

```bash
git tag -d v0.2.0
git push origin :refs/tags/v0.2.0
```

已经推到远端的 tag，只有在确认没人依赖这个版本时才建议删除。

## 本地发版脚本

发版脚本在：

- `cursortalk-macos/release-local.sh`

它会做这些检查：

- 当前分支必须是 `main`
- 工作区必须干净
- 本地 `main` 必须和 `origin/main` 同步
- tag 必须匹配 `Info.plist` 里的版本号

它会做这些动作：

- 本地执行 `build-dmg.sh`
- 创建 tag
- 推送 `main`
- 推送 tag
- 用 `gh release create` 或 `gh release upload` 上传 DMG
- 如果 tag 含有 `-alpha`、`-beta`、`-rc`，自动创建 `pre-release`

## 为什么不要每次 push 都发版

建议不要每次 push 都发版。

原因很简单：

- 普通 push 只是开发过程
- 只有你本地执行 release 脚本时，才代表一个明确的版本节点
- 给用户下载的安装包应该只来自正式 tag

同时：

- `v0.2.0` 这类 tag 会生成正式 release
- `v0.2.0-beta.1` 这类 tag 会生成 pre-release

这样正式版和测试版就不会混在一起。

## 后续“检查更新”怎么用到 GitHub Releases

后续 macOS 客户端可以直接请求：

- `https://api.github.com/repos/axxshen/cursortalk/releases/latest`

你会用到的字段主要是：

- `tag_name`
- `body`
- `assets`
- `assets[].browser_download_url`

客户端的大致逻辑是：

- 读取本地 app 版本号
- 请求 GitHub 最新 release
- 把远端版本和本地版本比较
- 如果远端更高，就提示用户下载更新

## 不用脚本时，怎么手动发版

如果你暂时不想跑脚本，也可以手动发版。

### 1. 先在本地构建安装包

```bash
cd cursortalk-macos
bash build-dmg.sh
```

### 2. 创建 tag 并推送

```bash
git tag v0.2.0
git push origin v0.2.0
```

### 3. 本地上传 release

```bash
gh release create v0.2.0 cursortalk-macos/dist/CursorTalk.dmg --title "v0.2.0" --generate-notes
```

如果是 beta：

```bash
gh release create v0.2.0-beta.3 cursortalk-macos/dist/CursorTalk.dmg --title "v0.2.0-beta.3" --generate-notes --prerelease --latest=false
```

需要覆盖上传时：

```bash
gh release upload v0.2.0 cursortalk-macos/dist/CursorTalk.dmg --clobber
```

这套手动流程就是当前可用的正式方案，不需要等 GitHub Actions。
