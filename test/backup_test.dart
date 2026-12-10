import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gemas/app.dart';
import 'package:gemas/data/app_store.dart';
import 'package:gemas/data/backup_files.dart';
import 'package:gemas/data/logic/backup.dart';
import 'package:gemas/data/models/child.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app_test.dart' show oneChild, smallPhone;
import 'growth_test.dart' show go, tapVisible;

class FakeFiles extends BackupFiles {
  FakeFiles([this.content]);
  String? content;

  @override
  Future<bool> save(String fileName, String text) async {
    content = text;
    return true;
  }

  @override
  Future<String?> open() async => content;
}

Future<SharedPreferences> pump(
  WidgetTester tester,
  FakeFiles files,
  Map<String, Object> values,
) async {
  SharedPreferences.setMockInitialValues(values);
  final prefs = await SharedPreferences.getInstance();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        prefsProvider.overrideWithValue(prefs),
        backupFilesProvider.overrideWithValue(files),
      ],
      child: const GemasApp(),
    ),
  );
  await tester.pumpAndSettle();
  return prefs;
}

void main() {
  setUpAll(() => initializeDateFormatting('id_ID'));

  final child = Child(
    id: 'x',
    name: 'Bima',
    gender: Gender.male,
    birthDate: DateTime(2026, 1, 1),
    measurements: [
      Measurement(
        id: 'm',
        date: DateTime(2026, 2, 1),
        heightCm: 55,
        weightKg: 4.5,
        lying: true,
      ),
    ],
    vaccinations: {'bcg': DateTime(2026, 2, 1), 'hepb0': null},
  );

  test('cadangan terbaca kembali utuh', () {
    final back = decodeBackup(
      encodeBackup([child], {'a1'}, DateTime(2026, 3, 1)),
    );
    expect(back.children.single.toJson(), child.toJson());
    expect(back.bookmarks, {'a1'});
  });

  test('file asing atau rusak ditolak dengan pesan jelas', () {
    for (final text in [
      'bukan json',
      '[]',
      '{"app":"lain"}',
      '{"app":"gemas","version":1,"children":[{"id":1}],"bookmarks":[]}',
    ]) {
      expect(
        () => decodeBackup(text),
        throwsA(
          isA<FormatException>().having(
            (e) => e.message,
            'pesan',
            contains('bukan cadangan Gemas'),
          ),
        ),
        reason: text,
      );
    }
    expect(
      () => decodeBackup('{"app":"gemas","version":99}'),
      throwsA(
        isA<FormatException>().having(
          (e) => e.message,
          'pesan',
          contains('lebih baru'),
        ),
      ),
    );
  });

  testWidgets('cadangkan lalu pulihkan tanpa menimpa anak lain', (
    tester,
  ) async {
    smallPhone(tester);
    final files = FakeFiles();
    final prefs = await pump(tester, files, oneChild);
    await go(tester, '/pengaturan');
    await tapVisible(tester, find.text('Cadangkan Data'));
    await tester.tap(find.text('Simpan File'));
    await tester.pumpAndSettle();
    expect(decodeBackup(files.content!).children.single.id, 'c1');

    files.content = encodeBackup([child], const {}, DateTime(2026, 3, 1));
    await tapVisible(tester, find.text('Pulihkan Data'));
    await tester.tap(find.text('Pulihkan'));
    await tester.pumpAndSettle();
    final saved = jsonDecode(prefs.getString('children')!) as List;
    expect(saved.map((c) => c['id']), ['c1', 'x']);
  });

  testWidgets('file salah tidak mengubah data', (tester) async {
    final prefs = await pump(tester, FakeFiles('rusak'), oneChild);
    final before = prefs.getString('children');
    await go(tester, '/pengaturan');
    await tapVisible(tester, find.text('Pulihkan Data'));
    expect(find.textContaining('bukan cadangan Gemas'), findsOneWidget);
    expect(prefs.getString('children'), before);
  });

  testWidgets('kebijakan privasi tampil, font besar tidak overflow', (
    tester,
  ) async {
    smallPhone(tester);
    await pump(tester, FakeFiles(), {...oneChild, 'largeFont': true});
    await go(tester, '/pengaturan/privasi');
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 200)),
    );
    await tester.pumpAndSettle();
    expect(find.text('Kebijakan Privasi Gemas'), findsOneWidget);
    for (var i = 0; i < 6; i++) {
      await tester.drag(find.byType(ListView).last, const Offset(0, -500));
      await tester.pumpAndSettle();
    }
  });
}
