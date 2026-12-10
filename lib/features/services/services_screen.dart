import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../data/app_store.dart';
import '../../data/mock/mock_data.dart';
import '../shared/widgets.dart';
import '../shell/coming_soon.dart';
import 'places.dart';

/// Tab Layanan: jadwal imunisasi, posyandu terdekat, dan rekomendasi dokter.
class ServicesScreen extends ConsumerWidget {
  const ServicesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final child = ref.watch(
      appStoreProvider.select((s) => s.children.firstOrNull),
    );
    // Dokter yang punya foto ditampilkan lebih dulu, seperti pada desain.
    final doctors = [...doctorList]
      ..sort((a, b) => (a.image == null ? 1 : 0) - (b.image == null ? 1 : 0));

    return Scaffold(
      floatingActionButton: const _ChatButton(),
      body: StatusBarStrip(
        child: ListView(
          // Ruang bawah agar tombol ChatBot tidak menutupi isi.
          padding: const EdgeInsets.only(bottom: 96),
          children: [
            Stack(
              children: [
                const Positioned.fill(
                  bottom: 40,
                  child: BlueHeader(child: SizedBox.expand()),
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    24,
                    MediaQuery.paddingOf(context).top + 20,
                    12,
                    0,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Selamat datang, Bunda',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 20,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Mari cegah Stunting dengan penuhi gizi harian',
                                  style: Theme.of(context).textTheme.bodySmall
                                      ?.copyWith(
                                        color: Colors.white,
                                        fontSize: 14,
                                      ),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            tooltip: 'Pengaturan',
                            icon: const AppIcon('setelan', color: Colors.white),
                            onPressed: () => context.push('/pengaturan'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Padding(
                        padding: const EdgeInsets.only(right: 12),
                        child: Card(
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(24, 16, 16, 16),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        child?.name ?? 'Data anak belum ada',
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w600,
                                          color: Theme.of(
                                            context,
                                          ).colorScheme.primary,
                                        ),
                                      ),
                                      Text(
                                        child == null
                                            ? 'Tambahkan untuk melihat jadwal'
                                            : 'Lihat jadwal imunisasi disini',
                                        style: const TextStyle(fontSize: 12),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                SmallButton(
                                  child == null ? 'Tambah' : 'Lihat',
                                  onPressed: () => context.push(
                                    child == null
                                        ? '/anak/baru'
                                        : '/anak/${child.id}/imunisasi',
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SectionTitle(
                    'Posyandu Terdekat',
                    action: 'Lihat semua',
                    onAction: () => context.push('/posyandu'),
                  ),
                  FeaturedPosyandu(posyandu: posyanduList.first),
                  const Divider(color: AppColors.divider, height: 24),
                  const SectionTitle('Rekomendasi Dokter Terdekat'),
                  const SizedBox(height: 8),
                  for (final d in doctors) DoctorCard(doctor: d),
                  const SampleNotice(
                    'Posyandu dan dokter di atas hanya contoh dan fotonya '
                    'sekadar ilustrasi. Jarak tidak dihitung dari lokasi Anda.',
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ChatButton extends StatelessWidget {
  const _ChatButton();

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: 'ChatBot',
    child: GestureDetector(
      onTap: () => showComingSoon(context, 'ChatBot'),
      child: const Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Material(
            elevation: 3,
            shape: CircleBorder(),
            child: ContentImage(
              'assets/images/konten/chatbot.jpg',
              width: 52,
              height: 52,
              radius: 26,
            ),
          ),
          SizedBox(height: 4),
          Text(
            'ChatBot',
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    ),
  );
}
