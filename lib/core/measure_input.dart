import 'format.dart';

/// Angka dengan koma atau titik desimal.
double? parseNumber(String text) =>
    double.tryParse(text.trim().replaceAll(',', '.'));

/// Validator isian ukuran dalam rentang [min]..[max].
String? Function(String?) numberRange(
  double min,
  double max,
  String unit, {
  bool optional = false,
}) => (text) {
  if (text == null || text.trim().isEmpty) {
    return optional ? null : 'Wajib diisi';
  }
  final v = parseNumber(text);
  if (v == null || v < min || v > max) {
    return 'Isi antara ${formatNumber(min)} dan ${formatNumber(max)} $unit';
  }
  return null;
};
