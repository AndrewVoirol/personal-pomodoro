import SwiftUI

public enum MainTab: String, CaseIterable, Identifiable {
    case timer = "Timer"
    case breakTasks = "Break"
    case stats = "Stats"
    case settings = "Settings"
    
    public var id: String { rawValue }
    
    public var iconName: String {
        switch self {
        case .timer: return "timer"
        case .breakTasks: return "sparkles"
        case .stats: return "chart.bar.fill"
        case .settings: return "gearshape.fill"
        }
    }
}

public struct PopoverContentView: View {
    @ObservedObject var timer: TimerManager
    @State private var selectedTab: MainTab
    private let viewHeight: CGFloat
    
    public init(timer: TimerManager, initialTab: MainTab = .timer, demoHeight: CGFloat? = nil) {
        self.timer = timer
        self._selectedTab = State(initialValue: initialTab)
        self.viewHeight = demoHeight ?? 550
    }
    
    public var body: some View {
        VStack(spacing: 0) {
            // Header Bar
            HStack(spacing: 8) {
                HStack(spacing: 6) {
                    Text("🍅")
                        .font(.system(size: 15))
                    Text("Pomodoro")
                        .font(.system(size: 13, weight: .bold))
                }
                
                Spacer()
                
                // Tab Navigation Buttons (Fixed size icon pills)
                HStack(spacing: 3) {
                    ForEach(MainTab.allCases) { tab in
                        Button(action: {
                            selectedTab = tab
                        }) {
                            Image(systemName: tab.iconName)
                                .font(.system(size: 12, weight: selectedTab == tab ? .bold : .medium))
                                .foregroundColor(selectedTab == tab ? .accentColor : .secondary)
                                .frame(width: 26, height: 26)
                                .background(selectedTab == tab ? Color.accentColor.opacity(0.18) : Color.secondary.opacity(0.08))
                                .cornerRadius(6)
                        }
                        .buttonStyle(.plain)
                        .help(tab.rawValue)
                    }
                }
                
                // Quit App Button
                Button(action: {
                    NSApplication.shared.terminate(nil)
                }) {
                    Image(systemName: "power")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundColor(.secondary)
                        .frame(width: 26, height: 26)
                        .background(Color.secondary.opacity(0.08))
                        .cornerRadius(6)
                }
                .buttonStyle(.plain)
                .help("Quit App")
            }
            .padding(.horizontal, 14)
            .padding(.top, 12)
            .padding(.bottom, 8)
            
            Divider()
                .padding(.horizontal, 10)
            
            // Active Tab View Content
            ScrollView(.vertical, showsIndicators: false) {
                VStack(spacing: 12) {
                    switch selectedTab {
                    case .timer:
                        PresetsView(timer: timer)
                        TimerDisplayView(timer: timer)
                        ControlsView(timer: timer)
                        PenaltyBannerView(timer: timer)
                        
                        if timer.mode == .shortBreak || timer.mode == .longBreak || timer.status == .completed {
                            BreakTaskCardView(timer: timer)
                        }
                        
                    case .breakTasks:
                        BreakTaskCardView(timer: timer)
                        
                    case .stats:
                        StatsView(timer: timer)
                        
                    case .settings:
                        SettingsView(timer: timer)
                    }
                }
                .padding(14)
            }
        }
        .frame(width: 330, height: viewHeight)
        .background(Color(NSColor.windowBackgroundColor))
    }
}
