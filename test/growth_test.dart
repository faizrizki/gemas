import 'dart:convert';

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gemas/app.dart';
import 'package:gemas/data/logic/immunization.dart';
import 'package:gemas/data/logic/who_standards.dart';
import 'package:gemas/data/models/child.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'app_test.dart' show oneChild, pumpApp, smallPhone;

Future<void> go(WidgetTester tester, String path) async {
  ProviderScope.containerOf(
    tester.element(find.byType(GemasApp)),
  ).read(routerProvider).push(path);
  await tester.pumpAndSettle();
}

Future<void> tapVisible(WidgetTester tester, Finder finder) async {
  await tester.scrollUntilVisible(
    finder,
    150,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Map<String, dynamic> savedChild(String raw) =>
    (jsonDecode(raw) as List).single as Map<String, dynamic>;

void main() {
  setUpAll(() => initializeDateFormatting('id_ID'));

  test('koreksi 0,7 cm mengikuti usia dan posisi ukur', () {
    Measurement m(bool? lying) => Measurement(
      id: '1',
      date: DateTime(2026),
      heightCm: 80,
      weightKg: 10,
      lying: lying,
    );
    expect(WhoStandards.standardHeight(400, m(null)), 80);
    expect(WhoStandards.standardHeight(400, m(true)), 80);
    expect(WhoStandards.standardHeight(400, m(false)), closeTo(80.7, 1e-9));
    expect(WhoStandards.standardHeight(900, m(false)), 80);
    expect(WhoStandards.standardHeight(900, m(true)), closeTo(79.3, 1e-9));
  });

  test('kurva grafik konsisten dengan perhitungan z-score', () {
    for (final g in Gender.values) {
      for (final z in [-3.0, -2.0, 0.0, 1.0, 3.0]) {
        final kg = WhoStandards.valueForAge(g, weight: true, days: 365, z: z);
        expect(WhoStandards.weightZ(g, 365, kg), closeTo(z, 1e-6));
        final cm = WhoStandards.valueForAge(g, weight: false, days: 365, z: z);
        expect(WhoStandards.heightZ(g, 365, cm), closeTo(z, 1e-6));
      }
    }
  });

  test('terlewat dihitung dari program yang belum dikonfirmasi', () {
    final birth = DateTime(2026, 1, 1);
    final now = DateTime(2026, 3, 15);
    Child child(Map<String, DateTime?> done) => Child(
      id: '1',
      name: 'A',
      gender: Gender.male,
      birthDate: birth,
      vaccinations: done,
    );
    final all = overdueImmunizations(child(const {}), now);
    expect(all.map((e) => e.vaccine.id), containsAll(['hepb0', 'bcg', 'dpt1']));
    expect(all.every((e) => e.vaccine.kind == VaccineKind.imunisasi), isTrue);

    final done = child({'hepb0': null, 'bcg': DateTime(2026, 2, 2)});
    expect(overdueImmunizations(done, now), hasLength(all.length - 2));
    // Tersimpan dan terbaca lagi.
    final back = Child.fromJson(
      jsonDecode(jsonEncode(done.toJson())) as Map<String, dynamic>,
    );
    expect(back.vaccinations, done.vaccinations);
  });

  testWidgets('tambah, ubah, hapus pengukuran dari grafik', (tester) async {
    smallPhone(tester);
    final prefs = await pumpApp(tester, oneChild);
    await tapVisible(tester, find.text('Grafik Pertumbuhan'));
    expect(find.text('Status gizi: Gizi Baik'), findsOneWidget);

    await tapVisible(tester, find.text('Tambah Data Baru'));
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Berat Badan (kg)'),
      '9,5',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Tinggi/Panjang (cm)'),
      '61',
    );
    await tapVisible(tester, find.text('Simpan'));
    var list = savedChild(prefs.getString('children')!)['measurements'] as List;
    expect(list, hasLength(2));
    expect(list.last['source'], 'manual');
    expect(list.last['lying'], isTrue);
    // Pengukuran baru di hari yang sama menjadi yang terbaru.
    await tester.scrollUntilVisible(
      find.text('Status gizi: Obesitas'),
      -200,
      scrollable: find.byType(Scrollable).first,
    );

    // Daftar dibuat malas: gulir dulu sampai riwayat terbentuk.
    await tester.drag(find.byType(ListView), const Offset(0, -600));
    await tester.pumpAndSettle();
    final menu = find.byType(PopupMenuButton<VoidCallback>).first;
    await tester.ensureVisible(menu);
    await tester.pumpAndSettle();
    await tester.tap(menu);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Hapus'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Hapus'));
    await tester.pumpAndSettle();
    list = savedChild(prefs.getString('children')!)['measurements'] as List;
    expect(list.single['id'], 'm1');
  });

  testWidgets('tinggi yang tidak wajar untuk usia minta diperiksa', (
    tester,
  ) async {
    smallPhone(tester);
    final prefs = await pumpApp(tester, oneChild);
    await go(tester, '/anak/c1/ukur');
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Berat Badan (kg)'),
      '6',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Tinggi/Panjang (cm)'),
      '100',
    );
    int saved() =>
        (savedChild(prefs.getString('children')!)['measurements'] as List)
            .length;
    final before = saved();

    await tapVisible(tester, find.text('Simpan'));
    expect(find.text('Periksa tinggi badan'), findsOneWidget);
    await tester.tap(find.text('Periksa lagi'));
    await tester.pumpAndSettle();
    expect(saved(), before);

    await tapVisible(tester, find.text('Simpan'));
    await tester.tap(find.text('Sudah benar'));
    await tester.pumpAndSettle();
    expect(saved(), before + 1);
  });

  testWidgets('profil anak: tinggi yang tidak wajar minta diperiksa', (
    tester,
  ) async {
    smallPhone(tester);
    final prefs = await pumpApp(tester, oneChild);
    await go(tester, '/anak/c1/ubah');
    final height = find.byKey(const ValueKey('Tinggi / Panjang Badan (cm)'));
    await tester.ensureVisible(height);
    await tester.enterText(height, '100');
    num saved() =>
        ((savedChild(prefs.getString('children')!)['measurements'] as List)
                    .first
                as Map)['heightCm']
            as num;
    final before = saved();

    await tester.ensureVisible(find.text('Simpan'));
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();
    expect(find.text('Periksa tinggi badan'), findsOneWidget);
    await tester.tap(find.text('Periksa lagi'));
    await tester.pumpAndSettle();
    expect(saved(), before);

    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sudah benar'));
    await tester.pumpAndSettle();
    expect(saved(), 100);
  });

  testWidgets('konfirmasi imunisasi satu, banyak, dan batalkan', (
    tester,
  ) async {
    smallPhone(tester);
    final prefs = await pumpApp(tester, oneChild);
    await go(tester, '/anak/c1/imunisasi');
    Map<String, dynamic> done() =>
        savedChild(prefs.getString('children')!)['vaccinations']
            as Map<String, dynamic>;

    await tapVisible(tester, find.text('Konfirmasi').first);
    await tester.tap(find.text('Sudah').last);
    await tester.pumpAndSettle();
    expect(done()['hepb0'], isNotNull);

    await tester.tap(find.byTooltip('Tandai beberapa sekaligus'));
    await tester.pumpAndSettle();
    await tapVisible(tester, find.text('BCG & Polio tetes 1'));
    await tapVisible(tester, find.text('PCV 1'));
    await tester.tap(find.text('Simpan (2 sudah diberikan)'));
    await tester.pumpAndSettle();
    expect(done().keys, containsAll(['hepb0', 'bcg', 'pcv1']));
    expect(done()['bcg'], isNull);

    await tester.drag(find.byType(ListView), const Offset(0, 3000));
    await tester.pumpAndSettle();
    await tapVisible(tester, find.text('Batalkan').first);
    expect(done().containsKey('hepb0'), isFalse);
  });

  for (final dark in [false, true]) {
    testWidgets(
      'layar pantau tumbuh tidak overflow, font besar (gelap: $dark)',
      (tester) async {
        smallPhone(tester);
        tester.platformDispatcher.textScaleFactorTestValue = 1.3;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        await pumpApp(tester, {
          ...oneChild,
          'largeFont': true,
          'darkMode': dark,
        });

        Future<void> scrollThrough() async {
          for (var i = 0; i < 8; i++) {
            await tester.drag(
              find.byType(Scrollable).hitTestable().first,
              const Offset(0, -500),
            );
            await tester.pumpAndSettle();
          }
        }

        await go(tester, '/anak/c1/grafik');
        await tester.scrollUntilVisible(
          find.byType(LineChart),
          150,
          scrollable: find.byType(Scrollable).first,
        );
        await tapVisible(tester, find.text('Tinggi').last);
        await tapVisible(tester, find.byType(DropdownButton<int>));
        await tester.tap(find.text('Grafik 0–60 bulan').last);
        await tester.pumpAndSettle();
        await scrollThrough();
        await go(tester, '/anak/c1/ukur');
        await scrollThrough();
        await go(tester, '/anak/c1/imunisasi');
        await scrollThrough();
        await go(tester, '/anak/c1');
      },
    );
  }
}
