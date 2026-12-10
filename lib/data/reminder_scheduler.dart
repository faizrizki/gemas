import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:timezone/timezone.dart' as tz;

import 'app_store.dart';
import 'logic/reminders.dart';

/// Penghubung ke notifikasi HP. Diganti tiruan di tes.
class ReminderScheduler {
  /// Dipanggil saat notifikasi diketuk, dengan id anak.
  ValueChanged<String>? onOpen;

  /// Id anak bila aplikasi dibuka lewat notifikasi.
  String? launchChildId;

  /// Minta izin notifikasi; true bila diizinkan.
  Future<bool> requestPermission() async => false;

  Future<bool> isAllowed() async => false;

  /// Ganti semua pengingat terjadwal dengan [reminders].
  Future<void> replaceAll(List<Reminder> reminders) async {}

  Future<void> showTest() async {}
}

const _details = NotificationDetails(
  android: AndroidNotificationDetails(
    'imunisasi',
    'Pengingat Imunisasi',
    channelDescription: 'Pengingat sebelum jadwal imunisasi anak',
    importance: Importance.high,
    priority: Priority.high,
    // Nama anak tidak ditampilkan di layar terkunci.
    visibility: NotificationVisibility.private,
    styleInformation: BigTextStyleInformation(''),
  ),
  iOS: DarwinNotificationDetails(),
);

class LocalReminderScheduler extends ReminderScheduler {
  final _plugin = FlutterLocalNotificationsPlugin();
  Future<void> _queue = Future.value();

  AndroidFlutterLocalNotificationsPlugin? get _android => _plugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >();

  IOSFlutterLocalNotificationsPlugin? get _ios => _plugin
      .resolvePlatformSpecificImplementation<
        IOSFlutterLocalNotificationsPlugin
      >();

  Future<void> init() async {
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('ic_notification'),
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      ),
      onDidReceiveNotificationResponse: (r) {
        final id = r.payload;
        if (id != null && id.isNotEmpty) onOpen?.call(id);
      },
    );
    final launch = await _plugin.getNotificationAppLaunchDetails();
    if (launch?.didNotificationLaunchApp ?? false) {
      launchChildId = launch!.notificationResponse?.payload;
    }
  }

  @override
  Future<bool> requestPermission() async {
    final android = _android;
    if (android != null) {
      return await android.requestNotificationsPermission() ?? false;
    }
    return await _ios?.requestPermissions(alert: true, sound: true) ?? false;
  }

  @override
  Future<bool> isAllowed() async {
    final android = _android;
    if (android != null) {
      return await android.areNotificationsEnabled() ?? false;
    }
    return (await _ios?.checkPermissions())?.isEnabled ?? false;
  }

  @override
  Future<void> replaceAll(List<Reminder> reminders) =>
      // Diantrikan agar dua perubahan beruntun tidak saling menimpa.
      _queue = _queue.then((_) async {
        try {
          await _plugin.cancelAllPendingNotifications();
          for (final (i, r) in reminders.indexed) {
            await _plugin.zonedSchedule(
              id: i + 1,
              title: r.title,
              body: r.body,
              scheduledDate: tz.TZDateTime.from(r.when, tz.UTC),
              notificationDetails: _details,
              // Tidak perlu izin alarm presisi; bisa mundur sampai sekitar 1 jam.
              androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
              payload: r.childId,
            );
          }
        } catch (e, s) {
          FlutterError.reportError(
            FlutterErrorDetails(exception: e, stack: s, library: 'pengingat'),
          );
        }
      });

  @override
  Future<void> showTest() => _plugin.show(
    id: 0,
    title: 'Notifikasi percobaan',
    body: 'Pengingat imunisasi Gemas akan tampil seperti ini.',
    notificationDetails: _details,
  );
}

final reminderSchedulerProvider = Provider<ReminderScheduler>(
  (ref) => ReminderScheduler(),
);

/// Menjadwalkan ulang setiap data anak atau saklar pengingat berubah.
final reminderSyncProvider = Provider<void>((ref) {
  final (on, children) = ref.watch(
    appStoreProvider.select((s) => (s.reminders, s.children)),
  );
  ref
      .watch(reminderSchedulerProvider)
      .replaceAll(on ? plannedReminders(children, DateTime.now()) : const []);
});
