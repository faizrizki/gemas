import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../data/app_store.dart';
import '../../data/demo.dart';
import '../../data/mock/mock_data.dart';
import 'backup_tiles.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  Future<void> _deleteAll(BuildContext context, WidgetRef ref) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus semua data?'),
        content: const Text(
          'Data anak dan pengaturan di HP ini dihapus permanen dan tidak '
          'bisa dikembalikan.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    final router = GoRouter.of(context);
    await ref.read(appStoreProvider.notifier).clearAll();
    router.go('/onboarding');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(appStoreProvider);
    final store = ref.read(appStoreProvider.notifier);
    final demo = ref.watch(demoProvider);
    final heading = Theme.of(
      context,
    ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600);

    return Scaffold(
      appBar: AppBar(title: const Text('Pengaturan')),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 8),
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text('Aksesibilitas', style: heading),
          ),
          SwitchListTile(
            secondary: const Icon(Icons.dark_mode_outlined),
            title: const Text('Mode Gelap'),
            value: state.darkMode,
            onChanged: store.setDarkMode,
          ),
          SwitchListTile(
            secondary: const Icon(Icons.text_fields),
            title: const Text('Font Lebih Besar'),
            value: state.largeFont,
            onChanged: store.setLargeFont,
          ),
          if (!demo) ...[
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text('Data', style: heading),
            ),
            const BackupTiles(),
          ],
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text('Lainnya', style: heading),
          ),
          if (!demo)
            ListTile(
              leading: const Icon(Icons.notifications_outlined),
              title: const Text('Pengingat Imunisasi'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push('/notifikasi'),
            ),
          ListTile(
            leading: const Icon(Icons.help_outline),
            title: const Text('Soal Sering Ditanya'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/pengaturan/faq'),
          ),
          ListTile(
            leading: const Icon(Icons.privacy_tip_outlined),
            title: const Text('Kebijakan Privasi'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/pengaturan/privasi'),
          ),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text('Tentang Aplikasi'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/pengaturan/tentang'),
          ),
          ListTile(
            leading: const Icon(Icons.delete_forever_outlined),
            title: const Text('Hapus Semua Data'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _deleteAll(context, ref),
          ),
          const Padding(
            padding: EdgeInsets.all(24),
            child: Text(
              'Gemas - OryzaSativa ©2024',
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }
}

class FaqScreen extends StatelessWidget {
  const FaqScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Soal Sering Ditanya')),
      body: ListView(
        children: [
          for (final (question, answer) in faqList)
            ExpansionTile(
              title: Text(question),
              childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              expandedCrossAxisAlignment: CrossAxisAlignment.start,
              children: [Text(answer)],
            ),
        ],
      ),
    );
  }
}

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tentang Aplikasi')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Center(
            child: Image.asset(
              'assets/images/logo.png',
              height: 96,
              excludeFromSemantics: true,
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Gemas - Generasi Emas Anti Stunting',
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          const Text(
            'Gemas membantu orang tua memantau tumbuh kembang anak. Informasi '
            'di aplikasi bukan diagnosis dan tidak menggantikan pemeriksaan '
            'tenaga kesehatan.',
          ),
          const SizedBox(height: 12),
          const Text(
            'Privasi: pada versi ini data anak hanya disimpan di HP Anda dan '
            'tidak dikirim ke server.',
          ),
          TextButton(
            onPressed: () => context.push('/pengaturan/privasi'),
            child: const Text('Baca Kebijakan Privasi'),
          ),
          const SizedBox(height: 12),
          const Text(
            'Desain dan logo: tim OryzaSativa, Universitas Telkom '
            '(INVENTION 2024).',
          ),
          const SizedBox(height: 24),
          OutlinedButton(
            onPressed: () =>
                showLicensePage(context: context, applicationName: 'Gemas'),
            child: const Text('Lisensi'),
          ),
        ],
      ),
    );
  }
}
