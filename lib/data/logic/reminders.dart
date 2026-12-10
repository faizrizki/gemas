import '../../core/format.dart';
import '../models/child.dart';
import 'immunization.dart';

/// Satu notifikasi pengingat yang akan dijadwalkan.
class Reminder {
  const Reminder({
    required this.childId,
    required this.when,
    required this.title,
    required this.body,
  });
  final String childId;
  final DateTime when;
  final String title, body;
}

/// Berapa hari sebelum jatuh tempo pengingat muncul.
const reminderDaysBefore = [7, 1];
const _hour = 9;

/// Pengingat yang masih akan datang untuk imunisasi program yang belum
/// dikonfirmasi. Dosis dengan tanggal sama digabung jadi satu notifikasi.
/// [limit] menjaga agar tidak melewati batas alarm sistem.
List<Reminder> plannedReminders(
  List<Child> children,
  DateTime now, {
  int limit = 40,
}) {
  final result = <Reminder>[];
  for (final child in children) {
    final byDate = <DateTime, List<String>>{};
    for (final item in immunizationSchedule(child, now)) {
      if (item.vaccine.kind != VaccineKind.imunisasi ||
          item.status == ImmunizationStatus.sudah) {
        continue;
      }
      (byDate[item.dueDate] ??= []).add(item.vaccine.name);
    }
    for (final MapEntry(key: due, value: names) in byDate.entries) {
      for (final days in reminderDaysBefore) {
        final when = DateTime(due.year, due.month, due.day - days, _hour);
        if (!when.isAfter(now)) continue;
        result.add(
          Reminder(
            childId: child.id,
            when: when,
            title:
                'Imunisasi ${child.name}: '
                '${days == 1 ? 'besok' : '$days hari lagi'}',
            body: '${names.join(', ')} • jadwal ${formatDate(due)}',
          ),
        );
      }
    }
  }
  result.sort((a, b) => a.when.compareTo(b.when));
  return result.take(limit).toList();
}
