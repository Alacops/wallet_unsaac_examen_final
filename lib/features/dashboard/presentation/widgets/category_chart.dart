import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:wallet_unsaac/core/utils/money.dart';
import 'package:wallet_unsaac/features/dashboard/domain/entities/dashboard_data.dart';

/// Gráfica circular de gastos por categoría.
///
/// Usa `PieChart` de `fl_chart` con `Key('category-chart')`. Si [data] está
/// vacía, muestra «Sin gastos para el filtro seleccionado.». La gráfica se
/// acompaña de una leyenda con el monto y el porcentaje de cada categoría.
class CategoryChart extends StatelessWidget {
  const CategoryChart({super.key, required this.data});

  final List<CategoryTotal> data;

  /// Paleta estable para que una misma categoría conserve su color.
  static const List<Color> _palette = <Color>[
    Color(0xFF6750A4),
    Color(0xFFB3261E),
    Color(0xFF1E6F50),
    Color(0xFF8C5000),
    Color(0xFF00629E),
    Color(0xFF7D5260),
    Color(0xFF4A6363),
    Color(0xFF984061),
  ];

  @override
  Widget build(BuildContext context) {
    if (data.isEmpty) {
      return const SizedBox(
        height: 220,
        child: Center(child: Text('Sin gastos para el filtro seleccionado.')),
      );
    }

    final total = data.fold<double>(0, (sum, item) => sum + item.amount);
    final theme = Theme.of(context);

    return SizedBox(
      key: const ValueKey('category-chart'),
      height: 220,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            flex: 3,
            child: PieChart(
              PieChartData(
                sectionsSpace: 2,
                centerSpaceRadius: 34,
                sections: <PieChartSectionData>[
                  for (int i = 0; i < data.length; i++)
                    PieChartSectionData(
                      value: data[i].amount,
                      color: _palette[i % _palette.length],
                      radius: 58,
                      title: total == 0
                          ? ''
                          : '${(data[i].amount / total * 100).round()}%',
                      titleStyle: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 4,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  for (int i = 0; i < data.length; i++)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 3),
                      child: Row(
                        children: <Widget>[
                          Container(
                            width: 12,
                            height: 12,
                            decoration: BoxDecoration(
                              color: _palette[i % _palette.length],
                              borderRadius: BorderRadius.circular(3),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              data[i].category,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodySmall,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            MoneyFormat.soles(data[i].amount),
                            style: theme.textTheme.labelSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
