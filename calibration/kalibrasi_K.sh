#!/usr/bin/env bash
set -u

TARGET="192.168.56.30"
MYSQL_USER="brutetest"
COOLDOWN=150
TOTAL_RUNS=15
COMPLETED=0

STAMP=$(date -u +%Y%m%dT%H%M%SZ)
MANIFEST="$HOME/kalibrasi_K_${STAMP}.csv"
RUNLOG="$HOME/kalibrasi_K_${STAMP}.log"

command -v mysql >/dev/null 2>&1 || {
    echo "ERROR: MySQL client tidak ditemukan."
    exit 1
}

read -r -s -p "Masukkan password yang sengaja salah: " WRONG_PASSWORD
echo

if [[ -z "$WRONG_PASSWORD" ]]; then
    echo "ERROR: Password tidak boleh kosong."
    exit 1
fi

printf 'scenario,ground_truth,rep,attempt,start_utc,end_utc,result\n' > "$MANIFEST"
: > "$RUNLOG"

log() {
    printf '%s | %s\n' \
        "$(date -u '+%Y-%m-%dT%H:%M:%S.%NZ')" "$*" \
        | tee -a "$RUNLOG"
}

run_case() {
    local scenario="$1"
    local ground_truth="$2"
    local attempts="$3"
    local interval="$4"

    for rep in 1 2 3; do
        log "BEGIN $scenario | GT=$ground_truth | REP=$rep"

        for ((attempt=1; attempt<=attempts; attempt++)); do
            local start end output rc

            start=$(date -u '+%Y-%m-%dT%H:%M:%S.%NZ')

            output=$(
                MYSQL_PWD="$WRONG_PASSWORD" mysql \
                    --protocol=TCP \
                    --skip-ssl \
                    --connect-timeout=5 \
                    -h "$TARGET" \
                    -P 3306 \
                    -u "$MYSQL_USER" \
                    -e 'SELECT 1' 2>&1
            )
            rc=$?

            end=$(date -u '+%Y-%m-%dT%H:%M:%S.%NZ')

            if [[ "$output" != *"ERROR 1045"* ]]; then
                log "ERROR pada $scenario-R$rep percobaan ke-$attempt"
                log "Exit code: $rc"
                log "$output"
                exit 1
            fi

            printf '%s,%s,%s,%s,%s,%s,%s\n' \
                "$scenario" "$ground_truth" "$rep" "$attempt" \
                "$start" "$end" "AUTH_FAILURE" >> "$MANIFEST"

            log "$scenario-R$rep | attempt=$attempt | AUTH_FAILURE"

            if (( attempt < attempts )); then
                sleep "$interval"
            fi
        done

        log "END $scenario-R$rep"

        COMPLETED=$((COMPLETED + 1))

        if (( COMPLETED < TOTAL_RUNS )); then
            log "COOLDOWN ${COOLDOWN}s"
            sleep "$COOLDOWN"
        fi
    done
}


run_case "K1" "NORMAL" 2 8
run_case "K2" "NORMAL" 3 8
run_case "K3" "NORMAL" 4 8
run_case "K4" "ATTACK" 10 3
run_case "K5" "ATTACK" 10 10

log "KALIBRASI SELESAI"
log "Manifest: $MANIFEST"
log "Run log: $RUNLOG"
