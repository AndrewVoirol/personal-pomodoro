import SwiftUI
import AppKit

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    private var menuBarController: MenuBarController?
    private var timerManager: TimerManager?
    
    func applicationDidFinishLaunching(_ notification: Notification) {
        // Set as accessory app (no dock icon, sits only in menu bar)
        NSApp.setActivationPolicy(.accessory)
        
        // Request notifications permission
        NotificationService.shared.requestAuthorization()
        
        // Parse launch arguments for screenshot instrumentation
        let args = ProcessInfo.processInfo.arguments
        let initialTab = Self.parseTab(from: args)
        let demoState = Self.parseDemoState(from: args)
        let demoHeight = Self.parseDemoHeight(from: args)
        
        // Initialize timer engine
        let manager = TimerManager()
        self.timerManager = manager
        
        // Apply demo state if requested (for screenshot capture)
        if let state = demoState {
            Self.applyDemoState(state, to: manager)
        }
        
        self.menuBarController = MenuBarController(timerManager: manager, initialTab: initialTab, demoHeight: demoHeight)
    }
    
    // MARK: - Launch Argument Parsing
    
    /// Parse --tab argument: timer | break | stats | settings
    private static func parseTab(from args: [String]) -> MainTab {
        guard let idx = args.firstIndex(of: "--tab"), idx + 1 < args.count else {
            return .timer
        }
        switch args[idx + 1].lowercased() {
        case "timer": return .timer
        case "break": return .breakTasks
        case "stats": return .stats
        case "settings": return .settings
        default: return .timer
        }
    }
    
    /// Parse --demo-state argument: penalty | running
    private static func parseDemoState(from args: [String]) -> String? {
        guard let idx = args.firstIndex(of: "--demo-state"), idx + 1 < args.count else {
            return nil
        }
        return args[idx + 1].lowercased()
    }
    
    /// Parse --demo-height argument: integer height in points for expanded popover
    private static func parseDemoHeight(from args: [String]) -> CGFloat? {
        guard let idx = args.firstIndex(of: "--demo-height"), idx + 1 < args.count,
              let height = Double(args[idx + 1]) else {
            return nil
        }
        return CGFloat(height)
    }
    
    /// Apply demo state to TimerManager for screenshot capture
    private static func applyDemoState(_ state: String, to manager: TimerManager) {
        switch state {
        case "penalty":
            // Simulate 3 snoozes to trigger penalty state
            manager.penaltyState.recordSnooze()
            manager.penaltyState.recordSnooze()
            manager.penaltyState.recordSnooze()
            // Set timer to a mid-session state for visual interest
            manager.status = .running
            manager.timeRemaining = 18 * 60 + 42  // 18:42 remaining
            manager.totalDuration = 25 * 60
        case "running":
            // Show timer actively counting down
            manager.status = .running
            manager.timeRemaining = 21 * 60 + 15  // 21:15 remaining
            manager.totalDuration = 25 * 60
        default:
            break
        }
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
