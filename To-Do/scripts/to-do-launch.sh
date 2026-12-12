#!/bin/bash
# Opens the To-Do TUI in a terminal window.
# Used by the app launcher entry and by the button of the menu bar panel.

dir=$(cd "$(dirname "$(readlink -f "$0")")" && pwd)
app=("$dir/to-do.sh" --tui)

# The desktop's own "run this in a terminal" helper, when there is one (Omarchy has it).
if command -v xdg-terminal-exec >/dev/null 2>&1
then
    exec xdg-terminal-exec "${app[@]}"
fi

for term in ghostty alacritty kitty foot wezterm konsole gnome-terminal xterm
do
    command -v "$term" >/dev/null 2>&1 || continue
    case "$term" in
        kitty|foot)
            exec "$term" "${app[@]}"
            ;;
        wezterm)
            exec wezterm start -- "${app[@]}"
            ;;
        gnome-terminal)
            exec gnome-terminal -- "${app[@]}"
            ;;
        *)
            exec "$term" -e "${app[@]}"
            ;;
    esac
done

echo "To-Do: no terminal emulator found" >&2
exit 1
