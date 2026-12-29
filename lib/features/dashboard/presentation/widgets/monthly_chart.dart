import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:wallet_unsaac/features/dashboard/domain/entities/dashboard_data.dart';

/// Gráfica de barras del saldo mensual.
///
/// Usa `BarChart` de `fl_chart` con `Key('monthly-chart')`. Si [data] está
/// vacía, muestra «Sin movimientos para el periodo seleccionado.». Los saldos
/// negativos se dibujan por debajo del eje cero con un color distinto.
class MonthlyChart extends StatelessWidget {
  const MonthlyChart({super.key, required this.data});

  final List<MonthlyBalance> data;

  @override
  Widget build(BuildContext context) {
    if (data.isEmpty) {
      return const SizedBox(
        height: 220,
        child: Center(
          child: Text('Sin movimientos para el periodo seleccionado.'),
        ),
      );
    }

    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    final maxBalance = data
        .map((item) => item.balance)
        .reduce((a, b) => a > b ? a : b);
    final minBalance = data
        .map((item) => item.balance)
        .reduce((a, b) => a < b ? a : b);
    final maxY = maxBalance <= 0 ? 0.0 : maxBalance * 1.2;
    final minY = minBalance >= 0 ? 0.0 : minBalance * 1.2;

    return SizedBox(
      key: const ValueKey('monthly-chart'),
      height: 220,
      child: BarChart(
        BarChartData(
          maxY: maxY == minY ? maxY + 1 : maxY,
          minY: minY,
          alignment: BarChartAlignment.spaceAround,
          barTouchData: BarTouchData(enabled: false),
          gridData: const FlGridData(show: true, drawVerticalLine: false),
          borderData: FlBorderData(show: false),
          titlesData: FlTitlesData(
            topTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            rightTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            leftTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 28,
                getTitlesWidget: (value, meta) {
                  final index = value.toInt();
                  if (index < 0 || index >= data.length) {
                    return const SizedBox.shrink();
                  }
                  return Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      data[index].label,
                      style: theme.textTheme.labelSmall,
                    ),
                  );
                },
              ),
            ),
          ),
          barGroups: <BarChartGroupData>[
            for (int i = 0; i < data.length; i++)
              BarChartGroupData(
                x: i,
                barRods: <BarChartRodData>[
                  BarChartRodData(
                    toY: data[i].balance,
                    width: 18,
                    borderRadius: BorderRadius.circular(4),
                    color: data[i].balance >= 0 ? scheme.primary : scheme.error,
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
