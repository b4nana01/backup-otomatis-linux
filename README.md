# Sistem Otomasi Backup dan Pemulihan Data Linux

Project Akhir Mata Kuliah Sistem Operasi 5A.

## Deskripsi
Sistem ini dibuat untuk mengotomatisasi proses
backup dan pemulihan data pada Linux menggunakan
Shell Script.

## Fitur Utama
1. Validasi sumber dan tujuan backup.
2. Pembuatan arsip backup otomatis.
3. Verifikasi integritas menggunakan checksum.
4. Pemulihan data (restore).
5. Lock untuk mencegah proses bersamaan.
6. Logging aktivitas backup.
7. Pembuatan laporan backup.
8. Pengujian Docker menggunakan read-only bind mount.

## Cara Menjalankan

Dari terminal Ubuntu, masuk ke direktori proyek dan jalankan:

```bash
bash main.sh
```

| Menu | Fungsi |
| --- | --- |
| **1 — Backup Data** | Membuat arsip dari `tests/test-data` ke `output/`, memverifikasi checksum SHA-256, dan menulis ringkasan backup. |
| **2 — Restore Data** | Memulihkan arsip terbaru ke `restore-output/` setelah checksum lolos verifikasi. |
| **3 — Lihat Laporan Backup** | Menampilkan riwayat aktivitas dari `logs/backup.log`. |
| **4 — Keluar** | Menutup program dan kembali ke terminal. |

Setelah backup, baca ringkasan terakhir dari terminal:

```bash
cat output/laporan.txt
```

Ringkasan berisi nama arsip, waktu backup, dan hasil verifikasi.

## Struktur Folder

- main.sh : Program utama.
- scripts/ : Kumpulan Shell Script.
- config/ : File konfigurasi.
- tests/ : Data pengujian.
- output/ : Hasil backup dan laporan.
- logs/ : Catatan aktivitas sistem.
- evidence/ : Bukti pengujian anggota.

## Anggota Kelompok

1. Arviana
2. Kesya
3. Lituy
4. Eca
5. Nabilah
6. Latissya

## Teknologi
- Ubuntu Linux
- Bash Shell Script
- Git dan GitHub
- Docker
