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

## Selesai (Edukasi dan Layanan, memakai data contoh)
- Cari (teks dan suara), artikel, resep, pembaca suara, simpanan
- Layanan, posyandu, dokter

## Selesai (persiapan uji coba)
- Logo vektor, cadangan dan pulihkan data, kebijakan privasi
- Panduan orang tua: `docs/UJI_COBA.md`

## Selesai (Belanja, simulasi)
- Katalog, detail, keranjang, checkout, riwayat pesanan (simulasi; produk dan foto mengikuti desain)

## Selesai (ChatBot offline)
- Asisten tanya jawab tanpa internet dari materi di aplikasi: 20 artikel, 11 resep, dan sekitar 40 topik jawaban; tanda bahaya diberi anjuran segera berobat; tidak memberi dosis obat

## Berikutnya
1. **Pengukuran AR** (ChatBot online sebagai tambahan, dengan cadangan offline, bila server dan peninjau kesehatan sudah ada)
2. **Akun (ditunda):** Supabase (daftar, masuk, sinkronisasi, RLS); akun wajib
3. **Belanja sungguhan** (mitra, pembayaran, server), video asli, peta, tombol bagikan

## Wajib sebelum rilis publik
- [ ] Verifikasi jadwal imunisasi ke dokumen asli IDAI 2024 dan Kemenkes
      (sumber saat ini hanya situs klinik; PCV, MR, polio, rotavirus berbeda
      antar sumber)
- [ ] Tenaga kesehatan meninjau status gizi, jadwal, dan teks edukasi
- [ ] Ganti data contoh (artikel, dokter, posyandu) dengan data asli berizin
- [ ] Pastikan syarat pemakaian data WHO Child Growth Standards
- [ ] Izin tim desain OryzaSativa untuk memakai desain, logo, dan ilustrasi
- [ ] Isi kontak resmi dan nama penanggung jawab di kebijakan privasi
- [ ] Hapus penanda "versi uji coba" setelah isi ditinjau
