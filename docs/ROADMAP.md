# Roadmap Gemas

Acuan: `PRD_Gemas.pdf` dan `Gemas_Desain_UI.pdf`.

## Selesai (fase Fondasi, data lokal di HP)
- Onboarding, Profil Anak (tambah, ubah, hapus), Beranda, navigasi 4 tab
- Pengaturan: mode gelap, font lebih besar, FAQ, tentang, hapus semua data
- Status gizi WHO (BB/TB, TB/U, BB/U) dengan ambang Permenkes 2/2020

## Berikutnya
1. **Pantau tumbuh:** tambah pengukuran, riwayat, grafik WHO, jadwal imunisasi
   dengan tombol konfirmasi, pengingat yang terlewat
2. **Akun:** Supabase (daftar, masuk, sinkronisasi, RLS)
3. **AR dan ChatBot**
4. **Konten dan layanan:** artikel, video, resep, posyandu, dokter, belanja

## Wajib sebelum rilis publik
- [ ] Verifikasi jadwal imunisasi ke dokumen asli IDAI 2024 dan Kemenkes
      (sumber saat ini hanya situs klinik; PCV, MR, polio, rotavirus berbeda
      antar sumber)
- [ ] Tenaga kesehatan meninjau status gizi, jadwal, dan teks edukasi
- [ ] Koreksi 0,7 cm untuk posisi ukur (telentang atau berdiri)
- [ ] Ganti data contoh (artikel, dokter, posyandu) dengan data asli berizin
- [ ] Pastikan syarat pemakaian data WHO Child Growth Standards
- [ ] Izin tim desain OryzaSativa untuk memakai desain, logo, dan ilustrasi
