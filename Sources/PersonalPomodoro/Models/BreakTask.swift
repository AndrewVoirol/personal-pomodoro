import SwiftUI

public enum BreakCategory: String, CaseIterable, Identifiable, Codable {
    case hydration = "Hydration"
    case stretch = "Stretch & Posture"
    case eyeRest = "Eye Relief"
    case mindfulness = "Breath & Mind"
    case movement = "Quick Movement"
    case tidy = "Desk & Workspace"
    case custom = "Custom Task"
    
    public var id: String { rawValue }
    
    public var iconName: String {
        switch self {
        case .hydration: return "drop.fill"
        case .stretch: return "figure.cooldown"
        case .eyeRest: return "eye.fill"
        case .mindfulness: return "wind"
        case .movement: return "figure.walk"
        case .tidy: return "sparkles"
        case .custom: return "checklist"
        }
    }
    
    public var color: Color {
        switch self {
        case .hydration: return .blue
        case .stretch: return .green
        case .eyeRest: return .indigo
        case .mindfulness: return .purple
        case .movement: return .orange
        case .tidy: return .yellow
        case .custom: return .pink
        }
    }
}

public struct BreakTask: Identifiable, Codable, Equatable, Hashable {
    public let id: String
    public var title: String
    public var instruction: String
    public var category: BreakCategory
    public var estimatedSeconds: Int
    public var isCustom: Bool
    
    public init(
        id: String = UUID().uuidString,
        title: String,
        instruction: String,
        category: BreakCategory,
        estimatedSeconds: Int = 60,
        isCustom: Bool = false
    ) {
        self.id = id
        self.title = title
        self.instruction = instruction
        self.category = category
        self.estimatedSeconds = estimatedSeconds
        self.isCustom = isCustom
    }
    
    public static let standardTasks: [BreakTask] = [
        BreakTask(
            title: "Hydrate Up",
            instruction: "Drink a full glass of cold or room-temperature water. Keep your mind fresh!",
            category: .hydration,
            estimatedSeconds: 30
        ),
        BreakTask(
            title: "20-20-20 Eye Relief",
            instruction: "Look away from your screen at an object 20 feet away for 20 seconds. Blink slowly 5 times.",
            category: .eyeRest,
            estimatedSeconds: 20
        ),
        BreakTask(
            title: "Shoulder & Neck Roll",
            instruction: "Roll your shoulders backwards 10 times, forwards 10 times, and gently tilt your head side to side.",
            category: .stretch,
            estimatedSeconds: 45
        ),
        BreakTask(
            title: "Stand & Reach High",
            instruction: "Stand up completely, interlock your fingers, and reach toward the ceiling. Inhale deeply.",
            category: .stretch,
            estimatedSeconds: 30
        ),
        BreakTask(
            title: "Box Breathing Reset",
            instruction: "Inhale for 4 seconds, hold for 4 seconds, exhale for 4 seconds, hold for 4 seconds. Complete 3 cycles.",
            category: .mindfulness,
            estimatedSeconds: 48
        ),
        BreakTask(
            title: "Quick Step-Away",
            instruction: "Walk away from your desk into another room or look out the window. Give your mind a genuine break.",
            category: .movement,
            estimatedSeconds: 60
        ),
        BreakTask(
            title: "Desk Reset",
            instruction: "Tidy up your immediate desk area: throw away trash, straighten your notebook, or put pens away.",
            category: .tidy,
            estimatedSeconds: 45
        ),
        BreakTask(
            title: "Wrist & Forearm Flex",
            instruction: "Extend one arm forward with fingers pointing up, gently pull fingers back with opposite hand for 15s. Repeat on other side.",
            category: .stretch,
            estimatedSeconds: 30
        )
    ]
}
