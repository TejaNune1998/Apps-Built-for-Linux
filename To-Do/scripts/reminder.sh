#!/bin/bash

pgrep -x hyprlock >/dev/null && exit 0

work_dir=@DATA_DIR@
install_dir=$HOME/.To-Do
alerts_dir="$install_dir/scripts/alerts_files"

mkdir -p "$alerts_dir"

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

remove_alert_unlocked() {
        local alerts_file="$1"
        local alert="$2"
        local temp_file

        temp_file=$(mktemp) || return 1

        awk -F'|' -v alert="$alert" '$1 != alert' "$alerts_file" > "$temp_file" &&
                mv "$temp_file" "$alerts_file" || {
                        rm -f "$temp_file"
                        return 1
                }
}

# The snooze button of a notification edits the same file, so take the same lock.
remove_alert() {
        with_lock "$(dirname "$1")/alerts.lock" remove_alert_unlocked "$@"
}

# Shows the notification with Snooze / Done / Dismiss buttons. The helper waits for
# the click in its own systemd unit, so this script never blocks on it.
notify_task() {
        local task="$1"
        local task_dir="$2"
        local helper="$install_dir/scripts/notify_action.sh"

        if [[ ! -f "$helper" ]]
        then
                notify-send -u critical -t 0 "To-Do Reminder" "$task"
                return
        fi

        if command -v systemd-run >/dev/null 2>&1 &&
                systemd-run --user --quiet --collect --no-block \
                        --description="To-Do reminder: $task" \
                        bash "$helper" "$task_dir" "$task" 2>/dev/null
        then
                return 0
        fi

        # No systemd user manager: run the helper detached instead.
        setsid -f bash "$helper" "$task_dir" "$task" >/dev/null 2>&1
}

send_notification() {

        while IFS= read -r file
        do
                task_dir=$(dirname "$(dirname "$file")")
                task=$(cat "$task_dir/.tmp/title")

                while IFS= read -r alert
                do
                        if [[ -z "$alert" ]]
                        then
                                continue
                        fi

                        if grep -Fxq -- "$alert" "$task_dir/.tmp/alert_history" 2>/dev/null
                        then
                                remove_alert "$file" "$alert"
                                continue
                        fi

                        if ! date -d "$alert" +%s >/dev/null 2>&1
                        then
                                continue
                        fi

                        current_time=$(date +%s)
                        alert_time=$(date -d "$alert" +%s)

                        if (( alert_time <= current_time ))
                        then
                                if notify_task "$task" "$task_dir"; then

                                        echo "$alert" >> "$task_dir/.tmp/alert_history"
                                        remove_alert "$file" "$alert"

                                fi
                        fi

                        break

                done < <(grep -v '#' "$file" | awk -F'|' '{print $1}')

        done < <(
                find "$work_dir" -type f -path '*/.tmp/alerts' |
                grep -vE '/(DONE|CANCEL|DELETED)_' |
                sort -u
        )
}

send_notification
