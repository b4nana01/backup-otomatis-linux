
#!/bin/bash
# verify.sh - Membuat dan memeriksa checksum arsip backup

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/../config/config.sh"

# Lokasi file checksum menggunakan nama arsip + .sha256
buat_checksum() {
    local ARCHIVE="$1"
    local CHECKSUM_FILE="${ARCHIVE}.sha256"

    if [ ! -f "$ARCHIVE" ]; then
        echo "ERROR: Arsip backup tidak ditemukan: $ARCHIVE" >&2
        return "$EXIT_SUMBER_TIDAK_ADA"
    fi

    if [ ! -r "$ARCHIVE" ]; then
        echo "ERROR: Arsip tidak bisa dibaca: $ARCHIVE" >&2
        return "$EXIT_SUMBER_TIDAK_BISA_DIBACA"
    fi

    if ! command -v sha256sum >/dev/null 2>&1; then
        echo "ERROR: Perintah sha256sum tidak tersedia." >&2
        return 1
    fi

    local HASH
    HASH=$(sha256sum -- "$ARCHIVE" | awk '{print $1}') || return 1

    if ! printf '%s\n' "$HASH" > "$CHECKSUM_FILE"; then
        echo "ERROR: Gagal menyimpan checksum." >&2
        return "$EXIT_TUJUAN_TIDAK_BISA_DITULIS"
    fi

    echo "Checksum berhasil dibuat."
    echo "Arsip     : $ARCHIVE"
    echo "Checksum  : $CHECKSUM_FILE"
    echo "SHA-256   : $HASH"
    return "$EXIT_OK"
}

# Memeriksa checksum arsip backup
periksa_checksum() {
    local ARCHIVE="$1"
    local CHECKSUM_FILE="${ARCHIVE}.sha256"

    if [ ! -f "$ARCHIVE" ]; then
        echo "ERROR: Arsip backup tidak ditemukan: $ARCHIVE" >&2
        return "$EXIT_SUMBER_TIDAK_ADA"
    fi

    if [ ! -r "$ARCHIVE" ]; then
        echo "ERROR: Arsip tidak bisa dibaca: $ARCHIVE" >&2
        return "$EXIT_SUMBER_TIDAK_BISA_DIBACA"
    fi

    if [ ! -f "$CHECKSUM_FILE" ] || [ ! -r "$CHECKSUM_FILE" ]; then
        echo "ERROR: File checksum tidak ditemukan atau tidak bisa dibaca." >&2
        return "$EXIT_SUMBER_TIDAK_ADA"
    fi

    local EXPECTED_HASH
    local ACTUAL_HASH

    EXPECTED_HASH=$(cat -- "$CHECKSUM_FILE")
    ACTUAL_HASH=$(sha256sum -- "$ARCHIVE" | awk '{print $1}') || return 1

    if [[ ! "$EXPECTED_HASH" =~ ^[[:xdigit:]]{64}$ ]]; then
        echo "ERROR: Format checksum tidak valid." >&2
        return 1
    fi

    echo "Memeriksa integritas arsip..."
    echo "Arsip: $ARCHIVE"

    if [ "$EXPECTED_HASH" = "$ACTUAL_HASH" ]; then
        echo "VALID: Arsip backup tidak mengalami perubahan."
        return "$EXIT_OK"
    else
        echo "TIDAK VALID: Checksum berbeda!"
        echo "Arsip mungkin telah dimodifikasi atau rusak."
        return 1
    fi
}

# Menu penggunaan
if [ "$#" -ne 2 ]; then
    echo "Penggunaan:"
    echo "  bash scripts/verify.sh generate <arsip>"
    echo "  bash scripts/verify.sh check <arsip>"
    exit "$EXIT_PARAM_SALAH"
fi

MODE="$1"
ARCHIVE="$2"

case "$MODE" in
    generate)
        buat_checksum "$ARCHIVE"
        exit $?
        ;;
    check)
        periksa_checksum "$ARCHIVE"
        exit $?
        ;;
    *)
        echo "ERROR: Mode tidak dikenal: $MODE" >&2
        echo "Gunakan generate atau check."
        exit "$EXIT_PARAM_SALAH"
        ;;
esac
