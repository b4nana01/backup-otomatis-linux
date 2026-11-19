#!/bin/bash
# backup.sh - membuat arsip backup bertimestamp
# Usage: bash scripts/backup.sh [sumber] [tujuan]

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/../config/config.sh"
source "$SCRIPT_DIR/lock.sh"
source "$SCRIPT_DIR/report.sh"

SRC="${1:-$DEFAULT_SOURCE}"
DEST="${2:-$DEFAULT_DEST}"

# Validasi sumber
if [ ! -e "$SRC" ]; then
    echo "ERROR: sumber '$SRC' tidak ditemukan" >&2
    log_event "ERROR" "Backup gagal: sumber '$SRC' tidak ditemukan"
    exit "$EXIT_SUMBER_TIDAK_ADA"
fi

if [ ! -d "$SRC" ] || [ ! -r "$SRC" ]; then
    echo "ERROR: sumber '$SRC' bukan direktori atau tidak bisa dibaca" >&2
    log_event "ERROR" "Backup gagal: sumber '$SRC' bukan direktori atau tidak bisa dibaca"
    exit "$EXIT_SUMBER_TIDAK_BISA_DIBACA"
fi

# Validasi tujuan
if [ ! -d "$DEST" ] || [ ! -w "$DEST" ]; then
    echo "ERROR: tujuan '$DEST' tidak ada atau tidak bisa ditulis" >&2
    log_event "ERROR" "Backup gagal: tujuan '$DEST' tidak ada atau tidak bisa ditulis"
    exit "$EXIT_TUJUAN_TIDAK_BISA_DITULIS"
fi

# Ambil lock sebelum membuat arsip
if ! acquire_lock; then
    log_event "ERROR" "Backup ditolak: proses backup lain sedang berjalan"
    exit "$EXIT_LOCK_GAGAL"
fi

trap release_lock EXIT

log_event "INFO" "Backup dimulai: sumber=$SRC tujuan=$DEST"

TIMESTAMP=$(date +%Y%m%d_%H%M%S)
WAKTU_BACKUP=$(date '+%Y-%m-%d %H:%M:%S')
ARCHIVE="$DEST/backup_${TIMESTAMP}.tar.gz"

if ! tar -czf "$ARCHIVE" -C "$(dirname "$SRC")" "$(basename "$SRC")"; then
    echo "ERROR: proses tar gagal" >&2
    rm -f -- "$ARCHIVE"
    log_event "ERROR" "Backup gagal: proses tar gagal untuk sumber $SRC"
    exit "$EXIT_BACKUP_GAGAL"
fi

echo "Arsip backup dibuat: $ARCHIVE"
log_event "INFO" "Arsip backup dibuat: $ARCHIVE"

HASIL_VERIFIKASI="Belum diverifikasi (verify.sh belum tersedia)"
STATUS_AKHIR="$EXIT_OK"

if [ -s "$SCRIPT_DIR/verify.sh" ]; then
    if ! bash "$SCRIPT_DIR/verify.sh" generate "$ARCHIVE"; then
        HASIL_VERIFIKASI="Gagal membuat checksum"
        STATUS_AKHIR="$EXIT_CHECKSUM_GAGAL"
    elif bash "$SCRIPT_DIR/verify.sh" check "$ARCHIVE"; then
        HASIL_VERIFIKASI="VALID (SHA-256 sesuai)"
    else
        HASIL_VERIFIKASI="Verifikasi checksum gagal"
        STATUS_AKHIR="$EXIT_CHECKSUM_GAGAL"
    fi
fi

if ! tulis_laporan_backup "$ARCHIVE" "$WAKTU_BACKUP" "$HASIL_VERIFIKASI"; then
    echo "ERROR: Gagal menulis output/laporan.txt" >&2
    log_event "ERROR" "Laporan backup gagal ditulis untuk $ARCHIVE"
    exit "$EXIT_LAPORAN_GAGAL"
fi

echo "Laporan tersimpan: $PROJECT_ROOT/output/laporan.txt"

if [ "$STATUS_AKHIR" -eq "$EXIT_OK" ]; then
    log_event "SUCCESS" "Backup berhasil: $ARCHIVE | $HASIL_VERIFIKASI"
else
    log_event "ERROR" "Backup gagal pada tahap checksum: $ARCHIVE | $HASIL_VERIFIKASI"
fi

exit "$STATUS_AKHIR"
