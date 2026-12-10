import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/format.dart';
import '../../core/measure_input.dart';
import '../../data/app_store.dart';
import '../../data/logic/who_standards.dart';
import '../../data/models/child.dart';
import '../shared/widgets.dart';

/// Input manual satu pengukuran. [measurementId] null berarti data baru.
class MeasurementFormScreen extends ConsumerStatefulWidget {
  const MeasurementFormScreen({
    super.key,
    required this.childId,
    this.measurementId,
  });
  final String childId;
  final String? measurementId;

  @override
  ConsumerState<MeasurementFormScreen> createState() =>
      _MeasurementFormScreenState();
}

class _MeasurementFormScreenState extends ConsumerState<MeasurementFormScreen> {
  final _form = GlobalKey<FormState>();
  final _dateText = TextEditingController();
  final _weight = TextEditingController();
  final _height = TextEditingController();
  final _head = TextEditingController();

  late DateTime _date;
  Child? _child;
  Measurement? _existing;
  bool? _lying;
  var _saving = false;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _date = DateTime(now.year, now.month, now.day);
    _child = ref.read(appStoreProvider).childById(widget.childId);
    final m = _child?.measurements
        .where((e) => e.id == widget.measurementId)
        .firstOrNull;
    if (m != null) {
      _existing = m;
      _date = m.date;
      _lying = m.lying;
      _weight.text = formatNumber(m.weightKg);
      _height.text = formatNumber(m.heightCm);
      if (m.headCm != null) _head.text = formatNumber(m.headCm!);
    }
    _dateText.text = formatDate(_date);
  }

  @override
  void dispose() {
    for (final c in [_dateText, _weight, _height, _head]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _pickDate() async {
    final birth = _child!.birthDate;
    final picked = await showDatePicker(
      context: context,
      initialDate: _date.isBefore(birth) ? birth : _date,
      firstDate: birth,
      lastDate: DateTime.now(),
      helpText: 'Tanggal pengukuran',
    );
    if (picked != null) {
      setState(() {
        _date = picked;
        _dateText.text = formatDate(picked);
      });
    }
  }

  /// Posisi ukur baku: telentang di bawah 2 tahun.
  bool get _standardLying =>
      WhoStandards.ageInDays(_child!.birthDate, _date) < 731;

  Future<void> _save() async {
    if (_saving || !_form.currentState!.validate()) return;
    _saving = true;
    final measurement = Measurement(
      id: _existing?.id ?? DateTime.now().microsecondsSinceEpoch.toString(),
      date: _date,
      weightKg: parseNumber(_weight.text)!,
      heightCm: parseNumber(_height.text)!,
      headCm: parseNumber(_head.text),
      source: _existing?.source ?? 'manual',
      lying: _lying ?? _standardLying,
    );
    if (!await confirmHeight(context, _child!, measurement)) {
      _saving = false;
      return;
    }
    await ref
        .read(appStoreProvider.notifier)
        .saveMeasurement(widget.childId, measurement);
    if (mounted) context.pop();
  }

  Widget _number(
    String label,
    IconData icon,
    TextEditingController controller,
    String? Function(String?) validator, {
    String? helper,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: TextFormField(
      controller: controller,
      validator: validator,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      decoration: InputDecoration(
        labelText: label,
        helperText: helper,
        prefixIcon: Icon(icon),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final child = _child;
    if (child == null) return const Scaffold();
    return Scaffold(
      appBar: AppBar(
        title: Text(_existing == null ? 'Tambah Data' : 'Ubah Data'),
      ),
      body: Form(
        key: _form,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(child.name, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: TextFormField(
                  controller: _dateText,
                  readOnly: true,
                  onTap: _pickDate,
                  decoration: const InputDecoration(
                    labelText: 'Tanggal Pengukuran',
                    prefixIcon: Icon(Icons.calendar_today_outlined),
                  ),
                ),
              ),
              _number(
                'Berat Badan (kg)',
                Icons.monitor_weight_outlined,
                _weight,
                numberRange(1, 40, 'kg'),
              ),
              _number(
                'Tinggi/Panjang (cm)',
                Icons.height,
                _height,
                numberRange(30, 130, 'cm'),
              ),
              const Text('Posisi saat diukur'),
              const SizedBox(height: 4),
              SegmentedButton<bool>(
                segments: const [
                  ButtonSegment(value: true, label: Text('Telentang')),
                  ButtonSegment(value: false, label: Text('Berdiri')),
                ],
                selected: {_lying ?? _standardLying},
                onSelectionChanged: (s) => setState(() => _lying = s.first),
              ),
              const SizedBox(height: 12),
              _number(
                'Lingkar Kepala (cm)',
                Icons.face_outlined,
                _head,
                numberRange(25, 60, 'cm', optional: true),
                helper: 'Boleh dikosongkan',
              ),
              const SizedBox(height: 8),
              FilledButton(onPressed: _save, child: const Text('Simpan')),
            ],
          ),
        ),
      ),
    );
  }
}
