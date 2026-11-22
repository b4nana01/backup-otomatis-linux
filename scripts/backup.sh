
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

# Validasi sumber
if [ ! -e "$SRC" ]; then
    echo "ERROR: sumber '$SRC' tidak ditemukan" >&2
    log_event "ERROR" "Backup gagal: sumber '$SRC' tidak ditemukan"
    exit "$EXIT_SUMBER_TIDAK_ADA"
fi

if [ ! -d "$SRC" ]; then
    echo "ERROR: sumber '$SRC' bukan direktori" >&2
    log_event "ERROR" "Backup gagal: sumber '$SRC' bukan direktori"
    exit "$EXIT_SUMBER_BUKAN_DIREKTORI"
fi

if [ ! -r "$SRC" ] || [ ! -x "$SRC" ]; then
    echo "ERROR: sumber '$SRC' tidak memiliki izin baca dan akses direktori yang diperlukan" >&2
    log_event "ERROR" "Backup gagal: izin baca atau akses direktori tidak memadai untuk '$SRC'"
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
WAKTU_BACKUP=$(date '+%Y-%m-%d %H:%M:%S')
ARCHIVE="$DEST/backup_${TIMESTAMP}.tar.gz"

# Proses pembuatan arsip
if ! tar -czf "$ARCHIVE" -C "$(dirname "$SRC")" "$(basename "$SRC")"; then
    echo "ERROR: proses tar gagal" >&2
    rm -f "$ARCHIVE"
    log_event "ERROR" "Backup gagal: proses tar gagal untuk sumber $SRC"
    exit "$EXIT_BACKUP_GAGAL"
fi

# Checksum: kegagalan di sini = backup gagal
HASIL_VERIFIKASI="VALID (SHA-256 sesuai)"
STATUS_AKHIR="$EXIT_OK"

if [ ! -s "$SCRIPT_DIR/verify.sh" ]; then
    HASIL_VERIFIKASI="GAGAL: modul checksum belum tersedia"
    STATUS_AKHIR="$EXIT_CHECKSUM_GAGAL"
elif ! bash "$SCRIPT_DIR/verify.sh" generate "$ARCHIVE"; then
    HASIL_VERIFIKASI="GAGAL: checksum tidak dapat dibuat"
    STATUS_AKHIR="$EXIT_CHECKSUM_GAGAL"
elif ! bash "$SCRIPT_DIR/verify.sh" check "$ARCHIVE"; then
    HASIL_VERIFIKASI="GAGAL: checksum tidak cocok"
    STATUS_AKHIR="$EXIT_CHECKSUM_GAGAL"
fi

# Laporan tetap ditulis, baik sukses maupun gagal
if ! tulis_laporan_backup "$ARCHIVE" "$WAKTU_BACKUP" "$HASIL_VERIFIKASI"; then
    echo "ERROR: Gagal menulis output/laporan.txt" >&2
    log_event "ERROR" "Laporan backup gagal ditulis untuk $ARCHIVE"
    exit "$EXIT_LAPORAN_GAGAL"
fi

if [ "$STATUS_AKHIR" -ne "$EXIT_OK" ]; then
    echo "ERROR: backup gagal, $HASIL_VERIFIKASI" >&2
    log_event "ERROR" "Backup gagal: $HASIL_VERIFIKASI ($ARCHIVE)"
    rm -f "$ARCHIVE" "$ARCHIVE.sha256"
    exit "$STATUS_AKHIR"
fi

echo "Backup berhasil: $ARCHIVE"
echo "Laporan tersimpan: $PROJECT_ROOT/output/laporan.txt"
log_event "SUCCESS" "Backup berhasil: $ARCHIVE ($HASIL_VERIFIKASI)"
exit "$EXIT_OK"
