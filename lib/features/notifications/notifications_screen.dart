import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/format.dart';
import '../../data/app_store.dart';
import '../../data/logic/reminders.dart';
import '../../data/reminder_scheduler.dart';
import '../shared/widgets.dart';

/// Saklar pengingat imunisasi dan daftar pengingat yang akan datang.
class NotificationsScreen extends ConsumerStatefulWidget {
  const NotificationsScreen({super.key});

  @override
  ConsumerState<NotificationsScreen> createState() =>
      _NotificationsScreenState();
}

class _NotificationsScreenState extends ConsumerState<NotificationsScreen> {
  /// false bila izin dicabut lewat Setelan HP.
  var _allowed = true;

  @override
  void initState() {
    super.initState();
    if (!ref.read(appStoreProvider).reminders) return;
    ref.read(reminderSchedulerProvider).isAllowed().then((v) {
      if (mounted) setState(() => _allowed = v);
    });
  }

  Future<void> _toggle(bool on) async {
    final store = ref.read(appStoreProvider.notifier);
    if (!on) return store.setReminders(false);
    final messenger = ScaffoldMessenger.of(context);
    final ok = await ref.read(reminderSchedulerProvider).requestPermission();
    if (!ok) {
      messenger.showSnackBar(
        const SnackBar(
          content: Text(
            'Izin notifikasi belum diberikan. Aktifkan lewat Setelan HP > '
            'Aplikasi > Gemas > Notifikasi.',
          ),
        ),
      );
      return;
    }
    if (mounted) setState(() => _allowed = true);
    await store.setReminders(true);
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(appStoreProvider);
    final upcoming = state.reminders
        ? plannedReminders(state.children, DateTime.now())
        : const <Reminder>[];

    return Scaffold(
      appBar: AppBar(title: const Text('Notifikasi')),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 8),
        children: [
          SwitchListTile(
            title: const Text('Pengingat Imunisasi'),
            subtitle: const Text(
              '7 hari dan 1 hari sebelum jadwal, antara pukul 09.00 dan 10.00',
            ),
            value: state.reminders,
            onChanged: _toggle,
          ),
          if (state.reminders) ...[
            if (!_allowed)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  'Notifikasi Gemas dimatikan di Setelan HP, jadi pengingat '
                  'tidak akan muncul.',
                  style: TextStyle(color: riskColor(context)),
                ),
              ),
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'Di HP Xiaomi, OPPO, vivo dan sejenisnya, aktifkan juga "Mulai '
                'otomatis" untuk Gemas agar pengingat tetap muncul. Jangan '
                'hanya mengandalkan notifikasi; periksa juga Buku KIA.',
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: OutlinedButton.icon(
                onPressed: () => ref.read(reminderSchedulerProvider).showTest(),
                icon: const Icon(Icons.notifications_active_outlined),
                label: const Text('Coba notifikasi'),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
              child: Text(
                'Pengingat berikutnya',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            if (upcoming.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: Text('Belum ada jadwal yang perlu diingatkan.'),
              ),
            for (final r in upcoming.take(10))
              ListTile(
                leading: const Icon(Icons.event_available),
                title: Text(r.title),
                subtitle: Text('Muncul ${formatDate(r.when)}\n${r.body}'),
                isThreeLine: true,
              ),
          ],
        ],
      ),
    );
  }
}
