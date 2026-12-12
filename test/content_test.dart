import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gemas/app.dart';
import 'package:gemas/data/app_store.dart';
import 'package:gemas/data/voice.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app_test.dart' show oneChild, pumpApp, smallPhone;
import 'growth_test.dart' show go, tapVisible;

class FakeVoice extends Voice {
  List<String>? spoken;
  var stopped = false;

  @override
  Future<bool> speak(List<String> parts) async {
    spoken = parts;
    return true;
  }

  @override
  Future<void> stop() async => stopped = true;

  @override
  Future<bool> listen({
    required ValueChanged<String> onText,
    required VoidCallback onDone,
  }) async {
    onText('sup labu');
    onDone();
    return true;
  }
}

Future<void> openTab(WidgetTester tester, String tab) async {
  await tester.tap(find.text(tab).last);
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(() => initializeDateFormatting('id_ID'));

  testWidgets('cari lewat suara, simpan, dan bacakan resep', (tester) async {
    smallPhone(tester);
    SharedPreferences.setMockInitialValues(oneChild);
    final prefs = await SharedPreferences.getInstance();
    final voice = FakeVoice();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          prefsProvider.overrideWithValue(prefs),
          voiceProvider.overrideWithValue(voice),
        ],
        child: const GemasApp(),
      ),
    );
    await tester.pumpAndSettle();
    await openTab(tester, 'Edukasi');

    await tester.tap(find.byTooltip('Cari suara'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Sup Labu Kuning'), findsOneWidget);
    expect(find.textContaining('Pure Wortel'), findsNothing);

    await tapVisible(tester, find.byTooltip('Simpan'));
    expect(prefs.getStringList('bookmarks'), ['r2']);

    await tester.tap(find.textContaining('Sup Labu Kuning'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Bacakan'));
    await tester.pumpAndSettle();
    expect(voice.spoken, contains('Bahan'));
  });

  testWidgets('pintasan Beranda membuka tab Edukasi yang sesuai', (
    tester,
  ) async {
    smallPhone(tester);
    await pumpApp(tester, oneChild);
    await tapVisible(tester, find.text('Resep MPASI'));
    expect(find.text('Tumbuh Bersama Rasa'), findsOneWidget);
    expect(find.text('Artikel Pilihan'), findsNothing);
  });

  testWidgets('layanan menuju posyandu dan dokter', (tester) async {
    await pumpApp(tester, oneChild);
    await openTab(tester, 'Layanan');
    await tapVisible(tester, find.text('Posyandu Merpati'));
    expect(find.text('Agenda Rutin'), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await tapVisible(tester, find.text('Dr. Ahmad Michel'));
    expect(find.text('Jadwal Praktek'), findsOneWidget);
  });

  for (final dark in [false, true]) {
    testWidgets('halaman konten tidak overflow, font besar (gelap: $dark)', (
      tester,
    ) async {
      smallPhone(tester);
      tester.platformDispatcher.textScaleFactorTestValue = 1.3;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await pumpApp(tester, {...oneChild, 'largeFont': true, 'darkMode': dark});

      Future<void> scroll() async {
        for (var i = 0; i < 6; i++) {
          await tester.drag(
            find.byType(ListView).hitTestable().first,
            const Offset(0, -500),
          );
          await tester.pumpAndSettle();
        }
      }

      for (final tab in ['Layanan', 'Edukasi']) {
        await openTab(tester, tab);
        await scroll();
      }
      for (final path in [
        '/artikel/a2',
        '/resep/r2',
        '/posyandu',
        '/posyandu/p1',
        '/dokter/d1',
        '/artikel/tidak-ada',
      ]) {
        await go(tester, path);
        if (!path.endsWith('tidak-ada')) await scroll();
      }
    });
  }
}
