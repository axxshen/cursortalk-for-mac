# 发布流程

这份文档说明 CursorTalk 当前推荐的发版方式，以及 Git tag 的具体操作。

## 当前推荐方案

当前最推荐的方案是把 `GitHub Releases` 当成安装包的托管位置。

意思是：

- 打出来的 `.dmg` 上传到 GitHub Release
- macOS 应用后续可以去检查 GitHub 上最新的 release
- 用户通过 release asset 的下载链接安装更新

对目前这个项目阶段来说，这是最省事也最稳妥的做法。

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

当前 workflow 会把带有 `-alpha`、`-beta`、`-rc` 的 tag 自动当成 GitHub `pre-release`。

## 推荐发版流程

建议按照这个顺序来：

1. 完成准备发布的代码改动，并先合并到 `main`
2. 更新 `cursortalk-macos/Info.plist` 里的版本号
3. 提交版本号修改
4. 切到 `main`，确认当前提交就是要发布的版本
5. 推送到 `main`
6. 创建对应版本的 Git tag
7. 把 tag 推到 GitHub
8. 由 GitHub Actions 自动构建 `.dmg` 并上传到 GitHub Releases

这里有一个重要规则：

- 正式版 tag 必须从 `main` 打
- beta / alpha / rc 也统一从 `main` 打

不要从 `dev` 直接打 release tag。

当前 workflow 已经做了保护：

- 如果 tag 指向的提交不在 `origin/main` 上，发布会直接失败

## Git Tag 的实际操作

下面以 `v0.2.0` 为例。

### 1. 先改版本号

打开：

- `cursortalk-macos/Info.plist`

修改为：

- `CFBundleShortVersionString = 0.2.0`
- `CFBundleVersion = 2`

### 2. 提交版本号改动

```bash
git add cursortalk-macos/Info.plist
git commit -m "release: v0.2.0"
```

### 3. 切到 `main` 并同步远端

```bash
git checkout main
git pull origin main
```

### 4. 推送分支

```bash
git push origin main
```

### 5. 在本地创建 tag

```bash
git tag v0.2.0
```

### 6. 把 tag 推到 GitHub

```bash
git push origin v0.2.0
```

这一步 `git push origin v0.2.0`，就是当前 GitHub Actions workflow 的触发点。

## 正式规则

发版时统一遵循下面的规则：

- 开发可以在 `dev`
- 准备发版时，先把要发的内容合并到 `main`
- release tag 只能从 `main` 当前确认过的提交打出
- 不要从 `dev`、临时分支或本地未同步提交上直接打 tag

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

## GitHub Releases 这部分怎么接

当前仓库里的自动发布逻辑是：

- 监听 tag push，匹配 `v*`
- 校验 tag 指向的提交是否属于 `origin/main`
- 自动构建 macOS `.dmg`
- 自动创建同名 GitHub Release
- 自动上传 `cursortalk-macos/dist/CursorTalk.dmg`
- 如果 tag 包含 `-alpha`、`-beta`、`-rc`，自动标记为 `pre-release`

对应 workflow 文件是：

- `.github/workflows/release-macos.yml`

## 为什么不要每次 push 都发版

建议只在 push tag 时发版，不要每次 push 到 `main` 就发。

原因很简单：

- 普通 push 只是开发过程
- tag 才代表一个明确的版本节点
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

## 在 CI/CD 还没接好之前，怎么先手动发版

如果 GitHub Actions 因为 runner、构建环境或权限问题没有正常跑通，你也可以先手动发版。

### 1. 先在本地构建安装包

```bash
cd cursortalk-macos
bash build-dmg.sh
```

### 2. 到 GitHub 仓库页面创建一个 Release

Release 使用和 tag 一样的版本号，比如 `v0.2.0`

### 3. 上传安装包

把下面这个文件作为 release asset 上传：

- `cursortalk-macos/dist/CursorTalk.dmg`

这套手动流程是完全可用的，可以先用来过渡，等后面再把 GitHub Actions 补上。
