# Skenario Demo Arviana — Menu Utama

**Tujuan.** Memastikan `main.sh` menjalankan pilihan yang valid dan memungkinkan pengguna memilih kembali setelah masukan yang tidak valid.

**Kondisi awal.** Jalankan `bash main.sh` dari direktori proyek. Gunakan data uji di `tests/test-data/` dan pastikan `output/` dapat ditulisi.

| Skenario | Langkah uji | Hasil yang diharapkan | Hasil aktual demo |
| --- | --- | --- | --- |
| Positif | Pilih `1` (Backup Data). Setelah proses selesai, tekan Enter untuk kembali ke menu, lalu pilih `3` (Lihat Laporan Backup). | Program menampilkan pesan “Backup berhasil”. Laporan aktivitas memuat catatan keberhasilan untuk arsip yang baru dibuat. | Diisi setelah demo. |
| Negatif | Kembali ke menu, masukkan `9`, lalu tunggu menu tampil kembali. Pilih `4` untuk mengakhiri sesi. | Program menampilkan “Pilihan tidak valid. Silakan pilih 1-4.” karena `9` berada di luar pilihan menu. Setelah menu muncul kembali, pilihan `4` menutup program dan mengembalikan pengguna ke prompt terminal. | Diisi setelah demo. |
