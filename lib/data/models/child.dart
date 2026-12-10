enum Gender {
  male('Laki-laki'),
  female('Perempuan');

  const Gender(this.label);
  final String label;
}

/// Satu catatan pengukuran. [source]: `profil`, `manual`, atau `ar`.
class Measurement {
  const Measurement({
    required this.id,
    required this.date,
    required this.heightCm,
    required this.weightKg,
    this.headCm,
    this.source = 'manual',
    this.lying,
  });

  final String id;
  final DateTime date;
  final double heightCm;
  final double weightKg;
  final double? headCm;
  final String source;

  /// Posisi ukur: true telentang, false berdiri, null tidak dicatat.
  final bool? lying;

  String get sourceLabel => switch (source) {
    'ar' => 'AR (perkiraan)',
    'profil' => 'Profil anak',
    _ => 'Manual',
  };

  Map<String, dynamic> toJson() => {
    'id': id,
    'date': date.toIso8601String(),
    'heightCm': heightCm,
    'weightKg': weightKg,
    'headCm': headCm,
    'source': source,
    'lying': lying,
  };

  factory Measurement.fromJson(Map<String, dynamic> j) => Measurement(
    id: j['id'] as String,
    date: DateTime.parse(j['date'] as String),
    heightCm: (j['heightCm'] as num).toDouble(),
    weightKg: (j['weightKg'] as num).toDouble(),
    headCm: (j['headCm'] as num?)?.toDouble(),
    source: j['source'] as String? ?? 'manual',
    lying: j['lying'] as bool?,
  );
}

class Child {
  const Child({
    required this.id,
    required this.name,
    required this.gender,
    required this.birthDate,
    this.measurements = const [],
    this.vaccinations = const {},
  });

  final String id;
  final String name;
  final Gender gender;
  final DateTime birthDate;
  final List<Measurement> measurements;

  /// Dosis yang sudah dikonfirmasi orang tua: id vaksin -> tanggal diberikan
  /// (null bila tanggalnya tidak diingat).
  final Map<String, DateTime?> vaccinations;

  /// Usia dalam bulan penuh pada [now].
  int ageMonths([DateTime? now]) {
    final n = now ?? DateTime.now();
    var m = (n.year - birthDate.year) * 12 + n.month - birthDate.month;
    if (n.day < birthDate.day) m--;
    return m < 0 ? 0 : m;
  }

  /// Pengukuran terbaru (null bila belum ada). Pada tanggal yang sama, yang
  /// dicatat belakangan menang.
  Measurement? get latest {
    Measurement? best;
    for (final m in measurements) {
      if (best == null || !m.date.isBefore(best.date)) best = m;
    }
    return best;
  }

  Child copyWith({
    String? name,
    Gender? gender,
    DateTime? birthDate,
    List<Measurement>? measurements,
    Map<String, DateTime?>? vaccinations,
  }) => Child(
    id: id,
    name: name ?? this.name,
    gender: gender ?? this.gender,
    birthDate: birthDate ?? this.birthDate,
    measurements: measurements ?? this.measurements,
    vaccinations: vaccinations ?? this.vaccinations,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'gender': gender.name,
    'birthDate': birthDate.toIso8601String(),
    'measurements': measurements.map((e) => e.toJson()).toList(),
    'vaccinations': {
      for (final e in vaccinations.entries) e.key: e.value?.toIso8601String(),
    },
  };

  factory Child.fromJson(Map<String, dynamic> j) => Child(
    id: j['id'] as String,
    name: j['name'] as String,
    gender: Gender.values.byName(j['gender'] as String),
    birthDate: DateTime.parse(j['birthDate'] as String),
    measurements: (j['measurements'] as List)
        .map((e) => Measurement.fromJson(e as Map<String, dynamic>))
        .toList(),
    vaccinations: {
      for (final e
          in (j['vaccinations'] as Map<String, dynamic>? ?? const {}).entries)
        e.key: e.value == null ? null : DateTime.parse(e.value as String),
    },
  );
}
