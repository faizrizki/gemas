import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/format.dart';
import '../../core/theme/app_colors.dart';
import '../../data/app_store.dart';
import '../../data/logic/who_standards.dart';
import '../../data/models/child.dart';
import '../shared/widgets.dart';
import 'growth_chart.dart';

const _explanations = {
  NutritionStatus.giziBuruk:
      'Berat jauh di bawah standar untuk tingginya. Segera periksakan.',
  NutritionStatus.giziKurang: 'Berat di bawah standar untuk tingginya.',
  NutritionStatus.baik: 'Berat sesuai dengan tingginya.',
  NutritionStatus.berisikoLebih: 'Berat mulai di atas standar untuk tingginya.',
  NutritionStatus.lebih: 'Berat di atas standar untuk tingginya.',
  NutritionStatus.obesitas: 'Berat jauh di atas standar untuk tingginya.',
};

/// Grafik pertumbuhan WHO dan riwayat pengukuran.
class GrowthScreen extends ConsumerStatefulWidget {
  const GrowthScreen({super.key, required this.id});
  final String id;

  @override
  ConsumerState<GrowthScreen> createState() => _GrowthScreenState();
}

class _GrowthScreenState extends ConsumerState<GrowthScreen> {
  late String _id = widget.id;
  var _weight = true;
  int? _range;

  Future<void> _delete(Measurement m) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus pengukuran?'),
        content: Text('Data tanggal ${formatDate(m.date)} akan dihapus.'),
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
    if (ok == true && mounted) {
      await ref.read(appStoreProvider.notifier).deleteMeasurement(_id, m.id);
    }
  }

  void _showInfo() => showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Cara membaca grafik'),
      content: const SingleChildScrollView(
        child: Text(
          'Garis hijau putus-putus adalah nilai tengah (median) anak seusia.\n\n'
          'Daerah hijau: dalam rentang normal.\n'
          'Daerah kuning: perlu diwaspadai.\n'
          'Di luar garis merah: jauh dari standar.\n\n'
          'Garis biru dan titik adalah pengukuran anak Anda. Satu titik kurang '
          'berarti; yang penting arah garisnya dari waktu ke waktu.\n\n'
          'Sumber: WHO Child Growth Standards, kategori mengikuti Permenkes '
          'No. 2 Tahun 2020.',
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Tutup'),
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(appStoreProvider);
    final child = state.childById(_id);
    if (child == null) return const Scaffold();
    final theme = Theme.of(context);
    final latest = child.latest;
    final nutrition = latest == null
        ? null
        : WhoStandards.statusOfNutrition(child, latest);

    // Rentang awal: yang terkecil yang memuat usia anak.
    final age = child.ageMonths();
    final range = _range ?? (age < 12 ? 12 : (age < 24 ? 24 : 60));

    // Terbaru di atas; pada tanggal sama, yang dicatat belakangan di atas.
    final history = child.measurements.reversed.toList()
      ..sort((a, b) => b.date.compareTo(a.date));

    // Kartu Berat/Tinggi sekaligus menjadi pemilih grafik.
    Widget value(bool weight, IconData icon, String label, String text) {
      final dark = theme.brightness == Brightness.dark;
      final color = weight ? AppColors.accentPink : AppColors.success;
      final active = _weight == weight;
      return Expanded(
        child: Semantics(
          selected: active,
          button: true,
          child: Material(
            color: color.withValues(alpha: dark ? .25 : .12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
              side: BorderSide(color: color, width: active ? 2.5 : 1),
            ),
            child: InkWell(
              borderRadius: BorderRadius.circular(10),
              onTap: () => setState(() => _weight = weight),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    Icon(icon, size: 32, color: dark ? Colors.white : color),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(label),
                          Text(
                            text,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Grafik Pertumbuhan')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ChildSelector(
            children: state.children,
            selectedId: _id,
            onSelected: (id) => setState(() {
              _id = id;
              _range = null;
            }),
          ),
          const SizedBox(height: 12),
          if (latest != null) ...[
            Row(
              children: [
                value(
                  true,
                  Icons.monitor_weight_outlined,
                  'Berat',
                  '${formatNumber(latest.weightKg)} kg',
                ),
                const SizedBox(width: 8),
                value(
                  false,
                  Icons.straighten,
                  'Tinggi',
                  '${formatNumber(latest.heightCm)} cm',
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              'Status gizi: ${nutrition?.label ?? 'tidak dapat dinilai'}',
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: nutrition == null
                    ? null
                    : nutrition.isRisk
                    ? riskColor(context)
                    : okColor(context),
              ),
            ),
            Text(
              nutrition == null
                  ? 'Usia atau ukuran di luar rentang standar WHO 0-5 tahun.'
                  : _explanations[nutrition]!,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
          ],
          Card(
            color: theme.brightness == Brightness.dark
                ? null
                : _weight
                ? AppColors.pinkSoft
                : const Color(0xFFE3F5EA),
            elevation: 0,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Grafik WHO',
                          style: theme.textTheme.titleSmall,
                        ),
                      ),
                      IconButton(
                        tooltip: 'Cara membaca grafik',
                        icon: const Icon(Icons.info_outline),
                        onPressed: _showInfo,
                      ),
                    ],
                  ),
                  Align(
                    alignment: Alignment.centerRight,
                    child: DropdownButton<int>(
                      value: range,
                      isDense: true,
                      isExpanded: true,
                      underline: const SizedBox(),
                      borderRadius: BorderRadius.circular(10),
                      items: [
                        for (final m in const [12, 24, 60])
                          DropdownMenuItem(
                            value: m,
                            alignment: Alignment.centerRight,
                            child: Text('Grafik 0–$m bulan'),
                          ),
                      ],
                      onChanged: (m) => setState(() => _range = m),
                    ),
                  ),
                  const SizedBox(height: 8),
                  GrowthChart(child: child, weight: _weight, maxMonths: range),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: () => context.push('/anak/$_id/ukur'),
            icon: const Icon(Icons.add),
            label: const Text('Tambah Data Baru'),
          ),
          const SizedBox(height: 16),
          Text('Riwayat Pengukuran', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          if (history.isEmpty) const Text('Belum ada pengukuran.'),
          for (final m in history)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: _HistoryCard(
                child: child,
                measurement: m,
                onEdit: () => context.push('/anak/$_id/ukur?m=${m.id}'),
                onDelete: () => _delete(m),
              ),
            ),
          const Text(
            'Hasil ini skrining awal, bukan diagnosis. Bila ada status yang '
            'berisiko, periksakan ke posyandu atau dokter.',
          ),
        ],
      ),
    );
  }
}

