import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gemas/app.dart';
import 'package:gemas/data/app_store.dart';
import 'package:gemas/data/models/child.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<SharedPreferences> pumpApp(
  WidgetTester tester, [
  Map<String, Object> values = const {},
]) async {
  SharedPreferences.setMockInitialValues(values);
  final prefs = await SharedPreferences.getInstance();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [prefsProvider.overrideWithValue(prefs)],
      child: const GemasApp(),
    ),
  );
  await tester.pumpAndSettle();
  return prefs;
}

void smallPhone(WidgetTester tester) {
  tester.view.physicalSize = const Size(360, 640);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

final oneChild = <String, Object>{
  'onboarded': true,
  'children': jsonEncode([
    Child(
      id: 'c1',
      name: 'Ananda Rizky Andi Pratama Wijaya',
      gender: Gender.male,
      birthDate: DateTime.now().subtract(const Duration(days: 92)),
      measurements: [
        Measurement(
          id: 'm1',
          date: DateUtils.dateOnly(DateTime.now()),
          heightCm: 61,
          weightKg: 6.4,
          source: 'profil',
        ),
      ],
    ).toJson(),
  ]),
};

void main() {
  setUpAll(() => initializeDateFormatting('id_ID'));

  testWidgets('onboarding sampai menyimpan anak pertama', (tester) async {
    smallPhone(tester);
    final prefs = await pumpApp(tester);

    await tester.tap(find.text('Selanjutnya'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Selanjutnya'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tambah Data Anak'));
    await tester.pumpAndSettle();

    // Kosong ditolak.
    await tester.ensureVisible(find.text('Simpan'));
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();
    expect(find.text('Wajib diisi'), findsWidgets);

    Future<void> enter(String label, String value) async {
      final field = find.widgetWithText(TextFormField, label);
      await tester.ensureVisible(field);
      await tester.enterText(field, value);
    }

    Future<void> open(String label) async {
      final field = find.widgetWithText(TextFormField, label);
      await tester.ensureVisible(field);
      await tester.tap(field);
      await tester.pumpAndSettle();
    }

    await enter('Nama Lengkap', 'Amelia');
    await open('Jenis Kelamin');
    await tester.tap(find.text('Perempuan'));
    await tester.pumpAndSettle();
    await open('Ulang Tahun');
    // Tombol konfirmasi pemilih tanggal (labelnya mengikuti lokal).
    await tester.tap(
      find
          .descendant(
            of: find.byType(DatePickerDialog),
            matching: find.byType(TextButton),
          )
          .last,
    );
    await tester.pumpAndSettle();
    await enter('Berat Badan (kg)', '3,2');
    await enter('Tinggi / Panjang Badan (cm)', '49');
    await tester.ensureVisible(find.text('Simpan'));
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();

    expect(find.text('Amelia'), findsWidgets);
    final saved = jsonDecode(prefs.getString('children')!) as List;
    expect(saved.single['measurements'].single['weightKg'], 3.2);
    expect(saved.single['measurements'].single['source'], 'profil');
  });

  testWidgets('detail anak, ubah, lalu hapus', (tester) async {
    smallPhone(tester);
    final prefs = await pumpApp(tester, oneChild);

    await tester.tap(find.text('6,4 kg • 61 cm'));
    await tester.pumpAndSettle();
    expect(find.text('Gizi Baik'), findsOneWidget);

    await tester.tap(find.byTooltip('Ubah data anak'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Berat Badan (kg)'),
      '7',
    );
    await tester.ensureVisible(find.text('Simpan'));
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();
    final saved = jsonDecode(prefs.getString('children')!) as List;
    expect(saved.single['measurements'], hasLength(1));
    expect(saved.single['measurements'].single['weightKg'], 7);

    await tester.tap(find.byTooltip('Hapus data anak'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Hapus'));
    await tester.pumpAndSettle();
    expect(jsonDecode(prefs.getString('children')!), isEmpty);
    expect(find.text('Tambahkan Anak'), findsOneWidget);
  });

  testWidgets('pengaturan tersimpan dan hapus semua data', (tester) async {
    final prefs = await pumpApp(tester, oneChild);
    await tester.tap(find.byTooltip('Pengaturan'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mode Gelap'));
    await tester.tap(find.text('Font Lebih Besar'));
    await tester.pumpAndSettle();
    expect(prefs.getBool('darkMode'), isTrue);
    expect(prefs.getBool('largeFont'), isTrue);

    await tester.scrollUntilVisible(find.text('Hapus Semua Data'), 150);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Hapus Semua Data'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Hapus'));
    await tester.pumpAndSettle();
    expect(prefs.getString('children'), isNull);
    expect(find.text('Selamat Datang'), findsOneWidget);
  });

  // Overflow tata letak otomatis menggagalkan tes.
  for (final dark in [false, true]) {
    testWidgets('layar kecil dengan font besar tidak overflow (gelap: $dark)', (
      tester,
    ) async {
      smallPhone(tester);
      tester.platformDispatcher.textScaleFactorTestValue = 1.3;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await pumpApp(tester, {...oneChild, 'largeFont': true, 'darkMode': dark});

      await tester.drag(find.byType(ListView).first, const Offset(0, -2000));
      await tester.pumpAndSettle();
      for (final tab in ['Layanan', 'Edukasi', 'Belanja', 'Beranda']) {
        await tester.tap(find.text(tab).last);
        await tester.pumpAndSettle();
      }
    });
  }

  testWidgets('onboarding dengan font besar tidak overflow', (tester) async {
    smallPhone(tester);
    await pumpApp(tester, {'largeFont': true});
    for (var i = 0; i < 2; i++) {
      await tester.tap(find.text('Selanjutnya'));
      await tester.pumpAndSettle();
    }
  });
}
