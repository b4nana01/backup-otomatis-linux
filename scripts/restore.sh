#!/bin/bash
# restore.sh - memulihkan data dari arsip backup
# Penggunaan: bash scripts/restore.sh [arsip] [tujuan]

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/../config/config.sh"
source "$SCRIPT_DIR/report.sh"

ARCHIVE="${1:-}"
DEST="${2:-$PROJECT_ROOT/restore-output}"

# Pilih arsip terbaru jika argumen arsip tidak diberikan.
if [ -z "$ARCHIVE" ]; then
    ARCHIVE=$(ls -t "$DEFAULT_DEST"/backup_*.tar.gz 2>/dev/null | head -n 1)

    if [ -z "$ARCHIVE" ]; then
        echo "ERROR: tidak ada arsip backup yang tersedia." >&2
        log_event "ERROR" "Restore gagal: tidak ada arsip backup"
        exit "$EXIT_SUMBER_TIDAK_ADA"
    fi

    echo "Menggunakan arsip backup terbaru: $ARCHIVE"
fi

if [ ! -f "$ARCHIVE" ]; then
    echo "ERROR: arsip '$ARCHIVE' tidak ditemukan." >&2
    log_event "ERROR" "Restore gagal: arsip tidak ditemukan: $ARCHIVE"
    exit "$EXIT_SUMBER_TIDAK_ADA"
fi

if [ ! -r "$ARCHIVE" ]; then
    echo "ERROR: arsip '$ARCHIVE' tidak bisa dibaca." >&2
    log_event "ERROR" "Restore gagal: arsip tidak bisa dibaca: $ARCHIVE"
    exit "$EXIT_SUMBER_TIDAK_BISA_DIBACA"
fi

if ! tar -tzf "$ARCHIVE" >/dev/null 2>&1; then
    echo "ERROR: arsip rusak atau bukan arsip tar.gz yang valid." >&2
    log_event "ERROR" "Restore ditolak: format arsip tidak valid: $ARCHIVE"
    exit "$EXIT_ARSIP_TIDAK_VALID"
fi

# Memeriksa checksum sebelum proses restore
if ! bash "$SCRIPT_DIR/verify.sh" check "$ARCHIVE"; then
    echo "ERROR: Restore dibatalkan karena checksum tidak valid." >&2
    log_event "ERROR" "Restore ditolak: checksum tidak valid untuk $ARCHIVE"
    exit "$EXIT_CHECKSUM_TIDAK_VALID"
# Verifikasi checksum sebelum membuat folder tujuan atau mengekstrak arsip.
if [ ! -s "$SCRIPT_DIR/verify.sh" ]; then
    echo "ERROR: Restore dibatalkan karena verify.sh belum tersedia." >&2
    log_event "ERROR" "Restore ditolak: modul checksum belum tersedia"
    exit "$EXIT_CHECKSUM_GAGAL"
fi

if ! bash "$SCRIPT_DIR/verify.sh" check "$ARCHIVE"; then
    echo "ERROR: Restore dibatalkan karena verifikasi checksum gagal." >&2
    log_event "ERROR" "Restore ditolak: verifikasi checksum gagal untuk $ARCHIVE"
    exit "$EXIT_CHECKSUM_GAGAL"
fi

if ! mkdir -p -- "$DEST" || [ ! -w "$DEST" ]; then
    echo "ERROR: direktori tujuan tidak bisa dibuat atau ditulis: $DEST" >&2
    log_event "ERROR" "Restore gagal: direktori tujuan tidak bisa ditulis: $DEST"
    exit "$EXIT_TUJUAN_TIDAK_BISA_DITULIS"
fi

echo "Memulai proses restore..."
echo "Arsip : $ARCHIVE"
echo "Tujuan: $DEST"

if ! tar -xzf "$ARCHIVE" -C "$DEST"; then
    echo "ERROR: proses restore gagal." >&2
    log_event "ERROR" "Restore gagal saat mengekstrak arsip $ARCHIVE"
    exit "$EXIT_RESTORE_GAGAL"
fi

if [ -z "$(find "$DEST" -mindepth 1 -print -quit)" ]; then
    echo "ERROR: direktori hasil restore kosong." >&2
    log_event "ERROR" "Restore gagal: hasil ekstraksi kosong dari $ARCHIVE"
    exit "$EXIT_RESTORE_KOSONG"
fi

echo "Restore berhasil."
echo "Pemeriksaan hasil restore: BERHASIL"
log_event "SUCCESS" "Restore berhasil dari arsip $ARCHIVE ke $DEST"
exit "$EXIT_OK"
