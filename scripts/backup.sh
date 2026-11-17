#!/bin/bash
# backup.sh - membuat arsip backup bertimestamp
# Usage: ./scripts/backup.sh [sumber] [tujuan]

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/../config/config.sh"

SRC="${1:-$DEFAULT_SOURCE}"
DEST="${2:-$DEFAULT_DEST}"
EXIT_BACKUP_GAGAL=5   # belum ada di config.sh, usulkan ke Kesya/Ana

if [ ! -e "$SRC" ]; then
    echo "ERROR: sumber '$SRC' tidak ditemukan" >&2
    exit $EXIT_SUMBER_TIDAK_ADA
fi

if [ ! -d "$SRC" ] || [ ! -r "$SRC" ]; then
    echo "ERROR: sumber '$SRC' tidak bisa dibaca" >&2
    exit $EXIT_SUMBER_TIDAK_BISA_DIBACA
fi

if [ ! -d "$DEST" ] || [ ! -w "$DEST" ]; then
    echo "ERROR: tujuan '$DEST' tidak ada atau tidak bisa ditulis" >&2
    exit $EXIT_TUJUAN_TIDAK_BISA_DITULIS
fi

TIMESTAMP=$(date +%Y%m%d_%H%M%S)
ARCHIVE="$DEST/backup_${TIMESTAMP}.tar.gz"

if tar -czf "$ARCHIVE" -C "$(dirname "$SRC")" "$(basename "$SRC")"; then
    echo "Backup berhasil: $ARCHIVE"
    exit $EXIT_OK
else
    echo "ERROR: proses tar gagal" >&2
    rm -f "$ARCHIVE"
    exit $EXIT_BACKUP_GAGAL
fi
