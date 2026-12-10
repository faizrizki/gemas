import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/format.dart';
import '../../core/theme/app_colors.dart';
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
          title: Text(
            item.vaccine.name,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Apakah Anda yakin sudah melakukan imunisasi pada si kecil?',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 15,
                    color: Theme.of(context).colorScheme.primary,
                  ),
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
          actionsAlignment: MainAxisAlignment.center,
          actions: [
            SmallButton(
              'Belum',
              outlined: true,
              onPressed: () => Navigator.pop(context, false),
            ),
            SmallButton('Sudah', onPressed: () => Navigator.pop(context, true)),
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

    Widget kind(VaccineKind value, String label) {
      final active = _kind == value;
      final style = ButtonStyle(
        minimumSize: const WidgetStatePropertyAll(Size(0, 40)),
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
        ),
      );
      void pick() => setState(() => _kind = value);
      return Expanded(
        child: Semantics(
          selected: active,
          child: active
              ? FilledButton(onPressed: pick, style: style, child: Text(label))
              : OutlinedButton(
                  onPressed: pick,
                  style: style,
                  child: Text(label),
                ),
        ),
      );
    }

    return Scaffold(
      appBar: blueAppBar(
        'Jadwal Vaksin & Imunisasi',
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
        padding: const EdgeInsets.only(bottom: 16),
        children: [
          BlueHeader(
            radius: 20,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              child.name,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: theme.colorScheme.primary,
                              ),
                            ),
                            if (next != null)
                              Text(
                                'Jadwal imunisasi: ${countdownText(next)} '
                                '(${next.vaccine.name})',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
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
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (state.children.length > 1) ...[
                  ChildSelector(
                    children: state.children,
                    selectedId: _id,
                    onSelected: (id) => setState(() {
                      _id = id;
                      _selected = null;
                    }),
                  ),
                  const SizedBox(height: 12),
                ],
                Row(
                  children: [
                    kind(VaccineKind.vaksin, 'Vaksin'),
                    const SizedBox(width: 6),
                    kind(VaccineKind.imunisasi, 'Imunisasi'),
                  ],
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
                if (overdue > 0)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      '$overdue imunisasi terlewat belum dikonfirmasi. Bila '
                      'sudah diberikan, tandai; bila belum, tanyakan ke '
                      'posyandu atau dokter.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: riskColor(context),
                      ),
                    ),
                  ),
                const SampleNotice(
                  'Jadwal ini panduan awal yang belum diverifikasi. Cocokkan '
                  'dengan Buku KIA atau tenaga kesehatan.',
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          if (items.isEmpty)
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text('Tidak ada data.', textAlign: TextAlign.center),
            ),
          for (final item in items) ...[
            if (selected == null)
              _row(child, item)
            else
              CheckboxListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 24),
                value: selected.contains(item.vaccine.id),
                title: Text(item.vaccine.name),
                subtitle: Text(item.vaccine.ageLabel),
                onChanged: (v) => setState(
                  () => v!
                      ? selected.add(item.vaccine.id)
                      : selected.remove(item.vaccine.id),
                ),
              ),
            const Divider(height: 1, color: AppColors.divider),
          ],
        ],
      ),
    );
  }

  Widget _row(Child child, ImmunizationItem item) {
    final done = item.status == ImmunizationStatus.sudah;
    final given = child.vaccinations[item.vaccine.id];
    final theme = Theme.of(context);
    final color = done
        ? theme.colorScheme.primary
        : item.overdue()
        ? riskColor(context)
        : item.status == ImmunizationStatus.segera
        ? okColor(context)
        : null;
    final small = TextStyle(
      fontSize: 12,
      fontWeight: FontWeight.w500,
      color: theme.brightness == Brightness.dark
          ? Colors.white70
          : AppColors.textMuted,
    );

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            item.vaccine.name,
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 4),
          TextWithAction(
            alignment: CrossAxisAlignment.end,
            text: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.vaccine.ageLabel, style: small),
                Text(
                  !done
                      ? 'Jadwal: ${formatDate(item.dueDate)}'
                      : given == null
                      ? 'Tanggal diberikan tidak dicatat'
                      : 'Diberikan: ${formatDate(given)}',
                  style: small,
                ),
                Text(
                  'Keterangan: ${item.status.label}'
                  '${item.overdue() ? ' (terlewat)' : ''}',
                  style: small.copyWith(
                    color: color,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            action: done
                ? SmallButton(
                    'Batalkan',
                    outlined: true,
                    onPressed: () => ref
                        .read(appStoreProvider.notifier)
                        .unconfirmVaccine(child.id, item.vaccine.id),
                  )
                : SmallButton(
                    'Konfirmasi',
                    onPressed: () => _confirm(child, item),
                  ),
          ),
        ],
      ),
    );
  }
}
