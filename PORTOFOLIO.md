# Portofolio Individu Arviana

## Sistem Otomasi Backup dan Pemulihan Data Linux

Proyek Akhir Sistem Operasi 5A, Kelompok 3. Proyek ini menggunakan Bash untuk menjalankan pencadangan, memulihkan berkas dari arsip, dan menampilkan riwayat aktivitas melalui terminal Linux.

## Kontribusi saya

- Mengerjakan menu utama `main.sh` yang menghubungkan pilihan pengguna dengan modul backup, restore, dan laporan aktivitas.
- Menyusun skenario demo positif dan negatif untuk memeriksa alur menu.
- Menulis bagian program utama dan integrasi modul pada BAB IV serta menyusun kesimpulan pada BAB VII berdasarkan hasil pengujian kelompok.

## Skenario demo individu

| Uji | Langkah | Hasil yang diharapkan |
| --- | --- | --- |
| Positif | Jalankan `bash main.sh`, pilih `1` untuk backup, lalu pilih `3` untuk melihat laporan aktivitas. | Backup berhasil dan catatan untuk arsip yang baru dibuat tampil. |
| Negatif | Masukkan `9`. Setelah menu muncul kembali, pilih `4`. | Program menolak pilihan `9`, menampilkan kembali menu, dan dapat ditutup melalui pilihan `4`. |

Hasil aktual rekaman dapat dicatat di [skenario demo Arviana](evidence/arviana/skenario-menu.md).

## Referensi proyek

- [Repository utama kelompok](https://github.com/b4nana01/backup-otomatis-linux)
- [Versi repo utama yang menjadi dasar portofolio](https://github.com/b4nana01/backup-otomatis-linux/commit/fff0bd190b31e5053251a94027d8d6860f79ec3f)
- [PR #26 — Skenario demo menu utama](https://github.com/b4nana01/backup-otomatis-linux/pull/26)
