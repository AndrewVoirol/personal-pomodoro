import SwiftUI
import Combine

@MainActor
public class TimerManager: ObservableObject {
    // MARK: - Published State
    @Published public var mode: PomodoroMode = .focus
    @Published public var status: TimerStatus = .idle
    @Published public var timeRemaining: TimeInterval = 25 * 60
    @Published public var totalDuration: TimeInterval = 25 * 60
    @Published public var penaltyState: PenaltyState = PenaltyState()
    @Published public var activeBreakTask: BreakTask? = nil
    @Published public var breakTaskCompleted: Bool = false
    @Published public var dailyStats: DailyStats
    @Published public var customBreakTasks: [BreakTask] = []
    
    // User Settings
    @Published public var focusMinutes: Int {
        didSet {
            StorageService.shared.focusMinutes = focusMinutes
            if status == .idle && mode == .focus {
                resetToDefault(for: .focus)
            }
        }
    }
    @Published public var shortBreakMinutes: Int {
        didSet {
            StorageService.shared.shortBreakMinutes = shortBreakMinutes
            if status == .idle && mode == .shortBreak {
                resetToDefault(for: .shortBreak)
            }
        }
    }
    @Published public var longBreakMinutes: Int {
        didSet {
            StorageService.shared.longBreakMinutes = longBreakMinutes
            if status == .idle && mode == .longBreak {
                resetToDefault(for: .longBreak)
            }
        }
    }
    @Published public var snoozeMinutes: Int {
        didSet { StorageService.shared.snoozeMinutes = snoozeMinutes }
    }
    @Published public var penaltyType: PenaltyType {
        didSet { StorageService.shared.penaltyType = penaltyType }
    }
    @Published public var soundEffect: SoundEffect {
        didSet { StorageService.shared.soundEffect = soundEffect }
    }
    @Published public var soundEnabled: Bool {
        didSet { StorageService.shared.soundEnabled = soundEnabled }
    }
    @Published public var notificationsEnabled: Bool {
        didSet { StorageService.shared.notificationsEnabled = notificationsEnabled }
    }
    @Published public var showTimeInMenuBar: Bool {
        didSet { StorageService.shared.showTimeInMenuBar = showTimeInMenuBar }
    }
    
    // MARK: - Internal Timing
    private var dispatchTimer: DispatchSourceTimer?
    private var targetEndDate: Date?
    private var consecutivePomodoros: Int = 0
    
    // MARK: - Initializer
    public init() {
        let storage = StorageService.shared
        self.focusMinutes = storage.focusMinutes
        self.shortBreakMinutes = storage.shortBreakMinutes
        self.longBreakMinutes = storage.longBreakMinutes
        self.snoozeMinutes = storage.snoozeMinutes
        self.penaltyType = storage.penaltyType
        self.soundEffect = storage.soundEffect
        self.soundEnabled = storage.soundEnabled
        self.notificationsEnabled = storage.notificationsEnabled
        self.showTimeInMenuBar = storage.showTimeInMenuBar
        self.dailyStats = storage.loadDailyStats()
        self.customBreakTasks = storage.loadCustomBreakTasks()
        
        let initialDuration = TimeInterval(storage.focusMinutes * 60)
        self.totalDuration = initialDuration
        self.timeRemaining = initialDuration
        self.activeBreakTask = BreakTask.standardTasks.randomElement()
    }
    
    // MARK: - Computed Properties
    public var progress: Double {
        guard totalDuration > 0 else { return 0.0 }
        return max(0.0, min(1.0, 1.0 - (timeRemaining / totalDuration)))
    }
    
