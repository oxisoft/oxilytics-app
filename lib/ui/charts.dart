import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';

import '../api/models.dart';
import '../core/format.dart';
import '../theme/tokens.dart';

/// Stacked bars per bucket, one colour per platform. Static (no animation).
class StackedBars extends StatelessWidget {
  const StackedBars({super.key, required this.series, required this.bucket, this.height = 220});
  final Series series;
  final String bucket;
  final double height;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    const order = ['ios', 'macos', 'android'];
    final lines = [...series.lines]..sort((a, b) {
        final ia = order.indexOf(a.key), ib = order.indexOf(b.key);
        return (ia < 0 ? 9 : ia).compareTo(ib < 0 ? 9 : ib);
      });
    final n = series.buckets.length;
    final totals = List.generate(n, (i) => lines.fold<int>(0, (s, l) => s + (i < l.values.length ? l.values[i] : 0)));
    final maxY = math.max(1, totals.fold<int>(0, math.max)).toDouble();
    final step = _niceStep(maxY);
    final top = (maxY / step).ceil() * step;
    final barW = n == 0 ? 8.0 : (260 / n).clamp(3.0, 22.0);
    final labelEvery = math.max(1, (n / 6).ceil());

    return SizedBox(
      height: height,
      child: BarChart(
        duration: Duration.zero,
        BarChartData(
          maxY: top,
          alignment: BarChartAlignment.spaceBetween,
          barTouchData: BarTouchData(
            touchTooltipData: BarTouchTooltipData(
              getTooltipColor: (_) => p.panelHi,
              tooltipBorder: BorderSide(color: p.line),
              tooltipBorderRadius: BorderRadius.circular(12),
              getTooltipItem: (g, _, _, _) => BarTooltipItem(
                '${context.bucketLabel(series.buckets[g.x], bucket)}\n',
                TextStyle(color: p.muted, fontSize: 11, fontWeight: FontWeight.w600),
                children: [
                  TextSpan(text: context.n(totals[g.x]), style: TextStyle(color: p.text, fontSize: 15, fontWeight: FontWeight.w800)),
                ],
              ),
            ),
          ),
          gridData: FlGridData(
            drawVerticalLine: false,
            horizontalInterval: step,
            getDrawingHorizontalLine: (_) => FlLine(color: p.line, strokeWidth: 1, dashArray: [3, 4]),
          ),
          borderData: FlBorderData(show: false),
          titlesData: FlTitlesData(
            topTitles: const AxisTitles(),
            rightTitles: const AxisTitles(),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 34,
                interval: step,
                getTitlesWidget: (v, m) => v == 0 || v > top
                    ? const SizedBox.shrink()
                    : Text(context.compact(v), style: TextStyle(color: p.muted, fontSize: 10.5)),
              ),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 24,
                getTitlesWidget: (v, m) {
                  final i = v.toInt();
                  if (i < 0 || i >= n || (n - 1 - i) % labelEvery != 0) return const SizedBox.shrink();
                  return Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(context.bucketLabel(series.buckets[i], bucket), style: TextStyle(color: p.muted, fontSize: 10.5)),
                  );
                },
              ),
            ),
          ),
          barGroups: [
            for (var i = 0; i < n; i++)
              BarChartGroupData(x: i, barRods: [
                BarChartRodData(
                  toY: totals[i].toDouble(),
                  width: barW,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(math.min(6, barW / 2))),
                  color: Colors.transparent,
                  rodStackItems: _stack(lines, i, p),
                  backDrawRodData: BackgroundBarChartRodData(show: true, toY: top, color: p.line.withValues(alpha: p.isDark ? .25 : .35)),
                ),
              ]),
          ],
        ),
      ),
    );
  }

  List<BarChartRodStackItem> _stack(List<({String key, String label, List<int> values})> lines, int i, Palette p) {
    final out = <BarChartRodStackItem>[];
    var y = 0.0;
    for (final l in lines) {
      final v = i < l.values.length ? l.values[i].toDouble() : 0.0;
      if (v <= 0) continue;
      out.add(BarChartRodStackItem(y, y + v, p.forPlatform(l.key)));
      y += v;
    }
    return out;
  }

  static double _niceStep(double max) {
    final raw = max / 4;
    final mag = math.pow(10, (math.log(raw) / math.ln10).floor()).toDouble();
    for (final m in [1, 2, 2.5, 5, 10]) {
      if (raw <= m * mag) return math.max(1, m * mag);
    }
    return math.max(1, 10 * mag);
  }
}

/// Small sparkline of the summed series, for list rows.
class Sparkline extends StatelessWidget {
  const Sparkline({super.key, required this.values, this.color, this.height = 36, this.width = 90});
  final List<int> values;
  final Color? color;
  final double height, width;
  @override
  Widget build(BuildContext context) {
    final c = color ?? context.pal.heroA;
    if (values.isEmpty) return SizedBox(width: width, height: height);
    final maxY = math.max(1, values.fold<int>(0, math.max)).toDouble();
    return SizedBox(
      width: width,
      height: height,
      child: LineChart(
        duration: Duration.zero,
        LineChartData(
          minY: 0,
          maxY: maxY * 1.1,
          lineTouchData: const LineTouchData(enabled: false),
          gridData: const FlGridData(show: false),
          borderData: FlBorderData(show: false),
          titlesData: const FlTitlesData(show: false),
          lineBarsData: [
            LineChartBarData(
              spots: [for (final (i, v) in values.indexed) FlSpot(i.toDouble(), v.toDouble())],
              isCurved: true,
              preventCurveOverShooting: true,
              color: c,
              barWidth: 2,
              dotData: const FlDotData(show: false),
              belowBarData: BarAreaData(
                show: true,
                gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [c.withValues(alpha: .35), c.withValues(alpha: 0)]),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
