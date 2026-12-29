# Bitácora de prompts — Wallet UNSAAC RC 2

> Registro del método Devin aplicado durante la EPL-UII. Cada fila documenta un
> prompt relevante, la síntesis de la respuesta de la IA, la decisión humana y
> cómo se verificó. No contiene secretos ni datos personales.
>
> - **Estudiante:** Condori, Alain · **Código:** 021501
> - **Herramienta de IA:** Claude (Anthropic) aplicando el método Devin
>   (explorar → especificar → delegar → verificar → revisar → documentar).
> - **Sesión de laboratorio:** 28/12/2026 · **Informe:** 29/12/2026.
> - **Entorno:** Flutter 3.44.9 · Dart 3.12.2 · Windows 11.

## 1. Registro de ejecuciones

| ID | Fecha | Hito | Prompt (resumen) | Respuesta de la IA (síntesis) | Decisión | Verificación |
|---|---|---|---|---|---|---|
| P0 | 28/12 | Exploración | «Actúa como dev Flutter senior. Mapea el repositorio base: capas, dependencias, TODO(hitoN) y riesgos. No cambies código.» | Mapa de capas (presentation→domain←data), 5 brechas con `TODO(hito1..4)` + `firestore.rules` abiertas; identificó las 46 pruebas de aceptación como especificación. | Aceptado | Contrastado con `README.md` y `docs/ARQUITECTURA.md`; `grep TODO(hito` confirma los puntos. |
| P1 | 28/12 | Plan | «Con base en las pruebas de `test/acceptance/`, define el orden de hitos, los archivos de cada uno y el criterio de “terminado” por hito.» | Plan H1→H5 con archivos y comando de aceptación por hito; un commit por hito. | Aceptado con ajuste | Se fijó `flutter test test/acceptance/hitoN_*.dart` como criterio verificable por hito. |
| P2 | 28/12 | H1 | «Implementa `MovementUpdated` y el manejo de errores de los 5 handlers de `MovementsBloc`. Alcance: solo `movements_bloc.dart`. Restricción: en éxito no emitir estado (el stream notifica). Criterio: pasa `hito1_movements_bloc_test.dart`.» | Try/catch por handler con mensajes estables; `_onStarted` emite `MovementsFailure` al fallar el stream y comprueba `emit.isDone`. | Aceptado | `flutter test test/acceptance/hito1_movements_bloc_test.dart` en verde (6 pruebas). |
| P3 | 28/12 | H2 | «Implementa `AuthBloc._onStarted` con `emit.forEach` sobre `authStateChanges`, `AuthErrorMapper` (códigos de Firebase y demo) y `authRedirect` (matriz pública/privada). Alcance: 3 archivos.» | Suscripción con `emit.forEach` + `onError`; `switch` de códigos; guardián puro con `AppRoutes.isPublic`. | Corregido | Faltaba `import app_routes.dart` en `auth_redirect.dart`; se añadió. `hito2_auth_router_test.dart` en verde (17 pruebas). |
| P4 | 28/12 | H3 | «Implementa los 5 métodos de `FirestoreWalletRepository` (orden por `date` desc, id de documento como fuente de verdad, baja idempotente, vaciado en batch) y reglas por uid. Verifica con `FakeFirebaseFirestore`.» | CRUD reactivo con `snapshots()` + `MovementMapper`; reglas con `request.auth.uid == uid`. | Corregido | La regla anidada no contenía la ruta plana que exige la prueba; se reescribió a `match /users/{uid}/transactions/{txId}`. `hito3_*` en verde (10 pruebas). |
| P5 | 28/12 | H4 | «Haz resiliente `HttpWeatherRepository.fetchCurrent`: distingue status≠200, timeout, red, JSON inválido/incompleto y desconocido. Implementa el reintento en `WeatherBloc`. Verifica con `MockClient`.» | `on`-clauses por tipo de excepción + `WeatherHttpException(status)`; `_onRetry => _fetch(emit)`. | Aceptado | `hito4_weather_test.dart` en verde (7 pruebas). |
| P6 | 28/12 | H4 | «Implementa `DashboardCalculator` (filtros tipo/rango inclusivo por día, categorías ordenadas desc con desempate alfabético, serie mensual ascendente, vacío si rango invertido) y las gráficas `CategoryChart` (PieChart) y `MonthlyChart` (BarChart) con estado vacío y `Key`.» | Cálculo puro con agrupaciones por `Map`; `PieChart`/`BarChart` de `fl_chart` con leyenda y barras firmadas. | Aceptado | `hito4_dashboard_test.dart` en verde (11 pruebas: 6 cálculo + 5 widget). |
| P7 | 29/12 | H5 | «Añade pruebas nuevas de widget para el formulario, la billetera y el perfil, y un benchmark del panel, para superar 70 % de cobertura. Registra la medición.» | 4 archivos de prueba nuevos (widget + benchmark); cobertura global por encima del umbral. | Aceptado | `flutter test --coverage`; cálculo con lcov.info (ver `docs/rendimiento.md`). |
| P8 | 29/12 | H5 | «Configura release: permiso INTERNET en el manifiesto principal, firma condicional en Gradle leyendo `key.properties`, `key.properties.example`, ProGuard y `.gitignore` de secretos. No verses credenciales.» | `uses-permission INTERNET`; `signingConfigs.release` condicional + minify/ofuscación; plantilla de firma; `.gitignore` ampliado. | Aceptado | `tool/verificar_entrega.sh --skip-tests` sin fallos (sección Android/firma/secretos). |
| P9 | 29/12 | Cierre | «Revisa el diff completo: busca cambios fuera de alcance, `print`, supresiones de pruebas, dependencias nuevas y secretos. Resume riesgos.» | Diff limitado a los archivos de cada hito; sin `print`, sin secretos, sin dependencias nuevas. | Aceptado | `flutter analyze` limpio; `git diff` revisado commit por commit. |
| R1 | 28/12 | Corrección | «La prueba de reglas falla: Actual no contiene `match /users/{uid}/transactions/{txid}`. Dame el síntoma→causa→arreglo.» | Causa: regla anidada en dos `match`; la prueba espera la ruta plana. Arreglo: un único `match` de ruta completa. | Aceptado | Reejecución: `hito3_rules_test.dart` en verde. |
| R2 | 29/12 | Corrección | «La cobertura quedó en 68.18 %, bajo el 70 %. ¿Qué archivos cubrir para el mayor impacto?» | Priorizar páginas de UI (`movement_form_page`, `wallet_home_page`, `profile_page`) con pruebas de widget. | Aceptado | Nueva cobertura ≥ 70 % tras añadir las pruebas de widget (ver rendimiento). |

