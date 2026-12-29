import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:wallet_unsaac/core/theme/theme_cubit.dart';
import 'package:wallet_unsaac/features/auth/data/repositories/demo_auth_repository.dart';
import 'package:wallet_unsaac/features/auth/domain/entities/app_user.dart';
import 'package:wallet_unsaac/features/auth/domain/repositories/auth_repository.dart';
import 'package:wallet_unsaac/features/auth/presentation/blocs/auth_bloc.dart';
import 'package:wallet_unsaac/features/auth/presentation/blocs/auth_event.dart';
import 'package:wallet_unsaac/features/auth/presentation/pages/profile_page.dart';

/// Pruebas de widget del perfil: datos de sesión, tema y cierre de sesión.
///
/// Se usa un `_StubAuthRepository` que emite el usuario con `Stream.value`
/// (sin `StreamController.broadcast` ni `signIn` asíncrono): así la sesión se
/// restaura de forma determinista con `pump` acotados, sin bloquear el event
/// loop del `WidgetTester` ni arriesgar el timeout de `pumpAndSettle`.
void main() {
  const user = AppUser(uid: 'demo-1', email: DemoAuthRepository.demoEmail);

  late AuthBloc authBloc;
  late ThemeCubit themeCubit;

  Future<void> settle(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));
  }

  Widget wrap() {
    final router = GoRouter(
      initialLocation: '/profile',
      routes: [
        GoRoute(
          path: '/profile',
          builder: (context, state) => const ProfilePage(),
        ),
        GoRoute(
          path: '/login',
          builder: (context, state) =>
              const Scaffold(body: Center(child: Text('PANTALLA LOGIN'))),
        ),
      ],
    );
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthBloc>.value(value: authBloc),
        BlocProvider<ThemeCubit>.value(value: themeCubit),
      ],
      child: MaterialApp.router(routerConfig: router),
    );
  }

  Future<void> pumpProfile(WidgetTester tester) async {
    // Superficie amplia para que «Cerrar sesión» quede dentro del área tappable.
    tester.view.physicalSize = const Size(1200, 2600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    authBloc = AuthBloc(repository: _StubAuthRepository(user))
      ..add(const AuthStarted());
    themeCubit = ThemeCubit();
    addTearDown(() async {
      await authBloc.close();
      await themeCubit.close();
    });

    await tester.pumpWidget(wrap());
    await settle(tester);
  }

  testWidgets('muestra el correo de la sesión y las opciones', (tester) async {
    await pumpProfile(tester);

    expect(find.text(DemoAuthRepository.demoEmail), findsOneWidget);
    expect(find.text('Tema oscuro'), findsOneWidget);
    expect(find.text('Cerrar sesión'), findsOneWidget);
    expect(find.text('Fuente de datos'), findsOneWidget);
  });

  testWidgets('alterna el tema oscuro desde el interruptor', (tester) async {
    await pumpProfile(tester);

    expect(themeCubit.state, ThemeMode.light);
    await tester.tap(find.byType(SwitchListTile));
    await settle(tester);
    expect(themeCubit.state, ThemeMode.dark);
  });

  testWidgets('cierra la sesión y navega al login', (tester) async {
    await pumpProfile(tester);

    await tester.tap(find.byKey(const ValueKey('sign-out')));
    await settle(tester);

    expect(find.text('PANTALLA LOGIN'), findsOneWidget);
  });
}

/// Repositorio de autenticación mínimo para pruebas de widget: emite un usuario
/// fijo una sola vez y cierra el stream, evitando temporizadores pendientes.
class _StubAuthRepository implements AuthRepository {
  _StubAuthRepository(this._user);

  AppUser? _user;

  @override
  AppUser? get currentUser => _user;

  @override
  Stream<AppUser?> authStateChanges() => Stream<AppUser?>.value(_user);

  @override
  Future<AppUser> signIn({
    required String email,
    required String password,
  }) async =>
      _user!;

  @override
  Future<AppUser> signUp({
    required String email,
    required String password,
  }) async =>
      _user!;

  @override
  Future<void> signOut() async {
    _user = null;
  }
}
