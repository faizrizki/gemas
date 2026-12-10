import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'logic/immunization.dart';
import 'models/child.dart';

/// true pada demo web: fitur khusus HP disembunyikan dan penanda diganti.
final demoProvider = Provider<bool>((ref) => false);

/// Isi data contoh sekali, hanya bila pengunjung belum punya data.
Future<void> seedDemoData(SharedPreferences prefs, DateTime now) async {
  if (prefs.getString('children') != null) return;
  await prefs.setString(
    'children',
    jsonEncode([for (final c in demoChildren(now)) c.toJson()]),
  );
}

/// Dua anak rekaan dengan riwayat yang wajar, relatif terhadap [now].
List<Child> demoChildren(DateTime now) {
  final today = DateTime(now.year, now.month, now.day);

  Child child(
    String id,
    String name,
    Gender gender,
    int ageDays,
    List<(int, double, double)> history,
    int confirmedUpToMonths,
  ) {
    final birth = today.subtract(Duration(days: ageDays));
    final draft = Child(
      id: id,
      name: name,
      gender: gender,
      birthDate: birth,
      measurements: [
        for (final (i, (day, cm, kg)) in history.indexed)
          Measurement(
            id: '$id-$i',
            date: birth.add(Duration(days: day)),
            heightCm: cm,
            weightKg: kg,
          ),
      ],
    );
    return draft.copyWith(
      vaccinations: {
        for (final item in immunizationSchedule(draft, now))
          if (item.vaccine.kind == VaccineKind.imunisasi &&
              item.vaccine.ageMonths <= confirmedUpToMonths &&
              !item.dueDate.isAfter(today))
            item.vaccine.id: item.dueDate,
      },
    );
  }

  return [
    // 10 bulan; dosis 9 bulan sengaja belum ditandai (contoh "terlewat").
    child('demo-amelia', 'Amelia', Gender.female, 305, const [
      (0, 49.1, 3.2),
      (60, 57.0, 5.1),
      (120, 62.1, 6.4),
      (182, 65.8, 7.3),
      (274, 70.2, 8.2),
      (300, 71.4, 8.5),
    ], 6),
    // Hampir 3 bulan; dosis 3 bulan segera jatuh tempo.
    child('demo-bima', 'Bima', Gender.male, 80, const [
      (0, 50.0, 3.3),
      (30, 54.6, 4.4),
      (75, 59.8, 5.9),
    ], 2),
  ];
}
