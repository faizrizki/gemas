import '../models/content.dart';

/// Data contoh untuk pengembangan. Pada rilis, semua daftar ini dibaca dari
/// tabel Supabase (posyandu, doctors, articles, videos, mpasi_recipes,
/// products) lewat repository; lihat supabase/migrations.

const posyanduList = <Posyandu>[
  Posyandu(
    id: 'p1',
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

const articleList = <Article>[
  Article(
    id: 'a1',
    title: 'Manfaat Konsumsi Suplemen yang Perlu diketahui',
    author: 'dr. Allert Benedicto Ieuan Noya',
    date: '11 Januari 2022',
    body: [
      'Anda dapat mempertimbangkan konsumsi suplemen untuk menunjang kesehatan. Suplemen dapat membantu Anda memastikan telah terpenuhinya kebutuhan tubuh akan nutrien-nutrien penting yang diperlukan agar tubuh dapat berfungsi dengan baik.',
      'Yang perlu diingat, suplemen bukan ditujukan sebagai pengganti obat-obatan atau prosedur medis lain dalam mengobati maupun mencegah suatu penyakit. Suplemen juga bukan pengganti makanan sepenuhnya. Anda tetap perlu mengonsumsi berbagai macam makanan sehat untuk memenuhi kebutuhan Anda sehari-hari. Artinya, suplemen tampil untuk melengkapi atau menambah asupan makan Anda.',
      'Lebih Jauh Mengenai Suplemen',
      'Suplemen dapat merupakan produk-produk yang mengandung satu atau lebih nutrien vitamin, mineral, asam amino, atau bahan lain yang dapat menunjang kesehatan.',
    ],
  ),
  Article(
    id: 'a2',
    title: 'Cara Penggunaan Stadiometer Analog untuk Mengukur Tinggi Anak',
    author: 'Tim Gemas',
    date: '3 Februari 2024',
    body: [
      'Stadiometer adalah alat ukur tinggi badan yang akurat. Pastikan anak berdiri tegak tanpa alas kaki, tumit, bokong, dan bahu menempel pada papan.',
      'Gunakan tanda ukur yang ditekan perlahan ke kepala anak, lalu baca angka pada skala dengan mata sejajar.',
    ],
  ),
  Article(
    id: 'a3',
    title: 'Mengenal Stunting dan Cara Mencegahnya Sejak Dini',
    author: 'Tim Gemas',
    date: '20 Februari 2024',
    body: [
      'Stunting adalah kondisi gagal tumbuh pada anak akibat kekurangan gizi kronis, terutama dalam 1.000 hari pertama kehidupan.',
      'Pencegahan dimulai sejak kehamilan: pemeriksaan rutin, asupan gizi seimbang, ASI eksklusif 6 bulan, dan MPASI bergizi sesudahnya.',
    ],
  ),
];

const videoList = <VideoItem>[
  VideoItem(
    id: 'v1',
    title: 'Peran penting suami untuk ibu hamil',
    source: 'https://example.com/video/1',
    date: '15/02/2024',
    likes: 120,
    comments: 16,
  ),
  VideoItem(
    id: 'v2',
    title: 'Tips penyelang MPASI praktis',
    source: 'https://example.com/video/2',
    date: '10/02/2024',
    likes: 98,
    comments: 9,
  ),
  VideoItem(
    id: 'v3',
    title: '5 vitamin penting bagi ibu hamil',
    source: 'https://example.com/video/3',
    date: '05/01/2024',
    likes: 140,
    comments: 21,
  ),
];

const recipeList = <Recipe>[
  Recipe(
    id: 'r1',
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
    title: 'Sup Labu Kuning: Resep Mudah Dapatkan Vitamin Lengkap',
    summary: 'Labu kuning mengandung Vitamin A, C, E dan mineral yang baik.',
    minutes: 35,
    minAgeMonths: 6,
    ingredients: [
      '100 g labu kuning',
      '1 siung bawang putih',
      '150 ml kaldu ayam',
      'secukupnya keju parut',
    ],
    steps: [
      'Kukus labu kuning hingga empuk.',
      'Tumis bawang putih, tambahkan kaldu dan labu.',
      'Blender hingga halus, sajikan.',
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
];

const productList = <Product>[
  Product(
    id: 'pr1',
    name: 'Blackmores Pregnancy Supplement Feeding Gold',
    category: ProductCategory.hamil,
    price: 505000,
    strikePrice: 805000,
    description:
        'Suplemen untuk ibu hamil dan menyusui. Isi 120 kapsul. Konsultasikan dengan dokter sebelum mengonsumsi.',
    weightGram: 250,
    originCity: 'Jakarta Barat',
    sold: 98,
  ),
  Product(
    id: 'pr2',
    name: 'Prenagen Mommy Vanilla 180 Gr',
    category: ProductCategory.hamil,
    price: 41000,
    strikePrice: 55000,
    description:
        'Susu Ibu Hamil Usia Kandungan 3 bulan ke atas (Trimester 2 dan 3) Rasa Vanilla\nBerat : 180 gram\nKomposisi: Serat Inulin, Kalsium, Asam Folat, Fosfor, Magnesium, Vitamin D, Kolin, DHA, Omega 3,6,9, Zat Besi.',
    weightGram: 180,
    originCity: 'Jakarta Barat',
    sold: 134,
  ),
  Product(
    id: 'pr3',
    name: 'PediaSure Go Cokelat Formula UHT 4x110ml',
    category: ProductCategory.menyusui,
    price: 40200,
    strikePrice: 45000,
    description: 'Susu pertumbuhan anak usia 1-10 tahun, rasa cokelat.',
    weightGram: 480,
    originCity: 'Bandung',
    sold: 210,
  ),
  Product(
    id: 'pr4',
    name: '[5 Pcs] Promina Bubur Tim 8+ Salmon Box',
    category: ProductCategory.mpasi,
    price: 18400,
    strikePrice: 20000,
    description: 'Bubur tim bayi usia 8 bulan ke atas rasa salmon Norwegia.',
    weightGram: 100,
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
    'Pada versi ini data hanya disimpan di HP Anda dan tidak dikirim ke server. Menghapus aplikasi ikut menghapus datanya.',
  ),
];
