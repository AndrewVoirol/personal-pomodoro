#!/bin/bash
set -e

# Kill any already-running instance of PersonalPomodoro
killall PersonalPomodoro 2>/dev/null || true

./Scripts/build_app.sh
echo "🚀 Launching Personal Pomodoro into Menu Bar..."
open PersonalPomodoro.app
