# Persiapan rilis Play Store

## Sudah disiapkan di proyek
- `applicationId` `id.oryzasativa.gemas` (permanen setelah unggahan pertama)
- `minSdk` 26 (Android 8.0), `targetSdk` 36
- Nama "Gemas", ikon launcher (termasuk adaptive icon), `store/icon-512.png`
- Penandatanganan rilis lewat `android/key.properties`
- Build `.aab`, tanpa izin sensitif, cadangan otomatis Android dimatikan

## Saat siap rilis
1. Buat kunci upload (sekali saja), simpan beserta sandinya di tempat aman:
   `keytool -genkey -v -keystore gemas-upload.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload`
2. Salin `android/key.properties.example` menjadi `android/key.properties`, isi.
3. Naikkan `version` di `pubspec.yaml` (angka setelah `+` harus selalu naik).
4. `flutter build appbundle --release`, hasilnya di
   `build/app/outputs/bundle/release/app-release.aab`.

## Yang dibutuhkan di Play Console
- Akun developer (berbayar sekali). Akun **pribadi** baru wajib uji tertutup
  minimal 12 penguji selama 14 hari berturut-turut sebelum produksi.
- Kebijakan privasi di URL publik dan bisa dibuka dari dalam aplikasi
- Form Data Safety dan deklarasi aplikasi kesehatan
- Rating konten, target audiens (orang tua, bukan anak)
- Deskripsi, tangkapan layar, feature graphic 1024x500
- Setelah ada akun pengguna: hapus akun di dalam aplikasi **dan** lewat web

Cek ulang aturan di halaman resmi saat akan rilis, karena sering berubah:
- https://support.google.com/googleplay/android-developer/answer/11926878
- https://support.google.com/googleplay/android-developer/answer/14151465
- https://support.google.com/googleplay/android-developer/answer/13327111
