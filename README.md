# NetGlimpse

<div align="center">

![Platform](https://img.shields.io/badge/platform-macOS%2012.0+-blue.svg)
![Swift](https://img.shields.io/badge/swift-5.9-orange.svg)
![License](https://img.shields.io/badge/license-MIT-green.svg)

一个轻量的 macOS 菜单栏网速监控工具

[功能特性](#功能特性) • [安装](#安装) • [使用](#使用) • [构建](#构建) • [配置](#配置)

</div>

---

## 📸 截图

*即将添加*

## ✨ 功能特性

- 🚀 **实时监控**：实时显示网络上传和下载速度
- 🎨 **自定义显示**：支持多种显示格式
  - 仅下载速度
  - 仅上传速度
  - 上传 + 下载
  - 总流量统计
  - 紧凑模式
- 🔄 **灵活配置**：可调节刷新频率（0.5秒 - 5秒）
- 🌐 **多接口支持**：支持选择特定网络接口或监控所有接口
- 💾 **单位选择**：支持二进制（KB = 1024B）和十进制（kB = 1000B）前缀
- 🎯 **轻量高效**：纯 Swift 编写，系统资源占用极低
- 🚫 **无 Dock 图标**：完全后台运行，不占用 Dock 空间
- 🍎 **原生体验**：采用 SwiftUI 和 AppKit，完美融入 macOS
- 💻 **芯片兼容**：支持 Intel 和 Apple Silicon (M系列) 芯片

## 📋 系统要求

- macOS 12.0 (Monterey) 或更高版本
- 支持 Intel 和 Apple Silicon (M系列) 芯片

## 📥 安装

### 方式一：从 Release 下载

1. 前往 [Releases](https://github.com/luckyerving/NetGlimpse/releases) 页面
2. 下载最新版本的 DMG 或 ZIP 文件
3. 如果下载 DMG：
   - 打开 DMG 文件
   - 将 NetGlimpse 拖拽到应用程序文件夹
4. 如果下载 ZIP：
   - 解压 ZIP 文件
   - 将 NetGlimpse.app 移动到应用程序文件夹

### 方式二：从源码构建

```bash
# 克隆仓库
git clone https://github.com/luckyerving/NetGlimpse.git
cd NetGlimpse

# 构建（支持 Apple Silicon 和 Intel）
swift build -c release --arch arm64 --arch x86_64

# 创建 App Bundle
./scripts/create_app.sh
```

构建完成后，在项目根目录会生成 `NetGlimpse.app`。

## 🚀 使用

1. **启动应用**：双击 NetGlimpse.app
2. **查看网速**：菜单栏会显示实时网速
3. **打开设置**：点击菜单栏图标，选择"偏好设置"
4. **自定义显示**：在偏好设置中调整显示格式、刷新频率等

### 首次运行

首次运行时，macOS 可能会提示"无法打开应用，因为无法验证开发者"。解决方法：

1. 打开"系统偏好设置" > "安全性与隐私"
2. 在"通用"标签页中，点击"仍要打开"
3. 或者在终端中运行：`xattr -cr /Applications/NetGlimpse.app`

## ⚙️ 配置

### 通用设置

- **网络接口**：选择要监控的网络接口（默认：全部接口）
- **刷新频率**：调整数据更新频率（默认：1秒）
- **单位前缀**：选择二进制（KB = 1024B）或十进制（kB = 1000B）
- **登录时启动**：设置是否在系统启动时自动运行

### 外观设置

选择菜单栏显示格式：

- **仅下载**：`↓ 100 KB/s`
- **仅上传**：`↑ 50 KB/s`
- **上传 + 下载**：`↓ 100 KB/s ↑ 50 KB/s`
- **总流量**：`总计: 10 GB`
- **紧凑模式**：`↓100↑50`

## 🏗️ 构建

### 本地构建

确保已安装 Xcode 14.0 或更高版本：

```bash
# 安装依赖
# Swift Package Manager 会自动处理依赖

# Debug 模式构建
swift build

# Release 模式构建
swift build -c release

# 构建通用二进制（Intel + Apple Silicon）
swift build -c release --arch arm64 --arch x86_64
```

### GitHub Actions 自动构建

项目配置了 GitHub Actions，推送版本标签时会自动构建并发布：

```bash
# 创建并推送版本标签
git tag v1.0.0
git push origin v1.0.0
```

Actions 会自动：
1. 构建通用二进制（支持 Intel 和 Apple Silicon）
2. 创建 App Bundle
3. 生成 DMG 和 ZIP 安装包
4. 计算校验和
5. 创建 GitHub Release

## 📁 项目结构

```
NetGlimpse/
├── Sources/
│   ├── main.swift              # 应用入口
│   ├── AppDelegate.swift       # 应用委托
│   ├── MenuBarController.swift # 菜单栏控制器
│   ├── NetworkMonitor.swift    # 网络监控核心
│   ├── PreferencesManager.swift# 配置管理
│   └── PreferencesView.swift   # 设置界面
├── Package.swift               # Swift Package 配置
├── Info.plist                  # 应用信息
├── NetGlimpse.entitlements    # 权限配置
└── .github/
    └── workflows/
        └── build.yml          # CI/CD 配置
```

## 🔧 技术栈

- **语言**：Swift 5.9
- **UI 框架**：SwiftUI + AppKit
- **系统框架**：
  - SystemConfiguration：网络接口数据获取
  - Combine：响应式编程
  - Foundation：基础框架
- **构建工具**：Swift Package Manager
- **CI/CD**：GitHub Actions

## 🤝 贡献

欢迎提交 Issue 和 Pull Request！

1. Fork 本仓库
2. 创建特性分支 (`git checkout -b feature/AmazingFeature`)
3. 提交更改 (`git commit -m 'Add some AmazingFeature'`)
4. 推送到分支 (`git push origin feature/AmazingFeature`)
5. 开启 Pull Request

## 📝 开发计划

- [ ] 添加网速图表
- [ ] 支持更多显示主题
- [ ] 导出流量统计数据
- [ ] 添加流量使用提醒
- [ ] 支持快捷键操作
- [ ] 添加 Homebrew 安装支持

## 📄 许可证

本项目采用 MIT 许可证 - 详见 [LICENSE](LICENSE) 文件

## 👨‍💻 作者

**luckyerving**

- GitHub: [@luckyerving](https://github.com/luckyerving)

## 🙏 致谢

感谢所有贡献者和使用者！

---

<div align="center">
如果觉得这个项目有帮助，欢迎给个 ⭐️！
</div>
