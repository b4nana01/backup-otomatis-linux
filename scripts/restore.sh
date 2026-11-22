#!/bin/bash
# restore.sh - memulihkan data dari arsip backup
# Usage: ./scripts/restore.sh [arsip] [tujuan]

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/../config/config.sh"
source "$SCRIPT_DIR/report.sh"

ARCHIVE="${1:-}"
DEST="${2:-$PROJECT_ROOT/restore-output}"

# Memilih arsip terbaru jika tidak diberikan
if [ -z "$ARCHIVE" ]; then
    ARCHIVE=$(ls -t "$DEFAULT_DEST"/backup_*.tar.gz 2>/dev/null | head -n 1)

    if [ -z "$ARCHIVE" ]; then
        echo "ERROR: tidak ada arsip backup yang tersedia." >&2
        exit "$EXIT_SUMBER_TIDAK_ADA"
    fi

    echo "Menggunakan arsip backup terbaru: $ARCHIVE"
fi

# Memeriksa keberadaan arsip
if [ ! -f "$ARCHIVE" ]; then
    echo "ERROR: arsip '$ARCHIVE' tidak ditemukan." >&2
    exit "$EXIT_SUMBER_TIDAK_ADA"
fi

# Memeriksa apakah arsip dapat dibaca
if [ ! -r "$ARCHIVE" ]; then
    echo "ERROR: arsip '$ARCHIVE' tidak bisa dibaca." >&2
    exit "$EXIT_SUMBER_TIDAK_BISA_DIBACA"
fi

# Memeriksa format dan integritas arsip
if ! tar -tzf "$ARCHIVE" >/dev/null 2>&1; then
    echo "ERROR: arsip rusak atau bukan arsip tar.gz yang valid." >&2
    exit 5
fi

# Memeriksa checksum sebelum proses restore
if ! bash "$SCRIPT_DIR/verify.sh" check "$ARCHIVE"; then
    echo "ERROR: Restore dibatalkan karena checksum tidak valid." >&2
    log_event "ERROR" "Restore ditolak: checksum tidak valid untuk $ARCHIVE"
    exit "$EXIT_CHECKSUM_TIDAK_VALID"
fi

# Membuat direktori tujuan jika belum tersedia
mkdir -p "$DEST" || {
    echo "ERROR: gagal membuat direktori tujuan." >&2
    exit "$EXIT_TUJUAN_TIDAK_BISA_DITULIS"
}

if [ ! -w "$DEST" ]; then
    echo "ERROR: direktori tujuan tidak bisa ditulis." >&2
    exit "$EXIT_TUJUAN_TIDAK_BISA_DITULIS"
fi

echo "Memulai proses restore..."
echo "Arsip : $ARCHIVE"
echo "Tujuan: $DEST"

# Mengekstrak arsip
if tar -xzf "$ARCHIVE" -C "$DEST"; then
    echo "Restore berhasil."

    # Memeriksa hasil ekstraksi
    if [ -n "$(find "$DEST" -mindepth 1 -print -quit)" ]; then
        echo "Pemeriksaan hasil restore: BERHASIL"
        log_event "SUCCESS" "Restore berhasil dari arsip $ARCHIVE ke $DEST"
        exit "$EXIT_OK"
    else
        echo "ERROR: direktori hasil restore kosong." >&2
        log_event "ERROR" "Restore gagal: hasil ekstraksi kosong dari $ARCHIVE"
        exit 6
    fi
else
    echo "ERROR: proses restore gagal." >&2
    log_event "ERROR" "Restore gagal dari arsip $ARCHIVE"
    exit 7
fi
