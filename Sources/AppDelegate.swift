import Cocoa

/// 应用委托
class AppDelegate: NSObject, NSApplicationDelegate {
    var menuBarController: MenuBarController!
    
    func applicationDidFinishLaunching(_ notification: Notification) {
        // 初始化菜单栏控制器
        menuBarController = MenuBarController()
        
        // 隐藏 Dock 图标（已在 Info.plist 中设置 LSUIElement）
        // 这里不需要额外代码
    }
    
    func applicationWillTerminate(_ notification: Notification) {
        // 清理工作
    }
    
    func applicationSupportsSecureRestorableState(_ app: NSApplication) -> Bool {
        return true
    }
}
