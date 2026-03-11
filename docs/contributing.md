# 协作说明

这个仓库当前主要围绕原生 macOS 版 CursorTalk，以及配套网页和授权基础设施。

## 改代码之前先看什么

- 先读 [项目结构](./project-structure.md)
- 看一下 `CHANGELOG.md` 里的最近变更
- 先判断你的修改影响的是哪一块：
  - 原生 macOS 客户端
  - 官网页面
  - 授权和 commerce 逻辑
  - 打包和发版流程

## 开发约定

- 尽量把改动范围控制清楚，方便 review
- 如果行为、流程或操作方式变了，要同步更新文档
- 不要把无关修复混在同一个改动里
- 如果不是专门在处理授权或本地状态，不要随意改动用户数据行为

## 版本相关约定

- 面向用户的版本号在 `cursortalk-macos/Info.plist`
- release tag 统一使用 `vX.Y.Z`
- 发版产物默认是 `.dmg`
- 发版统一从 `main` 执行
- 发版统一使用本地脚本 `cursortalk-macos/release-local.sh`

## 文档更新约定

如果你改了下面这些内容，要同步更新文档：

- 发版流程
- 打包方式
- 检查更新逻辑
- 本地开发和安装步骤

通常要看的文档有：

- `docs/release-process.md`
- `README.md`
- `CHANGELOG.md`

## 构建入口

- 原生应用打包：
  `cursortalk-macos/build-app.sh`
- 原生应用安装包：
  `cursortalk-macos/build-dmg.sh`
- 官网代码：
  `webpage/`

## 提交和合并说明

- 提交时写清楚用户可感知的变化
- 如果影响了打包、版本号或 release，要在描述里明确说明
- 如果影响了更新逻辑，要说明是否影响 release asset 或客户端检查更新
- UI 改动最好附截图
