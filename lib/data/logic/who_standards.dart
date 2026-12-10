import 'dart:math' as math;

import '../models/child.dart';
import 'who_tables.dart';

/// Tinggi/panjang badan menurut usia (TB/U).
enum HeightStatus {
  sangatPendek('Sangat Pendek', true),
  pendek('Pendek', true),
  normal('Tinggi Badan Normal', false),
  tinggi('Tinggi', false);

  const HeightStatus(this.label, this.isRisk);
  final String label;
  final bool isRisk;
}

/// Berat badan menurut usia (BB/U). Tidak dipakai untuk menilai obesitas.
enum WeightStatus {
  sangatKurang('Berat Badan Sangat Kurang', true),
  kurang('Berat Badan Kurang', true),
  normal('Berat Badan Normal', false),
  risikoLebih('Risiko Berat Badan Lebih', true);

  const WeightStatus(this.label, this.isRisk);
  final String label;
  final bool isRisk;
}

/// Status gizi: berat menurut panjang/tinggi badan (BB/TB).
enum NutritionStatus {
  giziBuruk('Gizi Buruk', true),
  giziKurang('Gizi Kurang', true),
  baik('Gizi Baik', false),
  berisikoLebih('Berisiko Gizi Lebih', true),
  lebih('Gizi Lebih', true),
  obesitas('Obesitas', true);

  const NutritionStatus(this.label, this.isRisk);
  final String label;
  final bool isRisk;
}

/// WHO Child Growth Standards 0-5 tahun (metode LMS), dengan ambang batas
/// kategori mengikuti Permenkes No. 2 Tahun 2020.
///
/// Anak di bawah 2 tahun yang diukur berdiri ditambah 0,7 cm; anak 2 tahun ke
/// atas yang diukur telentang dikurangi 0,7 cm.
///
/// Semua fungsi mengembalikan null bila data di luar rentang standar.
class WhoStandards {
  WhoStandards._();

  static const _maxAgeDays = 1856; // 60 bulan penuh
  static const _lengthUntilDays = 731; // < 24 bulan: panjang badan

  static int ageInDays(DateTime birth, DateTime at) => DateTime.utc(
    at.year,
    at.month,
    at.day,
  ).difference(DateTime.utc(birth.year, birth.month, birth.day)).inDays;

  static (double l, double m, double s)? _lms(
    List<List<double>> table,
    double x,
  ) {
    if (x < table.first[0] || x > table.last[0]) return null;
    var i = 1;
    while (table[i][0] < x) {
      i++;
    }
    final a = table[i - 1], b = table[i];
    final t = (x - a[0]) / (b[0] - a[0]);
    double mix(int k) => a[k] + (b[k] - a[k]) * t;
    return (mix(1), mix(2), mix(3));
  }

  /// z-score LMS. Untuk indikator berat, nilai di luar ±3 SD memakai
  /// penyesuaian WHO (jarak SD2 ke SD3).
  static double _z(
    (double, double, double) lms,
    double y, {
    required bool restricted,
  }) {
    final (l, m, s) = lms;
    double at(double z) => m * math.pow(1 + l * s * z, 1 / l);
    final z = (math.pow(y / m, l) - 1) / (l * s);
    if (!restricted || (z >= -3 && z <= 3)) return z;
    return z > 3
        ? 3 + (y - at(3)) / (at(3) - at(2))
        : -3 + (y - at(-3)) / (at(-2) - at(-3));
  }

  static double? _ageZ(
    List<List<double>> table,
    int days,
    double y, {
    required bool restricted,
  }) {
    if (days < 0 || days > _maxAgeDays || y <= 0) return null;
    // Tabel berakhir di hari 1826; sisa bulan ke-60 memakai baris terakhir.
    final lms = _lms(table, math.min(days.toDouble(), table.last[0]));
    return lms == null ? null : _z(lms, y, restricted: restricted);
  }

  static double? heightZ(Gender g, int days, double cm) => _ageZ(
    g == Gender.male ? lengthForAgeBoys : lengthForAgeGirls,
    days,
    cm,
    restricted: false,
  );

