import 'dart:convert';

import '../models/child.dart';

class Backup {
  const Backup(this.children, this.bookmarks);
  final List<Child> children;
  final Set<String> bookmarks;
}

const _version = 1;

String encodeBackup(
  List<Child> children,
  Set<String> bookmarks,
  DateTime now,
) => const JsonEncoder.withIndent('  ').convert({
  'app': 'gemas',
  'version': _version,
  'exportedAt': now.toIso8601String(),
  'children': [for (final c in children) c.toJson()],
  'bookmarks': bookmarks.toList(),
});

/// Melempar [FormatException] berisi pesan untuk pengguna bila file bukan
/// cadangan Gemas yang utuh.
Backup decodeBackup(String text) {
  const invalid = FormatException('File ini bukan cadangan Gemas yang utuh.');
  try {
    final json = jsonDecode(text) as Map<String, dynamic>;
    if (json['app'] != 'gemas') throw invalid;
    if ((json['version'] as int) > _version) {
      throw const FormatException(
        'Cadangan ini dibuat oleh Gemas versi lebih baru. Perbarui aplikasi.',
      );
    }
    return Backup(
      [
        for (final c in json['children'] as List)
          Child.fromJson(c as Map<String, dynamic>),
      ],
      {for (final b in json['bookmarks'] as List) b as String},
    );
  } on FormatException catch (e) {
    // Pesan jsonDecode berbahasa Inggris; ganti dengan pesan kita.
    throw e.source == null ? e : invalid;
  } catch (_) {
    throw invalid;
  }
}
