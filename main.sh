#!/bin/bash

# ==========================================
# SISTEM OTOMASI BACKUP DAN PEMULIHAN DATA
# PROJECT AKHIR SISTEM OPERASI 5A
# ==========================================

BASE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Memanggil file konfigurasi jika tersedia
if [ -f "$BASE_DIR/config/config.sh" ]; then
    source "$BASE_DIR/config/config.sh"
fi

# Fungsi untuk menampilkan garis
garis() {
    echo "=========================================="
}

# Fungsi untuk menampilkan menu utama
tampilkan_menu() {
    clear

    garis
    echo "       SISTEM BACKUP OTOMATIS LINUX"
    echo "=========================================="
    echo "  1. Backup Data"
    echo "  2. Restore Data"
    echo "  3. Lihat Laporan Backup"
    echo "  4. Keluar"
    garis
    echo
}

# Fungsi untuk backup
backup_data() {
    echo
    echo "===== MENU BACKUP DATA ====="

	if [ -s "$BASE_DIR/scripts/validate.sh" ] && \
   	[ -s "$BASE_DIR/scripts/backup.sh" ]; then

        bash "$BASE_DIR/scripts/validate.sh" || return
        bash "$BASE_DIR/scripts/backup.sh"

    else
        echo "Fitur backup belum tersedia."
        echo "Menunggu script dari anggota tim."
    fi

    echo
    read -rp "Tekan Enter untuk kembali ke menu..."
}

# Fungsi untuk restore
restore_data() {
    echo
    echo "===== MENU RESTORE DATA ====="

    if [ -s "$BASE_DIR/scripts/restore.sh" ]; then
        bash "$BASE_DIR/scripts/restore.sh"
    else
        echo "Fitur restore belum tersedia."
        echo "Menunggu script dari anggota tim."
    fi

    echo
    read -rp "Tekan Enter untuk kembali ke menu..."
}

# Fungsi untuk melihat laporan
lihat_laporan() {
    echo
    echo "===== LAPORAN BACKUP ====="

    if [ -s "$BASE_DIR/scripts/report.sh" ]; then
        bash "$BASE_DIR/scripts/report.sh"
    else
        echo "Laporan belum tersedia."
        echo "Menunggu script dari anggota tim."
    fi

    echo
    read -rp "Tekan Enter untuk kembali ke menu..."
}

# Program utama
while true
do
    tampilkan_menu

    read -rp "Pilih menu [1-4]: " pilihan

    case "$pilihan" in
        1)
            backup_data
            ;;
        2)
            restore_data
            ;;
        3)
            lihat_laporan
            ;;
        4)
            echo
            echo "Terima kasih telah menggunakan sistem backup."
            exit 0
            ;;
        *)
            echo
            echo "Pilihan tidak valid. Silakan pilih 1-4."
            sleep 2
            ;;
    esac
done
