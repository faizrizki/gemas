import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gemas/app.dart';
import 'package:gemas/data/app_store.dart';
import 'package:gemas/data/demo.dart';
import 'package:gemas/data/logic/immunization.dart';
import 'package:gemas/data/logic/who_standards.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'growth_test.dart' show go;

void main() {
  setUpAll(() => initializeDateFormatting('id_ID'));

  test('data contoh wajar dan memperlihatkan fitur', () {
    final now = DateTime(2026, 12, 11);
    final [amelia, bima] = demoChildren(now);
    for (final c in [amelia, bima]) {
      for (final m in c.measurements) {
        expect(WhoStandards.statusOfNutrition(c, m)?.isRisk, isFalse);
        expect(WhoStandards.statusOfHeight(c, m)?.isRisk, isFalse);
      }
    }
    expect(overdueImmunizations(amelia, now), isNotEmpty);
    expect(overdueImmunizations(bima, now), isEmpty);
  });

  test('tidak menimpa data pengunjung', () async {
    SharedPreferences.setMockInitialValues({'children': '[]'});
    final prefs = await SharedPreferences.getInstance();
    await seedDemoData(prefs, DateTime.now());
    expect(prefs.getString('children'), '[]');
  });

  testWidgets('demo di layar lebar: berbingkai, fitur HP disembunyikan', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({'onboarded': true});
    final prefs = await SharedPreferences.getInstance();
    await seedDemoData(prefs, DateTime.now());
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          prefsProvider.overrideWithValue(prefs),
          demoProvider.overrideWithValue(true),
        ],
        child: const GemasApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('Demo portofolio'), findsNWidgets(2));
    expect(find.text('Amelia'), findsWidgets);
    expect(find.byTooltip('Notifikasi'), findsNothing);
    // Selebar HP; tingginya mengikuti jendela, dengan ruang status bar.
    final screen = MediaQuery.of(tester.element(find.byType(Scaffold).first));
    expect(screen.size.width, 390);
    expect(screen.size.height, inInclusiveRange(640, 844));
    expect(screen.padding.top, 32);

    await go(tester, '/pengaturan');
    expect(find.text('Cadangkan Data'), findsNothing);
    expect(find.text('Pengingat Imunisasi'), findsNothing);
    expect(find.text('Mode Gelap'), findsOneWidget);
  });
}
