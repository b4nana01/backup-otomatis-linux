
#!/bin/bash
# verify.sh - Membuat dan memeriksa checksum arsip backup

set -o pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

source "$SCRIPT_DIR/../config/config.sh"
source "$SCRIPT_DIR/report.sh"

# ==========================================
# FUNGSI MEMBUAT CHECKSUM
# ==========================================
buat_checksum() {
    local ARCHIVE="$1"
    local CHECKSUM_FILE="${ARCHIVE}.sha256"
    local CHECKSUM_TMP
    local HASH_OUTPUT
    local HASH

    # Memeriksa keberadaan arsip
    if [ ! -f "$ARCHIVE" ]; then
        echo "ERROR: Arsip backup tidak ditemukan: $ARCHIVE" >&2
        log_event "ERROR" "Pembuatan checksum gagal: arsip tidak ditemukan: $ARCHIVE"
        return "$EXIT_SUMBER_TIDAK_ADA"
    fi

    # Memeriksa hak akses baca arsip
    if [ ! -r "$ARCHIVE" ]; then
        echo "ERROR: Arsip tidak bisa dibaca: $ARCHIVE" >&2
        log_event "ERROR" "Pembuatan checksum gagal: arsip tidak bisa dibaca: $ARCHIVE"
        return "$EXIT_SUMBER_TIDAK_BISA_DIBACA"
    fi

    # Memeriksa ketersediaan sha256sum
    if ! command -v sha256sum >/dev/null 2>&1; then
        echo "ERROR: Perintah sha256sum tidak tersedia." >&2
        log_event "ERROR" "Pembuatan checksum gagal: sha256sum tidak tersedia"
        return "$EXIT_PROSES_CHECKSUM_GAGAL"
    fi

    # Menghitung checksum dan memeriksa status proses
    if ! HASH_OUTPUT=$(sha256sum -- "$ARCHIVE"); then
        echo "ERROR: Proses pembuatan checksum gagal." >&2
        log_event "ERROR" "Proses pembuatan checksum gagal untuk $ARCHIVE"
        return "$EXIT_PROSES_CHECKSUM_GAGAL"
    fi

    HASH="${HASH_OUTPUT%% *}"

    # Memvalidasi hasil checksum
    if [[ ! "$HASH" =~ ^[[:xdigit:]]{64}$ ]]; then
        echo "ERROR: Hasil checksum tidak valid." >&2
        log_event "ERROR" "Hasil checksum tidak valid untuk $ARCHIVE"
        return "$EXIT_PROSES_CHECKSUM_GAGAL"
    fi

    # Memberi tahu jika checksum lama akan diperbarui
    if [ -e "$CHECKSUM_FILE" ]; then
        echo "INFO: File checksum sudah ada dan akan diperbarui."
        log_event "INFO" "Checksum lama akan diperbarui: $CHECKSUM_FILE"
    fi

    # Membuat file sementara di direktori yang sama
    if ! CHECKSUM_TMP=$(mktemp "${CHECKSUM_FILE}.tmp.XXXXXX"); then
        echo "ERROR: Gagal membuat file sementara checksum." >&2
        log_event "ERROR" "Gagal membuat file sementara checksum: $CHECKSUM_FILE"
        return "$EXIT_TUJUAN_TIDAK_BISA_DITULIS"
    fi

    # Menulis checksum ke file sementara
    if ! printf '%s\n' "$HASH" > "$CHECKSUM_TMP"; then
        echo "ERROR: Gagal menulis checksum ke file sementara." >&2
        rm -f -- "$CHECKSUM_TMP"
        log_event "ERROR" "Gagal menulis checksum: $CHECKSUM_FILE"
        return "$EXIT_TUJUAN_TIDAK_BISA_DITULIS"
    fi

    # Mengganti file checksum secara aman
    if ! mv -f -- "$CHECKSUM_TMP" "$CHECKSUM_FILE"; then
        echo "ERROR: Gagal mengganti file checksum." >&2
        rm -f -- "$CHECKSUM_TMP"
        log_event "ERROR" "Gagal mengganti file checksum: $CHECKSUM_FILE"
        return "$EXIT_TUJUAN_TIDAK_BISA_DITULIS"
    fi

    echo "Checksum berhasil dibuat."
    echo "Arsip     : $ARCHIVE"
    echo "Checksum  : $CHECKSUM_FILE"
    echo "SHA-256   : $HASH"

    log_event "SUCCESS" "Checksum berhasil dibuat untuk $ARCHIVE"

    return "$EXIT_OK"
}

