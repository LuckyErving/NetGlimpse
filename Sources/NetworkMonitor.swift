import Foundation
import SystemConfiguration

/// 网络速度数据结构
struct NetworkSpeed {
    let download: Double  // bytes per second
    let upload: Double    // bytes per second
    let timestamp: Date
}

/// 网络接口数据
struct NetworkInterfaceData {
    let name: String
    let bytesReceived: UInt64
    let bytesSent: UInt64
}

/// 网络监控器
class NetworkMonitor: ObservableObject {
    @Published var currentSpeed: NetworkSpeed
    @Published var totalBytesReceived: UInt64 = 0
    @Published var totalBytesSent: UInt64 = 0
    @Published var availableInterfaces: [String] = []
    
    private var timer: Timer?
    private var lastInterfaceData: NetworkInterfaceData?
    private var lastUpdateTime: Date?
    private let refreshInterval: TimeInterval
    private var selectedInterface: String
    
    init(refreshInterval: TimeInterval = 1.0, interface: String = "all") {
        self.refreshInterval = refreshInterval
        self.selectedInterface = interface
        self.currentSpeed = NetworkSpeed(download: 0, upload: 0, timestamp: Date())
        updateAvailableInterfaces()
    }
    
    /// 开始监控
    func startMonitoring() {
        stopMonitoring()
        
        // 初始化数据
        lastInterfaceData = getCurrentInterfaceData()
        lastUpdateTime = Date()
        
        // 创建定时器
        timer = Timer.scheduledTimer(withTimeInterval: refreshInterval, repeats: true) { [weak self] _ in
            self?.updateNetworkSpeed()
        }
        
        // 立即更新一次
        updateNetworkSpeed()
    }
    
    /// 停止监控
    func stopMonitoring() {
        timer?.invalidate()
        timer = nil
    }
    
    /// 更新刷新间隔
    func updateRefreshInterval(_ interval: TimeInterval) {
        if timer != nil {
            startMonitoring()
        }
    }
    
    /// 更新选择的网络接口
    func updateSelectedInterface(_ interface: String) {
        selectedInterface = interface
        lastInterfaceData = nil
        lastUpdateTime = nil
    }
    
    /// 更新可用的网络接口列表
    func updateAvailableInterfaces() {
        availableInterfaces = getNetworkInterfaces()
    }
    
    /// 更新网络速度
    private func updateNetworkSpeed() {
        let currentData = getCurrentInterfaceData()
        let currentTime = Date()
        
        guard let lastData = lastInterfaceData,
              let lastTime = lastUpdateTime else {
            lastInterfaceData = currentData
            lastUpdateTime = currentTime
            return
        }
        
        let timeInterval = currentTime.timeIntervalSince(lastTime)
        guard timeInterval > 0 else { return }
        
        // 计算速度（字节/秒）
        let downloadBytes = currentData.bytesReceived > lastData.bytesReceived 
            ? currentData.bytesReceived - lastData.bytesReceived 
            : 0
        let uploadBytes = currentData.bytesSent > lastData.bytesSent 
            ? currentData.bytesSent - lastData.bytesSent 
            : 0
        
        let downloadSpeed = Double(downloadBytes) / timeInterval
        let uploadSpeed = Double(uploadBytes) / timeInterval
        
        DispatchQueue.main.async {
            self.currentSpeed = NetworkSpeed(
                download: downloadSpeed,
                upload: uploadSpeed,
                timestamp: currentTime
            )
            self.totalBytesReceived = currentData.bytesReceived
            self.totalBytesSent = currentData.bytesSent
        }
        
        lastInterfaceData = currentData
        lastUpdateTime = currentTime
    }
    
    /// 获取当前网络接口数据
    private func getCurrentInterfaceData() -> NetworkInterfaceData {
        var bytesReceived: UInt64 = 0
        var bytesSent: UInt64 = 0
        
        var ifaddr: UnsafeMutablePointer<ifaddrs>?
        guard getifaddrs(&ifaddr) == 0, let firstAddr = ifaddr else {
            return NetworkInterfaceData(name: selectedInterface, bytesReceived: 0, bytesSent: 0)
        }
        
        defer { freeifaddrs(ifaddr) }
        
        var pointer = firstAddr
        while true {
            let interface = pointer.pointee
            let name = String(cString: interface.ifa_name)
            
            // 如果选择了特定接口，只统计该接口
            let shouldCount = selectedInterface == "all" || name == selectedInterface
            
            if shouldCount {
                if let data = getInterfaceBytes(name: name) {
                    bytesReceived += data.bytesReceived
                    bytesSent += data.bytesSent
                }
            }
            
            if let next = interface.ifa_next {
                pointer = next
            } else {
                break
            }
        }
        
        return NetworkInterfaceData(
            name: selectedInterface,
            bytesReceived: bytesReceived,
            bytesSent: bytesSent
        )
    }
    
