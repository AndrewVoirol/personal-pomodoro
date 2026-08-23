import SwiftUI

public struct ControlsView: View {
    @ObservedObject var timer: TimerManager
    
    public var body: some View {
        VStack(spacing: 8) {
            // Main Play/Pause/Resume + Reset Buttons
            HStack(spacing: 10) {
                // Stop & Reset Button
                Button(action: {
                    withAnimation(.spring(response: 0.25)) {
                        timer.stopAndReset()
                    }
                }) {
                    HStack(spacing: 5) {
                        Image(systemName: "arrow.counterclockwise")
                            .font(.system(size: 12, weight: .semibold))
                        Text("Reset")
                            .font(.system(size: 13, weight: .medium))
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
                }
                .buttonStyle(SecondaryGlassButtonStyle())
                .disabled(timer.status == .idle)
                
                // Primary Action Button (Start / Pause / Resume)
                Button(action: {
                    withAnimation(.spring(response: 0.25)) {
                        if timer.status == .running {
                            timer.pause()
                        } else {
                            timer.start()
                        }
                    }
                }) {
                    HStack(spacing: 6) {
                        Image(systemName: timer.status == .running ? "pause.fill" : "play.fill")
                            .font(.system(size: 13, weight: .bold))
                        Text(primaryButtonTitle)
                            .font(.system(size: 13, weight: .bold))
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
                }
                .buttonStyle(PrimaryAccentButtonStyle(backgroundColor: timer.mode.themeColor))
            }
            
            // Secondary Action Row: Snooze & Skip
            HStack(spacing: 10) {
                // Snooze Button
                Button(action: {
                    withAnimation(.spring(response: 0.25)) {
                        timer.snooze()
                    }
                }) {
                    HStack(spacing: 5) {
                        Image(systemName: "bed.double.fill")
                            .font(.system(size: 11))
                        Text("Snooze +\(timer.snoozeMinutes)m")
                            .font(.system(size: 12, weight: .medium))
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 6)
                }
                .buttonStyle(SnoozeButtonStyle(
                    isPenalty: timer.penaltyState.isPenaltyActive,
                    isDisabled: timer.isSnoozeDisabled
                ))
                .disabled(timer.isSnoozeDisabled)
                
                // Skip Button
                Button(action: {
                    withAnimation(.spring(response: 0.25)) {
                        timer.skipPhase()
                    }
                }) {
                    HStack(spacing: 5) {
                        Image(systemName: "forward.fill")
                            .font(.system(size: 11))
                        Text("Skip")
                            .font(.system(size: 12, weight: .medium))
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 6)
                }
                .buttonStyle(SecondaryGlassButtonStyle())
            }
        }
    }
    
    private var primaryButtonTitle: String {
        switch timer.status {
        case .idle: return "Start"
        case .running: return "Pause"
        case .paused: return "Resume"
        case .completed: return "Start Next"
        }
    }
}

public struct PrimaryAccentButtonStyle: ButtonStyle {
    var backgroundColor: Color
    
    public func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .background(backgroundColor.opacity(configuration.isPressed ? 0.75 : 1.0))
            .foregroundColor(.white)
            .cornerRadius(8)
            .contentShape(Rectangle())
            .shadow(color: backgroundColor.opacity(0.3), radius: 4, x: 0, y: 2)
            .scaleEffect(configuration.isPressed ? 0.97 : 1.0)
    }
}

public struct SecondaryGlassButtonStyle: ButtonStyle {
    public func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .background(configuration.isPressed ? Color.secondary.opacity(0.22) : Color.secondary.opacity(0.12))
            .foregroundColor(.primary)
            .cornerRadius(8)
            .contentShape(Rectangle())
            .scaleEffect(configuration.isPressed ? 0.97 : 1.0)
    }
}

public struct SnoozeButtonStyle: ButtonStyle {
    var isPenalty: Bool
    var isDisabled: Bool
    
    public func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .background(backgroundColor(pressed: configuration.isPressed))
            .foregroundColor(foregroundColor)
            .cornerRadius(8)
            .contentShape(Rectangle())
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .stroke(isPenalty ? Color.red.opacity(0.5) : Color.orange.opacity(0.3), lineWidth: 1)
            )
            .scaleEffect(configuration.isPressed && !isDisabled ? 0.97 : 1.0)
    }
    
    private func backgroundColor(pressed: Bool) -> Color {
        if isDisabled {
            return Color.secondary.opacity(0.08)
        }
        if isPenalty {
            return pressed ? Color.red.opacity(0.3) : Color.red.opacity(0.15)
        }
        return pressed ? Color.orange.opacity(0.25) : Color.orange.opacity(0.12)
    }
    
    private var foregroundColor: Color {
        if isDisabled { return Color.secondary.opacity(0.5) }
        if isPenalty { return Color.red }
        return Color.orange
    }
}
