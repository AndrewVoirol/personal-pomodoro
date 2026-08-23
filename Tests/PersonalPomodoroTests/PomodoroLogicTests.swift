import XCTest
@testable import PersonalPomodoro

final class PomodoroLogicTests: XCTestCase {
    
    @MainActor
    func testInitialState() {
        let manager = TimerManager()
        XCTAssertEqual(manager.status, .idle)
        XCTAssertEqual(manager.penaltyState.snoozeCount, 0)
        XCTAssertFalse(manager.penaltyState.isPenaltyActive)
        XCTAssertEqual(manager.penaltyState.snoozeAllowanceRemaining, 2)
    }
    
    @MainActor
    func testSnoozeLogicAndPenaltyTrigger() {
        let manager = TimerManager()
        manager.stopAndReset()
        
        // 1st Snooze
        manager.snooze()
        XCTAssertEqual(manager.penaltyState.snoozeCount, 1)
        XCTAssertFalse(manager.penaltyState.isPenaltyActive)
        XCTAssertEqual(manager.penaltyState.snoozeAllowanceRemaining, 1)
        
        // 2nd Snooze
        manager.snooze()
        XCTAssertEqual(manager.penaltyState.snoozeCount, 2)
        XCTAssertFalse(manager.penaltyState.isPenaltyActive)
        XCTAssertEqual(manager.penaltyState.snoozeAllowanceRemaining, 0)
        
        // 3rd Snooze (Penalty Triggered!)
        manager.snooze()
        XCTAssertEqual(manager.penaltyState.snoozeCount, 3)
        XCTAssertTrue(manager.penaltyState.isPenaltyActive)
        XCTAssertNotNil(manager.penaltyState.activeChallenge)
    }
    
    @MainActor
    func testMinuteAdjustments() {
        let manager = TimerManager()
        manager.stopAndReset()
        let initialTime = manager.timeRemaining
        
        manager.adjustMinutes(by: 5)
        XCTAssertEqual(manager.timeRemaining, initialTime + 300)
        
        manager.adjustMinutes(by: -1)
        XCTAssertEqual(manager.timeRemaining, initialTime + 240)
    }
    
    @MainActor
    func testPresetApplication() {
        let manager = TimerManager()
        let preset = PresetOption(title: "Deep Work", subtitle: "50 min", durationMinutes: 50, mode: .focus)
        
        manager.applyPreset(preset)
        XCTAssertEqual(manager.mode, .focus)
        XCTAssertEqual(manager.totalDuration, 50 * 60)
        XCTAssertEqual(manager.timeRemaining, 50 * 60)
    }
    
    @MainActor
    func testBreakTaskShufflingAndCompletion() {
        let manager = TimerManager()
        XCTAssertNotNil(manager.activeBreakTask)
        
        manager.completeBreakTask()
        XCTAssertTrue(manager.breakTaskCompleted)
        XCTAssertGreaterThanOrEqual(manager.dailyStats.completedBreakTasks, 1)
    }
}
