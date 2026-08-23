import Foundation

public class StorageService {
    public static let shared = StorageService()
    
    private let defaults = UserDefaults.standard
    
    private enum Keys {
        static let focusMinutes = "focusMinutes"
        static let shortBreakMinutes = "shortBreakMinutes"
        static let longBreakMinutes = "longBreakMinutes"
        static let snoozeMinutes = "snoozeMinutes"
        static let maxFreeSnoozes = "maxFreeSnoozes"
        static let penaltyType = "penaltyType"
        static let soundEffect = "soundEffect"
        static let soundEnabled = "soundEnabled"
        static let notificationsEnabled = "notificationsEnabled"
        static let showTimeInMenuBar = "showTimeInMenuBar"
        static let customBreakTasks = "customBreakTasks"
        static let dailyStats = "dailyStats"
    }
    
    private init() {}
    
    public var focusMinutes: Int {
        get { defaults.object(forKey: Keys.focusMinutes) as? Int ?? 25 }
        set { defaults.set(newValue, forKey: Keys.focusMinutes) }
    }
    
    public var shortBreakMinutes: Int {
        get { defaults.object(forKey: Keys.shortBreakMinutes) as? Int ?? 5 }
        set { defaults.set(newValue, forKey: Keys.shortBreakMinutes) }
    }
    
    public var longBreakMinutes: Int {
        get { defaults.object(forKey: Keys.longBreakMinutes) as? Int ?? 15 }
        set { defaults.set(newValue, forKey: Keys.longBreakMinutes) }
    }
    
    public var snoozeMinutes: Int {
        get { defaults.object(forKey: Keys.snoozeMinutes) as? Int ?? 5 }
        set { defaults.set(newValue, forKey: Keys.snoozeMinutes) }
    }
    
    public var maxFreeSnoozes: Int {
        get { defaults.object(forKey: Keys.maxFreeSnoozes) as? Int ?? 2 }
        set { defaults.set(newValue, forKey: Keys.maxFreeSnoozes) }
    }
    
    public var penaltyType: PenaltyType {
        get {
            guard let raw = defaults.string(forKey: Keys.penaltyType),
                  let type = PenaltyType(rawValue: raw) else {
                return .physicalChallenge
            }
            return type
        }
        set {
            defaults.set(newValue.rawValue, forKey: Keys.penaltyType)
        }
    }
    
    public var soundEffect: SoundEffect {
        get {
            guard let raw = defaults.string(forKey: Keys.soundEffect),
                  let effect = SoundEffect(rawValue: raw) else {
                return .glass
            }
            return effect
        }
        set {
            defaults.set(newValue.rawValue, forKey: Keys.soundEffect)
        }
    }
    
    public var soundEnabled: Bool {
        get { defaults.object(forKey: Keys.soundEnabled) as? Bool ?? true }
        set { defaults.set(newValue, forKey: Keys.soundEnabled) }
    }
    
    public var notificationsEnabled: Bool {
        get { defaults.object(forKey: Keys.notificationsEnabled) as? Bool ?? true }
        set { defaults.set(newValue, forKey: Keys.notificationsEnabled) }
    }
    
    public var showTimeInMenuBar: Bool {
        get { defaults.object(forKey: Keys.showTimeInMenuBar) as? Bool ?? true }
        set { defaults.set(newValue, forKey: Keys.showTimeInMenuBar) }
    }
    
    public func loadCustomBreakTasks() -> [BreakTask] {
        guard let data = defaults.data(forKey: Keys.customBreakTasks) else { return [] }
        return (try? JSONDecoder().decode([BreakTask].self, from: data)) ?? []
    }
    
    public func saveCustomBreakTasks(_ tasks: [BreakTask]) {
        if let data = try? JSONEncoder().encode(tasks) {
            defaults.set(data, forKey: Keys.customBreakTasks)
        }
    }
    
    public func loadDailyStats() -> DailyStats {
        let today = DailyStats.todayString()
        guard let data = defaults.data(forKey: Keys.dailyStats),
              let stats = try? JSONDecoder().decode(DailyStats.self, from: data),
              stats.dateString == today else {
            return DailyStats(dateString: today)
        }
        return stats
    }
    
    public func saveDailyStats(_ stats: DailyStats) {
        if let data = try? JSONEncoder().encode(stats) {
            defaults.set(data, forKey: Keys.dailyStats)
        }
    }
}
