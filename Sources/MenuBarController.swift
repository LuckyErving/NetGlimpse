import Cocoa
import Combine
import SwiftUI

/// 菜单栏控制器
class MenuBarController: NSObject {
    private var statusItem: NSStatusItem!
    private var networkMonitor: NetworkMonitor!
    private var preferences: PreferencesManager!
    private var cancellables = Set<AnyCancellable>()
    private var preferencesWindow: NSWindow?
    
    override init() {
        super.init()
        
        // 初始化状态栏图标
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        
        if let button = statusItem.button {
            button.title = "-- KB/s"
            button.target = self
            button.action = #selector(statusBarButtonClicked)
            button.sendAction(on: [.leftMouseUp, .rightMouseUp])
        }
        
        // 初始化配置管理器
        preferences = PreferencesManager.shared
        
        // 初始化网络监控器
        networkMonitor = NetworkMonitor(
            refreshInterval: preferences.refreshInterval,
            interface: preferences.selectedInterface
        )
        
        // 创建菜单
        setupMenu()
        
        // 订阅网络速度更新
        networkMonitor.$currentSpeed
            .receive(on: DispatchQueue.main)
            .sink { [weak self] speed in
                self?.updateStatusBarTitle(speed: speed)
            }
            .store(in: &cancellables)
        
        // 订阅配置变更
        setupPreferencesObservers()
        
        // 开始监控
        networkMonitor.startMonitoring()
    }
    
    /// 设置菜单
    private func setupMenu() {
        let menu = NSMenu()
        
        // 显示当前状态
        let statusItem = NSMenuItem(title: "NetGlimpse", action: nil, keyEquivalent: "")
        statusItem.isEnabled = false
        menu.addItem(statusItem)
        
        menu.addItem(NSMenuItem.separator())
        
        // 总流量信息
        let trafficItem = NSMenuItem(title: "总流量: 计算中...", action: nil, keyEquivalent: "")
        trafficItem.tag = 100 // 用于后续更新
        trafficItem.isEnabled = false
        menu.addItem(trafficItem)
        
        menu.addItem(NSMenuItem.separator())
        
        // 偏好设置
        let preferencesItem = NSMenuItem(
            title: "偏好设置...",
            action: #selector(showPreferences),
            keyEquivalent: ","
        )
        preferencesItem.target = self
        menu.addItem(preferencesItem)
        
        menu.addItem(NSMenuItem.separator())
        
        // 关于
        let aboutItem = NSMenuItem(
            title: "关于 NetGlimpse",
            action: #selector(showAbout),
            keyEquivalent: ""
        )
        aboutItem.target = self
        menu.addItem(aboutItem)
        
        // 退出
        let quitItem = NSMenuItem(
            title: "退出 NetGlimpse",
            action: #selector(quitApp),
            keyEquivalent: "q"
        )
        quitItem.target = self
        menu.addItem(quitItem)
        
        statusItem.menu = menu
        
        // 订阅总流量更新
        Publishers.CombineLatest(
            networkMonitor.$totalBytesReceived,
            networkMonitor.$totalBytesSent
        )
        .receive(on: DispatchQueue.main)
        .sink { [weak self] received, sent in
            self?.updateTrafficMenuItem(received: received, sent: sent)
        }
        .store(in: &cancellables)
    }
    
    /// 更新状态栏标题
    private func updateStatusBarTitle(speed: NetworkSpeed) {
        guard let button = statusItem.button else { return }
        
        let displayText = preferences.formatSpeed(
            download: speed.download,
            upload: speed.upload
        )
        
        button.title = displayText
    }
    
    /// 更新总流量菜单项
    private func updateTrafficMenuItem(received: UInt64, sent: UInt64) {
        guard let menu = statusItem.menu,
              let trafficItem = menu.item(withTag: 100) else {
            return
        }
        
        let trafficText = preferences.formatTotalTraffic(received: received, sent: sent)
        trafficItem.title = "总流量: \(trafficText)"
    }
    
    /// 状态栏按钮点击
    @objc private func statusBarButtonClicked() {
        guard let event = NSApp.currentEvent else { return }
        
        if event.type == .rightMouseUp {
            // 右键点击：显示菜单
            statusItem.menu = statusItem.menu
            statusItem.button?.performClick(nil)
        } else {
            // 左键点击：显示菜单
            statusItem.menu = statusItem.menu
            statusItem.button?.performClick(nil)
        }
    }
    
    /// 显示偏好设置
    @objc private func showPreferences() {
        if let window = preferencesWindow, window.isVisible {
            window.makeKeyAndOrderFront(nil)
            NSApp.activate(ignoringOtherApps: true)
            return
        }
        
        let preferencesView = PreferencesView(
            preferences: preferences,
            networkMonitor: networkMonitor
        )
        
        let hostingController = NSHostingController(rootView: preferencesView)
        
        let window = NSWindow(contentViewController: hostingController)
        window.title = "NetGlimpse 偏好设置"
        window.styleMask = [.titled, .closable, .miniaturizable]
        window.setContentSize(NSSize(width: 500, height: 600))
        window.center()
        window.isReleasedWhenClosed = false
        
        preferencesWindow = window
        window.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
    }
    
    /// 显示关于
    @objc private func showAbout() {
        let alert = NSAlert()
        alert.messageText = "NetGlimpse"
        alert.informativeText = """
        版本 1.0.0
        
        一个轻量的 macOS 菜单栏网速监控工具
        
        © 2025 luckyerving
        """
        alert.alertStyle = .informational
        alert.addButton(withTitle: "确定")
        alert.runModal()
    }
    
    /// 退出应用
    @objc private func quitApp() {
        networkMonitor.stopMonitoring()
        NSApplication.shared.terminate(nil)
    }
    
    /// 设置配置观察者
    private func setupPreferencesObservers() {
        // 监听刷新间隔变化
        preferences.$refreshInterval
            .sink { [weak self] interval in
                self?.networkMonitor.updateRefreshInterval(interval)
            }
            .store(in: &cancellables)
        
        // 监听网络接口变化
        preferences.$selectedInterface
            .sink { [weak self] interface in
                self?.networkMonitor.updateSelectedInterface(interface)
            }
            .store(in: &cancellables)
        
        // 监听显示格式变化
        preferences.$displayFormat
            .sink { [weak self] _ in
                // 立即更新显示
                if let speed = self?.networkMonitor.currentSpeed {
                    self?.updateStatusBarTitle(speed: speed)
                }
            }
            .store(in: &cancellables)
        
        // 监听单位前缀变化
        preferences.$useBinaryPrefix
            .sink { [weak self] _ in
                // 立即更新显示
                if let speed = self?.networkMonitor.currentSpeed {
                    self?.updateStatusBarTitle(speed: speed)
                }
            }
            .store(in: &cancellables)
    }
}
