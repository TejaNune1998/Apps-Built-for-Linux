#!/bin/bash
# Shows one To-Do reminder with the buttons: Snooze 10 min, Done, Dismiss,
# and acts on the one that was chosen.
# Usage: notify_action.sh <task-folder> <task title>
# Started by reminder.sh, so waiting for a click never blocks the reminders.

task_dir="$1"
title="$2"
snooze_minutes=10

install_dir=$(cd "$(dirname "$(readlink -f "$0")")/.." && pwd)
tui="$install_dir/scripts/tui/to-do-tui"

# Nothing to do if the task was closed or deleted in the meantime.
[[ -d "$task_dir/.tmp" ]] || exit 0

# Old notify-send without action support: plain persistent notification.
if ! notify-send --help 2>&1 | grep -q -- '--action'
then
        notify-send -u critical -t 0 "To-Do Reminder" "$title"
        exit 0
fi

with_lock() {
        local lock="$1"
        shift
        if command -v flock >/dev/null 2>&1
        then
                ( flock 9; "$@" ) 9>"$lock"
        else
                "$@"
        fi
}

add_snooze_alert() {
        local alerts="$task_dir/.tmp/alerts"
        local at

        at=$(date -d "+$snooze_minutes minutes" '+%Y-%m-%d %H:%M')
        { cat "$alerts" 2>/dev/null; echo "$at|Snoozed $snooze_minutes minutes"; } |
                grep -v '^$' | sort -t '|' -k1,1 > "$alerts.new" &&
                mv "$alerts.new" "$alerts"
}

action=$(notify-send -u critical -t 0 --wait \
        --action=snooze="Snooze $snooze_minutes min" \
        --action=done="Done" \
        --action=dismiss="Dismiss" \
        "To-Do Reminder" "$title")

case "$action" in
        snooze)
                if [[ -d "$task_dir/.tmp" ]]
                then
                        with_lock "$task_dir/.tmp/alerts.lock" add_snooze_alert
                        notify-send -t 4000 "To-Do Reminder" "Snoozed '$title' for $snooze_minutes minutes"
                fi
                ;;
        done)
                if [[ ! -d "$task_dir/.tmp" ]]
                then
                        notify-send -t 4000 "To-Do Reminder" "'$title' is already closed"
                elif [[ ! -x "$tui" ]]
                then
                        notify-send -u critical -t 0 "To-Do Reminder" "Could not mark '$title' as done: $tui not found"
                elif result=$("$tui" --complete "$task_dir" 2>&1)
                then
                        notify-send -t 4000 "To-Do Reminder" "'$title' marked as done"
                else
                        notify-send -u critical -t 0 "To-Do Reminder" "Could not mark '$title' as done: $result"
                fi
                ;;
        *)
                # dismiss, or the notification was closed: nothing to do
                ;;
esac
