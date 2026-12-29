import 'package:wallet_unsaac/core/router/app_routes.dart';
import 'package:wallet_unsaac/features/auth/presentation/blocs/auth_state.dart';

/// Decide si una navegación debe redirigirse según el estado de sesión.
///
/// Es una función pura para poder probar la matriz de accesos sin levantar
/// widgets. El `GoRouter` la invoca en cada navegación y en cada cambio de
/// [AuthState] gracias a `refreshListenable`.
///
/// Matriz esperada:
/// | Estado                              | Ruta pública | Ruta privada |
/// |-------------------------------------|--------------|--------------|
/// | AuthAuthenticated                   | /wallet      | null         |
/// | AuthUnauthenticated / AuthFailure   | null         | /login       |
/// | AuthInitial / AuthLoading           | null         | /login       |
///
/// `AuthLoading` se considera no autenticado a efectos de rutas: mientras se
/// restaura la sesión no se debe mostrar información privada.
///
String? authRedirect({
  required AuthState state,
  required String location,
}) {
  final bool isAuthenticated = state is AuthAuthenticated;
  final bool isPublic = AppRoutes.isPublic(location);

  if (isAuthenticated) {
    // Con sesión, las rutas públicas (login/registro) redirigen al área
    // privada; las privadas se permiten.
    return isPublic ? AppRoutes.wallet : null;
  }

  // Sin sesión (incluye AuthInitial, AuthLoading y AuthFailure): las rutas
  // privadas redirigen al login; las públicas se permiten.
  return isPublic ? null : AppRoutes.login;
}
