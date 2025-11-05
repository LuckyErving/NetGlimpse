import SwiftUI

/// 偏好设置视图
struct PreferencesView: View {
    @ObservedObject var preferences: PreferencesManager
    @ObservedObject var networkMonitor: NetworkMonitor
    
    var body: some View {
        TabView {
            GeneralPreferencesView(preferences: preferences, networkMonitor: networkMonitor)
                .tabItem {
                    Label("通用", systemImage: "gear")
                }
            
            AppearancePreferencesView(preferences: preferences)
                .tabItem {
                    Label("外观", systemImage: "paintbrush")
                }
            
            AboutView()
                .tabItem {
                    Label("关于", systemImage: "info.circle")
                }
        }
        .frame(width: 500, height: 600)
    }
}

/// 通用设置视图
struct GeneralPreferencesView: View {
    @ObservedObject var preferences: PreferencesManager
    @ObservedObject var networkMonitor: NetworkMonitor
    
    var body: some View {
        Form {
            Section(header: Text("网络监控").font(.headline)) {
                // 网络接口选择
                Picker("网络接口:", selection: $preferences.selectedInterface) {
                    ForEach(networkMonitor.availableInterfaces, id: \.self) { interface in
                        Text(interface == "all" ? "全部接口" : interface)
                            .tag(interface)
                    }
                }
                .onChange(of: preferences.selectedInterface) { _ in
                    networkMonitor.updateAvailableInterfaces()
                }
                
                // 刷新频率
                Picker("刷新频率:", selection: $preferences.refreshInterval) {
                    ForEach(PreferencesManager.refreshIntervalOptions, id: \.self) { interval in
                        Text(PreferencesManager.formatRefreshInterval(interval))
                            .tag(interval)
                    }
                }
                
                // 单位前缀
                Toggle("使用二进制前缀 (KB = 1024 B)", isOn: $preferences.useBinaryPrefix)
                    .help("启用后使用 KB, MB, GB (1024)，禁用后使用 kB, MB, GB (1000)")
            }
            .padding()
            
            Section(header: Text("启动设置").font(.headline)) {
                Toggle("登录时启动", isOn: $preferences.launchAtLogin)
                    .help("在系统启动时自动运行 NetGlimpse")
            }
            .padding()
            
            Section(header: Text("当前状态").font(.headline)) {
                VStack(alignment: .leading, spacing: 10) {
                    HStack {
                        Text("下载速度:")
                            .frame(width: 100, alignment: .leading)
                        Text(NetworkMonitor.formatBytes(
                            networkMonitor.currentSpeed.download,
                            useBinaryPrefix: preferences.useBinaryPrefix
                        ))
                        .foregroundColor(.green)
                    }
                    
                    HStack {
                        Text("上传速度:")
                            .frame(width: 100, alignment: .leading)
                        Text(NetworkMonitor.formatBytes(
                            networkMonitor.currentSpeed.upload,
                            useBinaryPrefix: preferences.useBinaryPrefix
                        ))
                        .foregroundColor(.blue)
                    }
                    
                    Divider()
                    
                    HStack {
                        Text("总下载:")
                            .frame(width: 100, alignment: .leading)
                        Text(NetworkMonitor.formatTotalBytes(
                            networkMonitor.totalBytesReceived,
                            useBinaryPrefix: preferences.useBinaryPrefix
                        ))
                    }
                    
                    HStack {
                        Text("总上传:")
                            .frame(width: 100, alignment: .leading)
                        Text(NetworkMonitor.formatTotalBytes(
                            networkMonitor.totalBytesSent,
                            useBinaryPrefix: preferences.useBinaryPrefix
                        ))
                    }
                }
                .font(.system(.body, design: .monospaced))
            }
            .padding()
            
            Spacer()
            
            Button("重置为默认设置") {
                preferences.resetToDefaults()
            }
            .padding()
        }
        .padding()
    }
}

/// 外观设置视图
struct AppearancePreferencesView: View {
    @ObservedObject var preferences: PreferencesManager
    
    var body: some View {
        Form {
            Section(header: Text("显示格式").font(.headline)) {
                VStack(alignment: .leading, spacing: 15) {
                    ForEach(DisplayFormat.allCases, id: \.self) { format in
                        HStack {
                            RadioButton(
                                isSelected: preferences.displayFormat == format,
                                action: {
                                    preferences.displayFormat = format
                                }
                            )
                            
                            VStack(alignment: .leading, spacing: 4) {
                                Text(format.displayName)
                                    .font(.body)
                                Text(format.description)
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                        }
                    }
                }
                .padding()
            }
            
            Section(header: Text("预览").font(.headline)) {
                VStack(spacing: 10) {
                    Text("菜单栏显示效果：")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    Text(preferences.formatSpeed(download: 102400, upload: 51200))
                        .font(.system(.body, design: .monospaced))
                        .padding()
                        .background(Color.gray.opacity(0.1))
                        .cornerRadius(8)
                }
                .padding()
            }
            
            Spacer()
        }
        .padding()
    }
}

/// 单选按钮组件
struct RadioButton: View {
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Image(systemName: isSelected ? "largecircle.fill.circle" : "circle")
                .foregroundColor(isSelected ? .accentColor : .gray)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

/// 关于视图
struct AboutView: View {
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "network")
                .font(.system(size: 80))
                .foregroundColor(.accentColor)
                .padding(.top, 40)
            
            Text("NetGlimpse")
                .font(.largeTitle)
                .fontWeight(.bold)
            
            Text("版本 1.0.0")
                .font(.subheadline)
                .foregroundColor(.secondary)
            
            Divider()
                .padding(.horizontal, 50)
            
            Text("一个轻量的 macOS 菜单栏网速监控工具")
                .font(.body)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
            
            VStack(alignment: .leading, spacing: 10) {
                FeatureRow(icon: "speedometer", text: "实时监控网络速度")
                FeatureRow(icon: "slider.horizontal.3", text: "自定义显示格式")
                FeatureRow(icon: "network", text: "支持多网络接口")
                FeatureRow(icon: "gauge", text: "可调节刷新频率")
            }
            .padding(.horizontal, 40)
            
            Spacer()
            
            Text("© 2025 luckyerving")
                .font(.caption)
                .foregroundColor(.secondary)
                .padding(.bottom, 20)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

/// 特性行组件
struct FeatureRow: View {
    let icon: String
    let text: String
    
    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: icon)
                .foregroundColor(.accentColor)
                .frame(width: 20)
            Text(text)
                .font(.subheadline)
        }
    }
}

/// 预览
#Preview {
    PreferencesView(
        preferences: PreferencesManager.shared,
        networkMonitor: NetworkMonitor()
    )
}
