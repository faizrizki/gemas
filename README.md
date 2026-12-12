# Gemas — Generasi Emas Anti Stunting

Aplikasi Android untuk membantu orang tua memantau tumbuh kembang anak: mencatat berat dan tinggi, melihat posisinya pada grafik WHO, mengingat jadwal imunisasi, dan membaca materi gizi.

## [⬇️ Unduh APK](https://github.com/faizrizki/gemas/releases/latest/download/gemas.apk)

**[Coba demo web](https://faizrizki.github.io/gemas/)** tanpa memasang apa pun. Demo berisi data contoh; pengingat notifikasi dan cadangan file hanya ada di aplikasi Android.

Android 8.0 ke atas · sekitar 56 MB · [semua rilis](https://github.com/faizrizki/gemas/releases)

> [!WARNING]
> **Ini versi uji coba, belum ditinjau tenaga kesehatan.** Jangan jadikan Gemas dasar keputusan kesehatan. Untuk status gizi dan jadwal imunisasi, ikuti Buku KIA, posyandu, atau dokter.
> Daftar posyandu, dokter, artikel, dan resep adalah data contoh. Belanja hanya simulasi: tidak ada barang yang dijual atau dikirim.

## Tampilan

Data pada gambar adalah data karangan.

| Beranda | Layanan | Edukasi |
| :---: | :---: | :---: |
| <img src="docs/screenshots/beranda.png" width="250" alt="Beranda"> | <img src="docs/screenshots/layanan.png" width="250" alt="Layanan"> | <img src="docs/screenshots/edukasi.png" width="250" alt="Edukasi"> |
| **Grafik Pertumbuhan** | **Imunisasi** | **Belanja (simulasi)** |
| <img src="docs/screenshots/grafik.png" width="250" alt="Grafik pertumbuhan"> | <img src="docs/screenshots/imunisasi.png" width="250" alt="Jadwal imunisasi"> | <img src="docs/screenshots/belanja.png" width="250" alt="Belanja"> |

## Cara memasang

1. Buka tautan **Unduh APK** di atas dari HP Android Anda.
2. Buka file `gemas.apk` yang terunduh.
3. Bila diminta, izinkan "Pasang aplikasi dari sumber ini". Setelah selesai, izin itu boleh dimatikan lagi.
4. Bila Play Protect memberi peringatan, itu karena aplikasi tidak berasal dari Play Store. Lanjutkan hanya bila file diunduh dari halaman ini.

Panduan mencoba aplikasi untuk orang tua: [docs/UJI_COBA.md](docs/UJI_COBA.md).

## Fitur

- **Profil anak**, bisa lebih dari satu.
- **Pantau pertumbuhan:** catat berat, tinggi, dan lingkar kepala; status gizi dan grafik memakai WHO Child Growth Standards (0–5 tahun) dengan kategori Permenkes No. 2 Tahun 2020. Aplikasi meminta konfirmasi bila tinggi yang diisi tidak wajar untuk usia anak.
- **Imunisasi:** jadwal menurut usia, tandai yang sudah diberikan, dan pengingat notifikasi.
- **Edukasi:** 20 artikel, 11 resep MPASI, pencarian teks atau suara, dibacakan, dan disimpan.
- **ChatBot (offline):** tanya jawab seputar MPASI, ASI, imunisasi, dan lainnya dari materi di aplikasi, tanpa internet. Bukan diagnosis dan tidak memberi dosis obat.
- **Layanan:** posyandu dan dokter (data contoh).
- **Belanja:** katalog, keranjang, checkout, dan riwayat pesanan (simulasi).
- **Aksesibilitas:** mode gelap dan huruf lebih besar.
- **Cadangkan dan pulihkan data** lewat file.

Belum tersedia: pengukuran AR, ChatBot online, akun dan sinkronisasi, peta, video asli, dan tombol bagikan. Rencananya ada di [docs/ROADMAP.md](docs/ROADMAP.md).

## Privasi

Data disimpan di HP Anda saja. Aplikasi Android tidak meminta izin internet, tidak memuat iklan, dan tidak memakai pelacak. Selengkapnya: [Kebijakan Privasi](docs/KEBIJAKAN_PRIVASI.md).

## Untuk pengembang

Dibuat dengan Flutter (Dart SDK 3.8 ke atas), Riverpod, go_router, fl_chart, dan shared_preferences.

```bash
flutter pub get
flutter analyze
flutter test
flutter run              # HP atau emulator Android (aktifkan USB debugging)
flutter run -d chrome    # demo web, terisi data contoh
```

### Membuat APK rilis

```bash
flutter build apk --release
# hasil: build/app/outputs/flutter-apk/app-release.apk
```

Untuk menandatangani dengan kunci sendiri, salin `android/key.properties.example` menjadi `android/key.properties` lalu isi. Tanpa file itu, APK ditandatangani dengan kunci debug: bisa dicoba di HP, tetapi tidak bisa memperbarui APK resmi. Jangan commit `key.properties` atau file keystore. Untuk Play Store, lihat [docs/RILIS_PLAYSTORE.md](docs/RILIS_PLAYSTORE.md).

### Susunan kode

| Folder | Isi |
| --- | --- |
| `lib/core` | Tema, format teks, validasi isian |
| `lib/data` | Model, penyimpanan, perhitungan WHO, jadwal imunisasi, data contoh |
| `lib/features` | Layar, satu folder per fitur |
| `assets` | Gambar, ikon, dan font |
| `test` | Tes unit dan widget |

### Alur Git

Cabang `main` berisi versi yang sudah diterima. Fitur dikerjakan di cabang sendiri lalu digabung lewat pull request.

## Kredit dan hak pakai

- Desain dan logo: tim OryzaSativa, Universitas Telkom.
- Standar pertumbuhan: [WHO Child Growth Standards](https://www.who.int/tools/child-growth-standards).
- Jadwal imunisasi disusun dengan mengacu pada rekomendasi IDAI 2024 dan **belum diverifikasi**.
- Font Poppins, Open Sans, dan Atkinson Hyperlegible memakai SIL Open Font License (lihat `assets/fonts`).

Repositori ini belum memiliki lisensi pemakaian ulang. Desain, foto, serta nama dan merek produk adalah milik pemegang haknya masing-masing; pencantumannya bukan berarti ada kerja sama atau dukungan dari mereka.
