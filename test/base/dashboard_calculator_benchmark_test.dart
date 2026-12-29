import 'package:flutter_test/flutter_test.dart';
import 'package:wallet_unsaac/features/dashboard/domain/entities/dashboard_filter.dart';
import 'package:wallet_unsaac/features/dashboard/domain/services/dashboard_calculator.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/movement.dart';

/// Micro-benchmark del cálculo del panel (reto de rendimiento del Hito 5).
///
/// Verifica que el cálculo con un volumen alto de movimientos sea correcto y
/// termine en un tiempo razonable. No es una prueba de rendimiento de UI: mide
/// solo la lógica de dominio pura, que se ejecuta fuera del `build`.
void main() {
  List<Movement> buildMovements(int count) {
    const categories = <String>['Alimentación', 'Transporte', 'Ocio', 'Beca'];
    return List<Movement>.generate(count, (i) {
      final isIncome = i % 4 == 0;
      return Movement(
        id: 'tx-$i',
        title: 'Movimiento $i',
        category: categories[i % categories.length],
        amount: (i % 50) + 1,
        type: isIncome ? MovementType.income : MovementType.expense,
        date: DateTime(2026, (i % 12) + 1, (i % 27) + 1),
      );
    });
  }

  test('calcula el panel de 1000 movimientos correctamente y rápido', () {
    final movements = buildMovements(1000);

    final stopwatch = Stopwatch()..start();
    final data = DashboardCalculator.calculate(movements);
    stopwatch.stop();

    // Correctitud: cada categoría de gasto aparece una vez y hay 12 meses.
    expect(data.count, 1000);
    expect(data.expensesByCategory.length, lessThanOrEqualTo(4));
    expect(data.monthlyBalance, hasLength(12));
    // Las categorías quedan ordenadas de mayor a menor monto.
    for (var i = 0; i < data.expensesByCategory.length - 1; i++) {
      expect(
        data.expensesByCategory[i].amount,
        greaterThanOrEqualTo(data.expensesByCategory[i + 1].amount),
      );
    }

    // Rendimiento: el cálculo puro debe ser muy por debajo de un frame largo.
    expect(stopwatch.elapsedMilliseconds, lessThan(200));
  });

  test('un filtro combinado sobre 1000 movimientos sigue siendo coherente', () {
    final movements = buildMovements(1000);
    final data = DashboardCalculator.calculate(
      movements,
      filter: DashboardFilter(
        type: MovementType.expense,
        from: DateTime(2026, 6, 1),
        to: DateTime(2026, 6, 30),
      ),
    );

    expect(data.income, 0);
    expect(data.monthlyBalance.every((m) => m.month == 6 && m.year == 2026),
        isTrue);
  });
}
