import SwiftUI

public enum PomodoroMode: String, CaseIterable, Identifiable, Codable {
    case focus = "Focus"
    case shortBreak = "Short Break"
    case longBreak = "Long Break"
    case custom = "Custom"
    
    public var id: String { rawValue }
    
    public var defaultDuration: TimeInterval {
        switch self {
        case .focus:
            return 25 * 60
        case .shortBreak:
            return 5 * 60
        case .longBreak:
            return 15 * 60
        case .custom:
            return 30 * 60
        }
    }
    
    public var iconName: String {
        switch self {
        case .focus:
            return "brain.head.profile"
        case .shortBreak:
            return "cup.and.saucer.fill"
        case .longBreak:
            return "figure.walk"
        case .custom:
            return "slider.horizontal.3"
        }
    }
    
    public var menuBarEmoji: String {
        switch self {
        case .focus:
            return "🍅"
        case .shortBreak:
            return "☕"
        case .longBreak:
            return "🌴"
        case .custom:
            return "⏱️"
        }
    }
    
    public var themeColor: Color {
        switch self {
        case .focus:
            return Color.red
        case .shortBreak:
            return Color.teal
        case .longBreak:
            return Color.blue
        case .custom:
            return Color.orange
        }
    }
}

public enum TimerStatus: String, Codable {
    case idle
    case running
    case paused
    case completed
}

public struct PresetOption: Identifiable, Hashable {
    public let id: String
    public let title: String
    public let subtitle: String
    public let durationMinutes: Int
    public let mode: PomodoroMode
    
    public init(id: String = UUID().uuidString, title: String, subtitle: String, durationMinutes: Int, mode: PomodoroMode) {
        self.id = id
        self.title = title
        self.subtitle = subtitle
        self.durationMinutes = durationMinutes
        self.mode = mode
    }
    
    public static let standardPresets: [PresetOption] = [
        PresetOption(title: "Classic Focus", subtitle: "25 min focus", durationMinutes: 25, mode: .focus),
        PresetOption(title: "Quick Sprint", subtitle: "15 min sprint", durationMinutes: 15, mode: .focus),
        PresetOption(title: "Deep Work", subtitle: "50 min deep dive", durationMinutes: 50, mode: .focus),
        PresetOption(title: "Short Break", subtitle: "5 min recharge", durationMinutes: 5, mode: .shortBreak),
        PresetOption(title: "Long Break", subtitle: "15 min rest", durationMinutes: 15, mode: .longBreak)
    ]
}
