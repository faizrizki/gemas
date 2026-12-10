import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../core/format.dart';
import '../../data/logic/who_standards.dart';
import '../../data/models/child.dart';

const _daysPerMonth = 30.4375;

/// Kurva WHO menurut usia dengan titik pengukuran anak.
class GrowthChart extends StatelessWidget {
  const GrowthChart({
    super.key,
    required this.child,
    required this.weight,
    required this.maxMonths,
  });
  final Child child;

  /// true = berat (BB/U), false = tinggi (TB/U).
  final bool weight;
  final int maxMonths;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    // Batas z: merah bawah, waspada bawah, median, batas normal atas, merah atas.
    final zs = weight
        ? const [-3.0, -2.0, 0.0, 1.0, 3.0]
        : const [-3.0, -2.0, 0.0, 3.0];

    final curves = [
      for (final z in zs)
        [
          for (var m = 0; m <= maxMonths; m++)
            FlSpot(
              m.toDouble(),
              WhoStandards.valueForAge(
                child.gender,
                weight: weight,
                days: (m * _daysPerMonth).round(),
                z: z,
              ),
            ),
        ],
    ];

    final points = <FlSpot>[];
    for (final m in child.measurements) {
      final days = WhoStandards.ageInDays(child.birthDate, m.date);
      final x = days / _daysPerMonth;
      if (days < 0 || x > maxMonths) continue;
      points.add(
        FlSpot(x, weight ? m.weightKg : WhoStandards.standardHeight(days, m)),
      );
    }
    points.sort((a, b) => a.x.compareTo(b.x));

    final all = [for (final c in curves) ...c, ...points].map((s) => s.y);
    final step = weight ? 2.0 : 10.0;
    final minY = (all.reduce(math.min) / step).floor() * step;
    final maxY = (all.reduce(math.max) / step).ceil() * step;
    final monthStep = maxMonths <= 12 ? 2.0 : (maxMonths <= 24 ? 4.0 : 12.0);

    LineChartBarData curve(List<FlSpot> spots, double z) => LineChartBarData(
      spots: spots,
      barWidth: z == 0 ? 1.5 : 1,
      color: z == 0
          ? const Color(0xFF15803D)
          : z.abs() == 3
          ? const Color(0xFFD1124A)
          : const Color(0xFFB45309),
      dashArray: z == 0 ? [4, 4] : null,
      dotData: const FlDotData(show: false),
    );

    const warn = Color(0x55FBBF24), ok = Color(0x5522C55E);
    final unit = weight ? 'kg' : 'cm';
    final labelStyle = Theme.of(context).textTheme.labelSmall;

    SideTitles titles(double interval, double size) => SideTitles(
      showTitles: true,
      interval: interval,
      reservedSize: size,
      getTitlesWidget: (v, meta) => SideTitleWidget(
        meta: meta,
        child: Text(formatNumber(v), style: labelStyle),
      ),
    );

    return Semantics(
      label:
          'Grafik WHO ${weight ? 'berat' : 'tinggi'} menurut usia, '
          '0 sampai $maxMonths bulan. Nilai tiap pengukuran ada di riwayat.',
      child: ExcludeSemantics(
        // Label sumbu tidak ikut diperbesar penuh agar tidak bertumpuk.
        child: MediaQuery.withClampedTextScaling(
          maxScaleFactor: 1.2,
          child: AspectRatio(
            aspectRatio: 1.15,
            child: LineChart(
              LineChartData(
                minX: 0,
                maxX: maxMonths.toDouble(),
                minY: minY,
                maxY: maxY,
                clipData: const FlClipData.all(),
                lineTouchData: const LineTouchData(enabled: false),
                borderData: FlBorderData(
                  border: Border.all(color: scheme.outlineVariant),
                ),
                gridData: FlGridData(
                  verticalInterval: monthStep,
                  horizontalInterval: step,
                ),
                titlesData: FlTitlesData(
                  topTitles: const AxisTitles(),
                  rightTitles: const AxisTitles(),
                  bottomTitles: AxisTitles(
                    axisNameWidget: Text('Usia (bulan)', style: labelStyle),
                    axisNameSize: 24,
                    sideTitles: titles(monthStep, 28),
                  ),
                  leftTitles: AxisTitles(
                    axisNameWidget: Text(unit, style: labelStyle),
                    axisNameSize: 20,
                    sideTitles: titles(step * 2, 36),
                  ),
                ),
                lineBarsData: [
                  for (var i = 0; i < zs.length; i++) curve(curves[i], zs[i]),
                  if (points.isNotEmpty)
                    LineChartBarData(
                      spots: points,
                      color: scheme.primary,
                      barWidth: 2.5,
                    ),
                ],
                betweenBarsData: [
                  BetweenBarsData(fromIndex: 0, toIndex: 1, color: warn),
                  BetweenBarsData(fromIndex: 1, toIndex: 3, color: ok),
                  if (weight)
                    BetweenBarsData(fromIndex: 3, toIndex: 4, color: warn),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
