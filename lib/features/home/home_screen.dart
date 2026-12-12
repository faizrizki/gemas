import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/format.dart';
import '../../core/theme/app_colors.dart';
import '../../data/app_store.dart';
import '../../data/demo.dart';
import '../../data/logic/immunization.dart';
import '../../data/mock/mock_data.dart';
import '../../data/models/child.dart';
import '../education/education_screen.dart';
import '../shared/widgets.dart';
import '../shell/coming_soon.dart';

/// (label, ikon desain atau null untuk gambar ChatBot, warna ikon, latar).
const _services = [
  ('AR Pengukuran', 'ar', null, Color(0x1A6B27FD)),
  ('Riwayat Pengukuran', 'riwayat', null, Color(0x1A009345)),
  ('Grafik Pertumbuhan', 'grafik', null, Color(0xFFFDD7FA)),
  ('Posyandu Terdekat', 'posyandu', null, Color(0x1A6B27FD)),
  ('Jadwal Imunisasi', 'jadwal', null, Color(0x1A009345)),
  ('Resep MPASI', 'resep', null, Color(0x1AED204C)),
  ('ChatBot', null, null, Color(0x1A2396FE)),
  ('Dokter', 'dokter', null, Color(0xFFFDD7FA)),
];

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final children = ref.watch(appStoreProvider.select((s) => s.children));

    // Imunisasi program yang paling dekat di antara semua anak.
    (Child, ImmunizationItem)? next;
    var overdue = 0;
    for (final c in children) {
      overdue += overdueImmunizations(c).length;
      final item = nextImmunization(c);
      if (item == null) continue;
      if (next == null || item.dueDate.isBefore(next.$2.dueDate)) {
        next = (c, item);
      }
    }

    return Scaffold(
      body: StatusBarStrip(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            _Header(children: children),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 12, 24, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (next != null) ...[
                    _ImmunizationBanner(
                      child: next.$1,
                      item: next.$2,
                      overdue: overdue,
                    ),
                    const SizedBox(height: 16),
                  ],
                  const SectionTitle('Layanan Kami'),
                  const SizedBox(height: 8),
                  _ServiceGrid(childId: children.firstOrNull?.id),
                  const _TrialNotice(),
                  const SizedBox(height: 8),
                  SectionTitle(
                    'Rekomendasi Artikel',
                    action: 'Selengkapnya',
                    onAction: () => context.go('/edukasi'),
                  ),
                ],
              ),
            ),
            ArticleCarousel(
              articles: articleList.take(5).toList(),
              padding: const EdgeInsets.fromLTRB(24, 4, 16, 16),
            ),
          ],
        ),
      ),
    );
  }
}

class _Header extends ConsumerWidget {
  const _Header({required this.children});
  final List<Child> children;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Stack(
      children: [
        // Biru hanya sampai setengah kartu anak, seperti pada desain.
        const Positioned.fill(
          bottom: 46,
          child: BlueHeader(child: SizedBox.expand()),
        ),
        Padding(
          padding: EdgeInsets.only(top: MediaQuery.paddingOf(context).top + 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(left: 24, right: 12),
                child: Row(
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
                            'Mari cegah Stunting dengan penuhi gizi harian si kecil',
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(color: Colors.white, fontSize: 14),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'Pengaturan',
                      icon: const AppIcon('setelan', color: Colors.white),
                      onPressed: () => context.push('/pengaturan'),
                    ),
                    if (!ref.watch(demoProvider))
                      IconButton(
                        tooltip: 'Notifikasi',
                        icon: const AppIcon('lonceng', color: Colors.white),
                        onPressed: () => context.push('/notifikasi'),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              LayoutBuilder(
                builder: (context, constraints) => SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.fromLTRB(24, 4, 16, 8),
                  child: IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (final c in children) ...[
                          SizedBox(
                            width: constraints.maxWidth * .63,
                            child: _ChildCard(child: c),
                          ),
                          const SizedBox(width: 8),
                        ],
                        SizedBox(
                          width: constraints.maxWidth * .45,
                          child: const _AddChildCard(),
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
    );
  }
}

class _AddChildCard extends StatelessWidget {
  const _AddChildCard();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(
          color: scheme.primary.withValues(alpha: .35),
          width: 2,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: () => context.push('/anak/baru'),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  'Tambahkan Anak',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: scheme.primary,
                  ),
                ),
              ),
              Icon(Icons.chevron_right, color: scheme.primary),
            ],
          ),
        ),
      ),
    );
  }
}

class _ChildCard extends StatelessWidget {
  const _ChildCard({required this.child});
  final Child child;

