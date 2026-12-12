import '../models/content.dart';
import 'more_articles.dart';
import 'more_recipes.dart';

/// Data contoh untuk pengembangan. Jadwal dan profil tempat/dokter bersifat
/// rekaan; foto di [_img] diambil dari desain Figma dan memuat orang serta merek
/// asli. Sebelum rilis harus diganti data dan gambar yang berizin.
const _img = 'assets/images/konten';

const posyanduList = <Posyandu>[
  Posyandu(
    id: 'p1',
    image: '$_img/posyandu_merpati.jpg',
    name: 'Posyandu Merpati',
    address: 'Jl. Bojongloa Kidul No 8, Bandung',
    distanceKm: 2.5,
    carMin: 15,
    bikeMin: 5,
    walkMin: 25,
    rating: 4.5,
    openDays: 'Selasa - Rabu',
    hours: '08.00 - 11.00 WIB',
    agenda: [
      'Imunisasi gratis setiap hari selasa di awal bulan.',
      'Penimbangan dan pengukuran rutin setiap hari rabu.',
      'Penyuluhan kesehatan, penyuluhan tentang pola asuh balita, dan konseling, informasi, dan edukasi (KIE) pada remaja setiap hari rabu.',
    ],
  ),
  Posyandu(
    id: 'p2',
    name: 'Posyandu Anyer',
    address: 'Jl. Anyer No 12, Bandung',
    distanceKm: 3.0,
    carMin: 19,
    bikeMin: 6,
    walkMin: 35,
    rating: 4.2,
    openDays: 'Kamis',
    hours: '08.00 - 11.00 WIB',
    agenda: ['Penimbangan dan pengukuran rutin setiap hari kamis.'],
  ),
  Posyandu(
    id: 'p3',
    name: 'Posyandu Rumpun Bambu',
    address: 'Jl. Rumpun Bambu No 3, Bandung',
    distanceKm: 4.5,
    carMin: 25,
    bikeMin: 9,
    walkMin: 25,
    rating: 4.0,
    openDays: 'Senin',
    hours: '09.00 - 12.00 WIB',
    agenda: ['Imunisasi dan penimbangan setiap hari senin minggu kedua.'],
  ),
];

const doctorList = <Doctor>[
  Doctor(
    id: 'd1',
    name: 'Dr. Putri Mawar Airin',
    specialty: 'Spesialis Gizi',
    hospital: 'RS. Buah Hati Bandung',
    days: 'Senin',
    hours: '10.00 - 16.00 WIB',
    experienceYears: 9,
    rating: 4.7,
    profile:
        'Dr. Putri Mawar Airin adalah seorang dokter spesialis gizi yang berpraktik di Rumah Sakit Buah Hati Bandung. Beliau menamatkan pendidikan kedokteran khusus gizi di Universitas Padjajaran pada tahun 2015 lalu.',
  ),
  Doctor(
    id: 'd2',
    image: '$_img/dokter_ahmad.jpg',
    name: 'Dr. Ahmad Michel',
    specialty: 'Dokter Anak',
    hospital: 'RSUD Ananda',
    days: 'Selasa',
    hours: '10.00 - 16.00 WIB',
    experienceYears: 7,
    rating: 4.5,
    profile:
        'Dr. Ahmad Michel adalah dokter anak dengan fokus tumbuh kembang dan imunisasi anak.',
  ),
  Doctor(
    id: 'd3',
    name: 'Dr. Sinta Maharani',
    specialty: 'Dokter Anak',
    hospital: 'Puskesmas Regol',
    days: 'Selasa',
    hours: '10.00 - 16.00 WIB',
    experienceYears: 5,
    rating: 4.5,
    profile:
        'Dr. Sinta Maharani berpraktik di Puskesmas Regol dan melayani konsultasi gizi balita.',
  ),
];

