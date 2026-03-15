# 发布流程

## 当前发布形态

- macOS app 通过本地脚本生成 `.app` 和 `.dmg`
- website 作为 dry launch 官网单独构建和部署

## 基本步骤

1. 构建 macOS app：
   `cd cursortalk-macos && bash build-dmg.sh`
2. 构建 website：
   `cd webpage && npm run build`
3. 验证：
   - 菜单栏启动正常
   - 快捷键录音和插字正常
   - 官网文案与当前免费测试版状态一致

## 注意事项

- 不要把 `.backup/` 目录发布出去
- 不要提交本地 secret 或临时配置
- 当前公开版不包含付费、license 或远程 entitlement 流程
