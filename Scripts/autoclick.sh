#!/bin/bash

# Defaults: 5-second click interval, 3600 seconds (1 hour) total duration
INTERVAL=${1:-15}
DURATION=${2:-3600}

echo "Auto-clicking every ${INTERVAL}s for ${DURATION}s. Press Ctrl+C to abort."

# Reset Bash's built-in elapsed timer
SECONDS=0

while [ $SECONDS -lt "$DURATION" ]; do
    date +"%H:%M:%S - Clicked"
    ydotool click 0xC0 >/dev/null 2>&1
    sleep "$INTERVAL"
done

echo "$(date +"%H:%M:%S") - Time limit reached. Suspending system..."
systemctl suspend
