import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/format.dart';
import '../../data/app_store.dart';
import '../../data/models/child.dart';

/// Profil Anak. [id] null berarti tambah anak baru; data ukuran di sini
/// menjadi pengukuran pertama (sumber `profil`).
class ChildFormScreen extends ConsumerStatefulWidget {
  const ChildFormScreen({super.key, this.id});
  final String? id;

  @override
  ConsumerState<ChildFormScreen> createState() => _ChildFormScreenState();
}

class _ChildFormScreenState extends ConsumerState<ChildFormScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _gender = TextEditingController();
  final _birth = TextEditingController();
  final _age = TextEditingController();
  final _weight = TextEditingController();
  final _height = TextEditingController();
  final _head = TextEditingController();

  Gender? _genderValue;
  DateTime? _birthValue;
  Child? _existing;
  Measurement? _profile;
  var _saving = false;

  @override
  void initState() {
    super.initState();
    final id = widget.id;
    if (id == null) return;
    final child = ref.read(appStoreProvider).childById(id);
    if (child == null) return;
    _existing = child;
    _name.text = child.name;
    _setGender(child.gender);
    _setBirth(child.birthDate);
    _profile = child.measurements
        .where((m) => m.source == 'profil')
        .firstOrNull;
    final m = _profile;
    if (m != null) {
      _weight.text = formatNumber(m.weightKg);
      _height.text = formatNumber(m.heightCm);
      if (m.headCm != null) _head.text = formatNumber(m.headCm!);
    }
  }

  @override
  void dispose() {
    for (final c in [_name, _gender, _birth, _age, _weight, _height, _head]) {
      c.dispose();
    }
    super.dispose();
  }

  void _setGender(Gender g) {
    _genderValue = g;
    _gender.text = g.label;
  }

  void _setBirth(DateTime d) {
    _birthValue = d;
    _birth.text = formatDate(d);
    _age.text = formatAge(
      Child(id: '', name: '', gender: Gender.male, birthDate: d).ageMonths(),
    );
  }

  Future<void> _pickGender() async {
    final picked = await showModalBottomSheet<Gender>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final g in Gender.values)
              ListTile(
                title: Text(g.label, textAlign: TextAlign.center),
                onTap: () => Navigator.pop(context, g),
              ),
          ],
        ),
      ),
    );
    if (picked != null) setState(() => _setGender(picked));
  }

  Future<void> _pickBirth() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _birthValue ?? now,
      firstDate: DateTime(now.year - 10),
      lastDate: now,
      helpText: 'Tanggal lahir anak',
    );
    if (picked != null) setState(() => _setBirth(picked));
  }

  double? _parse(String text) =>
      double.tryParse(text.trim().replaceAll(',', '.'));

  String? Function(String?) _range(
    double min,
    double max,
    String unit, {
    bool optional = false,
  }) => (text) {
    if (text == null || text.trim().isEmpty) {
      return optional ? null : 'Wajib diisi';
    }
    final v = _parse(text);
    if (v == null || v < min || v > max) {
      return 'Isi antara ${formatNumber(min)} dan ${formatNumber(max)} $unit';
    }
    return null;
  };

  Future<void> _save() async {
    if (_saving || !_form.currentState!.validate()) return;
    _saving = true;
    final now = DateTime.now();
    final id = _existing?.id ?? now.microsecondsSinceEpoch.toString();

    Measurement? measurement;
    // Anak lama tanpa data profil boleh disimpan tanpa mengisi ukuran.
    if (_weight.text.trim().isNotEmpty) {
      measurement = Measurement(
        id: _profile?.id ?? '$id-profil',
        date: _profile?.date ?? DateTime(now.year, now.month, now.day),
        weightKg: _parse(_weight.text)!,
        heightCm: _parse(_height.text)!,
        headCm: _parse(_head.text),
        source: 'profil',
        lying: _profile?.lying,
      );
    }

    final child = Child(
      id: id,
      name: _name.text.trim(),
      gender: _genderValue!,
      birthDate: _birthValue!,
      vaccinations: _existing?.vaccinations ?? const {},
      measurements: [
        for (final m in _existing?.measurements ?? const <Measurement>[])
          if (m.id != measurement?.id) m,
        ?measurement,
      ],
    );
    await ref.read(appStoreProvider.notifier).saveChild(child);
    if (mounted) context.pop();
  }

  Widget _field(
    String label,
    IconData icon,
    TextEditingController controller, {
    String? hint,
    String? Function(String?)? validator,
    VoidCallback? onTap,
    bool readOnly = false,
    bool number = false,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: TextFormField(
      controller: controller,
      readOnly: readOnly || onTap != null,
      onTap: onTap,
      validator: validator,
      keyboardType: number
          ? const TextInputType.numberWithOptions(decimal: true)
          : null,
      textCapitalization: TextCapitalization.words,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final needsMeasure = _existing == null || _profile != null;
    return Scaffold(
      appBar: AppBar(title: const Text('Profil Anak')),
      body: Form(
        key: _form,
        // Bukan ListView agar semua isian tetap tervalidasi saat di luar layar.
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _field(
                'Nama Lengkap',
                Icons.person_outline,
                _name,
                validator: (t) =>
                    (t ?? '').trim().isEmpty ? 'Wajib diisi' : null,
              ),
              _field(
                'Jenis Kelamin',
                Icons.wc,
                _gender,
                onTap: _pickGender,
                validator: (_) => _genderValue == null ? 'Wajib diisi' : null,
              ),
              _field(
                'Ulang Tahun',
                Icons.calendar_today_outlined,
                _birth,
                hint: 'Pilih tanggal',
                onTap: _pickBirth,
                validator: (_) => _birthValue == null ? 'Wajib diisi' : null,
              ),
              _field(
                'Usia',
                Icons.cake_outlined,
                _age,
                hint: 'Dihitung dari tanggal lahir',
                readOnly: true,
              ),
              _field(
                'Berat Badan (kg)',
                Icons.monitor_weight_outlined,
                _weight,
                number: true,
                validator: _range(1, 40, 'kg', optional: !needsMeasure),
              ),
              _field(
                'Tinggi / Panjang Badan (cm)',
                Icons.height,
                _height,
                number: true,
                validator: (t) => _range(
                  30,
                  130,
                  'cm',
                  optional: _weight.text.trim().isEmpty,
                )(t),
              ),
              _field(
                'Lingkar Kepala (cm, opsional)',
                Icons.face_outlined,
                _head,
                number: true,
                validator: _range(25, 60, 'cm', optional: true),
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
