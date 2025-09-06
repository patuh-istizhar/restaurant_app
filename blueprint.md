# Ringkasan Proyek

Aplikasi ini adalah aplikasi penjelajah restoran yang memungkinkan pengguna untuk melihat daftar restoran, mencari restoran tertentu, melihat detail restoran, dan menandainya sebagai favorit. Aplikasi ini memiliki tema terang dan gelap, serta notifikasi pengingat harian.

# Desain dan Fitur

*   **Daftar Restoran:** Menampilkan daftar restoran dengan gambar, nama, lokasi, dan peringkat.
*   **Pencarian Restoran:** Memungkinkan pengguna untuk mencari restoran berdasarkan nama.
*   **Detail Restoran:** Menampilkan informasi rinci tentang restoran, termasuk gambar, alamat, kategori, menu (makanan dan minuman), dan ulasan pelanggan.
*   **Favorit:** Pengguna dapat menambahkan dan menghapus restoran dari daftar favorit mereka.
*   **Pengaturan:**
    *   **Tema:** Beralih antara mode terang dan gelap.
    *   **Notifikasi:** Mengaktifkan atau menonaktifkan pengingat harian pada jam 11:00 pagi.
*   **Animasi Hero:** Transisi animasi yang mulus saat beralih dari daftar restoran ke detail restoran.
*   **Penanganan Error:** Menampilkan pesan error yang informatif ketika terjadi masalah saat mengambil data.
*   **Desain Responsif:** Aplikasi ini dirancang untuk bekerja dengan baik di berbagai ukuran layar.

# Rencana Perubahan Saat Ini

**Masalah:** Aplikasi mengalami crash ketika kembali dari halaman detail restoran ke halaman daftar restoran. Hal ini disebabkan oleh duplikasi `tag` pada `Hero` widget selama transisi.

**Solusi:**

1.  **Mengidentifikasi `Hero` Widget:** Temukan `Hero` widget di `RestaurantCard` dan `RestaurantDetailScreen`.
2.  **Memodifikasi `tag`:** Ubah `tag` pada `Hero` widget di `RestaurantDetailScreen` untuk mencegah duplikasi selama transisi.
3.  **Verifikasi:** Pastikan animasi transisi tetap berfungsi dengan baik setelah perubahan.