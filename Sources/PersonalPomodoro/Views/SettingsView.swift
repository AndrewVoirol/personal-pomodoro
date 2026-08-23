import SwiftUI

public struct SettingsView: View {
    @ObservedObject var timer: TimerManager
    
    public var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "gearshape.fill")
                    .foregroundColor(.secondary)
                    .font(.system(size: 13))
                Text("Preferences")
                    .font(.system(size: 13, weight: .bold))
            }
            
            // Section: Default Durations
            VStack(alignment: .leading, spacing: 6) {
                Text("DEFAULT DURATIONS")
                    .font(.system(size: 9, weight: .bold))
                    .foregroundColor(.secondary)
                
                Stepper(value: $timer.focusMinutes, in: 1...120) {
                    HStack {
                        Text("Focus Session:")
                            .font(.system(size: 11))
                        Spacer()
                        Text("\(timer.focusMinutes) min")
                            .font(.system(size: 11, weight: .semibold))
                    }
                }
                
                Stepper(value: $timer.shortBreakMinutes, in: 1...60) {
                    HStack {
                        Text("Short Break:")
                            .font(.system(size: 11))
                        Spacer()
                        Text("\(timer.shortBreakMinutes) min")
                            .font(.system(size: 11, weight: .semibold))
                    }
                }
                
                Stepper(value: $timer.longBreakMinutes, in: 1...60) {
                    HStack {
                        Text("Long Break:")
                            .font(.system(size: 11))
                        Spacer()
                        Text("\(timer.longBreakMinutes) min")
                            .font(.system(size: 11, weight: .semibold))
                    }
                }
                
                Stepper(value: $timer.snoozeMinutes, in: 1...30) {
                    HStack {
                        Text("Snooze Increment:")
                            .font(.system(size: 11))
                        Spacer()
                        Text("\(timer.snoozeMinutes) min")
                            .font(.system(size: 11, weight: .semibold))
                    }
                }
            }
            .padding(8)
            .background(Color.secondary.opacity(0.05))
            .cornerRadius(8)
            
            // Section: Snooze Penalty Policy
            VStack(alignment: .leading, spacing: 6) {
                Text("SNOOZE PENALTY POLICY (>2 SNOOZES)")
                    .font(.system(size: 9, weight: .bold))
                    .foregroundColor(.secondary)
                
                Picker("Penalty Type:", selection: $timer.penaltyType) {
                    ForEach(PenaltyType.allCases) { type in
                        Text(type.rawValue).tag(type)
                    }
                }
                .pickerStyle(.menu)
                
                Text(timer.penaltyType.description)
                    .font(.system(size: 10))
                    .foregroundColor(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(8)
            .background(Color.secondary.opacity(0.05))
            .cornerRadius(8)
            
            // Section: Audio & Alerts
            VStack(alignment: .leading, spacing: 6) {
                Text("NOTIFICATIONS & AUDIO")
                    .font(.system(size: 9, weight: .bold))
                    .foregroundColor(.secondary)
                
                Toggle(isOn: $timer.notificationsEnabled) {
                    Text("macOS System Notifications")
                        .font(.system(size: 11))
                }
                .toggleStyle(.checkbox)
                
                Toggle(isOn: $timer.soundEnabled) {
                    Text("Sound Effects")
                        .font(.system(size: 11))
                }
                .toggleStyle(.checkbox)
                
                HStack {
                    Text("Alert Chime:")
                        .font(.system(size: 11))
                    
                    Spacer()
                    
                    Picker("", selection: $timer.soundEffect) {
                        ForEach(SoundEffect.allCases) { sound in
                            Text(sound.rawValue).tag(sound)
                        }
                    }
                    .pickerStyle(.menu)
                    .frame(width: 100)
                    
                    Button(action: {
                        SoundService.shared.play(timer.soundEffect)
                    }) {
                        Image(systemName: "speaker.wave.2.fill")
                            .font(.system(size: 11))
                    }
                    .buttonStyle(.plain)
                }
                
                Toggle(isOn: $timer.showTimeInMenuBar) {
                    Text("Show countdown in menu bar")
                        .font(.system(size: 11))
                }
                .toggleStyle(.checkbox)
            }
            .padding(8)
            .background(Color.secondary.opacity(0.05))
            .cornerRadius(8)
        }
    }
}
