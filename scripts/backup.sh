
#!/bin/bash
# backup.sh - membuat arsip backup bertimestamp
# Usage: ./scripts/backup.sh [sumber] [tujuan]

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/../config/config.sh"

# Memuat fitur lock dan logging
source "$SCRIPT_DIR/lock.sh"
source "$SCRIPT_DIR/report.sh"

SRC="${1:-$DEFAULT_SOURCE}"
DEST="${2:-$DEFAULT_DEST}"

EXIT_BACKUP_GAGAL=5
EXIT_LOCK_GAGAL=6

# Validasi sumber
if [ ! -e "$SRC" ]; then
    echo "ERROR: sumber '$SRC' tidak ditemukan" >&2
    log_event "ERROR" "Backup gagal: sumber '$SRC' tidak ditemukan"
    exit "$EXIT_SUMBER_TIDAK_ADA"
fi

if [ ! -d "$SRC" ] || [ ! -r "$SRC" ]; then
    echo "ERROR: sumber '$SRC' tidak bisa dibaca" >&2
    log_event "ERROR" "Backup gagal: sumber '$SRC' tidak bisa dibaca"
    exit "$EXIT_SUMBER_TIDAK_BISA_DIBACA"
fi

# Validasi tujuan
if [ ! -d "$DEST" ] || [ ! -w "$DEST" ]; then
    echo "ERROR: tujuan '$DEST' tidak ada atau tidak bisa ditulis" >&2
    log_event "ERROR" "Backup gagal: tujuan '$DEST' tidak bisa ditulis"
    exit "$EXIT_TUJUAN_TIDAK_BISA_DITULIS"
fi

# Mendapatkan lock sebelum backup
if ! acquire_lock; then
    log_event "ERROR" "Backup ditolak: proses backup lain sedang berjalan"
    exit "$EXIT_LOCK_GAGAL"
fi

# Melepaskan lock otomatis ketika script selesai
trap release_lock EXIT

log_event "INFO" "Backup dimulai: sumber=$SRC tujuan=$DEST"

TIMESTAMP=$(date +%Y%m%d_%H%M%S)
ARCHIVE="$DEST/backup_${TIMESTAMP}.tar.gz"

# Proses pembuatan arsip
if tar -czf "$ARCHIVE" -C "$(dirname "$SRC")" "$(basename "$SRC")"; then
    echo "Backup berhasil: $ARCHIVE"
    log_event "SUCCESS" "Backup berhasil: $ARCHIVE"
    exit "$EXIT_OK"
else
    echo "ERROR: proses tar gagal" >&2
    rm -f "$ARCHIVE"
    log_event "ERROR" "Backup gagal: proses tar gagal untuk sumber $SRC"
    exit "$EXIT_BACKUP_GAGAL"
fi
