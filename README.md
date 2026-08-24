# 🍅 Personal Pomodoro

A native, lightweight macOS Menu Bar Pomodoro timer built with Swift and SwiftUI. Designed for frictionless focus, disciplined snoozing with penalties, and restorative break micro-tasks.

![Demo — timer, penalty, stats, and settings](screenshots/demo.gif)

| Timer Idle | Session Active | Penalty Triggered |
|:---:|:---:|:---:|
| ![Timer at 25:00](screenshots/timer-idle.png) | ![Timer at 21:15](screenshots/timer-running.png) | ![Penalty with physical challenge](screenshots/timer-penalty.png) |

| Stats Dashboard | Settings |
|:---:|:---:|
| ![Today's productivity](screenshots/stats-dashboard.png) | ![Preferences panel](screenshots/settings-preferences.png) |


## ⚡ Quick Start

```bash
git clone https://github.com/AndrewVoirol/personal-pomodoro.git
cd personal-pomodoro
make run
```

*Requires macOS 13.0+ (Ventura, Sonoma, Sequoia or newer) and Swift 5.9+.*

---

## 🎯 How It Works

1. **Click the 🍅 icon in your macOS Menu Bar**: The timer dropdown opens with a clean glass popover showing your session countdown and controls.
2. **Start Focusing**: Hit **Start** (or press the preset of your choice: 25m Classic, 15m Sprint, 50m Deep Work, or use the minute slider/stepper).
3. **Need a quick extension?**: Hit **Snooze (+5m)**. 
   - *Free Snooze 1 & 2*: Enjoy your extension guilt-free.
   - *Snooze 3 and Beyond*: **🚨 Penalty Triggered!** The menu bar badge switches to a fiery alert (`⚠️`) and assigns a mandatory physical challenge (e.g. 20 Squats, 15 Pushups, or 45s Plank) or cuts your upcoming break time in half!
4. **Timer Hits 00:00**: A native macOS notification rings alongside a sound chime, presenting an interactive **Break Activity** (e.g., 20-20-20 eye relief, posture roll, box breathing, hydration, or a custom task).
5. **Mark Task Done**: Check off your break activity to bank healthy habit streak points and transition into your next focus block refreshed.

---

## ✨ Features

- **⏱️ By-the-Minute & Presets**: Adjust focus durations by ±1m or ±5m directly from the main view, or slide between 1 and 120 minutes.
- **🚨 3+ Snooze Penalty Engine**: Prevents infinite procrastination by escalating consequences when snoozing more than twice. Choose between *Physical Challenge*, *Break Time Tax (-50%)*, or *Strict Snooze Lockout*.
- **🧘 Curated Break Micro-Tasks**: Hydration prompts, desk resets, eye-strain relief (20-20-20 rule), and breathing cycles, plus support for adding custom break tasks.
- **📊 Daily Productivity Dashboard**: Track completed sessions, total focus time, snooze count, penalty violations, and break habits checked off.
- **🔔 Native Audio & Notifications**: High-fidelity sound chimes (Glass, Ping, Hero, Bottle, Submarine, Tink) and system alerts that wake you even if the popover is closed.
- **🪶 Ultra-Lightweight & Dockless**: Runs as a pure macOS accessory item (`LSUIElement`) with 0ms lag and minimal CPU/memory footprint.

---

## 🛠️ Tech Stack

| Component | Technology |
|---|---|
| **Language** | Swift 6 / Swift 5.9+ |
| **UI Framework** | SwiftUI (`MenuBarExtra`, `VisualEffectView`) |
| **System Integration** | AppKit (`NSApplication.setActivationPolicy(.accessory)`, `NSSound`) |
| **Notifications** | `UserNotifications` Framework |
| **Persistence** | `UserDefaults` (`StorageService`) |
| **Build System** | Swift Package Manager (SPM) |

---

## 💻 Commands

| Command | Action |
|---|---|
| `make` / `make build` | Builds the release `.app` bundle |
| `make run` | Builds and launches the app directly into your menu bar |
| `make test` | Runs the automated test suite |
| `make clean` | Cleans build artifacts and caches |

---

## ⚙️ Configuration & Customization

Open the **Settings** tab (⚙️) inside the menu bar popup to configure:
- Default focus, short break, and long break durations
- Snooze increment (+2m to +30m)
- Snooze penalty policy (Physical Challenge, Break Tax, Lockout, or All)
- Sound effect selection & live preview
- Menu bar display mode (show icon + countdown text, or icon only)