/// Tulisan contoh buatan sendiri; belum ditinjau tenaga kesehatan.
final articleList = <Article>[
  Article(
    id: 'a1',
    image: '$_img/artikel_suplemen.jpg',
    title: 'Suplemen untuk Anak: Kapan Diperlukan?',
    author: 'Tim Gemas (contoh)',
    date: '11 Januari 2024',
    body: [
      'Makanan yang beragam adalah sumber gizi utama anak. Suplemen hanya melengkapi, bukan pengganti makanan.',
      'Sebagian anak memang membutuhkan tambahan tertentu, misalnya zat besi atau vitamin A sesuai program posyandu.',
      'Sebelum memberikan suplemen apa pun, tanyakan dulu ke dokter atau petugas kesehatan, termasuk takarannya.',
    ],
  ),
  Article(
    id: 'a2',
    image: '$_img/artikel_stadiometer.jpg',
    title: 'Cara Mengukur Tinggi Anak dengan Stadiometer',
    author: 'Tim Gemas (contoh)',
    date: '3 Februari 2024',
    body: [
      'Anak yang sudah bisa berdiri diukur tanpa alas kaki. Tumit, bokong, dan bahu menempel pada papan.',
      'Turunkan penunjuk perlahan sampai menyentuh puncak kepala, lalu baca angkanya dengan mata sejajar.',
      'Anak di bawah 2 tahun diukur telentang dengan alat pengukur panjang badan.',
    ],
  ),
  Article(
    id: 'a3',
    title: 'Mengenal Stunting dan Cara Mencegahnya Sejak Dini',
    author: 'Tim Gemas (contoh)',
    date: '20 Februari 2024',
    body: [
      'Stunting adalah kondisi gagal tumbuh pada anak akibat kekurangan gizi kronis, terutama dalam 1.000 hari pertama kehidupan.',
      'Pencegahan dimulai sejak kehamilan: pemeriksaan rutin, asupan gizi seimbang, ASI eksklusif 6 bulan, dan MPASI bergizi sesudahnya.',
    ],
  ),
  ...moreArticles,
];

const videoList = <VideoItem>[
  VideoItem(
    id: 'v1',
    image: '$_img/video_suami.jpg',
    title: 'Peran penting suami untuk ibu hamil',
    source: 'https://example.com/video/1',
    date: '15/02/2024',
    likes: 120,
    comments: 16,
  ),
  VideoItem(
    id: 'v2',
    image: '$_img/video_mpasi.jpg',
    title: 'Tips penyelang MPASI praktis',
    source: 'https://example.com/video/2',
    date: '10/02/2024',
    likes: 98,
    comments: 9,
  ),
  VideoItem(
    id: 'v3',
    image: '$_img/video_vitamin.jpg',
    title: '5 vitamin penting bagi ibu hamil',
    source: 'https://example.com/video/3',
    date: '05/01/2024',
    likes: 140,
    comments: 21,
  ),
];

final recipeList = <Recipe>[
  Recipe(
    id: 'r1',
    image: '$_img/resep_bubur_bayam.jpg',
    title: 'Resep MPASI Sederhana: Bubur Nasi dan Bayam',
    summary:
        'Bayam mengandung zat besi tinggi, sangat baik untuk mencegah anemia.',
    minutes: 60,
    minAgeMonths: 6,
    ingredients: [
      '3 sdm beras',
      '1 genggam bayam',
      '200 ml air',
      '1 sdt minyak zaitun',
    ],
    steps: [
      'Cuci beras, rebus dengan air hingga menjadi bubur.',
      'Masukkan bayam cincang, masak 5 menit.',
      'Haluskan, tambahkan minyak zaitun, sajikan hangat.',
    ],
  ),
  Recipe(
    id: 'r2',
    image: '$_img/resep_labu.jpg',
    title: 'Sup Labu Kuning: Resep Mudah Dapatkan Vitamin Lengkap',
    summary: 'Labu kuning mengandung Vitamin A, C, E dan mineral yang baik.',
    minutes: 35,
    minAgeMonths: 6,
    ingredients: [
      '300 g labu kuning kukus',
      '1 buah kentang ukuran sedang',
      '1/2 buah wortel',
      '100 g ayam',
      '100 ml susu UHT',
      '500 ml kaldu ayam',
      '1 batang daun bawang',
      '1 sdm tepung maizena',
      '1 sdm margarin',
      '1/2 buah bawang bombay',
      '2 siung bawang putih',
      'sejumput lada',
    ],
    steps: [
      'Potong besar kentang, wortel, dan ayam, lalu rebus sampai empuk (bisa juga dikukus bersama labunya).',
      'Bila sudah empuk, tiriskan lalu blender bersama labu kukus hingga lembut.',
      'Cincang bawang putih, bawang bombay, dan daun bawang.',
      'Panaskan margarin, tumis bawang putih dan bawang bombay.',
      'Masukkan susu dan kaldu. Setelah mendidih, masukkan labu yang sudah diblender, aduk dan beri lada. Masak hingga matang dan air menyusut.',
      'Larutkan tepung maizena dengan sedikit air, tuang ke panci, aduk cepat. Matikan kompor bila sup sudah mengental.',
    ],
    stepImages: [
      ['$_img/labu_langkah_1.jpg'],
      ['$_img/labu_langkah_2.jpg', '$_img/labu_langkah_3.jpg'],
      ['$_img/labu_langkah_4.jpg'],
      ['$_img/labu_langkah_5.jpg'],
      ['$_img/labu_langkah_6.jpg'],
      ['$_img/labu_langkah_7.jpg'],
    ],
  ),
  Recipe(
    id: 'r3',
    title: 'Pure Wortel Pertama: Resep Mudah',
    summary: 'Wortel mengandung Vitamin A yang tinggi, baik untuk mata.',
    minutes: 20,
    minAgeMonths: 6,
    ingredients: ['2 buah wortel', 'air secukupnya'],
    steps: [
      'Kupas dan potong wortel.',
      'Kukus 15 menit hingga lunak.',
      'Haluskan dengan sedikit air matang.',
    ],
  ),
  ...moreRecipes,
];

