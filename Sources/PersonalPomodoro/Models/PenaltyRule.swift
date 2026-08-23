import SwiftUI

public enum PenaltyType: String, CaseIterable, Identifiable, Codable {
    case physicalChallenge = "Physical Challenge"
    case breakTax = "Break Time Tax (-50%)"
    case lockout = "Strict Snooze Lockout"
    case maximumDiscipline = "Maximum Discipline (All)"
    
    public var id: String { rawValue }
    
    public var description: String {
        switch self {
        case .physicalChallenge:
            return "Requires completing a physical or movement micro-challenge before returning to focus."
        case .breakTax:
            return "Cuts the upcoming break time in half as a consequence for snoozing."
        case .lockout:
            return "Completely disables further snoozing once 2 snoozes are exhausted."
        case .maximumDiscipline:
            return "Combines physical challenge, break reduction, and strict snooze lockout."
        }
    }
}

public struct PenaltyChallenge: Identifiable, Codable, Equatable {
    public let id: String
    public let title: String
    public let detail: String
    public let repsOrDuration: String
    public let iconName: String
    
    public init(id: String = UUID().uuidString, title: String, detail: String, repsOrDuration: String, iconName: String) {
        self.id = id
        self.title = title
        self.detail = detail
        self.repsOrDuration = repsOrDuration
        self.iconName = iconName
    }
    
    public static let standardChallenges: [PenaltyChallenge] = [
        PenaltyChallenge(
            title: "20 Deep Squats",
            detail: "Wake up your lower body and boost blood flow with full bodyweight squats.",
            repsOrDuration: "20 reps",
            iconName: "figure.cross.training"
        ),
        PenaltyChallenge(
            title: "15 Push-ups",
            detail: "Engage chest, shoulders, and core to re-energize your brain.",
            repsOrDuration: "15 reps",
            iconName: "figure.strengthtraining.traditional"
        ),
        PenaltyChallenge(
            title: "45-Second Plank",
            detail: "Solid core hold — no slumping allowed after hitting snooze!",
            repsOrDuration: "45 seconds",
            iconName: "figure.core.training"
        ),
        PenaltyChallenge(
            title: "30 Jumping Jacks",
            detail: "Quick cardio burst to shake off any remaining sluggishness.",
            repsOrDuration: "30 reps",
            iconName: "figure.jumprope"
        ),
        PenaltyChallenge(
            title: "1-Minute Wall Sit",
            detail: "Burn those quads and build focus endurance against the wall.",
            repsOrDuration: "60 seconds",
            iconName: "figure.step.training"
        ),
        PenaltyChallenge(
            title: "25 High Knees",
            detail: "Pump your knees up high and reset your posture.",
            repsOrDuration: "25 reps / leg",
            iconName: "figure.run"
        )
    ]
    
    public static func randomChallenge() -> PenaltyChallenge {
        standardChallenges.randomElement() ?? standardChallenges[0]
    }
}

public struct PenaltyState: Codable, Equatable {
    public var snoozeCount: Int = 0
    public var maxFreeSnoozes: Int = 2
    public var activeChallenge: PenaltyChallenge? = nil
    public var isPenaltyActive: Bool {
        snoozeCount > maxFreeSnoozes
    }
    
    public var snoozeAllowanceRemaining: Int {
        max(0, maxFreeSnoozes - snoozeCount)
    }
    
    public mutating func recordSnooze() {
        snoozeCount += 1
        if isPenaltyActive && activeChallenge == nil {
            activeChallenge = PenaltyChallenge.randomChallenge()
        }
    }
    
    public mutating func reset() {
        snoozeCount = 0
        activeChallenge = nil
    }
}
