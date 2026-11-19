#!/bin/bash
# validate.sh
# Kode exit didefinisikan di config/config.sh.

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/../config/config.sh"
source "$SCRIPT_DIR/report.sh"

pesan_ok() { echo "[OK] $1"; }

gagal() {
    local KODE="$1"
    local PESAN="$2"
    echo "[ERROR] $PESAN" >&2
    log_event "ERROR" "Validasi gagal: $PESAN"
    exit "$KODE"
}

if [ "$#" -eq 0 ]; then
    SUMBER="$DEFAULT_SOURCE"
    TUJUAN="$DEFAULT_DEST"
elif [ "$#" -eq 2 ]; then
    SUMBER="$1"
    TUJUAN="$2"
else
    gagal "$EXIT_PARAM_SALAH" "Jumlah parameter salah. Penggunaan: $0 [<sumber> <tujuan>]"
fi

if [ -z "$SUMBER" ] || [ -z "$TUJUAN" ]; then
    gagal "$EXIT_PARAM_SALAH" "Parameter sumber/tujuan tidak boleh kosong."
fi

if [ ! -e "$SUMBER" ]; then
    gagal "$EXIT_SUMBER_TIDAK_ADA" "Sumber '$SUMBER' tidak ditemukan."
fi

if [ ! -d "$SUMBER" ]; then
pesan_error "$EXIT_SUMBER_BUKAN_DIREKTORI" "Sumber '$SUMBER' bukan direktori."
exit "$EXIT_SUMBER_TIDAK_ADA"
fi

if [ ! -r "$SUMBER" ] || [ ! -x "$SUMBER" ]; then
    gagal "$EXIT_SUMBER_TIDAK_BISA_DIBACA" "Tidak ada hak akses baca pada sumber '$SUMBER'."
fi
pesan_ok "Sumber valid: $SUMBER"

if [ ! -e "$TUJUAN" ]; then
    gagal "$EXIT_TUJUAN_TIDAK_BISA_DITULIS" "Tujuan '$TUJUAN' tidak ditemukan."
fi

if [ ! -d "$TUJUAN" ]; then
    gagal "$EXIT_TUJUAN_TIDAK_BISA_DITULIS" "Tujuan '$TUJUAN' bukan direktori."
fi

if [ ! -w "$TUJUAN" ] || [ ! -x "$TUJUAN" ]; then
    gagal "$EXIT_TUJUAN_TIDAK_BISA_DITULIS" "Tujuan '$TUJUAN' tidak bisa ditulisi."
fi

SUMBER_ABS="$(cd "$SUMBER" && pwd)"
TUJUAN_ABS="$(cd "$TUJUAN" && pwd)"
case "$TUJUAN_ABS/" in
    "$SUMBER_ABS"/*)
        gagal "$EXIT_PARAM_SALAH" "Tujuan '$TUJUAN' berada di dalam sumber '$SUMBER'."
        ;;
esac
pesan_ok "Tujuan valid: $TUJUAN"

exit "$EXIT_OK"
