import SwiftUI

public struct TimerDisplayView: View {
    @ObservedObject var timer: TimerManager
    
    public var body: some View {
        VStack(spacing: 10) {
            ZStack {
                // Background Track
                Circle()
                    .stroke(
                        Color.secondary.opacity(0.15),
                        lineWidth: 9
                    )
                
                // Progress Track
                Circle()
                    .trim(from: 0.0, to: CGFloat(timer.progress))
                    .stroke(
                        AngularGradient(
                            gradient: Gradient(colors: [
                                timer.mode.themeColor.opacity(0.8),
                                timer.mode.themeColor,
                                timer.mode.themeColor.opacity(0.9)
                            ]),
                            center: .center
                        ),
                        style: StrokeStyle(lineWidth: 9, lineCap: .round)
                    )
                    .rotationEffect(.degrees(-90))
                    .animation(.easeInOut(duration: 0.25), value: timer.progress)
                
                // Central Content
                VStack(spacing: 3) {
                    HStack(spacing: 4) {
                        Image(systemName: timer.mode.iconName)
                            .font(.system(size: 12, weight: .semibold))
                        Text(timer.mode.rawValue.uppercased())
                            .font(.system(size: 10, weight: .bold, design: .rounded))
                    }
                    .foregroundColor(timer.mode.themeColor)
                    
                    Text(timer.formattedTime)
                        .font(.system(size: 36, weight: .semibold, design: .rounded))
                        .monospacedDigit()
                        .foregroundColor(.primary)
                    
                    // State subtitle badge
                    Text(statusSubtitle)
                        .font(.system(size: 10, weight: .medium))
                        .foregroundColor(.secondary)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 2)
                        .background(Color.secondary.opacity(0.1))
                        .cornerRadius(6)
                }
            }
            .frame(width: 150, height: 150)
            .padding(.top, 2)
            
            // Minute Quick-Adjustment Bar
            HStack(spacing: 6) {
                Button(action: { timer.adjustMinutes(by: -5) }) {
                    Text("-5m")
                        .font(.system(size: 11, weight: .medium))
                }
                .buttonStyle(SubtleGlassButtonStyle())
                .disabled(timer.timeRemaining <= 300)
                
                Button(action: { timer.adjustMinutes(by: -1) }) {
                    Text("-1m")
                        .font(.system(size: 11, weight: .medium))
                }
                .buttonStyle(SubtleGlassButtonStyle())
                .disabled(timer.timeRemaining <= 60)
                
                Button(action: { timer.adjustMinutes(by: 1) }) {
                    Text("+1m")
                        .font(.system(size: 11, weight: .medium))
                }
                .buttonStyle(SubtleGlassButtonStyle())
                
                Button(action: { timer.adjustMinutes(by: 5) }) {
                    Text("+5m")
                        .font(.system(size: 11, weight: .medium))
                }
                .buttonStyle(SubtleGlassButtonStyle())
            }
        }
    }
    
    private var statusSubtitle: String {
        switch timer.status {
        case .idle:
            return "Ready to Start"
        case .running:
            return "Session Active"
        case .paused:
            return "Paused"
        case .completed:
            return "Session Done!"
        }
    }
}

public struct SubtleGlassButtonStyle: ButtonStyle {
    public func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(configuration.isPressed ? Color.secondary.opacity(0.25) : Color.secondary.opacity(0.12))
            .foregroundColor(.primary)
            .cornerRadius(6)
            .contentShape(Rectangle())
            .scaleEffect(configuration.isPressed ? 0.96 : 1.0)
    }
}
