import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/format.dart';
import '../../data/app_store.dart';
import '../../data/logic/immunization.dart';
import '../../data/models/child.dart';
import '../shared/widgets.dart';

enum _Filter {
  semua('Semua'),
  belum('Belum'),
  segera('Segera'),
  sudah('Sudah');

  const _Filter(this.label);
  final String label;

  bool matches(ImmunizationStatus s) => switch (this) {
    semua => true,
    belum => s == ImmunizationStatus.belum,
    segera => s == ImmunizationStatus.segera,
    sudah => s == ImmunizationStatus.sudah,
  };
}

/// Jadwal Vaksin & Imunisasi dengan konfirmasi satu per satu atau sekaligus.
class ImmunizationScreen extends ConsumerStatefulWidget {
  const ImmunizationScreen({super.key, required this.id});
  final String id;

  @override
  ConsumerState<ImmunizationScreen> createState() => _ImmunizationScreenState();
}

class _ImmunizationScreenState extends ConsumerState<ImmunizationScreen> {
  late String _id = widget.id;
  var _kind = VaccineKind.imunisasi;
  var _filter = _Filter.semua;

  /// null berarti tidak sedang memilih banyak.
  Set<String>? _selected;

  Future<void> _confirm(Child child, ImmunizationItem item) async {
    final now = DateTime.now();
    var date = DateTime(now.year, now.month, now.day);
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialog) => AlertDialog(
          title: Text(item.vaccine.name),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Apakah Anda yakin sudah melakukan imunisasi pada si kecil?',
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  icon: const Icon(Icons.calendar_today_outlined),
                  label: Text('Tanggal: ${formatDate(date)}'),
                  onPressed: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: date,
                      firstDate: child.birthDate,
                      lastDate: now,
                      helpText: 'Tanggal diberikan',
                    );
                    if (picked != null) setDialog(() => date = picked);
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Belum'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Sudah'),
            ),
          ],
        ),
      ),
    );
    if (ok != true || !mounted) return;
    await ref.read(appStoreProvider.notifier).confirmVaccines(child.id, {
      item.vaccine.id: date,
    });
  }

  Future<void> _saveSelected() async {
    final doses = {for (final v in _selected!) v: null as DateTime?};
    setState(() => _selected = null);
    await ref.read(appStoreProvider.notifier).confirmVaccines(_id, doses);
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(appStoreProvider);
    final child = state.childById(_id);
    if (child == null) return const Scaffold();
    final theme = Theme.of(context);
    final selected = _selected;

    final next = nextImmunization(child);
    final overdue = overdueImmunizations(child).length;
    final items = immunizationSchedule(child).where((e) {
      if (e.vaccine.kind != _kind) return false;
      // Saat memilih banyak: hanya dosis yang sudah waktunya dan belum ditandai.
      if (selected != null) {
        return e.status != ImmunizationStatus.sudah &&
            !e.dueDate.isAfter(DateTime.now());
      }
      return _filter.matches(e.status);
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Jadwal Vaksin & Imunisasi'),
        actions: [
          IconButton(
            tooltip: selected == null ? 'Tandai beberapa sekaligus' : 'Batal',
            icon: Icon(selected == null ? Icons.checklist : Icons.close),
            onPressed: () => setState(
              () => _selected = selected == null ? <String>{} : null,
            ),
          ),
        ],
      ),
      bottomNavigationBar: selected == null
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: FilledButton(
                  onPressed: selected.isEmpty ? null : _saveSelected,
                  child: Text('Simpan (${selected.length} sudah diberikan)'),
                ),
              ),
            ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ChildSelector(
            children: state.children,
            selectedId: _id,
            onSelected: (id) => setState(() {
              _id = id;
              _selected = null;
            }),
          ),
          const SizedBox(height: 8),
          if (next != null)
            Text(
              'Jadwal imunisasi: ${countdownText(next)} (${next.vaccine.name})',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          if (overdue > 0)
            Text(
              '$overdue imunisasi terlewat belum dikonfirmasi. Bila sudah '
              'diberikan, tandai; bila belum, tanyakan ke posyandu atau dokter.',
              style: TextStyle(color: riskColor(context)),
            ),
          const SizedBox(height: 4),
          Text(
            'Jadwal ini panduan awal yang belum diverifikasi. Cocokkan dengan '
            'Buku KIA atau tenaga kesehatan.',
            style: theme.textTheme.bodySmall,
          ),
          const SizedBox(height: 12),
          SegmentedButton<VaccineKind>(
            segments: const [
              ButtonSegment(value: VaccineKind.vaksin, label: Text('Vaksin')),
              ButtonSegment(
                value: VaccineKind.imunisasi,
                label: Text('Imunisasi'),
              ),
            ],
            selected: {_kind},
            onSelectionChanged: (s) => setState(() => _kind = s.first),
          ),
          if (selected == null)
            Wrap(
              spacing: 8,
              children: [
                for (final f in _Filter.values)
                  ChoiceChip(
                    label: Text(f.label),
                    selected: _filter == f,
                    onSelected: (_) => setState(() => _filter = f),
                  ),
              ],
            ),
          const SizedBox(height: 8),
          if (items.isEmpty)
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text('Tidak ada data.', textAlign: TextAlign.center),
            ),
          for (final item in items)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Card(
                child: selected == null
                    ? _row(child, item)
                    : CheckboxListTile(
                        value: selected.contains(item.vaccine.id),
                        title: Text(item.vaccine.name),
                        subtitle: Text(item.vaccine.ageLabel),
                        onChanged: (v) => setState(
                          () => v!
                              ? selected.add(item.vaccine.id)
                              : selected.remove(item.vaccine.id),
                        ),
                      ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _row(Child child, ImmunizationItem item) {
    final done = item.status == ImmunizationStatus.sudah;
    final given = child.vaccinations[item.vaccine.id];
    final color = done
        ? Theme.of(context).colorScheme.primary
        : item.overdue()
        ? riskColor(context)
        : item.status == ImmunizationStatus.segera
        ? okColor(context)
        : null;

    return Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            item.vaccine.name,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          Text(item.vaccine.ageLabel),
          Text(
            !done
                ? 'Jadwal: ${formatDate(item.dueDate)}'
                : given == null
                ? 'Tanggal diberikan tidak dicatat'
                : 'Diberikan: ${formatDate(given)}',
          ),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Keterangan: ${item.status.label}'
                  '${item.overdue() ? ' (terlewat)' : ''}',
                  style: TextStyle(color: color, fontWeight: FontWeight.w600),
                ),
              ),
              if (done)
                TextButton(
                  onPressed: () => ref
                      .read(appStoreProvider.notifier)
                      .unconfirmVaccine(child.id, item.vaccine.id),
                  child: const Text('Batalkan'),
                )
              else
                TextButton(
                  onPressed: () => _confirm(child, item),
                  child: const Text('Konfirmasi'),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
