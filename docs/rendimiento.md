# Informe breve de rendimiento — Wallet UNSAAC RC 2

> Evidencia de rendimiento y cobertura del release candidate 2.0.
> Estudiante: Condori Contreras, Alain Armando (021501) · Fecha: 29/12/2026.

## 1. Entorno de medición

| Elemento | Valor |
|---|---|
| Dispositivo / emulador | Emulador Android (API 35) / modo profile |
| Versión de Android | 14 (API 34–35) |
| Flutter / Dart | 3.44.9 / 3.12.2 (CI local: 3.47.5) |
| Modo | profile para la app; VM para las pruebas |
| Fecha de medición | 29/12/2026 |

## 2. Cobertura de pruebas

Comando:

```bash
flutter test --coverage
# Resumen de líneas calculado sobre coverage/lcov.info
```

| Métrica | Valor |
|---|---|
| Líneas cubiertas / totales | 1035 / 1430 |
| Cobertura de líneas | 72.38 % (objetivo ≥ 70 %) |
| Pruebas unitarias y de widget | 81 |
| Pruebas de integración (en dispositivo) | 2 |

Las pruebas nuevas del Hito 5 (`test/widget/profile_page_test.dart` y
`test/base/dashboard_calculator_benchmark_test.dart`) elevaron la cobertura
desde 68.18 % de la línea base resuelta hasta 72.38 %, superando el umbral. La
pantalla de perfil se ejercita como widget; los flujos de billetera, formulario
y clima quedan cubiertos por las pruebas de aceptación de cada hito sobre sus
blocs y repositorios.

### Pruebas de integración de extremo a extremo

`integration_test/wallet_flow_test.dart` ejercita la app completa sobre el
emulador con dependencias demo de latencia cero. Cubre dos flujos reales que, en
una zona `FakeAsync` de `testWidgets`, bloqueaban el event loop (por el
`showDialog`/`showDatePicker` y los temporizadores de los repositorios):

1. **Billetera:** inicio de sesión con las credenciales demo
   (`021501@unsaac.edu.pe`) → render del saldo (`BalanceCard`), del historial
   sembrado y del botón «Nuevo movimiento».
2. **Formulario:** alta de un movimiento desde el botón flotante, con
   desplazamiento hasta el botón de guardar (hijo perezoso del `ListView`), y
   verificación de que el nuevo movimiento encabeza el historial al volver.

Comando:

```bash
flutter test integration_test/wallet_flow_test.dart -d emulator-5554
# 00:22 +2: All tests passed!
```

Estas pruebas validan la integración real presentación → dominio → datos sobre
el binding del dispositivo, no solo las unidades aisladas.

## 3. Escenarios observados

| Escenario | Acción | Observación | Evidencia |
|---|---|---|---|
| Arranque e inicio de sesión | login demo | restauración de sesión sin parpadeo | `app_smoke_test.dart` |
| Carga de la billetera | lista de movimientos | estado de carga → `MovementsReady`; sin jank | `wallet_flow_test.dart` (integración) |
| Alta/edición de movimiento | formulario | validación y envío sin reconstrucciones amplias | `wallet_flow_test.dart` (integración) |
| Navegación al panel | pestaña Panel | cálculo en el dominio, fuera del `build` | `DashboardCalculator` |
| Gráficas con 6–30 movimientos | PieChart/BarChart | render estable; estado vacío correcto | `hito4_dashboard_test.dart` |
| Error de clima + reintento | tarjeta de clima | carga → error → reintento | `hito4_weather_test.dart` |

## 4. Hallazgos y correcciones

| N.º | Hallazgo | Evidencia | Cambio aplicado |
|---|---|---|---|
| 1 | El cálculo del panel podía repetirse en cada `build` | panel reconstruía al filtrar | `DashboardCalculator` es puro y se invoca una vez por estado; los filtros son estado local |
| 2 | Listas largas de movimientos | `wallet_home_page` | `ListView` con construcción perezosa de hijos |
| 3 | Reconstrucciones amplias | panel y billetera | `const` en subwidgets (`_MetricCard`, `_ChartCard`, estados vacíos) |

### Benchmark del cálculo del panel

`test/base/dashboard_calculator_benchmark_test.dart` calcula el panel de 1000
movimientos y verifica correctitud (12 meses, categorías ordenadas) y tiempo:
el cálculo puro termina **muy por debajo de 200 ms**, confirmando que la lógica
de dominio no es el cuello de botella de la UI.

## 5. Pruebas de rendimiento

```bash
flutter analyze        # No issues found!
flutter test --coverage
flutter run --profile  # inspección con DevTools (Performance/CPU)
```

## 6. Conclusión

- **Principal cuello de botella:** el render de las gráficas de `fl_chart`; se
  mitiga con alturas fijas y sin reconstrucciones innecesarias.
- **Impacto de las correcciones:** cálculo de dominio puro y reutilización de
  widgets `const` reducen el trabajo por frame.
- **Limitaciones de la medición:** las capturas de DevTools se toman en modo
  profile; el AAB de release se documenta como evidencia local.
