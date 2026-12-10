import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'data/app_store.dart';
import 'data/backup_files.dart';
import 'data/reminder_scheduler.dart';
import 'data/voice.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('id_ID');
  final prefs = await SharedPreferences.getInstance();

  LicenseRegistry.addLicense(() async* {
    for (final (font, file) in [
      ('Poppins', 'OFL-Poppins.txt'),
      ('Atkinson Hyperlegible', 'OFL-Atkinson.txt'),
    ]) {
      yield LicenseEntryWithLineBreaks([
        font,
      ], await rootBundle.loadString('assets/fonts/$file'));
    }
  });

  // Gagal menyiapkan notifikasi tidak boleh menghalangi aplikasi dibuka.
  final scheduler = LocalReminderScheduler();
  try {
    await scheduler.init();
  } catch (e, s) {
    FlutterError.reportError(FlutterErrorDetails(exception: e, stack: s));
  }

  runApp(
    ProviderScope(
      overrides: [
        prefsProvider.overrideWithValue(prefs),
        reminderSchedulerProvider.overrideWithValue(scheduler),
        voiceProvider.overrideWithValue(DeviceVoice()),
        backupFilesProvider.overrideWithValue(DeviceBackupFiles()),
      ],
      child: const GemasApp(),
    ),
  );
}
