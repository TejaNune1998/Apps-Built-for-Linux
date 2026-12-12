#!/bin/bash

install_dir=@INSTALL_DIR@
data_dir=@DATA_DIR@

case "${1:-}" in
    --cli)
        bash "$install_dir/scripts/to-do_cli.sh"
        ;;

    --tui)
        "$install_dir/scripts/tui/to-do-tui" "$data_dir"
        ;;

    --today)
        "$install_dir/scripts/tui/to-do-tui" --today "$data_dir"
        ;;

    -h|--help)
        printf -- "--cli for Command Line Interface\n\n--tui for Terminal User Interface\n\n--today for today's tasks as JSON (used by the menu bar panel)\n"
        ;;

    -v|--version)
        cat "$install_dir/assets/version.txt"
        ;;

    *)
        "$install_dir/scripts/tui/to-do-tui" "$data_dir"
        ;;
esac
