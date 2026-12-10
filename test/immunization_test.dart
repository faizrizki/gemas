import 'package:flutter_test/flutter_test.dart';
import 'package:gemas/data/logic/immunization.dart';
import 'package:gemas/data/models/child.dart';

void main() {
  final birth = DateTime(2026, 1, 31);
  Child child([Set<String> done = const {}]) => Child(
    id: '1',
    name: 'A',
    gender: Gender.female,
    birthDate: birth,
    vaccinations: {for (final id in done) id: null},
  );

  test('id dosis unik', () {
    expect(vaccineMaster.map((v) => v.id).toSet().length, vaccineMaster.length);
  });

  test('jadwal akhir bulan tidak melompat ke bulan berikutnya', () {
    final bcg = immunizationSchedule(
      child(),
      birth,
    ).firstWhere((e) => e.vaccine.id == 'bcg');
    expect(bcg.dueDate, DateTime(2026, 2, 28));
  });

  test('pengingat berikutnya hanya program dan yang belum dikonfirmasi', () {
    final next = nextImmunization(
      child({'hepb0', 'bcg'}),
      DateTime(2026, 3, 1),
    );
    expect(next!.vaccine.ageMonths, 2);
    expect(next.vaccine.kind, VaccineKind.imunisasi);

    final program = vaccineMaster
        .where((v) => v.kind == VaccineKind.imunisasi)
        .map((v) => v.id)
        .toSet();
    expect(nextImmunization(child(program), birth), isNull);
  });
}
