import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/format.dart';
import '../../core/theme/app_colors.dart';
import '../../data/app_store.dart';
import '../../data/mock/mock_data.dart';
import '../shared/widgets.dart';
import '../shell/coming_soon.dart';
import 'places.dart';

/// Tab Layanan: pintasan, posyandu, dan rekomendasi dokter.
class ServicesScreen extends ConsumerWidget {
  const ServicesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final children = ref.watch(appStoreProvider.select((s) => s.children));
    final childId = children.firstOrNull?.id;
    final theme = Theme.of(context);
    final heading = theme.textTheme.titleMedium?.copyWith(
      fontWeight: FontWeight.w600,
    );

    void openForChild(String page) =>
        context.push(childId == null ? '/anak/baru' : '/anak/$childId/$page');

    Widget shortcut(String label, IconData icon, bool pink, VoidCallback tap) =>
        Expanded(
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: tap,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 24,
                    backgroundColor: theme.brightness == Brightness.dark
                        ? Colors.white10
                        : pink
                        ? AppColors.pinkSoft
                        : AppColors.primarySoft,
                    child: Icon(
                      icon,
                      color: pink
                          ? AppColors.accentPink
                          : theme.colorScheme.primary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    label,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.labelSmall?.copyWith(
                      letterSpacing: 0,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );

    return Scaffold(
      appBar: AppBar(title: const Text('Semua Layanan, Satu Tempat')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showComingSoon(context, 'ChatBot'),
        icon: const ContentImage(
          'assets/images/konten/chatbot.jpg',
          width: 32,
          height: 32,
          radius: 16,
        ),
        label: const Text('ChatBot'),
      ),
      body: ListView(
        // Ruang bawah agar tombol ChatBot tidak menutupi isi.
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final c in children)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: Card(
                      child: InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: () => context.push('/anak/${c.id}'),
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                c.name,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Text(
                                '${c.gender.label} • '
                                '${formatAge(c.ageMonths())}',
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                if (children.isEmpty)
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 48),
                    ),
                    onPressed: () => context.push('/anak/baru'),
                    icon: const Icon(Icons.add),
                    label: const Text('Tambahkan Anak'),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              shortcut(
                'AR Pengukuran',
                Icons.view_in_ar,
                false,
                () => showComingSoon(context, 'AR Pengukuran'),
              ),
              shortcut(
                'Jadwal Imunisasi',
                Icons.event_available,
                true,
                () => openForChild('imunisasi'),
              ),
              shortcut(
                'Posyandu Terdekat',
                Icons.local_hospital_outlined,
                false,
                () => context.push('/posyandu'),
              ),
              shortcut(
                'Grafik Tumbuh',
                Icons.show_chart,
                true,
                () => openForChild('grafik'),
              ),
            ],
          ),
          const SampleNotice(
            'Posyandu dan dokter di bawah ini hanya contoh dan fotonya sekadar '
            'ilustrasi. Jarak tidak dihitung dari lokasi Anda.',
          ),
          const SizedBox(height: 8),
          Text('Posyandu Terdekat', style: heading),
          const SizedBox(height: 8),
          for (final p in posyanduList) PosyanduCard(posyandu: p),
          const SizedBox(height: 8),
          Text('Rekomendasi Dokter', style: heading),
          const SizedBox(height: 8),
          for (final d in doctorList) DoctorCard(doctor: d),
        ],
      ),
    );
  }
}
