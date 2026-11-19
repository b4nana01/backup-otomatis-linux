
#!/bin/bash
# report.sh
# Mencatat dan menampilkan aktivitas backup

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/../config/config.sh"

LOG_FILE="$PROJECT_ROOT/logs/backup.log"

mkdir -p "$PROJECT_ROOT/logs"

# Fungsi mencatat aktivitas
log_event() {
    local STATUS="$1"
    local MESSAGE="$2"
    local WAKTU

    WAKTU="$(date '+%Y-%m-%d %H:%M:%S')"

    echo "[$WAKTU] [$STATUS] $MESSAGE" >> "$LOG_FILE"
}

# Menampilkan laporan
show_report() {
    echo "=================================="
    echo "       LAPORAN AKTIVITAS BACKUP"
    echo "=================================="

    if [ -s "$LOG_FILE" ]; then
        cat "$LOG_FILE"
    else
        echo "Belum ada aktivitas backup."
    fi

    echo "=================================="
}

tulis_laporan_backup() {
    local arsip="$1"
    local waktu="$2"
    local hasil="$3"
    local laporan="$PROJECT_ROOT/output/laporan.txt"
    local sementara

    sementara=$(mktemp "${laporan}.XXXXXX") || return 1

    if printf 'LAPORAN BACKUP\nNama arsip: %s\nWaktu backup: %s\nHasil verifikasi: %s\n' \
        "$(basename -- "$arsip")" "$waktu" "$hasil" > "$sementara" &&
        mv -f -- "$sementara" "$laporan"; then
        return 0
    fi

    rm -f -- "$sementara"
    return 1
}

# Jika dijalankan langsung, tampilkan laporan
if [[ "${BASH_SOURCE[0]}" == "$0" ]]; then
    show_report
fi
