import '../models/child.dart';

enum VaccineKind { vaksin, imunisasi }

enum ImmunizationStatus {
  sudah('Sudah'),
  segera('Segera'),
  belum('Belum');

  const ImmunizationStatus(this.label);
  final String label;
}

class Vaccine {
  const Vaccine(this.id, this.name, this.kind, this.ageMonths, this.ageLabel);
  final String id;
  final String name;
  final VaccineKind kind;
  final int ageMonths;
  final String ageLabel;
}

/// [VaccineKind.imunisasi] = program imunisasi nasional,
/// [VaccineKind.vaksin] = tambahan anjuran IDAI (mandiri / daerah tertentu).
/// Tiap dosis hanya muncul sekali agar pengingat tidak ganda.
///
/// BELUM TERVERIFIKASI ke dokumen asli: disusun dari rangkuman situs klinik
/// atas rekomendasi IDAI 2024. Wajib dicocokkan dengan jadwal IDAI dan
/// Kemenkes serta ditinjau tenaga kesehatan sebelum rilis.
const _program = VaccineKind.imunisasi;
const _extra = VaccineKind.vaksin;

const vaccineMaster = <Vaccine>[
  Vaccine(
    'hepb0',
    'Hepatitis B (HB0)',
    _program,
    0,
    'Dalam 24 jam setelah lahir',
  ),
  Vaccine('bcg', 'BCG & Polio tetes 1', _program, 1, 'Usia 1 bulan'),
  Vaccine('dpt1', 'DPT-HB-Hib 1 & Polio tetes 2', _program, 2, 'Usia 2 bulan'),
  Vaccine('pcv1', 'PCV 1', _program, 2, 'Usia 2 bulan'),
  Vaccine('rv1', 'Rotavirus 1', _program, 2, 'Usia 2 bulan'),
  Vaccine('dpt2', 'DPT-HB-Hib 2 & Polio tetes 3', _program, 3, 'Usia 3 bulan'),
  Vaccine('dpt3', 'DPT-HB-Hib 3 & Polio tetes 4', _program, 4, 'Usia 4 bulan'),
  Vaccine('ipv1', 'Polio suntik (IPV) 1', _program, 4, 'Usia 4 bulan'),
  Vaccine('pcv2', 'PCV 2', _program, 4, 'Usia 4 bulan'),
  Vaccine('rv2', 'Rotavirus 2', _program, 4, 'Usia 4 bulan'),
  Vaccine('pcv3', 'PCV 3', _program, 6, 'Usia 6 bulan'),
  Vaccine(
    'rv3',
    'Rotavirus 3 (sesuai jenis vaksin)',
    _program,
    6,
    'Usia 6 bulan',
  ),
  Vaccine(
    'flu',
    'Influenza (diulang tiap tahun)',
    _extra,
    6,
    'Mulai usia 6 bulan',
  ),
  Vaccine('mr1', 'Campak-Rubela (MR) 1', _program, 9, 'Usia 9 bulan'),
  Vaccine('ipv2', 'Polio suntik (IPV) 2', _program, 9, 'Usia 9 bulan'),
  Vaccine(
    'je',
    'Japanese Encephalitis (daerah endemis)',
    _extra,
    9,
    'Usia 9 bulan',
  ),
  Vaccine('pcv4', 'PCV lanjutan', _program, 12, 'Usia 12-15 bulan'),
  Vaccine('hepa', 'Hepatitis A (2 dosis)', _extra, 12, 'Mulai usia 12 bulan'),
  Vaccine('varisela', 'Varisela / cacar air', _extra, 12, 'Usia 12-18 bulan'),
  Vaccine('dpt4', 'DPT-HB-Hib lanjutan & Polio', _program, 18, 'Usia 18 bulan'),
  Vaccine('mr2', 'Campak-Rubela (MR) 2', _program, 18, 'Usia 18 bulan'),
  Vaccine(
    'tifoid',
    'Tifoid (diulang tiap 3 tahun)',
    _extra,
    24,
    'Mulai usia 2 tahun',
  ),
];

class ImmunizationItem {
  const ImmunizationItem(this.vaccine, this.dueDate, this.status);
  final Vaccine vaccine;
  final DateTime dueDate;
  final ImmunizationStatus status;

  /// Sudah lewat jatuh tempo dan belum dikonfirmasi.
  bool overdue([DateTime? now]) =>
      status != ImmunizationStatus.sudah &&
      dueDate.isBefore(_dateOnly(now ?? DateTime.now()));
}

DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

DateTime _addMonths(DateTime d, int months) {
  final total = d.month - 1 + months;
  final y = d.year + total ~/ 12;
  final m = total % 12 + 1;
  final lastDay = DateTime(y, m + 1, 0).day;
  return DateTime(y, m, d.day > lastDay ? lastDay : d.day);
}

/// Jadwal otomatis dari tanggal lahir. "Segera" = jatuh tempo dalam 30 hari
/// ke depan atau sudah lewat tetapi belum lebih dari 30 hari.
List<ImmunizationItem> immunizationSchedule(Child child, [DateTime? now]) {
  final today = _dateOnly(now ?? DateTime.now());
  return [
    for (final v in vaccineMaster)
      () {
        final due = _addMonths(child.birthDate, v.ageMonths);
        final days = due.difference(today).inDays;
        final status = child.vaccinations.containsKey(v.id)
            ? ImmunizationStatus.sudah
            : (days <= 30 && days >= -30)
            ? ImmunizationStatus.segera
            : ImmunizationStatus.belum;
        return ImmunizationItem(v, due, status);
      }(),
  ];
}

/// Imunisasi program berikutnya yang belum dikonfirmasi (terdekat dari hari
/// ini). Vaksin tambahan tidak dimunculkan sebagai pengingat utama.
ImmunizationItem? nextImmunization(Child child, [DateTime? now]) {
  final today = now ?? DateTime.now();
  final pending =
      immunizationSchedule(child, today)
          .where(
            (e) =>
                e.vaccine.kind == VaccineKind.imunisasi &&
                e.status != ImmunizationStatus.sudah,
          )
          .toList()
        ..sort((a, b) => a.dueDate.compareTo(b.dueDate));
  if (pending.isEmpty) return null;
  // Utamakan yang jatuh tempo hari ini atau ke depan; bila tidak ada, yang terlewat terakhir.
  final upcoming = pending.where(
    (e) => !e.dueDate.isBefore(DateTime(today.year, today.month, today.day)),
  );
  return upcoming.isNotEmpty ? upcoming.first : pending.last;
}

/// Imunisasi program yang terlewat dan belum dikonfirmasi.
List<ImmunizationItem> overdueImmunizations(Child child, [DateTime? now]) => [
  for (final e in immunizationSchedule(child, now))
    if (e.vaccine.kind == VaccineKind.imunisasi && e.overdue(now)) e,
];

String countdownText(ImmunizationItem item, [DateTime? now]) {
  final today = now ?? DateTime.now();
  final d0 = DateTime(today.year, today.month, today.day);
  final days = item.dueDate.difference(d0).inDays;
  if (days > 0) return '$days hari lagi\u00A0!';
  if (days == 0) return 'hari ini\u00A0!';
  return 'terlewat ${-days} hari';
}
