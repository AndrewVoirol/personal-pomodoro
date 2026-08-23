import SwiftUI

public struct StatsView: View {
    @ObservedObject var timer: TimerManager
    
    public var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "chart.bar.xaxis")
                    .foregroundColor(.blue)
                    .font(.system(size: 13))
                Text("Today's Productivity")
                    .font(.system(size: 13, weight: .bold))
                
                Spacer()
                
                Text(timer.dailyStats.dateString)
                    .font(.system(size: 10))
                    .foregroundColor(.secondary)
            }
            
            // 2x2 Metric Grid
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 8) {
                StatCard(
                    title: "Focus Completed",
                    value: "\(timer.dailyStats.completedPomodoros)",
                    unit: "sessions",
                    icon: "checkmark.seal.fill",
                    color: .red
                )
                
                StatCard(
                    title: "Total Focus Time",
                    value: timer.dailyStats.formattedFocusTime,
                    unit: "active",
                    icon: "clock.fill",
                    color: .blue
                )
                
                StatCard(
                    title: "Snoozes Used",
                    value: "\(timer.dailyStats.snoozesUsed)",
                    unit: "times",
                    icon: "bed.double.fill",
                    color: .orange
                )
                
                StatCard(
                    title: "Penalties Triggered",
                    value: "\(timer.dailyStats.penaltiesIncurred)",
                    unit: "violations",
                    icon: "exclamationmark.triangle.fill",
                    color: timer.dailyStats.penaltiesIncurred > 0 ? .red : .green
                )
            }
            
            // Break Activities Completed Card
            HStack {
                Image(systemName: "figure.mind.and.body")
                    .font(.system(size: 14))
                    .foregroundColor(.green)
                
                VStack(alignment: .leading, spacing: 1) {
                    Text("Healthy Habits Completed")
                        .font(.system(size: 11, weight: .semibold))
                    Text("\(timer.dailyStats.completedBreakTasks) break micro-tasks checked off")
                        .font(.system(size: 10))
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                Text("+\(timer.dailyStats.completedBreakTasks * 10) pts")
                    .font(.system(size: 11, weight: .bold, design: .rounded))
                    .foregroundColor(.green)
            }
            .padding(8)
            .background(Color.green.opacity(0.08))
            .cornerRadius(8)
        }
    }
}

public struct StatCard: View {
    let title: String
    let value: String
    let unit: String
    let icon: String
    let color: Color
    
    public var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Image(systemName: icon)
                    .font(.system(size: 11))
                    .foregroundColor(color)
                Text(title)
                    .font(.system(size: 10, weight: .medium))
                    .foregroundColor(.secondary)
                    .lineLimit(1)
            }
            
            HStack(alignment: .lastTextBaseline, spacing: 3) {
                Text(value)
                    .font(.system(size: 16, weight: .bold, design: .rounded))
                    .foregroundColor(.primary)
                Text(unit)
                    .font(.system(size: 9))
                    .foregroundColor(.secondary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(8)
        .background(Color.secondary.opacity(0.06))
        .cornerRadius(8)
    }
}
