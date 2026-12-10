import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gemas/app.dart';
import 'package:gemas/data/app_store.dart';
import 'package:gemas/data/logic/immunization.dart';
import 'package:gemas/data/logic/reminders.dart';
import 'package:gemas/data/models/child.dart';
import 'package:gemas/data/reminder_scheduler.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app_test.dart' show oneChild, smallPhone;

class FakeScheduler extends ReminderScheduler {
  FakeScheduler({this.allow = true});
  final bool allow;
  var scheduled = <Reminder>[];

  @override
  Future<bool> requestPermission() async => allow;

  @override
  Future<bool> isAllowed() async => allow;

  @override
  Future<void> replaceAll(List<Reminder> reminders) async =>
      scheduled = reminders;
}

Future<void> pump(WidgetTester tester, FakeScheduler scheduler) async {
  SharedPreferences.setMockInitialValues(oneChild);
  final prefs = await SharedPreferences.getInstance();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        prefsProvider.overrideWithValue(prefs),
        reminderSchedulerProvider.overrideWithValue(scheduler),
      ],
      child: const GemasApp(),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(() => initializeDateFormatting('id_ID'));

  final birth = DateTime(2026, 1, 15);
  Child child([Map<String, DateTime?> done = const {}]) => Child(
    id: 'c1',
    name: 'Amel',
    gender: Gender.female,
    birthDate: birth,
    vaccinations: done,
  );

  test('H-7 dan H-1 pukul 09.00, dosis sehari digabung', () {
    final list = plannedReminders([child()], birth);
    // Dosis usia 1 bulan jatuh tempo 15 Februari.
    expect(list[0].when, DateTime(2026, 2, 8, 9));
    expect(list[1].when, DateTime(2026, 2, 14, 9));
    expect(list[1].title, 'Imunisasi Amel: besok');
    // Usia 2 bulan: tiga dosis dalam satu notifikasi.
    final two = list.firstWhere((r) => r.when == DateTime(2026, 3, 8, 9));
    for (final name in ['DPT-HB-Hib 1', 'PCV 1', 'Rotavirus 1']) {
      expect(two.body, contains(name));
    }
  });

  test('yang sudah dikonfirmasi, lewat, atau tambahan tidak diingatkan', () {
    final done = plannedReminders([
      child({'bcg': null}),
    ], birth);
    expect(done.any((r) => r.body.contains('BCG')), isFalse);

    final later = DateTime(2026, 6, 1);
    final list = plannedReminders([child()], later);
    expect(list.every((r) => r.when.isAfter(later)), isTrue);

    final extras = vaccineMaster
        .where((v) => v.kind == VaccineKind.vaksin)
        .map((v) => v.name);
    for (final r in plannedReminders([child()], birth)) {
      expect(extras.any(r.body.contains), isFalse);
    }
    expect(plannedReminders([child()], birth, limit: 3), hasLength(3));
  });

  testWidgets('saklar menjadwalkan dan membatalkan pengingat', (tester) async {
    smallPhone(tester);
    final scheduler = FakeScheduler();
    await pump(tester, scheduler);
    expect(scheduler.scheduled, isEmpty);

    await tester.tap(find.byTooltip('Notifikasi'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(SwitchListTile));
    await tester.pumpAndSettle();
    expect(scheduler.scheduled, isNotEmpty);
    expect(find.text('Pengingat berikutnya'), findsOneWidget);

    await tester.tap(find.byType(SwitchListTile));
    await tester.pumpAndSettle();
    expect(scheduler.scheduled, isEmpty);
  });

  testWidgets('izin ditolak: saklar tetap mati', (tester) async {
    final scheduler = FakeScheduler(allow: false);
    await pump(tester, scheduler);
    await tester.tap(find.byTooltip('Notifikasi'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(SwitchListTile));
    await tester.pumpAndSettle();
    expect(
      tester.widget<SwitchListTile>(find.byType(SwitchListTile)).value,
      isFalse,
    );
    expect(find.textContaining('Izin notifikasi'), findsOneWidget);
    expect(scheduler.scheduled, isEmpty);
  });

  testWidgets('dibuka dari notifikasi menuju jadwal anak', (tester) async {
    await pump(tester, FakeScheduler()..launchChildId = 'c1');
    expect(find.text('Jadwal Vaksin & Imunisasi'), findsOneWidget);
  });
}
