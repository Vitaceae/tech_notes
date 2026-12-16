#!/bin/bash
# strict mode: immediately stops execution and reports the error when an error occurs
set -euo pipefail

# --- Configuration ---
readonly WORK_DIR="/root/reboot-test"
readonly LOG_FILE="/root/reboot-test.log"
readonly STATE_FILE="${WORK_DIR}/state.env"
readonly SVC_NAME="reboot_test"
readonly WDT_DMESG_LOG="/root/test-dmesg.log"
readonly WDT_PATTERN="WDT TMO near"

log() {
    echo "[$(date +'%F %T')] $*" | tee -a "$LOG_FILE"
}

load_state() {
    # shellcheck disable=SC1090
    source "$STATE_FILE"
}

save_state() {
    local curr_val="$1"
    local target_val="$2"
    cat <<EOF > "${STATE_FILE}.tmp"
CURR=${curr_val}
TARGET=${target_val}
EOF
    mv "${STATE_FILE}.tmp" "$STATE_FILE"
}

cleanup() {
    log "Test completed. Cleaning up..."
    systemctl disable "$SVC_NAME" &>/dev/null || true
    rm -f "/etc/systemd/system/${SVC_NAME}.service" /usr/local/bin/reboot_test.sh
    rm -rf "$WORK_DIR"
    systemctl daemon-reload
    exit 0
}

setup_service() {
    cp "$0" /usr/local/bin/reboot_test.sh
    chmod +x /usr/local/bin/reboot_test.sh
    cat <<EOF > "/etc/systemd/system/${SVC_NAME}.service"
[Unit]
Description=Reboot Test Service
After=network.target

[Service]
Type=oneshot
ExecStart=/usr/local/bin/reboot_test.sh

[Install]
WantedBy=multi-user.target
EOF
    systemctl daemon-reload && systemctl enable "$SVC_NAME"
}

run_custom_tests() {
    local curr target deadline found
    load_state
    curr="$CURR"
    target="$TARGET"

    log "Running custom test items... (Reboot count after boot: ${curr}/${target})"

    # custom test: polling for 40s checking "WDT TMO near"
    readonly POLL_DURATION=40
    readonly POLL_INTERVAL=1
    readonly WDT_DMESG_LOG="/root/test-dmesg.log"
    readonly WDT_PATTERN="WDT TMO near"

    deadline=$((SECONDS + POLL_DURATION))
    found=0

    while (( SECONDS < deadline )); do
        if dmesg -T 2>/dev/null | grep -qF "$WDT_PATTERN" || dmesg | grep -qF "$WDT_PATTERN"; then
            found=1
            break
        fi
        sleep "$POLL_INTERVAL"
    done

    if (( found == 1 )); then
        log "WARNING: Found '${WDT_PATTERN}' in dmesg during ${POLL_DURATION}s polling. Saving dmesg to ${WDT_DMESG_LOG}..."
        dmesg -T > "$WDT_DMESG_LOG" 2>&1 || dmesg > "$WDT_DMESG_LOG"

        log "--- systemd-analyze blame ---"
        systemd-analyze blame 2>&1 | tee -a "$LOG_FILE" || true

        log "--- systemd-analyze critical-chain ---"
        systemd-analyze critical-chain 2>&1 | tee -a "$LOG_FILE" || true
    else
        log "No '${WDT_PATTERN}' found in dmesg within ${POLL_DURATION}s."
    fi

    log "All tests passed. (Current reboot count: ${curr}/${target})"
}

mkdir -p "$WORK_DIR" "$(dirname "$LOG_FILE")"

if [[ ! -f $STATE_FILE ]]; then
    #[[ ${1:-} =~ ^[0-9]+$ ]] || { echo -e "\e[33mUsage: $0 <target_cycles>\e[0m"; exit 1; }
    if [[ ! -f $STATE_FILE ]]; then
        case "${1:-}" in
            ''|*[!0-9]*)
                echo -e "\e[33mUsage: $0 <target_cycles>\e[0m"
                exit 1
                ;;
        esac
        save_state 0 "$1"
        setup_service
        log "Initialized test. Target cycles: $1"
    fi

    save_state 0 "$1"
    setup_service
    log "Initialized test. Target cycles: $1"
fi

log "Progress: Waiting 5s..."

run_custom_tests

load_state

if (( CURR >= TARGET )); then
    log "SUCCESS: Completed all ${TARGET} reboot cycles."
#    cleanup
fi

CURR=$((CURR + 1))
save_state "$CURR" "$TARGET"

log "Progress: [${CURR}/${TARGET}] - Rebooting"

sync && sleep 1

systemctl reboot