  static double? weightZ(Gender g, int days, double kg) => _ageZ(
    g == Gender.male ? weightForAgeBoys : weightForAgeGirls,
    days,
    kg,
    restricted: true,
  );

  static double? weightForHeightZ(Gender g, int days, double cm, double kg) {
    if (days < 0 || days > _maxAgeDays || kg <= 0) return null;
    final table = days < _lengthUntilDays
        ? (g == Gender.male ? weightForLengthBoys : weightForLengthGirls)
        : (g == Gender.male ? weightForHeightBoys : weightForHeightGirls);
    final lms = _lms(table, cm);
    return lms == null ? null : _z(lms, kg, restricted: true);
  }

  /// Tinggi yang disetarakan dengan posisi ukur standar WHO untuk usianya.
  static double standardHeight(int days, Measurement m) {
    final lying = m.lying;
    if (lying == null) return m.heightCm;
    if (days < _lengthUntilDays) return lying ? m.heightCm : m.heightCm + 0.7;
    return lying ? m.heightCm - 0.7 : m.heightCm;
  }

  /// Nilai berat (kg) atau tinggi (cm) pada z-score [z] menurut usia, untuk
  /// menggambar kurva. [days] 0 sampai 60 bulan.
  static double valueForAge(
    Gender g, {
    required bool weight,
    required int days,
    required double z,
  }) {
    final male = g == Gender.male;
    final table = weight
        ? (male ? weightForAgeBoys : weightForAgeGirls)
        : (male ? lengthForAgeBoys : lengthForAgeGirls);
    final (l, m, s) = _lms(
      table,
      days.clamp(0, table.last[0].toInt()).toDouble(),
    )!;
    return m * math.pow(1 + l * s * z, 1 / l);
  }

  static HeightStatus heightStatus(double z) {
    if (z < -3) return HeightStatus.sangatPendek;
    if (z < -2) return HeightStatus.pendek;
    if (z <= 3) return HeightStatus.normal;
    return HeightStatus.tinggi;
  }

  static WeightStatus weightStatus(double z) {
    if (z < -3) return WeightStatus.sangatKurang;
    if (z < -2) return WeightStatus.kurang;
    if (z <= 1) return WeightStatus.normal;
    return WeightStatus.risikoLebih;
  }

  static NutritionStatus nutritionStatus(double z) {
    if (z < -3) return NutritionStatus.giziBuruk;
    if (z < -2) return NutritionStatus.giziKurang;
    if (z <= 1) return NutritionStatus.baik;
    if (z <= 2) return NutritionStatus.berisikoLebih;
    if (z <= 3) return NutritionStatus.lebih;
    return NutritionStatus.obesitas;
  }

  /// Rentang tinggi yang umum (±2 SD) bila tinggi pada [m] begitu jauh dari
  /// usianya sehingga lebih mungkin salah ketik, selain itu null. Batas ±6 SD
  /// adalah batas WHO untuk menandai data TB/U yang tidak masuk akal.
  static ({double low, double high})? unusualHeight(Child c, Measurement m) {
    final days = ageInDays(c.birthDate, m.date);
    final z = heightZ(c.gender, days, standardHeight(days, m));
    if (z == null || z.abs() <= 6) return null;
    double at(double z) =>
        valueForAge(c.gender, weight: false, days: days, z: z);
    return (low: at(-2), high: at(2));
  }

  static HeightStatus? statusOfHeight(Child c, Measurement m) {
    final days = ageInDays(c.birthDate, m.date);
    final z = heightZ(c.gender, days, standardHeight(days, m));
    return z == null ? null : heightStatus(z);
  }

  static WeightStatus? statusOfWeight(Child c, Measurement m) {
    final z = weightZ(c.gender, ageInDays(c.birthDate, m.date), m.weightKg);
    return z == null ? null : weightStatus(z);
  }

  static NutritionStatus? statusOfNutrition(Child c, Measurement m) {
    final days = ageInDays(c.birthDate, m.date);
    final z = weightForHeightZ(
      c.gender,
      days,
      standardHeight(days, m),
      m.weightKg,
    );
    return z == null ? null : nutritionStatus(z);
  }
}
