# 项目结构

这个仓库当前主要围绕 CursorTalk 的免费公开测试版展开。

## 顶层目录

- `cursortalk-macos/`
  原生 macOS 应用主目录，包含 Swift 源码、打包脚本、本地模型资源。
- `webpage/`
  官网和 dry launch 页面代码。
- `docs/`
  项目文档、发布流程和协作说明。
- `CHANGELOG.md`
  版本变更记录。

## 原生应用目录

产品核心开发主要发生在 `cursortalk-macos/` 下面。

- `Sources/App/`
  应用启动、AppDelegate、菜单栏行为和主窗口初始化。
- `Sources/Core/`
  录音、转写、文字插入、快捷键和运行时核心逻辑。
- `Sources/Support/`
  快捷键、权限和辅助支持代码。
- `Sources/UI/`
  原生界面和 ViewModel。
- `Resources/`
  App 图标、模型文件和示例资源。

## 构建入口

- `cursortalk-macos/build-app.sh`
  生成 `.app`
- `cursortalk-macos/build-dmg.sh`
  生成 `.dmg`
- `cursortalk-macos/Info.plist`
  管理 bundle id 和应用版本信息

## 说明

- 这个 macOS 应用目前是通过 shell 脚本和 `swiftc` 直接打包的，不是完整的 Xcode 工程。
- 当前公开版本不包含在线授权、支付或后端依赖。
