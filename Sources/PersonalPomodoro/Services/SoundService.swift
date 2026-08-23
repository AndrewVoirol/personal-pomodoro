import AppKit

public enum SoundEffect: String, CaseIterable, Identifiable, Codable {
    case glass = "Glass"
    case ping = "Ping"
    case hero = "Hero"
    case bottle = "Bottle"
    case submarine = "Submarine"
    case purr = "Purr"
    case funk = "Funk"
    case tink = "Tink"
    case sosumi = "Sosumi"
    case mute = "Mute"
    
    public var id: String { rawValue }
    
    public var systemName: String? {
        switch self {
        case .glass: return "Glass"
        case .ping: return "Ping"
        case .hero: return "Hero"
        case .bottle: return "Bottle"
        case .submarine: return "Submarine"
        case .purr: return "Purr"
        case .funk: return "Funk"
        case .tink: return "Tink"
        case .sosumi: return "Sosumi"
        case .mute: return nil
        }
    }
}

public class SoundService {
    public static let shared = SoundService()
    
    private init() {}
    
    public func play(_ soundEffect: SoundEffect) {
        guard soundEffect != .mute, let name = soundEffect.systemName else { return }
        DispatchQueue.main.async {
            if let sound = NSSound(named: NSSound.Name(name)) {
                sound.play()
            } else {
                NSSound.beep()
            }
        }
    }
    
    public func playPenaltyAlert() {
        DispatchQueue.main.async {
            if let sound = NSSound(named: NSSound.Name("Basso")) {
                sound.play()
            } else if let sound = NSSound(named: NSSound.Name("Sosumi")) {
                sound.play()
            } else {
                NSSound.beep()
            }
        }
    }
    
    public func playSnoozeTone() {
        DispatchQueue.main.async {
            if let sound = NSSound(named: NSSound.Name("Tink")) {
                sound.play()
            } else {
                NSSound.beep()
            }
        }
    }
}