  @override
  Widget build(BuildContext context) {
    final m = child.latest;
    final male = child.gender == Gender.male;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final detail = TextStyle(
      fontSize: 12,
      fontWeight: FontWeight.w600,
      color: dark ? Colors.white70 : AppColors.textMuted,
    );
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: () => context.push('/anak/${child.id}'),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      child.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (m != null)
                      Text(
                        '${formatNumber(m.weightKg)} kg • '
                        '${formatNumber(m.heightCm)} cm',
                        style: detail,
                      ),
                    Row(
                      children: [
                        Icon(
                          male ? Icons.male : Icons.female,
                          size: 16,
                          semanticLabel: child.gender.label,
                          color: male
                              ? Theme.of(context).colorScheme.primary
                              : AppColors.accentPink,
                        ),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            formatAge(child.ageMonths()),
                            style: detail,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right,
                size: 28,
                color: Theme.of(context).colorScheme.primary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ImmunizationBanner extends StatelessWidget {
  const _ImmunizationBanner({
    required this.child,
    required this.item,
    required this.overdue,
  });
  final Child child;
  final ImmunizationItem item;
  final int overdue;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    const white = TextStyle(color: Colors.white);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: dark ? const Color(0xFF2B3F70) : AppColors.primary,
        borderRadius: BorderRadius.circular(12),
      ),
      child: TextWithAction(
        text: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              child.name,
              style: white.copyWith(fontWeight: FontWeight.w600),
            ),
            Text('Jadwal imunisasi: ${countdownText(item)}', style: white),
            Text(item.vaccine.name, style: white),
            if (overdue > 0)
              Text(
                '$overdue imunisasi terlewat belum dikonfirmasi',
                style: white.copyWith(fontWeight: FontWeight.w600),
              ),
          ],
        ),
        action: TextButton(
          style: TextButton.styleFrom(
            backgroundColor: AppColors.accentBlue,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(3),
            ),
            textStyle: Theme.of(
              context,
            ).textTheme.labelMedium?.copyWith(fontSize: 12),
          ),
          onPressed: () => context.push('/anak/${child.id}/imunisasi'),
          child: const Text('Cek Disini'),
        ),
      ),
    );
  }
}

class _ServiceGrid extends ConsumerWidget {
  const _ServiceGrid({required this.childId});

  /// Anak yang dibuka pertama pada layanan per anak (null: belum ada anak).
  final String? childId;

  static const _routes = {
    'Jadwal Imunisasi': 'imunisasi',
    'Grafik Pertumbuhan': 'grafik',
  };

  void _open(BuildContext context, WidgetRef ref, String label) {
    final route = _routes[label];
    final tab = switch (label) {
      'Resep MPASI' => EducationTab.resep,
      _ => null,
    };
    if (tab != null) {
      ref.read(educationTabProvider.notifier).select(tab);
      context.go('/edukasi');
    } else if (label == 'Riwayat Pengukuran') {
      context.push(childId == null ? '/anak/baru' : '/anak/$childId/grafik');
    } else if (label == 'Posyandu Terdekat') {
      context.push('/posyandu');
    } else if (label == 'ChatBot') {
      context.push('/chatbot');
    } else if (label == 'Dokter') {
      context.go('/layanan');
    } else if (route == null) {
      showComingSoon(context, label);
    } else {
      context.push(childId == null ? '/anak/baru' : '/anak/$childId/$route');
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return LayoutBuilder(
      builder: (context, constraints) {
        // Kurangi kolom bila teks diperbesar agar label tidak terpotong.
        final columns = MediaQuery.textScalerOf(context).scale(14) > 17 ? 3 : 4;
        final width = constraints.maxWidth / columns;
        return Wrap(
          children: [
            for (final (label, icon, _, background) in _services)
              SizedBox(
                width: width,
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () => _open(context, ref, label),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Column(
                      children: [
                        if (icon == null)
                          const ContentImage(
                            'assets/images/konten/chatbot.jpg',
                            width: 40,
                            height: 40,
                            radius: 20,
                          )
                        else
                          Container(
                            width: 40,
                            height: 40,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: dark ? Colors.white : background,
                            ),
                            child: AppIcon(icon),
                          ),
                        const SizedBox(height: 8),
                        Text(
                          label,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 10,
                            height: 1.2,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

/// Selama uji coba, selalu tampil agar tidak dijadikan dasar keputusan medis.
class _TrialNotice extends ConsumerWidget {
  const _TrialNotice();

  @override
  Widget build(BuildContext context, WidgetRef ref) => SampleNotice(
    ref.watch(demoProvider)
        ? 'Demo portofolio dengan data contoh. Bukan alat medis.'
        : 'Versi uji coba. Jadwal imunisasi dan isi artikel belum ditinjau '
              'tenaga kesehatan.',
  );
}
