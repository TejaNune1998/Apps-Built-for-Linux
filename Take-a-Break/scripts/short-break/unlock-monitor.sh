#!/usr/bin/env bash
# Take-a-Break lock monitor for Omarchy's senysisu.lock plugin.
# It consumes the plugin's QML journal messages and controls the short-break
# timer. Unknown state is fail-safe: the timer remains stopped.
set -u

TIMER="take-a-short-break.timer"
TAG="[take-a-break-lock-monitor]"

log() {
    printf '%s %s\n' "$TAG" "$*" >&2
}

stop_timer() {
    if systemctl --user stop "$TIMER"; then
        log "Session locked; short-break timer stopped."
    else
        log "Could not stop $TIMER."
    fi
}

start_timer() {
    if systemctl --user start "$TIMER"; then
        log "Session unlocked; fresh short-break interval started."
    else
        log "Could not start $TIMER."
    fi
}

if ! command -v journalctl >/dev/null 2>&1; then
    log "journalctl is unavailable; leaving short-break timer stopped."
    systemctl --user stop "$TIMER" || true
    exit 1
fi

log "Watching Omarchy senysisu.lock events in the user journal."
# Fail safe until we replay the journal and establish the latest known state.
systemctl --user stop "$TIMER" || true

# -n all replays this boot's existing events before following new events.
# This also establishes the current state if the monitor starts after login.
while IFS= read -r line; do
    [[ "$line" == *"omarchy lock "* ]] || continue
    event="${line##* }"

    case "$event" in
        lock-requested|session-locked=true|secure=true)
            stop_timer
            ;;
        unlocked)
            start_timer
            ;;
        # These are intermediate unlock/lock signals. Wait for the final
        # `unlocked` event before restarting the interval.
        session-locked=false|secure=false|lock-pending:*)
            ;;
    esac
done < <(journalctl --user --no-pager -b -n all -f -o cat)

log "Journal stream ended; stopping short-break timer for safety."
systemctl --user stop "$TIMER" || true
