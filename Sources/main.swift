import Cocoa

let app = NSApplication.shared
let delegate = AppDelegate()
app.delegate = delegate

// 设置激活策略
app.setActivationPolicy(.accessory)

// 运行应用
app.run()
