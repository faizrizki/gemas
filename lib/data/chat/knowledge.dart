/// Materi ChatBot offline. Jawaban ditulis ringkas dan konservatif: tanpa dosis
/// obat atau suplemen, dan belum ditinjau tenaga kesehatan.
class KnowledgeEntry {
  const KnowledgeEntry({
    required this.id,
    required this.triggers,
    required this.answer,
    this.links = const [],
    this.urgent = false,
    this.ageNote,
  });

  final String id;

  /// Pemicu. Tiap kata pemicu dicocokkan dengan awalan kata pada pertanyaan;
  /// akhiran `$` berarti kata harus persis sama. Beberapa kata dalam satu pemicu
  /// harus muncul semuanya (urutan bebas).
  final List<String> triggers;
  final String answer;

  /// Pasangan (label, rute), mis. ('Artikel ASI eksklusif', '/artikel/a4').
  final List<(String, String)> links;

  /// Jawaban selalu diawali anjuran segera ke layanan kesehatan.
  final bool urgent;

  /// Catatan tambahan yang hanya ditampilkan bila anak berusia di bawah
  /// 3 bulan.
  final String? ageNote;
}

const emergencyPrefix =
    'Ini bisa jadi tanda bahaya. Segera bawa anak ke IGD atau fasilitas '
    'kesehatan terdekat, atau hubungi 112. Jangan menunggu.';

/// Tanda bahaya: diperiksa lebih dulu dan menambahkan anjuran segera berobat.
const redFlagTriggers = <String>[
  'kejang',
  'step\$',
  'tidak sadar',
  'pingsan',
  'sesak',
  'sulit napas',
  'susah napas',
  'bibir biru',
  'membiru',
  'berdarah',
  'muntah darah',
  'bab darah',
  'tinja darah',
  'lemas sekali',
  'tidak mau minum',
  'tidak bisa minum',
  'tersedak',
  'keracunan',
  'tertelan',
];

