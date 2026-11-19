#!/bin/bash
# validate.sh
# Exit status: 0 = valid, 1-4 = cek config/config.sh


SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/../config/config.sh"

pesan_error() { echo  "[ERROR] $1" >&2; }
pesan_ok() { echo "[OK] $1"; }

if [ "$#" -eq 0 ]; then
SUMBER="$DEFAULT_SOURCE"
TUJUAN="$DEFAULT_DEST"
elif [ "$#" -eq 2 ]; then
SUMBER="$1"
TUJUAN="$2"
else
pesan_error "Jumlah parameter salah. Penggunaan: $0 [<sumber> <tujuan>]"
exit "$EXIT_PARAM_SALAH"
fi


if [ -z "$SUMBER" ] || [ -z "$TUJUAN" ]; then
pesan_error "Parameter sumber/tujuan tidak boleh kosong."
exit "$EXIT_PARAM_SALAH"
fi
if [ ! -e "$SUMBER" ]; then
pesan_error "Sumber '$SUMBER' tidak ditemukan."
exit "$EXIT_SUMBER_TIDAK_ADA"
fi
if [ ! -d "$SUMBER" ]; then
pesan_error "$EXIT_SUMBER_BUKAN_DIREKTORI" "Sumber '$SUMBER' bukan direktori."
exit "$EXIT_SUMBER_TIDAK_ADA"
fi
if [ ! -r "$SUMBER" ] || [ ! -x "$SUMBER" ]; then
pesan_error "Tidak ada hak akses baca pada sumber '$SUMBER'."
exit "$EXIT_SUMBER_TIDAK_BISA_DIBACA"
fi
pesan_ok "Sumber valid: $SUMBER"


if [ -e "$TUJUAN" ]; then
	if [ ! -d "$TUJUAN" ]; then
	pesan_error "Tujuan '$TUJUAN' bukan direktori."
	exit "$EXIT_TUJUAN_TIDAK_BISA_DITULIS"
	fi

	if [ ! -w "$TUJUAN" ] || [ ! -x "$TUJUAN" ]; then
	pesan_error "Tujuan '$TUJUAN' tidak bisa ditulisi."
	exit "$EXIT_TUJUAN_TIDAK_BISA_DITULIS"
	fi
else
INDUK="$(dirname "$TUJUAN")"
if [ ! -d "$INDUK" ] || [ ! -w "$INDUK" ]; then
pesan_error "Tujuan '$TUJUAN' belum ada dan direktori induknya tidak bisa ditulisi."
exit "$EXIT_TUJUAN_TIDAK_BISA_DITULIS"
fi
fi
pesan_ok "Tujuan valid: $TUJUAN"

exit "$EXIT_OK"

