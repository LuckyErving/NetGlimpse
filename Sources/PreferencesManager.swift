import Foundation
import Combine

/// 显示格式类型
enum DisplayFormat: String, CaseIterable, Codable {
    case downloadOnly = "download_only"
    case uploadOnly = "upload_only"
    case both = "both"
    case total = "total"
    case compact = "compact"
    
    var displayName: String {
        switch self {
        case .downloadOnly:
            return "仅下载"
        case .uploadOnly:
            return "仅上传"
        case .both:
            return "上传 + 下载"
        case .total:
            return "总流量"
        case .compact:
            return "紧凑模式"
        }
    }
    
    var description: String {
        switch self {
        case .downloadOnly:
            return "↓ 100 KB/s"
        case .uploadOnly:
            return "↑ 50 KB/s"
        case .both:
            return "↓ 100 KB/s ↑ 50 KB/s"
        case .total:
            return "总计: 10 GB"
        case .compact:
            return "↓100↑50"
        }
    }
}

/// 配置管理器
class PreferencesManager: ObservableObject {
    static let shared = PreferencesManager()
    
    private let defaults = UserDefaults.standard
    
    // MARK: - Keys
    private enum Keys {
        static let displayFormat = "displayFormat"
        static let refreshInterval = "refreshInterval"
        static let selectedInterface = "selectedInterface"
        static let useBinaryPrefix = "useBinaryPrefix"
        static let showIcon = "showIcon"
        static let launchAtLogin = "launchAtLogin"
    }
    
    // MARK: - Published Properties
    @Published var displayFormat: DisplayFormat {
        didSet {
            defaults.set(displayFormat.rawValue, forKey: Keys.displayFormat)
        }
    }
    
    @Published var refreshInterval: Double {
        didSet {
            defaults.set(refreshInterval, forKey: Keys.refreshInterval)
        }
    }
    
    @Published var selectedInterface: String {
        didSet {
            defaults.set(selectedInterface, forKey: Keys.selectedInterface)
        }
    }
    
    @Published var useBinaryPrefix: Bool {
        didSet {
            defaults.set(useBinaryPrefix, forKey: Keys.useBinaryPrefix)
        }
    }
    
    @Published var showIcon: Bool {
        didSet {
            defaults.set(showIcon, forKey: Keys.showIcon)
        }
    }
    
    @Published var launchAtLogin: Bool {
        didSet {
            defaults.set(launchAtLogin, forKey: Keys.launchAtLogin)
            updateLaunchAtLogin(launchAtLogin)
        }
    }
    
    // MARK: - Initialization
    private init() {
        // 从 UserDefaults 加载配置，如果不存在则使用默认值
        if let formatString = defaults.string(forKey: Keys.displayFormat),
           let format = DisplayFormat(rawValue: formatString) {
            self.displayFormat = format
        } else {
            self.displayFormat = .both
        }
        
        let interval = defaults.double(forKey: Keys.refreshInterval)
        self.refreshInterval = interval > 0 ? interval : 1.0
        
        self.selectedInterface = defaults.string(forKey: Keys.selectedInterface) ?? "all"
        self.useBinaryPrefix = defaults.object(forKey: Keys.useBinaryPrefix) as? Bool ?? true
        self.showIcon = defaults.object(forKey: Keys.showIcon) as? Bool ?? true
        self.launchAtLogin = defaults.bool(forKey: Keys.launchAtLogin)
    }
    
    // MARK: - Format Methods
    
    /// 根据配置格式化网速显示
    func formatSpeed(download: Double, upload: Double) -> String {
        let downStr = NetworkMonitor.formatBytes(download, useBinaryPrefix: useBinaryPrefix)
        let upStr = NetworkMonitor.formatBytes(upload, useBinaryPrefix: useBinaryPrefix)
        
        switch displayFormat {
        case .downloadOnly:
            return "↓ \(downStr)"
        case .uploadOnly:
            return "↑ \(upStr)"
        case .both:
            return "↓ \(downStr) ↑ \(upStr)"
        case .total:
            let total = download + upload
            let totalStr = NetworkMonitor.formatBytes(total, useBinaryPrefix: useBinaryPrefix)
            return totalStr
        case .compact:
            // 紧凑模式：移除空格和单位中的 /s
            let downCompact = downStr.replacingOccurrences(of: " ", with: "")
                .replacingOccurrences(of: "/s", with: "")
            let upCompact = upStr.replacingOccurrences(of: " ", with: "")
                .replacingOccurrences(of: "/s", with: "")
            return "↓\(downCompact)↑\(upCompact)"
        }
    }
    
    /// 格式化总流量
    func formatTotalTraffic(received: UInt64, sent: UInt64) -> String {
        let receivedStr = NetworkMonitor.formatTotalBytes(received, useBinaryPrefix: useBinaryPrefix)
        let sentStr = NetworkMonitor.formatTotalBytes(sent, useBinaryPrefix: useBinaryPrefix)
        return "↓ \(receivedStr)  ↑ \(sentStr)"
    }
    
    // MARK: - Reset
    
    /// 重置为默认配置
    func resetToDefaults() {
        displayFormat = .both
        refreshInterval = 1.0
        selectedInterface = "all"
        useBinaryPrefix = true
        showIcon = true
        launchAtLogin = false
    }
    
    // MARK: - Launch at Login
    
    private func updateLaunchAtLogin(_ enabled: Bool) {
        // macOS 13+ 使用 SMAppService
        if #available(macOS 13.0, *) {
            // 注意：这需要在 Info.plist 中配置 Launch Agent
            // 由于这是一个菜单栏应用，通常不使用标准的登录项
            // 可以考虑使用 SMAppService.mainApp
        } else {
            // macOS 12 及以下版本使用传统的 LSSharedFileList API
            // 为了简化，这里暂不实现，可以后续添加
        }
    }
    
    // MARK: - Available Options
    
    /// 可用的刷新间隔选项
    static let refreshIntervalOptions: [Double] = [0.5, 1.0, 2.0, 3.0, 5.0]
    
    /// 格式化刷新间隔显示
    static func formatRefreshInterval(_ interval: Double) -> String {
        if interval == 1.0 {
            return "1 秒"
        } else if interval < 1.0 {
            return String(format: "%.1f 秒", interval)
        } else {
            return String(format: "%.0f 秒", interval)
        }
    }
}
