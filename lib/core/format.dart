import 'package:intl/intl.dart';

String formatDate(DateTime d) => DateFormat('d MMMM y', 'id_ID').format(d);

/// 41000 -> "Rp41.000".
String formatRupiah(int value) => NumberFormat.currency(
  locale: 'id_ID',
  symbol: 'Rp',
  decimalDigits: 0,
).format(value);

/// 5.0 -> "5", 5.25 -> "5,25".
String formatNumber(double v) => NumberFormat('0.##', 'id_ID').format(v);

String formatAge(int months) {
  if (months < 24) return '$months bulan';
  final y = months ~/ 12, m = months % 12;
  return m == 0 ? '$y tahun' : '$y tahun $m bulan';
}
