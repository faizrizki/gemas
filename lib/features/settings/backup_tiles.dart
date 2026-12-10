import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/app_store.dart';
import '../../data/backup_files.dart';
import '../../data/logic/backup.dart';

/// Cadangkan dan pulihkan data anak ke/dari file.
class BackupTiles extends ConsumerWidget {
  const BackupTiles({super.key});

  Future<bool> _ask(
    BuildContext context,
    String title,
    String message,
    String action,
  ) async =>
      await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(title),
          content: SingleChildScrollView(child: Text(message)),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Batal'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(action),
            ),
          ],
        ),
      ) ??
      false;

  void _say(ScaffoldMessengerState messenger, String text) =>
      messenger.showSnackBar(SnackBar(content: Text(text)));

  Future<void> _export(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    final files = ref.read(backupFilesProvider);
    final state = ref.read(appStoreProvider);
    if (state.children.isEmpty) {
      return _say(messenger, 'Belum ada data anak untuk dicadangkan.');
    }
    final ok = await _ask(
      context,
      'Cadangkan data?',
      'File cadangan berisi nama, tanggal lahir, dan data kesehatan anak '
          'tanpa kata sandi. Simpan di tempat yang aman dan jangan bagikan ke '
          'orang lain.',
      'Simpan File',
    );
    if (!ok) return;
    final now = DateTime.now();
    final date = now.toIso8601String().substring(0, 10);
    try {
      final saved = await files.save(
        'cadangan-gemas-$date.json',
        encodeBackup(state.children, state.bookmarks, now),
      );
      if (saved) _say(messenger, 'Cadangan tersimpan.');
    } catch (_) {
      _say(messenger, 'Cadangan gagal disimpan.');
    }
  }

  Future<void> _import(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    final store = ref.read(appStoreProvider.notifier);
    try {
      final text = await ref.read(backupFilesProvider).open();
      if (text == null || !context.mounted) return;
      final backup = decodeBackup(text);
      final ok = await _ask(
        context,
        'Pulihkan data?',
        'Cadangan berisi ${backup.children.length} anak. Data anak yang sama '
            'di HP ini akan diganti dengan isi cadangan; anak lain tetap ada.',
        'Pulihkan',
      );
      if (!ok) return;
      await store.restore(backup);
      _say(messenger, 'Data dipulihkan.');
    } on FormatException catch (e) {
      _say(messenger, e.message);
    } catch (_) {
      _say(messenger, 'File tidak bisa dibaca.');
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) => Column(
    children: [
      ListTile(
        leading: const Icon(Icons.save_alt),
        title: const Text('Cadangkan Data'),
        subtitle: const Text('Simpan data anak ke file'),
        onTap: () => _export(context, ref),
      ),
      ListTile(
        leading: const Icon(Icons.restore),
        title: const Text('Pulihkan Data'),
        subtitle: const Text('Ambil dari file cadangan'),
        onTap: () => _import(context, ref),
      ),
    ],
  );
}
