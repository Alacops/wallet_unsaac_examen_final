import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:wallet_unsaac/app.dart';
import 'package:wallet_unsaac/app_dependencies.dart';
import 'package:wallet_unsaac/features/auth/data/repositories/demo_auth_repository.dart';
import 'package:wallet_unsaac/features/wallet/presentation/widgets/balance_card.dart';

/// Pruebas de integración de extremo a extremo sobre el emulador.
///
/// Reemplazan a las dos pruebas de widget (billetera y formulario) que, al
/// correr dentro de la zona `FakeAsync` de `testWidgets`, bloqueaban el event
/// loop por el `showDialog`/`showDatePicker` y los temporizadores de los
/// repositorios. Aquí la app corre sobre el binding real del dispositivo, con
/// dependencias demo de latencia cero, de modo que `pumpAndSettle` avanza el
/// reloj verdadero y el flujo completo (login → billetera → formulario) se
/// ejercita de forma determinista. Elevan el criterio C6 a cobertura de flujo
/// real, no solo de unidades.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  /// Monta la app completa en modo demo e inicia sesión con las credenciales
  /// del laboratorio, dejando a la billetera lista en pantalla.
  Future<void> abrirBilletera(WidgetTester tester) async {
    await tester.pumpWidget(
      WalletApp(dependencies: AppDependencies.demo()),
    );
    await tester.pumpAndSettle();

    // Inicio de sesión con las credenciales demo (021501@unsaac.edu.pe).
    await tester.enterText(
      find.byKey(const ValueKey('auth-email')),
      DemoAuthRepository.demoEmail,
    );
    await tester.enterText(
      find.byKey(const ValueKey('auth-password')),
      DemoAuthRepository.demoPassword,
    );
    await tester.tap(find.byKey(const ValueKey('auth-submit')));
    await tester.pumpAndSettle();
  }

  testWidgets(
    'billetera: inicia sesión y muestra saldo, historial y acción de alta',
    (tester) async {
      await abrirBilletera(tester);

      // La billetera es la vista autenticada inicial.
      expect(find.text('Wallet UNSAAC'), findsOneWidget);
      expect(find.byType(BalanceCard), findsOneWidget);
      expect(find.text('Movimientos recientes'), findsOneWidget);
      expect(find.text('Nuevo movimiento'), findsOneWidget);
      // Un movimiento de la semilla demo debe listarse.
      expect(find.text('Venta de apuntes'), findsWidgets);
    },
  );

  testWidgets(
    'formulario: registra un movimiento nuevo y aparece en el historial',
    (tester) async {
      await abrirBilletera(tester);

      // Abrir el formulario de alta desde el botón flotante.
      await tester.tap(
        find.widgetWithText(FloatingActionButton, 'Nuevo movimiento'),
      );
      await tester.pumpAndSettle();

      expect(find.text('Registra un ingreso o un egreso de tu billetera.'),
          findsOneWidget);

      // Completar la descripción y el monto.
      const descripcion = 'Compra de libros de laboratorio';
      await tester.enterText(
        find.byKey(const ValueKey('movement-title')),
        descripcion,
      );
      await tester.enterText(
        find.byKey(const ValueKey('movement-amount')),
        '55.50',
      );
      await tester.pumpAndSettle();

      // El botón de guardar es el último hijo del ListView del formulario, que
      // construye sus hijos de forma perezosa. Se desplaza hasta hacerlo visible
      // (y así construirlo) antes de pulsarlo.
      final guardar = find.byKey(const ValueKey('movement-save'));
      await tester.scrollUntilVisible(
        guardar,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(guardar);
      await tester.pumpAndSettle();

      // De vuelta en la billetera, el nuevo movimiento encabeza el historial.
      expect(find.text('Wallet UNSAAC'), findsOneWidget);
      expect(find.text(descripcion), findsOneWidget);
    },
  );
}
