import SwiftUI
import AppKit

final class AppDelegate: NSObject, NSApplicationDelegate {
    private var menuBarController: MenuBarController?
    private var timerManager: TimerManager?
    
    func applicationDidFinishLaunching(_ notification: Notification) {
        // Set as accessory app (no dock icon, sits only in menu bar)
        NSApp.setActivationPolicy(.accessory)
        
        // Request notifications permission
        NotificationService.shared.requestAuthorization()
        
        // Initialize timer engine and status bar controller
        let manager = TimerManager()
        self.timerManager = manager
        self.menuBarController = MenuBarController(timerManager: manager)
    }
}

@main
struct PersonalPomodoroApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    
    var body: some Scene {
        Settings {
            EmptyView()
        }
    }
}
