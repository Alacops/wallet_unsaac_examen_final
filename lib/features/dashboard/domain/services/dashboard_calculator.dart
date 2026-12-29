import 'package:wallet_unsaac/features/dashboard/domain/entities/dashboard_data.dart';
import 'package:wallet_unsaac/features/dashboard/domain/entities/dashboard_filter.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/movement.dart';

/// Cálculos del panel financiero.
///
/// Es una clase pura: no conoce Flutter, Firestore ni el bloc. Recibe la lista
/// de movimientos y un filtro, y devuelve un [DashboardData] listo para pintar.
/// Al ser pura se puede probar con casos límite sin levantar widgets.
abstract final class DashboardCalculator {
  /// Calcula los indicadores del panel.
  ///
  /// Reglas que debe cumplir la implementación completa:
  /// - aplicar [DashboardFilter.type] y el rango inclusivo [from]–[to] por día;
  /// - sumar ingresos y egresos del conjunto filtrado;
  /// - `expensesByCategory`: solo egresos, agrupados por categoría, ordenados
  ///   de mayor a menor monto (desempate alfabético);
  /// - `monthlyBalance`: suma de `signedAmount` agrupada por año-mes, ordenada
  ///   ascendentemente;
  /// - si no hay movimientos que cumplan el filtro, devolver
  ///   `DashboardData.empty()`;
  /// - si `from` es posterior a `to`, devolver vacío.
  ///
  static DashboardData calculate(
    List<Movement> movements, {
    DashboardFilter filter = const DashboardFilter(),
  }) {
    // Un rango invertido (from posterior a to) no selecciona nada.
    final from = filter.from;
    final to = filter.to;
    if (from != null && to != null && _dayOf(from).isAfter(_dayOf(to))) {
      return const DashboardData.empty();
    }

    final filtered = movements
        .where((movement) => _matches(movement, filter))
        .toList();
    if (filtered.isEmpty) return const DashboardData.empty();

    final income = filtered
        .where((movement) => movement.isIncome)
        .fold<double>(0, (total, movement) => total + movement.amount);
    final expenses = filtered
        .where((movement) => !movement.isIncome)
        .fold<double>(0, (total, movement) => total + movement.amount);

    return DashboardData(
      income: income,
      expenses: expenses,
      balance: income - expenses,
      count: filtered.length,
      expensesByCategory: _expensesByCategory(filtered),
      monthlyBalance: _monthlyBalance(filtered),
    );
  }

  /// Verdadero si el movimiento cumple el filtro de tipo y de rango por día.
  static bool _matches(Movement movement, DashboardFilter filter) {
    if (filter.type != null && movement.type != filter.type) return false;
    final day = _dayOf(movement.date);
    if (filter.from != null && day.isBefore(_dayOf(filter.from!))) return false;
    if (filter.to != null && day.isAfter(_dayOf(filter.to!))) return false;
    return true;
  }

  /// Gastos agrupados por categoría, de mayor a menor monto; desempate por
  /// nombre ascendente.
  static List<CategoryTotal> _expensesByCategory(List<Movement> movements) {
    final totals = <String, double>{};
    for (final movement in movements.where((m) => !m.isIncome)) {
      totals.update(
        movement.category,
        (value) => value + movement.amount,
        ifAbsent: () => movement.amount,
      );
    }
    final result = totals.entries
        .map((entry) => CategoryTotal(category: entry.key, amount: entry.value))
        .toList();
    result.sort((a, b) {
      final byAmount = b.amount.compareTo(a.amount);
      return byAmount != 0 ? byAmount : a.category.compareTo(b.category);
    });
    return result;
  }

  /// Saldo neto (`signedAmount`) agrupado por año-mes, ascendente.
  static List<MonthlyBalance> _monthlyBalance(List<Movement> movements) {
    final totals = <int, double>{}; // clave: año * 100 + mes
    for (final movement in movements) {
      final key = movement.date.year * 100 + movement.date.month;
      totals.update(
        key,
        (value) => value + movement.signedAmount,
        ifAbsent: () => movement.signedAmount,
      );
    }
    final result = totals.entries
        .map(
          (entry) => MonthlyBalance(
            year: entry.key ~/ 100,
            month: entry.key % 100,
            balance: entry.value,
          ),
        )
        .toList();
    result.sort((a, b) {
      final byYear = a.year.compareTo(b.year);
      return byYear != 0 ? byYear : a.month.compareTo(b.month);
    });
    return result;
  }

  /// Normaliza una fecha a su día (sin hora) para comparar rangos inclusivos.
  static DateTime _dayOf(DateTime date) =>
      DateTime(date.year, date.month, date.day);
}
