import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
import '../shell/coming_soon.dart';

const _services = [
  ('AR Pengukuran', Icons.view_in_ar, false),
  ('Video', Icons.play_circle_outline, true),
  ('ChatBot', Icons.smart_toy_outlined, false),
  ('Jadwal Imunisasi', Icons.event_available, true),
  ('Resep MPASI', Icons.restaurant_menu, true),
  ('Posyandu Terdekat', Icons.local_hospital_outlined, false),
  ('Grafik Pertumbuhan', Icons.show_chart, true),
  ('Dokter', Icons.people_outline, false),
];

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final children = ref.watch(appStoreProvider.select((s) => s.children));
    final theme = Theme.of(context);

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
      body: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            _Header(children: children),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const _TrialNotice(),
                  const SizedBox(height: 16),
                  if (next != null) ...[
                    _ImmunizationBanner(
                      child: next.$1,
                      item: next.$2,
                      overdue: overdue,
                    ),
                    const SizedBox(height: 16),
                  ],
                  Text(
                    'Layanan Kami',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  _ServiceGrid(childId: children.firstOrNull?.id),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Artikel Pilihan',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: () => context.go('/edukasi'),
                        child: const Text('Lihat semua'),
                      ),
                    ],
                  ),
                  for (final a in articleList)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Card(
                        child: ListTile(
                          leading: const Icon(Icons.article_outlined),
                          title: Text(a.title),
                          subtitle: Text(a.date),
                          onTap: () => context.push('/artikel/${a.id}'),
                        ),
                      ),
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

class _Header extends ConsumerWidget {
  const _Header({required this.children});
  final List<Child> children;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      color: dark ? const Color(0xFF223A75) : AppColors.primary,
      padding: EdgeInsets.fromLTRB(
        16,
        MediaQuery.paddingOf(context).top + 12,
        0,
        16,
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
                    Text(
                      'Selamat datang, Bunda',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const Text(
                      'Mari cegah stunting dengan penuhi gizi harian si kecil',
                      style: TextStyle(color: Colors.white),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Pengaturan',
                color: Colors.white,
                icon: const Icon(Icons.settings_outlined),
                onPressed: () => context.push('/pengaturan'),
              ),
              if (!ref.watch(demoProvider))
                IconButton(
                  tooltip: 'Notifikasi',
                  color: Colors.white,
                  icon: const Icon(Icons.notifications_outlined),
                  onPressed: () => context.push('/notifikasi'),
                ),
            ],
          ),
          const SizedBox(height: 12),
          LayoutBuilder(
            builder: (context, constraints) => SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.only(right: 16),
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final c in children) ...[
                      SizedBox(
                        width: constraints.maxWidth * .7,
                        child: _ChildCard(child: c),
                      ),
                      const SizedBox(width: 12),
                    ],
                    SizedBox(
                      width: constraints.maxWidth * .45,
                      child: Card(
                        child: InkWell(
                          borderRadius: BorderRadius.circular(12),
                          onTap: () => context.push('/anak/baru'),
                          child: const Padding(
                            padding: EdgeInsets.all(14),
                            child: Row(
                              children: [
                                Expanded(child: Text('Tambahkan Anak')),
                                Icon(Icons.add),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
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
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => context.push('/anak/${child.id}'),
        child: Padding(
          padding: const EdgeInsets.all(14),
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
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    if (m != null)
                      Text(
                        '${formatNumber(m.weightKg)} kg • '
                        '${formatNumber(m.heightCm)} cm',
                      ),
                    Row(
                      children: [
                        Icon(
                          male ? Icons.male : Icons.female,
                          size: 18,
                          semanticLabel: child.gender.label,
                          color: male
                              ? Theme.of(context).colorScheme.primary
                              : AppColors.accentPink,
                        ),
                        const SizedBox(width: 4),
                        Flexible(child: Text(formatAge(child.ageMonths()))),
                      ],
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right),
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
      child: Row(
        children: [
          Expanded(
            child: Column(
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
          ),
          const SizedBox(width: 8),
          TextButton(
            style: TextButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: AppColors.primaryDark,
            ),
            onPressed: () => context.push('/anak/${child.id}/imunisasi'),
            child: const Text('Detail'),
          ),
        ],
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
      'Video' => EducationTab.video,
      'Resep MPASI' => EducationTab.resep,
      _ => null,
    };
    if (tab != null) {
      ref.read(educationTabProvider.notifier).select(tab);
      context.go('/edukasi');
    } else if (label == 'Posyandu Terdekat') {
      context.push('/posyandu');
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
    final scheme = Theme.of(context).colorScheme;
    final dark = scheme.brightness == Brightness.dark;
    return LayoutBuilder(
      builder: (context, constraints) {
        // Kurangi kolom bila teks diperbesar agar label tidak terpotong.
        final columns = MediaQuery.textScalerOf(context).scale(14) > 17 ? 3 : 4;
        final width = constraints.maxWidth / columns;
        return Wrap(
          children: [
            for (final (label, icon, pink) in _services)
              SizedBox(
                width: width,
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () => _open(context, ref, label),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Column(
                      children: [
                        CircleAvatar(
                          radius: 24,
                          backgroundColor: dark
                              ? Colors.white10
                              : pink
                              ? AppColors.pinkSoft
                              : AppColors.primarySoft,
                          child: Icon(
                            icon,
                            color: pink ? AppColors.accentPink : scheme.primary,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          label,
                          textAlign: TextAlign.center,
                          style: Theme.of(
                            context,
                          ).textTheme.labelSmall?.copyWith(letterSpacing: 0),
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
  Widget build(BuildContext context, WidgetRef ref) => Card(
    child: Padding(
      padding: const EdgeInsets.all(12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.science_outlined, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              ref.watch(demoProvider)
                  ? 'Demo portofolio dengan data contoh. Bukan alat medis.'
                  : 'Versi uji coba. Jadwal imunisasi dan isi artikel belum '
                        'ditinjau tenaga kesehatan.',
            ),
          ),
        ],
      ),
    ),
  );
}