    /// 获取网络接口列表
    private func getNetworkInterfaces() -> [String] {
        var interfaces: [String] = ["all"]
        var ifaddr: UnsafeMutablePointer<ifaddrs>?
        
        guard getifaddrs(&ifaddr) == 0, let firstAddr = ifaddr else {
            return interfaces
        }
        
        defer { freeifaddrs(ifaddr) }
        
        var pointer = firstAddr
        var seenInterfaces = Set<String>()
        
        while true {
            let interface = pointer.pointee
            let name = String(cString: interface.ifa_name)
            
            // 只添加网络接口（排除lo0等）
            if !seenInterfaces.contains(name) && 
               (name.hasPrefix("en") || name.hasPrefix("pdp_ip") || 
                name.hasPrefix("utun") || name.hasPrefix("bridge")) {
                interfaces.append(name)
                seenInterfaces.insert(name)
            }
            
            if let next = interface.ifa_next {
                pointer = next
            } else {
                break
            }
        }
        
        return interfaces.sorted()
    }
    
    /// 获取特定接口的字节数
    private func getInterfaceBytes(name: String) -> (bytesReceived: UInt64, bytesSent: UInt64)? {
        var ifaddrs: UnsafeMutablePointer<ifaddrs>?
        guard getifaddrs(&ifaddrs) == 0 else { return nil }
        defer { freeifaddrs(ifaddrs) }
        
        var bytesIn: UInt64 = 0
        var bytesOut: UInt64 = 0
        
        var ptr = ifaddrs
        while ptr != nil {
            defer { ptr = ptr?.pointee.ifa_next }
            
            guard let interface = ptr?.pointee,
                  let addr = interface.ifa_addr,
                  addr.pointee.sa_family == UInt8(AF_LINK),
                  String(cString: interface.ifa_name) == name else {
                continue
            }
            
            let data = unsafeBitCast(interface.ifa_data, to: UnsafeMutablePointer<if_data>.self)
            bytesIn = UInt64(data.pointee.ifi_ibytes)
            bytesOut = UInt64(data.pointee.ifi_obytes)
            break
        }
        
        return (bytesIn, bytesOut)
    }
    
    deinit {
        stopMonitoring()
    }
}

/// 格式化字节数
extension NetworkMonitor {
    static func formatBytes(_ bytes: Double, useBinaryPrefix: Bool = true) -> String {
        let units = useBinaryPrefix 
            ? ["B/s", "KB/s", "MB/s", "GB/s", "TB/s"]
            : ["B/s", "kB/s", "MB/s", "GB/s", "TB/s"]
        let divisor = useBinaryPrefix ? 1024.0 : 1000.0
        
        var value = bytes
        var unitIndex = 0
        
        while value >= divisor && unitIndex < units.count - 1 {
            value /= divisor
            unitIndex += 1
        }
        
        if unitIndex == 0 {
            return String(format: "%.0f %@", value, units[unitIndex])
        } else if value >= 100 {
            return String(format: "%.0f %@", value, units[unitIndex])
        } else if value >= 10 {
            return String(format: "%.1f %@", value, units[unitIndex])
        } else {
            return String(format: "%.2f %@", value, units[unitIndex])
        }
    }
    
    static func formatTotalBytes(_ bytes: UInt64, useBinaryPrefix: Bool = true) -> String {
        let units = useBinaryPrefix 
            ? ["B", "KB", "MB", "GB", "TB"]
            : ["B", "kB", "MB", "GB", "TB"]
        let divisor: Double = useBinaryPrefix ? 1024.0 : 1000.0
        
        var value = Double(bytes)
        var unitIndex = 0
        
        while value >= divisor && unitIndex < units.count - 1 {
            value /= divisor
            unitIndex += 1
        }
        
        if unitIndex == 0 {
            return String(format: "%.0f %@", value, units[unitIndex])
        } else if value >= 100 {
            return String(format: "%.1f %@", value, units[unitIndex])
        } else {
            return String(format: "%.2f %@", value, units[unitIndex])
        }
    }
}
