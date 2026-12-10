import 'package:flutter_test/flutter_test.dart';
import 'package:gemas/data/logic/who_standards.dart';
import 'package:gemas/data/models/child.dart';

void main() {
  Child child(Gender g, DateTime birth) =>
      Child(id: '1', name: 'A', gender: g, birthDate: birth);
  Measurement at(DateTime d, double cm, double kg) =>
      Measurement(id: 'm', date: d, heightCm: cm, weightKg: kg);

  test('median WHO menghasilkan z = 0', () {
    expect(WhoStandards.heightZ(Gender.male, 0, 49.8842), closeTo(0, 1e-6));
    expect(WhoStandards.weightZ(Gender.male, 0, 3.3464), closeTo(0, 1e-6));
    expect(
      WhoStandards.weightForHeightZ(Gender.male, 0, 45, 2.441),
      closeTo(0, 1e-6),
    );
  });

  test('nilai acuan WHO usia 12 bulan', () {
    // Median anak laki-laki: panjang 75,7 cm, berat 9,6 kg.
    expect(WhoStandards.heightZ(Gender.male, 365, 75.7), closeTo(0, 0.05));
    expect(WhoStandards.weightZ(Gender.male, 365, 9.6), closeTo(0, 0.1));
    // Garis -2 SD panjang badan laki-laki 12 bulan: 71,0 cm.
    expect(WhoStandards.heightZ(Gender.male, 365, 71.0), closeTo(-2, 0.05));
  });

  test('ambang kategori', () {
    expect(WhoStandards.heightStatus(-3.01), HeightStatus.sangatPendek);
    expect(WhoStandards.heightStatus(-2.01), HeightStatus.pendek);
    expect(WhoStandards.heightStatus(-2), HeightStatus.normal);
    expect(WhoStandards.heightStatus(3.01), HeightStatus.tinggi);
    expect(WhoStandards.weightStatus(1.01), WeightStatus.risikoLebih);
    expect(WhoStandards.nutritionStatus(-3.01), NutritionStatus.giziBuruk);
    expect(WhoStandards.nutritionStatus(1), NutritionStatus.baik);
    expect(WhoStandards.nutritionStatus(2.5), NutritionStatus.lebih);
    expect(WhoStandards.nutritionStatus(3.01), NutritionStatus.obesitas);
  });

  test('anak tinggi besar yang proporsional tidak disebut obesitas', () {
    final c = child(Gender.male, DateTime(2025, 1, 1));
    final m = at(DateTime(2026, 1, 1), 82, 11.2);
    expect(WhoStandards.statusOfWeight(c, m), WeightStatus.risikoLebih);
    expect(WhoStandards.statusOfNutrition(c, m), NutritionStatus.baik);
  });

  test('contoh desain: 3 bulan, 5 kg bukan obesitas', () {
    final c = child(Gender.male, DateTime(2026, 1, 1));
    final m = at(DateTime(2026, 4, 1), 60, 5);
    expect(WhoStandards.statusOfWeight(c, m), WeightStatus.normal);
    // Menurut panjang badannya ia justru sedikit di bawah -2 SD.
    expect(WhoStandards.statusOfNutrition(c, m), NutritionStatus.giziKurang);
  });

  test('di luar rentang standar menghasilkan null', () {
    final c = child(Gender.female, DateTime(2018, 1, 1));
    final m = at(DateTime(2026, 1, 1), 125, 25);
    expect(WhoStandards.statusOfHeight(c, m), isNull);
    expect(WhoStandards.statusOfWeight(c, m), isNull);
    expect(WhoStandards.statusOfNutrition(c, m), isNull);
    // Sebelum lahir.
    expect(WhoStandards.heightZ(Gender.male, -1, 50), isNull);
  });

  test('bulan ke-60 masih dinilai', () {
    expect(WhoStandards.heightZ(Gender.female, 1850, 109), isNotNull);
    expect(WhoStandards.heightZ(Gender.female, 1857, 109), isNull);
  });
}
