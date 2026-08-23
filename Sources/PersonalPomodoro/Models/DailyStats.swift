import Foundation

public struct DailyStats: Codable, Equatable {
    public var dateString: String // YYYY-MM-DD
    public var completedPomodoros: Int = 0
    public var totalFocusSeconds: TimeInterval = 0
    public var totalBreakSeconds: TimeInterval = 0
    public var snoozesUsed: Int = 0
    public var penaltiesIncurred: Int = 0
    public var completedBreakTasks: Int = 0
    
    public init(
        dateString: String = DailyStats.todayString(),
        completedPomodoros: Int = 0,
        totalFocusSeconds: TimeInterval = 0,
        totalBreakSeconds: TimeInterval = 0,
        snoozesUsed: Int = 0,
        penaltiesIncurred: Int = 0,
        completedBreakTasks: Int = 0
    ) {
        self.dateString = dateString
        self.completedPomodoros = completedPomodoros
        self.totalFocusSeconds = totalFocusSeconds
        self.totalBreakSeconds = totalBreakSeconds
        self.snoozesUsed = snoozesUsed
        self.penaltiesIncurred = penaltiesIncurred
        self.completedBreakTasks = completedBreakTasks
    }
    
    public static func todayString() -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter.string(from: Date())
    }
    
    public var formattedFocusTime: String {
        let minutes = Int(totalFocusSeconds / 60)
        let hours = minutes / 60
        let remainingMinutes = minutes % 60
        if hours > 0 {
            return "\(hours)h \(remainingMinutes)m"
        } else {
            return "\(minutes)m"
        }
    }
}