# ==========================================
# FUNGSI MEMERIKSA CHECKSUM
# ==========================================
periksa_checksum() {
    local ARCHIVE="$1"
    local CHECKSUM_FILE="${ARCHIVE}.sha256"
    local EXPECTED_HASH
    local HASH_OUTPUT
    local ACTUAL_HASH

    # Memeriksa keberadaan arsip
    if [ ! -f "$ARCHIVE" ]; then
        echo "ERROR: Arsip backup tidak ditemukan: $ARCHIVE" >&2
        log_event "ERROR" "Verifikasi gagal: arsip tidak ditemukan: $ARCHIVE"
        return "$EXIT_SUMBER_TIDAK_ADA"
    fi

    # Memeriksa hak akses baca arsip
    if [ ! -r "$ARCHIVE" ]; then
        echo "ERROR: Arsip tidak bisa dibaca: $ARCHIVE" >&2
        log_event "ERROR" "Verifikasi gagal: arsip tidak bisa dibaca: $ARCHIVE"
        return "$EXIT_SUMBER_TIDAK_BISA_DIBACA"
    fi

    # Memeriksa keberadaan file checksum
    if [ ! -f "$CHECKSUM_FILE" ]; then
        echo "ERROR: File checksum tidak ditemukan: $CHECKSUM_FILE" >&2
        log_event "ERROR" "Verifikasi gagal: file checksum tidak ditemukan untuk $ARCHIVE"
        return "$EXIT_CHECKSUM_TIDAK_VALID"
    fi

    # Memeriksa hak akses file checksum
    if [ ! -r "$CHECKSUM_FILE" ]; then
        echo "ERROR: File checksum tidak bisa dibaca." >&2
        log_event "ERROR" "Verifikasi gagal: file checksum tidak bisa dibaca untuk $ARCHIVE"
        return "$EXIT_PROSES_CHECKSUM_GAGAL"
    fi

    # Memeriksa ketersediaan sha256sum
    if ! command -v sha256sum >/dev/null 2>&1; then
        echo "ERROR: Perintah sha256sum tidak tersedia." >&2
        log_event "ERROR" "Verifikasi gagal: sha256sum tidak tersedia"
        return "$EXIT_PROSES_CHECKSUM_GAGAL"
    fi

    # Membaca checksum yang tersimpan
    if ! IFS= read -r EXPECTED_HASH < "$CHECKSUM_FILE"; then
        echo "ERROR: Gagal membaca isi file checksum." >&2
        log_event "ERROR" "Gagal membaca file checksum: $CHECKSUM_FILE"
        return "$EXIT_PROSES_CHECKSUM_GAGAL"
    fi

    # Memvalidasi format checksum
    if [[ ! "$EXPECTED_HASH" =~ ^[[:xdigit:]]{64}$ ]]; then
        echo "ERROR: Format checksum tidak valid." >&2
        log_event "ERROR" "Format checksum tidak valid untuk $ARCHIVE"
        return "$EXIT_CHECKSUM_TIDAK_VALID"
    fi

    # Menghitung ulang checksum arsip
    if ! HASH_OUTPUT=$(sha256sum -- "$ARCHIVE"); then
        echo "ERROR: Proses pemeriksaan checksum gagal." >&2
        log_event "ERROR" "Proses checksum gagal untuk $ARCHIVE"
        return "$EXIT_PROSES_CHECKSUM_GAGAL"
    fi

    ACTUAL_HASH="${HASH_OUTPUT%% *}"

    # Memvalidasi hasil perhitungan checksum
    if [[ ! "$ACTUAL_HASH" =~ ^[[:xdigit:]]{64}$ ]]; then
        echo "ERROR: Hasil pemeriksaan checksum tidak valid." >&2
        log_event "ERROR" "Hasil pemeriksaan checksum tidak valid untuk $ARCHIVE"
        return "$EXIT_PROSES_CHECKSUM_GAGAL"
    fi

    echo "Memeriksa integritas arsip..."
    echo "Arsip: $ARCHIVE"

    # Membandingkan checksum
    if [ "$EXPECTED_HASH" = "$ACTUAL_HASH" ]; then
        echo "VALID: Arsip backup tidak mengalami perubahan."

        log_event "SUCCESS" "Verifikasi checksum berhasil: $ARCHIVE"

        return "$EXIT_OK"
    else
        echo "TIDAK VALID: Checksum berbeda!"
        echo "Arsip mungkin telah dimodifikasi atau rusak."

        log_event "ERROR" "Verifikasi checksum gagal: arsip berubah atau rusak: $ARCHIVE"

        return "$EXIT_CHECKSUM_TIDAK_VALID"
    fi
}

# ==========================================
# VALIDASI PARAMETER DAN MENU PENGGUNAAN
# ==========================================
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
