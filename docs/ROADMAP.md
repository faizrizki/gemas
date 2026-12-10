# Roadmap Gemas

Acuan: `PRD_Gemas.pdf` dan `Gemas_Desain_UI.pdf`.

## Selesai (fase Fondasi, data lokal di HP)
- Onboarding, Profil Anak (tambah, ubah, hapus), Beranda, navigasi 4 tab
- Pengaturan: mode gelap, font lebih besar, FAQ, tentang, hapus semua data
- Status gizi WHO (BB/TB, TB/U, BB/U) dengan ambang Permenkes 2/2020

## Selesai (fase Pantau tumbuh)
- Pengukuran: tambah, ubah, hapus, riwayat; posisi ukur dan koreksi 0,7 cm
- Grafik WHO berat dan tinggi menurut usia (0-12, 0-24, 0-60 bulan)
- Jadwal imunisasi: konfirmasi satu per satu atau sekaligus, penanda terlewat

## Selesai (notifikasi)
- Pengingat imunisasi H-7 dan H-1 di HP, mati secara bawaan

## Berikutnya
1. **Akun:** Supabase (daftar, masuk, sinkronisasi, RLS)
2. **AR dan ChatBot**
3. **Konten dan layanan:** artikel, video, resep, posyandu, dokter, belanja

## Wajib sebelum rilis publik
- [ ] Verifikasi jadwal imunisasi ke dokumen asli IDAI 2024 dan Kemenkes
      (sumber saat ini hanya situs klinik; PCV, MR, polio, rotavirus berbeda
      antar sumber)
- [ ] Tenaga kesehatan meninjau status gizi, jadwal, dan teks edukasi
- [ ] Ganti data contoh (artikel, dokter, posyandu) dengan data asli berizin
- [ ] Pastikan syarat pemakaian data WHO Child Growth Standards
- [ ] Izin tim desain OryzaSativa untuk memakai desain, logo, dan ilustrasi