/// Katalog simulasi mengikuti desain; harga dan jumlah terjual hanya contoh.
const productList = <Product>[
  Product(
    id: 'pr1',
    image: '$_img/produk_blackmores.jpg',
    name: 'Blackmores Pregnancy & Breast-Feeding Gold 120 Kapsul',
    category: ProductCategory.hamil,
    price: 505000,
    strikePrice: 805000,
    description:
        'Suplemen untuk ibu hamil dan menyusui. Konsultasikan dengan dokter atau bidan sebelum mengonsumsi.',
    weightGram: 250,
    originCity: 'Bandung',
    sold: 98,
  ),
  Product(
    id: 'pr2',
    image: '$_img/produk_prenagen.jpg',
    name: 'Prenagen Mommy French Vanilla 180 g',
    category: ProductCategory.hamil,
    price: 41000,
    strikePrice: 55000,
    description: 'Susu untuk ibu hamil rasa vanila, kemasan 180 gram.',
    weightGram: 180,
    originCity: 'Jakarta Barat',
    sold: 134,
  ),
  Product(
    id: 'pr3',
    name: 'Pelukan Bantal Menyusui',
    category: ProductCategory.menyusui,
    price: 89000,
    strikePrice: 120000,
    description:
        'Bantal berbentuk U dengan sarung yang bisa dilepas dan dicuci.',
    weightGram: 600,
    originCity: 'Bandung',
    sold: 76,
  ),
  Product(
    id: 'pr4',
    name: 'AsiAman Kantong Penyimpan ASI isi 30',
    category: ProductCategory.menyusui,
    price: 35000,
    strikePrice: 45000,
    description: 'Kantong sekali pakai dengan kolom tanggal dan jumlah.',
    weightGram: 120,
    originCity: 'Surabaya',
    sold: 210,
  ),
  Product(
    id: 'pr5',
    image: '$_img/produk_pediasure.jpg',
    name: 'PediaSure Go Cokelat Formula UHT 4 x 110 ml',
    category: ProductCategory.mpasi,
    price: 40200,
    strikePrice: 45000,
    description:
        'Minuman formula siap minum untuk anak usia 1-10 tahun. Bukan untuk bayi; tanyakan ke dokter sebelum memberikan.',
    weightGram: 480,
    originCity: 'Yogyakarta',
    sold: 187,
  ),
  Product(
    id: 'pr6',
    image: '$_img/produk_promina.jpg',
    name: 'Promina Bubur Tim 8+ Salmon, 5 Box',
    category: ProductCategory.mpasi,
    price: 18400,
    strikePrice: 20000,
    description:
        'Bubur tim rasa salmon untuk usia 8 bulan ke atas. Berisi ikan.',
    weightGram: 500,
    originCity: 'Bandung',
    sold: 320,
  ),
];

const faqList = <(String, String)>[
  (
    'Apa arti status gizi di aplikasi?',
    'Status dihitung dari standar pertumbuhan WHO untuk usia 0-5 tahun. Ini skrining awal, bukan diagnosis. Bila ada status yang berisiko, periksakan ke posyandu atau dokter.',
  ),
  (
    'Bagaimana jadwal imunisasi ditentukan?',
    'Jadwal dibuat otomatis dari tanggal lahir anak. Jadwal di versi ini masih perlu diverifikasi, jadi ikuti anjuran dokter atau posyandu.',
  ),
  (
    'Siapa yang bisa melihat data anak saya?',
    'Pada versi ini data anak hanya disimpan di HP Anda dan tidak dikirim ke server. Menghapus aplikasi ikut menghapus datanya, jadi buat cadangan lewat Pengaturan. Pencarian suara memakai layanan pengenal suara di HP Anda, yang bisa memproses rekaman secara online.',
  ),
];
