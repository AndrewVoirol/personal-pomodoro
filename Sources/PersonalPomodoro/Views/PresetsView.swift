import SwiftUI

public struct PresetsView: View {
    @ObservedObject var timer: TimerManager
    
    public var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            // Mode Selector Segmented Control
            HStack(spacing: 4) {
                ForEach(PomodoroMode.allCases) { mode in
                    Button(action: {
                        withAnimation(.easeInOut(duration: 0.15)) {
                            timer.selectMode(mode)
                        }
                    }) {
                        HStack(spacing: 4) {
                            Text(mode.menuBarEmoji)
                                .font(.system(size: 11))
                            Text(mode.rawValue)
                                .font(.system(size: 11, weight: timer.mode == mode ? .bold : .regular))
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 6)
                        .background(
                            timer.mode == mode ?
                            mode.themeColor.opacity(0.2) :
                            Color.secondary.opacity(0.08)
                        )
                        .foregroundColor(timer.mode == mode ? mode.themeColor : .secondary)
                        .cornerRadius(6)
                        .overlay(
                            RoundedRectangle(cornerRadius: 6)
                                .stroke(timer.mode == mode ? mode.themeColor.opacity(0.5) : Color.clear, lineWidth: 1)
                        )
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }
            }
            
            // Standard Preset Chips
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 6) {
                    ForEach(PresetOption.standardPresets) { preset in
                        Button(action: {
                            withAnimation(.easeInOut(duration: 0.15)) {
                                timer.applyPreset(preset)
                            }
                        }) {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(preset.title)
                                    .font(.system(size: 11, weight: .semibold))
                                    .foregroundColor(.primary)
                                Text("\(preset.durationMinutes) min")
                                    .font(.system(size: 10))
                                    .foregroundColor(.secondary)
                            }
                            .padding(.horizontal, 8)
                            .padding(.vertical, 5)
                            .background(Color.secondary.opacity(0.08))
                            .cornerRadius(6)
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            
            // Custom Minute Slider (Active when mode == .custom or for fine-tuning)
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text("Duration:")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundColor(.secondary)
                    
                    Spacer()
                    
                    Text("\(Int(timer.totalDuration / 60)) minutes")
                        .font(.system(size: 11, weight: .bold, design: .rounded))
                        .foregroundColor(.primary)
                }
                
                Slider(
                    value: Binding(
                        get: { timer.totalDuration / 60 },
                        set: { newMinutes in
                            timer.setCustomDuration(minutes: Int(newMinutes))
                        }
                    ),
                    in: 1...120,
                    step: 1
                )
                .tint(timer.mode.themeColor)
            }
            .padding(8)
            .background(Color.secondary.opacity(0.05))
            .cornerRadius(8)
        }
    }
}