## 2. Notas de iteración (ciclo P×R)

- **Fallo detectado (R1):** `hito3_rules_test.dart` esperaba la ruta plana
  `users/{uid}/transactions/{txId}` y la primera versión anidaba los `match`.
- **Cómo se diagnosticó:** el mensaje de la prueba mostró el `Actual` normalizado
  (minúsculas, espacios colapsados) sin la subcadena esperada.
- **Prompt de reparación usado:** se entregó a la IA el texto exacto del fallo y
  se pidió síntoma→causa→arreglo, no «inténtalo de nuevo».
- **Prueba de regresión:** la misma `hito3_rules_test.dart` quedó como guardia;
  además `tool/verificar_entrega.sh` revisa las reglas de forma independiente.
- **Aprendizaje:** las reglas de Firestore se escriben contra el criterio
  verificable (ruta exacta y condición por uid), no «como suele hacerse».

- **Fallo detectado (R2):** cobertura 68.18 %, por debajo del 70 % exigido.
- **Cómo se diagnosticó:** cálculo por archivo sobre `coverage/lcov.info`;
  las páginas de UI concentraban las líneas sin cubrir.
- **Acción:** pruebas de widget con `GoRouter` real para que `context.push`/
  `context.pop`/`context.go` se ejecuten, cubriendo alta, edición, no-encontrado,
  estado vacío, error, eliminación y cierre de sesión.
- **Aprendizaje:** la cobertura se sube con pruebas significativas de flujos
  reales, no con pruebas triviales; cada una verifica comportamiento observable.

## 3. Política de uso de IA

El código fue propuesto por la IA bajo instrucciones específicas y **revisado,
verificado y aceptado por el estudiante**. Ninguna respuesta se integró sin una
prueba en verde o una comprobación estática. No se pegaron credenciales,
`google-services.json`, `key.properties` ni datos personales en ningún prompt.
