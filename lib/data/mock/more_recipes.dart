import '../models/content.dart';

/// Resep tambahan, tanpa gula dan garam tambahan. Belum ditinjau tenaga
/// kesehatan. Telur, ikan, ayam, dan hati harus matang sempurna.
const moreRecipes = <Recipe>[
  Recipe(
    id: 'r4',
    title: 'Bubur Ikan dan Wortel',
    summary:
        'Ikan sumber protein hewani; wortel menambah vitamin A. Cocok untuk awal MPASI.',
    minutes: 30,
    minAgeMonths: 6,
    ingredients: [
      '3 sdm beras',
      '30 g daging ikan tanpa duri (misalnya kembung atau lele)',
      '1/2 buah wortel, parut',
      '250 ml air atau kaldu tanpa garam',
      '1 sdt minyak',
    ],
    steps: [
      'Cuci beras, masak dengan air sampai menjadi bubur lembut.',
      'Kukus ikan sampai matang, buang semua duri, lalu suwir halus.',
      'Masukkan wortel dan ikan ke dalam bubur, masak 5 menit.',
      'Haluskan sesuai tekstur yang sesuai usia anak, tambahkan minyak, dan sajikan hangat.',
    ],
  ),
  Recipe(
    id: 'r5',
    title: 'Tim Hati Ayam dan Tahu',
    summary: 'Hati ayam kaya zat besi dan vitamin A, membantu mencegah anemia.',
    minutes: 40,
    minAgeMonths: 6,
    ingredients: [
      '3 sdm beras',
      '1 buah hati ayam (sekitar 30 g)',
      '2 sdm tahu putih',
      '1 siung bawang putih',
      '300 ml air',
      '1 sdt minyak',
    ],
    steps: [
      'Rebus hati ayam sampai matang sempurna, lalu haluskan.',
      'Tumis bawang putih dengan sedikit minyak, masukkan beras dan air.',
      'Masak sampai menjadi bubur, masukkan tahu dan hati ayam.',
      'Masak 5 menit lagi, haluskan atau saring sesuai usia anak.',
    ],
  ),
  Recipe(
    id: 'r6',
    title: 'Telur Orak-arik Lembut dengan Labu',
    summary:
        'Telur dan labu kuning, mudah dibuat dan kaya protein serta vitamin A.',
    minutes: 15,
    minAgeMonths: 8,
    ingredients: [
      '1 butir telur',
      '3 sdm labu kuning kukus, lumatkan',
      '1 sdt minyak atau margarin',
      '1 sdm air matang atau ASI',
    ],
    steps: [
      'Kocok telur dengan air matang atau ASI.',
      'Panaskan minyak dengan api kecil, tuang telur, aduk sampai matang sempurna.',
      'Campurkan dengan labu yang sudah dilumatkan.',
      'Sajikan hangat dengan tekstur sesuai usia anak.',
    ],
  ),
  Recipe(
    id: 'r7',
    title: 'Bubur Ayam Brokoli',
    summary:
        'Ayam dan brokoli, kombinasi protein dan sayur hijau untuk anak mulai MPASI.',
    minutes: 40,
    minAgeMonths: 6,
    ingredients: [
      '3 sdm beras',
      '30 g daging ayam tanpa kulit',
      '2 kuntum brokoli',
      '300 ml air atau kaldu ayam tanpa garam',
      '1 sdt minyak',
    ],
    steps: [
      'Rebus ayam sampai matang, lalu cincang halus.',
      'Masak beras dengan air atau kaldu sampai menjadi bubur.',
      'Masukkan ayam dan brokoli yang sudah dicincang, masak sampai empuk.',
      'Haluskan, tambahkan minyak, dan sajikan hangat.',
    ],
  ),
  Recipe(
    id: 'r8',
    title: 'Puree Alpukat dan Pisang',
    summary: 'Tanpa dimasak, kaya lemak sehat dan menambah kalori untuk anak.',
    minutes: 5,
    minAgeMonths: 6,
    ingredients: [
      '1/2 buah alpukat matang',
      '1/2 buah pisang matang',
      '1 sdm ASI atau air matang',
    ],
    steps: [
      'Kerok daging alpukat dan potong pisang.',
      'Lumatkan keduanya dengan garpu atau blender.',
      'Tambahkan ASI atau air matang sampai teksturnya sesuai, sajikan segera.',
    ],
  ),
  Recipe(
    id: 'r9',
    title: 'Sup Ikan, Tahu, dan Sayur',
    summary:
        'Sup hangat berisi ikan, tahu, dan sayuran, dengan potongan halus.',
    minutes: 30,
    minAgeMonths: 9,
    ingredients: [
      '40 g daging ikan tanpa duri',
      '2 potong tahu putih',
      '1/2 buah wortel',
      '1 batang daun bawang',
      '300 ml air atau kaldu tanpa garam',
      '1 sdt minyak',
    ],
    steps: [
      'Potong dadu kecil wortel dan tahu, iris halus daun bawang.',
      'Rebus air atau kaldu bersama wortel sampai setengah empuk.',
      'Masukkan ikan, tahu, dan daun bawang, masak sampai ikan matang.',
      'Pastikan tidak ada duri, tambahkan minyak, dan sajikan hangat.',
    ],
  ),
  Recipe(
    id: 'r10',
    title: 'Pancake Pisang dan Telur (Finger Food)',
    summary: 'Camilan yang bisa dipegang sendiri, tanpa tambahan gula.',
    minutes: 15,
    minAgeMonths: 9,
    ingredients: [
      '1 buah pisang matang',
      '1 butir telur',
      '2 sdm tepung atau oat halus',
      'sedikit minyak untuk menggoreng',
    ],
    steps: [
      'Lumatkan pisang, campurkan telur dan tepung sampai rata.',
      'Panaskan wajan dengan sedikit minyak dan api kecil.',
      'Tuang adonan kecil-kecil, masak kedua sisinya sampai matang sempurna.',
      'Dinginkan, lalu potong memanjang agar mudah dipegang anak.',
    ],
  ),
  Recipe(
    id: 'r11',
    title: 'Nasi Tim Ayam dan Sayur',
    summary: 'Nasi lembut dengan ayam dan sayur, cocok sebagai makan utama.',
    minutes: 45,
    minAgeMonths: 9,
    ingredients: [
      '4 sdm beras',
      '40 g daging ayam tanpa kulit',
      '1/2 buah wortel',
      '1 genggam bayam',
      '1 siung bawang putih',
      '350 ml air atau kaldu tanpa garam',
      '1 sdt minyak',
    ],
    steps: [
      'Cincang halus ayam, wortel, bayam, dan bawang putih.',
      'Tumis bawang putih dengan sedikit minyak, masukkan ayam sampai berubah warna.',
      'Tambahkan beras dan air atau kaldu, masak dengan api kecil sampai nasi lembut.',
      'Masukkan wortel dan bayam, masak sampai empuk dan sajikan hangat.',
    ],
  ),
];
