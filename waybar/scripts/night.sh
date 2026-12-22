#!/usr/bin/env bash

TEMP_LOW=3000
TEMP_HIGH=6500
STATE_FILE="${XDG_RUNTIME_DIR:-/tmp}/waybar-wlsunset-$UID.state"

get_pid() {
    pgrep -u "$UID" -x -o wlsunset 2>/dev/null
}

read_state() {
    local current_pid="$1"
    local saved_pid=""
    local saved_mode=""

    if [ -r "$STATE_FILE" ]; then
        read -r saved_pid saved_mode < "$STATE_FILE"
    fi

    if [ "$saved_pid" = "$current_pid" ]; then
        case "$saved_mode" in
            auto|off|on)
                printf '%s\n' "$saved_mode"
                return 0
                ;;
        esac
    fi

    printf 'auto\n'
}

save_state() {
    local pid="$1"
    local mode="$2"
    printf '%s %s\n' "$pid" "$mode" > "$STATE_FILE"
}

PID=$(get_pid)

if [ "$1" = "toggle" ]; then
    if [ -z "$PID" ]; then
        pkill -u "$UID" -RTMIN+9 -x waybar 2>/dev/null || true
        exit 0
    fi

    MODE=$(read_state "$PID")

    case "$MODE" in
        auto) NEXT_MODE="off" ;;
        off)  NEXT_MODE="on" ;;
        on)   NEXT_MODE="auto" ;;
    esac

    if kill -USR1 "$PID" 2>/dev/null; then
        save_state "$PID" "$NEXT_MODE"
    fi

    pkill -u "$UID" -RTMIN+9 -x waybar 2>/dev/null || true
    exit 0
fi

if [ -z "$PID" ]; then
    for _ in 1 2 3 4 5; do
        sleep 0.2
        PID=$(get_pid)
        [ -n "$PID" ] && break
    done
fi

if [ -z "$PID" ]; then
    printf '{"text":"night err","tooltip":"wlsunset off","class":"error"}\n'
    exit 0
fi

MODE=$(read_state "$PID")

case "$MODE" in
    auto)
        printf '{"text":"night auto","tooltip":"[ %sK-%sK ]","class":"auto"}\n' "$TEMP_LOW" "$TEMP_HIGH"
        ;;
    off)
        printf '{"text":"night off","tooltip":"[ %sK ]","class":"off"}\n' "$TEMP_HIGH"
        ;;
    on)
        printf '{"text":"night on","tooltip":"[ %sK ]","class":"on"}\n' "$TEMP_LOW"
        ;;
esac