class _HistoryCard extends StatelessWidget {
  const _HistoryCard({
    required this.child,
    required this.measurement,
    required this.onEdit,
    required this.onDelete,
  });
  final Child child;
  final Measurement measurement;
  final VoidCallback onEdit, onDelete;

  @override
  Widget build(BuildContext context) {
    final m = measurement;
    final height = WhoStandards.statusOfHeight(child, m);
    final weight = WhoStandards.statusOfWeight(child, m);
    final nutrition = WhoStandards.statusOfNutrition(child, m);

    Widget line(String title, String? label, bool risk) => Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Text.rich(
        TextSpan(
          text: '$title: ',
          children: [
            TextSpan(
              text: label ?? 'tidak dapat dinilai',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: label == null
                    ? null
                    : risk
                    ? riskColor(context)
                    : okColor(context),
              ),
            ),
          ],
        ),
      ),
    );

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 4, 4, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    formatDate(m.date),
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
                PopupMenuButton<VoidCallback>(
                  tooltip: 'Pilihan pengukuran ${formatDate(m.date)}',
                  onSelected: (action) => action(),
                  itemBuilder: (_) => [
                    PopupMenuItem(value: onEdit, child: const Text('Ubah')),
                    PopupMenuItem(value: onDelete, child: const Text('Hapus')),
                  ],
                ),
              ],
            ),
            Text(
              '${formatNumber(m.weightKg)} kg • '
              '${formatNumber(m.heightCm)} cm • ${m.sourceLabel}',
            ),
            line('Gizi', nutrition?.label, nutrition?.isRisk ?? false),
            line('Tinggi', height?.label, height?.isRisk ?? false),
            line('Berat', weight?.label, weight?.isRisk ?? false),
          ],
        ),
      ),
    );
  }
}
