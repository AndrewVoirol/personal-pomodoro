import UserNotifications
import AppKit

public class NotificationService {
    public static let shared = NotificationService()
    
    private init() {
        requestAuthorization()
    }
    
    public func requestAuthorization() {
        let center = UNUserNotificationCenter.current()
        center.requestAuthorization(options: [.alert, .sound, .badge]) { granted, error in
            if let error = error {
                print("Notification authorization error: \(error.localizedDescription)")
            }
        }
    }
    
    public func sendSessionCompleteNotification(
        mode: PomodoroMode,
        breakTask: BreakTask?,
        penaltyChallenge: PenaltyChallenge?
    ) {
        let content = UNMutableNotificationContent()
        
        switch mode {
        case .focus, .custom:
            content.title = "🍅 Focus Session Complete!"
            if let penalty = penaltyChallenge {
                content.subtitle = "⚠️ Snooze Penalty Active: \(penalty.title)"
                content.body = "You snoozed >2 times. Penalty: \(penalty.detail) (\(penalty.repsOrDuration)). Complete this before resting!"
            } else if let task = breakTask {
                content.subtitle = "Break Time — Quick Task: \(task.title)"
                content.body = task.instruction
            } else {
                content.body = "Time to step away from your desk and recharge!"
            }
        case .shortBreak, .longBreak:
            content.title = "☕ Break Over!"
            content.subtitle = "Ready for the next focus sprint?"
            content.body = "Take your seat, eliminate distractions, and let's get back into the zone."
        }
        
        content.sound = UNNotificationSound.default
        
        let request = UNNotificationRequest(
            identifier: UUID().uuidString,
            content: content,
            trigger: nil // deliver immediately
        )
        
        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                print("Failed to schedule notification: \(error.localizedDescription)")
            }
        }
    }
}
