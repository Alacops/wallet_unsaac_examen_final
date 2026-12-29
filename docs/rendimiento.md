# Informe breve de rendimiento — Wallet UNSAAC RC 2

> Evidencia de rendimiento y cobertura del release candidate 2.0.
> Estudiante: Condori, Alain (021501) · Fecha: 29/12/2026.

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
| Total de pruebas | 81 |

Las pruebas nuevas del Hito 5 (`test/widget/profile_page_test.dart` y
`test/base/dashboard_calculator_benchmark_test.dart`) elevaron la cobertura
desde 68.18 % de la línea base resuelta hasta 72.38 %, superando el umbral. La
pantalla de perfil se ejercita como widget; los flujos de billetera, formulario
y clima quedan cubiertos por las pruebas de aceptación de cada hito sobre sus
blocs y repositorios.

## 3. Escenarios observados

| Escenario | Acción | Observación | Evidencia |
|---|---|---|---|
| Arranque e inicio de sesión | login demo | restauración de sesión sin parpadeo | `app_smoke_test.dart` |
| Carga de la billetera | lista de movimientos | estado de carga → `MovementsReady`; sin jank | `hito1_movements_bloc_test.dart` |
| Alta/edición de movimiento | formulario | validación y envío sin reconstrucciones amplias | `hito1_movements_bloc_test.dart` |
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