    public var formattedTime: String {
        let totalSeconds = max(0, Int(ceil(timeRemaining)))
        let minutes = totalSeconds / 60
        let seconds = totalSeconds % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
    
    public var menuBarDisplay: String {
        if status == .idle {
            return "\(mode.menuBarEmoji) \(Int(totalDuration / 60))m"
        }
        
        var prefix = mode.menuBarEmoji
        if penaltyState.isPenaltyActive {
            prefix = "⚠️"
        } else if status == .paused {
            prefix = "⏸️"
        }
        
        if showTimeInMenuBar {
            return "\(prefix) \(formattedTime)"
        } else {
            return prefix
        }
    }
    
    public var isSnoozeDisabled: Bool {
        if penaltyType == .lockout || penaltyType == .maximumDiscipline {
            return penaltyState.snoozeCount >= penaltyState.maxFreeSnoozes
        }
        return false
    }
    
    // MARK: - Timer Actions
    public func start() {
        guard status != .running else { return }
        
        if timeRemaining <= 0 {
            timeRemaining = totalDuration
        }
        
        targetEndDate = Date().addingTimeInterval(timeRemaining)
        status = .running
        startTimerLoop()
    }
    
    public func pause() {
        guard status == .running else { return }
        status = .paused
        stopTimerLoop()
        targetEndDate = nil
    }
    
    public func stopAndReset() {
        stopTimerLoop()
        targetEndDate = nil
        status = .idle
        penaltyState.reset()
        resetToDefault(for: mode)
    }
    
    public func setCustomDuration(minutes: Int) {
        let clamped = max(1, min(180, minutes))
        mode = .custom
        totalDuration = TimeInterval(clamped * 60)
        timeRemaining = totalDuration
        if status == .running {
            targetEndDate = Date().addingTimeInterval(timeRemaining)
        }
    }
    
    public func adjustMinutes(by deltaMinutes: Int) {
        let currentMinutes = Int(timeRemaining / 60)
        let newMinutes = max(1, min(180, currentMinutes + deltaMinutes))
        let diffSeconds = TimeInterval(deltaMinutes * 60)
        
        totalDuration = max(60, totalDuration + diffSeconds)
        timeRemaining = max(1, TimeInterval(newMinutes * 60))
        
        if status == .running {
            targetEndDate = Date().addingTimeInterval(timeRemaining)
        }
    }
    
    public func applyPreset(_ preset: PresetOption) {
        stopTimerLoop()
        targetEndDate = nil
        status = .idle
        penaltyState.reset()
        
        mode = preset.mode
        totalDuration = TimeInterval(preset.durationMinutes * 60)
        timeRemaining = totalDuration
    }
    
    public func selectMode(_ newMode: PomodoroMode) {
        stopTimerLoop()
        targetEndDate = nil
        status = .idle
        penaltyState.reset()
        mode = newMode
        resetToDefault(for: newMode)
    }
    
    public func snooze() {
        guard !isSnoozeDisabled else { return }
        
        let snoozeSeconds = TimeInterval(snoozeMinutes * 60)
        timeRemaining += snoozeSeconds
        totalDuration += snoozeSeconds
        
        penaltyState.recordSnooze()
        dailyStats.snoozesUsed += 1
        
        if penaltyState.isPenaltyActive {
            dailyStats.penaltiesIncurred += 1
            if soundEnabled {
                SoundService.shared.playPenaltyAlert()
            }
        } else {
            if soundEnabled {
                SoundService.shared.playSnoozeTone()
            }
        }
        
        StorageService.shared.saveDailyStats(dailyStats)
        
        if status == .running {
            targetEndDate = Date().addingTimeInterval(timeRemaining)
        } else {
            start()
        }
    }
    
    public func skipPhase() {
        completeSession()
    }
    
    // MARK: - Break Tasks & Suggestions
    public func shuffleBreakTask() {
        let allTasks = BreakTask.standardTasks + customBreakTasks
        if let randomTask = allTasks.filter({ $0.id != activeBreakTask?.id }).randomElement() {
            activeBreakTask = randomTask
        } else {
            activeBreakTask = allTasks.randomElement()
        }
        breakTaskCompleted = false
    }
    
    public func completeBreakTask() {
        breakTaskCompleted = true
        dailyStats.completedBreakTasks += 1
        StorageService.shared.saveDailyStats(dailyStats)
        if soundEnabled {
            SoundService.shared.play(.tink)
        }
    }
    
    public func addCustomBreakTask(title: String, instruction: String, category: BreakCategory) {
        let newTask = BreakTask(
            title: title.trimmingCharacters(in: .whitespacesAndNewlines),
            instruction: instruction.trimmingCharacters(in: .whitespacesAndNewlines),
            category: category,
            isCustom: true
        )
        customBreakTasks.append(newTask)
        StorageService.shared.saveCustomBreakTasks(customBreakTasks)
    }
    
    public func removeCustomBreakTask(at offsets: IndexSet) {
        customBreakTasks.remove(atOffsets: offsets)
        StorageService.shared.saveCustomBreakTasks(customBreakTasks)
    }
    
    // MARK: - Helper Methods
    private func resetToDefault(for mode: PomodoroMode) {
        switch mode {
        case .focus:
            totalDuration = TimeInterval(focusMinutes * 60)
        case .shortBreak:
            totalDuration = TimeInterval(shortBreakMinutes * 60)
        case .longBreak:
            totalDuration = TimeInterval(longBreakMinutes * 60)
        case .custom:
            totalDuration = TimeInterval(30 * 60)
        }
        timeRemaining = totalDuration
    }
    
    private func startTimerLoop() {
        stopTimerLoop()
        let timer = DispatchSource.makeTimerSource(flags: .strict, queue: .main)
        timer.schedule(deadline: .now(), repeating: .milliseconds(250), leeway: .milliseconds(50))
        timer.setEventHandler { [weak self] in
            guard let self = self else { return }
            self.tick()
        }
        dispatchTimer = timer
        timer.resume()
    }
    
    private func stopTimerLoop() {
        dispatchTimer?.cancel()
        dispatchTimer = nil
    }
    
    private func tick() {
        guard status == .running, let target = targetEndDate else { return }
        
        let remaining = target.timeIntervalSinceNow
        if remaining <= 0 {
            timeRemaining = 0
            completeSession()
        } else {
            timeRemaining = remaining
        }
    }
    
    private func completeSession() {
        stopTimerLoop()
        targetEndDate = nil
        status = .completed
        
        let completedMode = mode
        
        // Audio & Notifications
        if soundEnabled {
            SoundService.shared.play(soundEffect)
        }
        
        if notificationsEnabled {
            NotificationService.shared.sendSessionCompleteNotification(
                mode: completedMode,
                breakTask: activeBreakTask,
                penaltyChallenge: penaltyState.isPenaltyActive ? penaltyState.activeChallenge : nil
            )
        }
        
        // Update Stats
        if completedMode == .focus || completedMode == .custom {
            consecutivePomodoros += 1
            dailyStats.completedPomodoros += 1
            dailyStats.totalFocusSeconds += totalDuration
        } else {
            dailyStats.totalBreakSeconds += totalDuration
        }
        StorageService.shared.saveDailyStats(dailyStats)
        
        // Prepare next phase
        shuffleBreakTask()
        
        // Determine Next Phase
        if completedMode == .focus || completedMode == .custom {
            var nextBreakMinutes = (consecutivePomodoros % 4 == 0) ? longBreakMinutes : shortBreakMinutes
            let nextMode: PomodoroMode = (consecutivePomodoros % 4 == 0) ? .longBreak : .shortBreak
            
            if penaltyState.isPenaltyActive && (penaltyType == .breakTax || penaltyType == .maximumDiscipline) {
                nextBreakMinutes = max(1, nextBreakMinutes / 2)
            }
            
            mode = nextMode
            totalDuration = TimeInterval(nextBreakMinutes * 60)
            timeRemaining = totalDuration
        } else {
            mode = .focus
            totalDuration = TimeInterval(focusMinutes * 60)
            timeRemaining = totalDuration
            penaltyState.reset()
        }
    }
}
