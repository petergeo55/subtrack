import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../core/utils/money.dart';

/// Round steps around [low]..[high], so every grid line has its own evenly
/// spaced label.
({double min, double max, double step}) niceAxis(double low, double high) {
  final span = math.max(high - low, high == 0 ? 1.0 : high * 0.25);
  final power = math.pow(10, (math.log(span / 2) / math.ln10).floor());
  final lead = span / 2 / power;
  final step =
      (lead <= 1
          ? 1
          : lead <= 2
          ? 2
          : lead <= 5
          ? 5
          : 10) *
      power.toDouble();
  return (
    min: math.max(0, ((low - span / 4) / step).floor()) * step,
    max: ((high + span / 4) / step).ceil() * step,
    step: step,
  );
}

AxisTitles moneyTitles(BuildContext context, double step, String currency) =>
    AxisTitles(
      sideTitles: SideTitles(
        showTitles: true,
        interval: step,
        reservedSize: 48,
        getTitlesWidget: (v, _) => Padding(
          padding: const EdgeInsets.only(right: 8),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              // "$18", not "$18.00".
              Money.compact(v * 100, currency).replaceFirst('.00', ''),
              style: Theme.of(context).textTheme.labelSmall,
            ),
          ),
        ),
      ),
    );

/// One label per month slot, oldest first, thinned out until they fit.
AxisTitles monthTitles(BuildContext context, List<DateTime> months) {
  final style = Theme.of(context).textTheme.labelSmall;
  final scaler = MediaQuery.textScalerOf(context);
  final format = DateFormat.MMM(Localizations.localeOf(context).toString());
  final width = [
    for (var m = 1; m <= 12; m++)
      TextPainter.computeMaxIntrinsicWidth(
        text: TextSpan(text: format.format(DateTime(2026, m)), style: style),
        textDirection: Directionality.of(context),
        textScaler: scaler,
      ),
  ].reduce(math.max);

  return AxisTitles(
    sideTitles: SideTitles(
      showTitles: true,
      interval: 1,
      minIncluded: false,
      maxIncluded: false,
      reservedSize: scaler.scale(11) * 1.6 + 6,
      getTitlesWidget: (v, meta) {
        final slot = meta.parentAxisSize / months.length;
        if (slot <= 0) return const SizedBox.shrink();
        // The last month's label may move in from the edge.
        final shift = math.max(0, (width - slot) / 2);
        // Count back from the last month, evenly.
        final every = math.max(
          (months.length / 4).ceil(),
          ((width + shift + 4) / slot).ceil(),
        );
        final ago = months.length - 1 - v.toInt();
        // Only the last month may move: no room, no label.
        final fits = ago == 0 || (v + 0.5) * slot >= width / 2;
        if (ago % every != 0 || !fits) return const SizedBox.shrink();
        return SideTitleWidget(
          meta: meta,
          space: 6,
          fitInside: SideTitleFitInsideData.fromTitleMeta(
            meta,
            distanceFromEdge: 0,
          ),
          child: Text(format.format(months[v.toInt()]), style: style),
        );
      },
    ),
  );
}