const knowledge = <KnowledgeEntry>[
  KnowledgeEntry(
    id: 'sapa',
    triggers: [
      'halo',
      'hai',
      'hallo',
      'selamat pagi',
      'selamat siang',
      'selamat sore',
      'selamat malam',
      'assalamualaikum',
    ],
    answer:
        'Halo Bunda! Saya Asisten Gemas. Tanyakan seputar MPASI, ASI, gizi, '
        'imunisasi, posyandu, atau cara memakai aplikasi ini.',
  ),
  KnowledgeEntry(
    id: 'terima_kasih',
    triggers: ['terima kasih', 'makasih', 'thanks', 'terimakasih'],
    answer: 'Sama-sama, Bunda. Kalau ada pertanyaan lain, silakan tanya lagi.',
  ),
  KnowledgeEntry(
    id: 'kemampuan',
    triggers: [
      'kamu siapa',
      'anda siapa',
      'bisa apa',
      'fitur chatbot',
      'apa itu gemas',
    ],
    answer:
        'Saya asisten otomatis di aplikasi Gemas. Jawaban saya diambil dari '
        'materi di aplikasi (artikel dan resep), tanpa internet. Saya bukan '
        'dokter dan tidak memberi diagnosis. Untuk keluhan, tanyakan ke '
        'tenaga kesehatan.',
  ),
  KnowledgeEntry(
    id: 'stunting',
    triggers: ['stunting', 'kerdil', 'apa itu stunting', 'cegah stunting'],
    answer:
        'Stunting adalah kondisi anak terlalu pendek untuk usianya karena '
        'kekurangan gizi dalam waktu lama, terutama pada 1.000 hari pertama '
        'kehidupan. Pencegahannya: gizi ibu hamil yang baik, ASI eksklusif '
        '6 bulan, MPASI bergizi dengan protein hewani, imunisasi, kebersihan, '
        'dan rutin menimbang serta mengukur anak di posyandu.',
    links: [
      ('Artikel 1.000 HPK', '/artikel/a5'),
      ('Artikel membaca grafik', '/artikel/a15'),
    ],
  ),
  KnowledgeEntry(
    id: 'hpk',
    triggers: ['1000 hpk', 'seribu hari', 'hpk', 'hari pertama kehidupan'],
    answer:
        '1.000 Hari Pertama Kehidupan dihitung sejak masa kehamilan sampai '
        'anak berusia 2 tahun. Masa ini sangat menentukan pertumbuhan dan '
        'perkembangan otak, sehingga gizi dan perawatan di periode ini '
        'penting sekali.',
    links: [('Artikel 1.000 HPK', '/artikel/a5')],
  ),
  KnowledgeEntry(
    id: 'asi',
    triggers: [
      'asi eksklusif',
      'asi saja',
      'menyusui bayi',
      'cara menyusui',
      'perlekatan',
    ],
    answer:
        'ASI eksklusif berarti bayi hanya diberi ASI sampai usia 6 bulan, '
        'tanpa makanan atau minuman lain, termasuk air putih. Susui sesuai '
        'keinginan bayi, siang dan malam. Perlekatan yang baik membantu bayi '
        'minum dengan efektif dan mengurangi nyeri pada ibu.',
    links: [('Artikel ASI eksklusif', '/artikel/a4')],
  ),
  KnowledgeEntry(
    id: 'asi_sedikit',
    triggers: [
      'asi sedikit',
      'asi tidak keluar',
      'asi kurang',
      'asi seret',
      'asi tidak lancar',
    ],
    answer:
        'ASI sering terasa sedikit padahal cukup. Tanda cukup: bayi sering '
        'buang air kecil, tampak puas setelah menyusu, dan berat badannya '
        'naik. Susui lebih sering, pastikan perlekatan benar, dan ibu cukup '
        'makan, minum, dan istirahat. Jika ragu, konsultasikan ke bidan atau '
        'konselor menyusui.',
    links: [('Artikel ASI eksklusif', '/artikel/a4')],
  ),
  KnowledgeEntry(
    id: 'mpasi_mulai',
    triggers: [
      'kapan mpasi',
      'mulai mpasi',
      'mpasi umur',
      'mpasi usia',
      'makanan pendamping',
      'mpasi pertama',
    ],
    answer:
        'MPASI dimulai saat bayi berusia 6 bulan, dengan melihat tanda siap: '
        'bisa duduk dengan sedikit bantuan, mengontrol kepala, tertarik pada '
        'makanan, dan refleks mendorong lidah mulai berkurang. ASI tetap '
        'diteruskan.',
    links: [
      ('Artikel kapan mulai MPASI', '/artikel/a6'),
      ('Ide menu MPASI', '/edukasi'),
    ],
  ),
  KnowledgeEntry(
    id: 'mpasi_tekstur',
    triggers: [
      'tekstur mpasi',
      'berapa kali makan',
      'porsi mpasi',
      'frekuensi mpasi',
      'jadwal makan',
      'finger food',
    ],
    answer:
        'Secara umum: 6 bulan mulai dari bubur halus dengan frekuensi sedikit '
        'dan bertahap bertambah; 7-8 bulan makanan lebih kental dan lumat; '
        '9-11 bulan makanan cincang dan finger food; 12 bulan ke atas '
        'makanan keluarga yang dipotong sesuai. Tambah porsi dan frekuensi '
        'perlahan sesuai nafsu makan anak.',
    links: [('Artikel tekstur dan frekuensi', '/artikel/a7')],
  ),
  KnowledgeEntry(
    id: 'protein_hewani',
    triggers: ['protein hewani', 'telur', 'hati ayam', 'daging', 'ikan'],
    answer:
        'Protein hewani (telur, ikan, ayam, daging, hati) kaya zat besi, seng, '
        'dan protein berkualitas yang penting untuk tumbuh kembang. Berikan '
        'di setiap kali makan utama bila memungkinkan, dan pastikan matang '
        'sempurna dan bebas duri.',
    links: [
      ('Artikel protein hewani', '/artikel/a8'),
      ('Ide menu MPASI', '/edukasi'),
    ],
  ),
  KnowledgeEntry(
    id: 'susah_makan',
    triggers: [
      'susah makan',
      'tidak mau makan',
      'gtm',
      'gerakan tutup mulut',
      'menolak makan',
      'picky',
      'pilih pilih makanan',
    ],
    answer:
        'Anak menolak makan itu umum. Coba: jadwal makan teratur tanpa '
        'camilan berlebihan, suasana santai tanpa gawai, tawarkan makanan '
        'baru berulang kali (bisa sampai belasan kali), variasikan bentuk '
        'dan warna, dan jangan memaksa. Jika berat badan tidak naik atau '
        'anak tampak lemas, periksakan ke tenaga kesehatan.',
    links: [('Artikel anak susah makan', '/artikel/a9')],
  ),
  KnowledgeEntry(
    id: 'anemia',
    triggers: ['anemia', 'zat besi', 'kurang darah', 'pucat'],
    answer:
        'Zat besi penting untuk darah dan perkembangan otak. Sumber terbaik: '
        'hati ayam, daging merah, ikan, dan telur; sayuran hijau dan '
        'kacang-kacangan juga membantu, apalagi bersama sumber vitamin C. '
        'Anak yang tampak pucat dan lesu perlu diperiksa tenaga kesehatan. '
        'Gemas tidak memberi dosis suplemen.',
    links: [('Artikel zat besi dan anemia', '/artikel/a10')],
  ),
  KnowledgeEntry(
    id: 'vitamin_a',
    triggers: ['vitamin a', 'kapsul vitamin', 'bulan vitamin'],
    answer:
        'Kapsul vitamin A biasanya dibagikan gratis di posyandu pada bulan '
        'Februari dan Agustus untuk anak 6-59 bulan. Datanglah ke posyandu '
        'dan tanyakan ke kader atau bidan; jangan memberi sendiri tanpa '
        'anjuran.',
    links: [
      ('Posyandu terdekat', '/posyandu'),
      ('Artikel posyandu', '/artikel/a19'),
    ],
  ),
  KnowledgeEntry(
    id: 'diare',
    triggers: [
      'diare',
      'mencret',
      'bab cair',
      'buang air besar cair',
      'berak cair',
    ],
    answer:
        'Saat diare, anak kehilangan banyak cairan. Teruskan ASI dan makanan, '
        'berikan cairan lebih sering, dan perhatikan tanda dehidrasi (mulut '
        'kering, jarang buang air kecil, menangis tanpa air mata, sangat '
        'lemas). Segera ke fasilitas kesehatan bila ada tanda dehidrasi, '
        'diare lebih dari beberapa hari, atau anak masih bayi kecil. Tanyakan '
        'ke tenaga kesehatan soal cairan oralit yang sesuai.',
    links: [('Artikel diare', '/artikel/a11')],
  ),
  KnowledgeEntry(
    id: 'demam',
    triggers: ['demam', 'panas', 'badan hangat', 'suhu tinggi'],
    answer:
        'Demam adalah respons tubuh terhadap infeksi. Pakaikan baju tipis, '
        'cukupi cairan, dan istirahat. Segera ke fasilitas kesehatan bila '
        'anak sangat lemas, kejang, demam lebih dari 2-3 hari, sulit '
        'bernapas, atau menolak minum. Gemas tidak memberi dosis obat; '
        'tanyakan ke dokter atau apoteker.',
    links: [
      ('Artikel demam', '/artikel/a12'),
      ('Tanda bahaya', '/artikel/a20'),
    ],
    ageNote:
        'Untuk bayi di bawah 3 bulan, demam perlu segera diperiksa dokter.',
  ),
  KnowledgeEntry(
    id: 'batuk_pilek',
    triggers: ['batuk', 'pilek', 'hidung tersumbat', 'flu\$'],
    answer:
        'Batuk pilek ringan biasanya sembuh sendiri. Beri cukup cairan, '
        'teruskan ASI dan makanan, jaga hidung tetap bersih, dan hindari '
        'asap rokok. Periksakan bila napas cepat atau berbunyi, batuk lebih '
        'dari 2 minggu, demam tinggi, atau anak tampak sangat lemas.',
    links: [('Tanda bahaya', '/artikel/a20')],
  ),
  KnowledgeEntry(
    id: 'sembelit',
    triggers: ['sembelit', 'susah bab', 'konstipasi', 'bab keras', 'tidak bab'],
    answer:
        'Untuk sembelit, pastikan cairan cukup dan beri makanan berserat '
        '(buah dan sayur) serta aktivitas bergerak. Konsultasikan ke tenaga '
        'kesehatan bila BAB sangat nyeri, berdarah, atau perut membuncit '
        'dan anak muntah.',
  ),
  KnowledgeEntry(
    id: 'muntah',
    triggers: ['muntah', 'gumoh'],
    answer:
        'Gumoh sedikit setelah menyusu pada bayi biasa terjadi. Muntah '
        'berulang perlu diwaspadai: beri cairan sedikit-sedikit tapi sering, '
        'dan segera ke fasilitas kesehatan bila muntah hijau, berdarah, '
        'disertai demam tinggi, lemas, atau tanda dehidrasi.',
    links: [('Tanda bahaya', '/artikel/a20')],
  ),
  KnowledgeEntry(
    id: 'alergi',
    triggers: ['alergi', 'gatal', 'ruam', 'biduran', 'bentol'],
    answer:
        'Kenalkan makanan baru satu per satu dengan jeda beberapa hari agar '
        'mudah mengenali reaksi. Tanda alergi: ruam, bibir atau wajah '
        'bengkak, muntah, atau diare setelah makan. Hentikan makanan '
        'tersebut dan konsultasikan ke dokter. Bila ada sesak napas atau '
        'bengkak di wajah, segera ke IGD.',
    links: [('Makanan yang dihindari', '/artikel/a16')],
  ),
  KnowledgeEntry(
    id: 'tersedak',
    triggers: ['tersedak', 'kemasukan', 'tertelan'],
    answer:
        'Jika anak tersedak dan tidak bisa bernapas atau bersuara, ini '
        'darurat: minta bantuan dan hubungi 112. Untuk pencegahan: anak '
        'selalu duduk saat makan dan diawasi, potong makanan kecil dan '
        'lunak, serta hindari kacang utuh, anggur utuh, dan permen keras.',
    links: [('Makanan yang dihindari', '/artikel/a16')],
  ),
  KnowledgeEntry(
    id: 'makanan_hindari',
    triggers: [
      'makanan dihindari',
      'pantangan',
      'tidak boleh dimakan',
      'madu',
      'garam',
      'gula',
      'larangan makan',
    ],
    answer:
        'Hindari: madu untuk bayi di bawah 1 tahun, susu sapi sebagai minuman '
        'utama sebelum 1 tahun, tambahan gula dan garam berlebihan, '
        'makanan kemasan manis, minuman bersoda, dan makanan yang berisiko '
        'tersedak (kacang utuh, anggur utuh). Makanan hewani harus matang '
        'sempurna.',
    links: [('Artikel makanan yang dihindari', '/artikel/a16')],
  ),
  KnowledgeEntry(
    id: 'cuci_tangan',
    triggers: [
      'cuci tangan',
      'sanitasi',
      'air bersih',
      'jamban',
      'bersih bersih',
      'higiene',
      'kebersihan',
    ],
    answer:
        'Cuci tangan dengan sabun sebelum menyiapkan makanan, sebelum '
        'menyuapi anak, setelah BAB atau mengganti popok, dan setelah '
        'bermain di luar. Gunakan air bersih, jaga alat makan tetap bersih, '
        'dan buang tinja pada jamban. Ini mengurangi diare yang dapat '
        'menghambat pertumbuhan.',
    links: [('Artikel cuci tangan dan sanitasi', '/artikel/a13')],
  ),
  KnowledgeEntry(
    id: 'hamil_gizi',
    triggers: [
      'ibu hamil',
      'hamil makan',
      'gizi hamil',
      'tablet tambah darah',
      'ttd',
      'lila',
      'kehamilan',
    ],
    answer:
        'Selama hamil, makan beragam dengan protein hewani, sayur, dan buah, '
        'serta minum tablet tambah darah sesuai anjuran bidan (umumnya '
        'minimal 90 tablet selama kehamilan). Periksa kehamilan secara '
        'rutin. LiLA kurang dari 23,5 cm menandakan risiko kurang energi '
        'kronis dan perlu dikonsultasikan ke bidan.',
    links: [('Artikel gizi ibu hamil', '/artikel/a14')],
  ),
  KnowledgeEntry(
    id: 'hamil_bahaya',
    triggers: [
      'hamil perdarahan',
      'hamil bengkak',
      'hamil pusing',
      'hamil kontraksi',
      'hamil air ketuban',
      'hamil gerak janin',
    ],
    answer:
        'Tanda bahaya kehamilan: perdarahan, sakit kepala hebat, bengkak di '
        'wajah atau tangan, pandangan kabur, gerak janin berkurang, atau '
        'keluar air ketuban. Segera ke bidan atau fasilitas kesehatan.',
    links: [('Tanda bahaya', '/artikel/a20')],
    urgent: true,
  ),
  KnowledgeEntry(
    id: 'menyusui_ibu',
    triggers: ['ibu menyusui', 'makan saat menyusui', 'busui'],
    answer:
        'Ibu menyusui memerlukan tambahan energi dan cairan. Makan '
        'beragam dengan protein, sayur, dan buah, minum cukup, dan '
        'istirahat. Tidak ada makanan yang wajib dihindari kecuali bila '
        'bayi menunjukkan reaksi tertentu; tanyakan ke tenaga kesehatan.',
    links: [('Artikel ASI eksklusif', '/artikel/a4')],
  ),
  KnowledgeEntry(
    id: 'grafik',
    triggers: [
      'grafik',
      'kurva',
      'z score',
      'zscore',
      'sd\$',
      'membaca grafik',
      'garis grafik',
    ],
    answer:
        'Grafik pertumbuhan membandingkan tinggi dan berat anak dengan '
        'standar WHO untuk usia dan jenis kelamin. Yang penting adalah arah '
        'garis: anak dengan pertumbuhan stabil mengikuti kurvanya. Titik di '
        'bawah -2 SD perlu diperiksa tenaga kesehatan. Aplikasi ini hanya '
        'skrining, bukan diagnosis.',
    links: [('Artikel membaca grafik', '/artikel/a15')],
  ),
  KnowledgeEntry(
    id: 'bb_tidak_naik',
    triggers: [
      'berat badan tidak naik',
      'bb tidak naik',
      'berat badan turun',
      'kurus',
      'bb kurang',
      'gizi kurang',
    ],
    answer:
        'Berat badan yang tidak naik atau turun perlu perhatian. Pastikan '
        'MPASI cukup porsi dan mengandung protein hewani, tambahkan '
        'makanan padat energi (misalnya alpukat atau minyak), dan periksa '
        'apakah anak sedang sakit. Bawa ke posyandu atau puskesmas untuk '
        'penilaian.',
    links: [('Posyandu terdekat', '/posyandu'), ('Ide menu MPASI', '/edukasi')],
  ),
  KnowledgeEntry(
    id: 'anak_pendek',
    triggers: [
      'anak pendek',
      'tinggi badan kurang',
      'tinggi tidak naik',
      'pendek',
    ],
    answer:
        'Tinggi badan dinilai dengan membandingkan usia dan tinggi anak pada '
        'standar WHO. Jika tinggi di bawah -2 SD, anak berisiko stunting dan '
        'perlu pemeriksaan di puskesmas. Perbaiki asupan protein hewani, '
        'jaga kebersihan, dan ukur secara rutin.',
    links: [('Artikel membaca grafik', '/artikel/a15')],
  ),
  KnowledgeEntry(
    id: 'ukur',
    triggers: [
      'cara mengukur',
      'ukur tinggi',
      'ukur panjang',
      'cara menimbang',
      'ukur anak',
      'mengukur badan',
    ],
    answer:
        'Anak di bawah 2 tahun diukur berbaring (panjang badan); 2 tahun ke '
        'atas diukur berdiri (tinggi badan). Lepas sepatu dan topi, pastikan '
        'posisi lurus. Untuk hasil terbaik, ukur di posyandu. Di Gemas, '
        'buka profil anak lalu tambahkan data pertumbuhan.',
    links: [('Posyandu terdekat', '/posyandu')],
  ),
  KnowledgeEntry(
    id: 'imunisasi',
    triggers: ['imunisasi', 'vaksin', 'jadwal imunisasi', 'imunisasi dasar'],
    answer:
        'Imunisasi dasar lengkap melindungi dari penyakit berbahaya. '
        'Jadwal dan jenisnya mengikuti buku KIA dan anjuran bidan atau '
        'dokter. Imunisasi dasar gratis tersedia di posyandu dan puskesmas.',
    links: [
      ('Artikel imunisasi dasar', '/artikel/a18'),
      ('Posyandu terdekat', '/posyandu'),
    ],
  ),
  KnowledgeEntry(
    id: 'imunisasi_efek',
    triggers: [
      'efek imunisasi',
      'demam setelah imunisasi',
      'bengkak bekas suntik',
      'kipi',
    ],
    answer:
        'Demam ringan atau bengkak di bekas suntikan setelah imunisasi bisa '
        'terjadi dan umumnya hilang dalam beberapa hari. Pantau anak. Bila '
        'demam tinggi, rewel terus-menerus, atau ada reaksi berat, '
        'hubungi tenaga kesehatan.',
    links: [('Artikel imunisasi dasar', '/artikel/a18')],
  ),
  KnowledgeEntry(
    id: 'posyandu',
    triggers: [
      'posyandu',
      'puskesmas',
      'bidan',
      'kader',
      'tempat periksa',
      'jadwal posyandu',
    ],
    answer:
        'Posyandu menyediakan penimbangan, pengukuran, imunisasi, dan '
        'konsultasi gizi. Datang setiap bulan agar pertumbuhan anak terpantau. '
        'Buka daftar posyandu di aplikasi untuk melihat lokasi.',
    links: [
      ('Posyandu terdekat', '/posyandu'),
      ('Artikel posyandu', '/artikel/a19'),
    ],
  ),
  KnowledgeEntry(
    id: 'stimulasi',
    triggers: [
      'stimulasi',
      'perkembangan anak',
      'belum bicara',
      'belum jalan',
      'bermain',
      'tengkurap',
      'bicara',
    ],
    answer:
        'Stimulasi lewat interaksi sehari-hari: mengajak bicara, bernyanyi, '
        'membacakan buku, dan bermain sesuai usia. Setiap anak berkembang '
        'dengan kecepatan berbeda. Jika anak tampak jauh tertinggal '
        'dibanding anak seusianya, konsultasikan ke tenaga kesehatan.',
    links: [('Artikel stimulasi', '/artikel/a17')],
  ),
  KnowledgeEntry(
    id: 'tanda_bahaya',
    triggers: [
      'tanda bahaya',
      'kapan ke dokter',
      'kapan harus ke dokter',
      'kapan ke rumah sakit',
      'darurat',
    ],
    answer:
        'Segera ke fasilitas kesehatan bila anak: kejang, sesak atau napas '
        'cepat, tidak sadar atau sangat lemas, menolak minum, muntah '
        'terus-menerus, diare dengan tanda dehidrasi, atau demam tinggi '
        'berkepanjangan. Dalam keadaan darurat hubungi 112.',
    links: [('Artikel tanda bahaya', '/artikel/a20')],
    urgent: true,
  ),
  KnowledgeEntry(
    id: 'resep',
    triggers: [
      'resep',
      'ide menu',
      'menu mpasi',
      'menu makan',
      'masak apa',
      'bikin apa',
      'makanan bayi',
      'bubur',
    ],
    answer:
        'Ini beberapa ide menu MPASI tanpa gula dan garam tambahan. Pilih '
        'sesuai usia anak, dan pastikan teksturnya sesuai.',
    links: [
      ('Bubur ikan dan wortel', '/resep/r4'),
      ('Tim hati ayam dan tahu', '/resep/r5'),
      ('Telur orak-arik labu', '/resep/r6'),
    ],
  ),
  KnowledgeEntry(
    id: 'tambah_anak',
    triggers: [
      'tambah anak',
      'daftar anak',
      'profil anak',
      'tambah data',
      'input data anak',
    ],
    answer:
        'Di Beranda, pilih tambah anak untuk mengisi nama, tanggal lahir, dan '
        'jenis kelamin. Setelah itu buka profil anak untuk menambah data '
        'tinggi dan berat badan.',
  ),
  KnowledgeEntry(
    id: 'cadangan',
    triggers: ['cadangan', 'backup', 'pulihkan', 'pindah hp', 'hapus data'],
    answer:
        'Data Gemas disimpan di HP ini saja. Untuk cadangan atau pindah HP, '
        'buka Pengaturan lalu pilih Cadangkan Data, dan di HP baru pilih '
        'Pulihkan Data.',
    links: [('Pengaturan', '/pengaturan')],
  ),
  KnowledgeEntry(
    id: 'pengingat',
    triggers: ['pengingat', 'notifikasi', 'alarm', 'jadwal ingatkan'],
    answer:
        'Pengingat jadwal dapat diatur di aplikasi. Pastikan izin '
        'notifikasi diaktifkan di Setelan HP agar pengingat muncul.',
    links: [('Pengaturan', '/pengaturan')],
  ),
  KnowledgeEntry(
    id: 'ar',
    triggers: [
      'ar\$',
      'ar pengukuran',
      'ukur pakai kamera',
      'pengukuran kamera',
    ],
    answer:
        'Fitur AR Pengukuran (mengukur dengan kamera) belum tersedia. '
        'Sementara itu, masukkan tinggi dan berat secara manual di profil '
        'anak, atau ukur di posyandu.',
  ),
  KnowledgeEntry(
    id: 'belanja',
    triggers: ['belanja', 'beli', 'produk', 'pesanan', 'checkout'],
    answer:
        'Halaman Belanja di aplikasi ini masih simulasi: tidak ada pembayaran '
        'atau pengiriman sungguhan.',
  ),
  KnowledgeEntry(
    id: 'obat_dosis',
    triggers: [
      'dosis',
      'obat apa',
      'berapa tetes',
      'berapa sendok obat',
      'paracetamol',
      'parasetamol',
      'antibiotik',
      'ibuprofen',
      'sirup',
    ],
    answer:
        'Maaf, saya tidak bisa memberi saran obat atau dosis. Dosis '
        'bergantung pada usia dan berat badan anak. Tanyakan kepada dokter, '
        'bidan, atau apoteker.',
  ),
  KnowledgeEntry(
    id: 'diagnosis',
    triggers: [
      'apakah anak saya stunting',
      'anak saya sakit apa',
      'diagnosis',
      'penyakit apa',
      'apakah normal',
    ],
    answer:
        'Saya tidak dapat memberi diagnosis. Aplikasi ini hanya membantu '
        'memantau dan memberi informasi umum. Untuk penilaian kondisi anak, '
        'bawa ke posyandu, puskesmas, atau dokter anak.',
    links: [('Posyandu terdekat', '/posyandu')],
  ),
  KnowledgeEntry(
    id: 'suplemen',
    triggers: [
      'suplemen',
      'vitamin tambahan',
      'vitamin penambah nafsu makan',
      'penambah nafsu makan',
      'multivitamin',
    ],
    answer:
        'Kebutuhan gizi anak sebaiknya dipenuhi dari makanan beragam. '
        'Suplemen hanya bila disarankan tenaga kesehatan; saya tidak '
        'memberi rekomendasi produk atau dosis.',
    links: [('Artikel zat besi dan anemia', '/artikel/a10')],
  ),
  KnowledgeEntry(
    id: 'susu_formula',
    triggers: [
      'susu formula',
      'sufor',
      'susu sapi',
      'susu uht',
      'susu pertumbuhan',
    ],
    answer:
        'ASI adalah makanan terbaik bagi bayi. Bila ASI tidak mencukupi, '
        'konsultasikan jenis dan takaran susu formula dengan tenaga '
        'kesehatan. Susu sapi segar sebaiknya tidak menjadi minuman utama '
        'sebelum usia 1 tahun.',
    links: [('Artikel ASI eksklusif', '/artikel/a4')],
  ),
];
