#!/usr/bin/env bash
#
# sensors-log.sh — Log `sensors -f` output and running processes to a text file
#                  in your home folder.
#
# Usage:
#   ./sensors-log.sh             Take one reading now and append it to the log
#   ./sensors-log.sh --install   Run automatically every 5 minutes (via cron)
#   ./sensors-log.sh --uninstall Stop the automatic runs
#
# Log file: ~/sensors_log.txt

LOG_FILE="$HOME/sensors_log.txt"

PROC_COUNT=20

export PATH="/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin:$PATH"

SCRIPT_PATH="$(readlink -f "$0")"
CRON_LINE="*/5 * * * * $SCRIPT_PATH"

log_reading() {
    if ! command -v sensors >/dev/null 2>&1; then
        echo "Error: 'sensors' not found. Install it with: sudo apt install lm-sensors" >&2
        exit 1
    fi
    {
        echo "===== $(date '+%Y-%m-%d %H:%M:%S') ====="
        sensors -f 2>&1
        echo
        echo "--- Running processes (sorted by CPU) ---"
        if [ "$PROC_COUNT" -gt 0 ]; then
            ps -eo pid,user,%cpu,%mem,comm --sort=-%cpu | head -n $((PROC_COUNT + 1))
        else
            ps -eo pid,user,%cpu,%mem,comm --sort=-%cpu
        fi
        echo
    } >> "$LOG_FILE"
}

install_cron() {
    chmod +x "$SCRIPT_PATH"
    # Remove any old entry for this script, then add the new one
    ( crontab -l 2>/dev/null | grep -vF "$SCRIPT_PATH"; echo "$CRON_LINE" ) | crontab -
    echo "Installed. sensors -f will be logged every 5 minutes to $LOG_FILE"
    log_reading   # take the first reading right away
}

uninstall_cron() {
    crontab -l 2>/dev/null | grep -vF "$SCRIPT_PATH" | crontab -
    echo "Removed. Automatic logging stopped (log file kept at $LOG_FILE)."
}

case "$1" in
    --install)   install_cron ;;
    --uninstall) uninstall_cron ;;
    "")          log_reading ;;
    *)           echo "Usage: $0 [--install | --uninstall]" >&2; exit 1 ;;
esac
