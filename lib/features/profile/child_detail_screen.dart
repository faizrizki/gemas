import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/format.dart';
import '../../core/theme/app_colors.dart';
import '../../data/app_store.dart';
import '../../data/logic/who_standards.dart';

class ChildDetailScreen extends ConsumerWidget {
  const ChildDetailScreen({super.key, required this.id});
  final String id;

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus data anak?'),
        content: const Text(
          'Semua pengukuran dan catatan imunisasinya ikut terhapus.',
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
    context.pop();
    await ref.read(appStoreProvider.notifier).deleteChild(id);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final child = ref.watch(appStoreProvider).childById(id);
    if (child == null) return const Scaffold();
    final m = child.latest;
    final theme = Theme.of(context);

    Widget status(String title, String? label, bool risk) {
      final dark = theme.brightness == Brightness.dark;
      final color = label == null
          ? theme.colorScheme.onSurface
          : risk
          ? (dark ? const Color(0xFFFF8FB0) : AppColors.danger)
          : (dark ? const Color(0xFF6EE7A0) : AppColors.success);
      return Card(
        child: ListTile(
          title: Text(title),
          subtitle: Text(
            label ?? 'Tidak dapat dinilai (di luar rentang standar WHO)',
            style: TextStyle(color: color, fontWeight: FontWeight.w600),
          ),
          leading: Icon(
            label == null
                ? Icons.help_outline
                : risk
                ? Icons.warning_amber
                : Icons.check_circle_outline,
            color: color,
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(child.name),
        actions: [
          IconButton(
            tooltip: 'Ubah data anak',
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => context.push('/anak/$id/ubah'),
          ),
          IconButton(
            tooltip: 'Hapus data anak',
            icon: const Icon(Icons.delete_outline),
            onPressed: () => _delete(context, ref),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text('${child.gender.label} • ${formatAge(child.ageMonths())}'),
          Text('Lahir ${formatDate(child.birthDate)}'),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: () => context.push('/anak/$id/grafik'),
            icon: const Icon(Icons.show_chart),
            label: const Text('Grafik & Riwayat'),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: () => context.push('/anak/$id/imunisasi'),
            icon: const Icon(Icons.event_available),
            label: const Text('Jadwal Imunisasi'),
          ),
          const SizedBox(height: 16),
          if (m == null)
            const Text('Belum ada pengukuran.')
          else ...[
            Text(
              'Pengukuran ${formatDate(m.date)}',
              style: theme.textTheme.titleMedium,
            ),
            Text(
              'Berat ${formatNumber(m.weightKg)} kg • '
              'Tinggi ${formatNumber(m.heightCm)} cm'
              '${m.headCm == null ? '' : ' • Lingkar kepala ${formatNumber(m.headCm!)} cm'}',
            ),
            const SizedBox(height: 12),
            status(
              'Status gizi (berat menurut tinggi)',
              WhoStandards.statusOfNutrition(child, m)?.label,
              WhoStandards.statusOfNutrition(child, m)?.isRisk ?? false,
            ),
            status(
              'Tinggi menurut usia',
              WhoStandards.statusOfHeight(child, m)?.label,
              WhoStandards.statusOfHeight(child, m)?.isRisk ?? false,
            ),
            status(
              'Berat menurut usia',
              WhoStandards.statusOfWeight(child, m)?.label,
              WhoStandards.statusOfWeight(child, m)?.isRisk ?? false,
            ),
            const SizedBox(height: 12),
            const Text(
              'Hasil ini skrining awal, bukan diagnosis. Bila ada status yang '
              'berisiko, periksakan ke posyandu atau dokter.',
            ),
          ],
        ],
      ),
    );
  }
}
