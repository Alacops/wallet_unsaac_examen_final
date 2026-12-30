# Revisión de seguridad — Wallet UNSAAC RC 2

> Revisión académica del release candidate 2.0. Cada afirmación se respalda con
> una regla, un comando o una prueba. No contiene secretos reales.
>
> Responsable: Condori Contreras, Alain Armando (021501) · Fecha: 29/12/2026.

## 1. Alcance y modelo de amenazas

- **Activos:** datos financieros del usuario, credenciales de acceso,
  configuración de Firebase y almacén de claves de firma.
- **Actores:** usuario autenticado, usuario anónimo y cliente con la app
  modificada.
- **Fuera de alcance:** seguridad del dispositivo físico, ingeniería inversa
  avanzada y ataques a la infraestructura de Google.

## 2. Autenticación y sesión

| Control | Evidencia | Resultado |
|---|---|---|
| Registro/inicio con correo y contraseña | `firebase_auth_repository.dart` / `demo_auth_repository.dart` | OK |
| Restauración de sesión al reiniciar | `AuthBloc._onStarted` + `authStateChanges` (prueba «restaura la sesión vigente al arrancar») | OK |
| Cierre de sesión limpia el estado | `AuthBloc._onSignOut` → `AuthUnauthenticated` (prueba «refleja el cierre de sesión») | OK |
| Rutas privadas bloqueadas sin sesión | `authRedirect` (6 pruebas de la matriz en `hito2_auth_router_test.dart`) | OK |
| Errores sin filtrar detalles internos | `AuthErrorMapper` traduce a mensajes neutros; `user-not-found`/`wrong-password`/`invalid-credential` comparten mensaje | OK |

## 3. Reglas de Cloud Firestore

Versión final (ver `firestore.rules`):

```text
service cloud.firestore {
  match /databases/{database}/documents {
    match /users/{uid}/transactions/{txId} {
      allow read, write: if request.auth != null && request.auth.uid == uid;
    }
  }
}
```

Pruebas de aislamiento realizadas:

| Caso | Mecanismo | Resultado esperado | Evidencia |
|---|---|---|---|
| Leer colección propia | repo con `uidProvider` = user-1 | Permitido | `hito3_firestore_repository_test.dart` |
| Leer colección ajena | repo con `uidProvider` = user-2 | Vacío/Denegado | prueba «aislamiento: otro usuario no ve…» |
| Operar sin sesión | `uidProvider` = '' | `WalletDataException` | prueba «sin usuario autenticado no permite operar» |
| Comodín global / `if true` | análisis de `firestore.rules` | Ausente | `hito3_rules_test.dart` + `verificar_entrega.sh` |

> Verificación recomendada adicional (no bloqueante en el laboratorio): correr
> `firebase emulators:start --only auth,firestore` y repetir los casos con dos
> cuentas reales.

## 4. Secretos y configuración

| Archivo | ¿Versionado? | Justificación |
|---|---|---|
| `lib/firebase_options.dart` | Sí (plantilla) | Claves públicas de identificación; conserva marcadores `REEMPLAZAR_` |
| `android/app/google-services.json` | **No** | Excluido en `.gitignore`; se genera localmente |
| `android/key.properties` | **No** | Credenciales de firma; excluido en `.gitignore` |
| `*.jks` / `*.keystore` | **No** | Almacén de claves; excluido en `.gitignore` |
| `android/key.properties.example` | Sí | Plantilla sin valores reales |

Comandos de verificación ejecutados:

```bash
git ls-files | grep -E 'key\.properties$|\.jks|google-services|serviceAccount'   # sin resultados
./tool/verificar_entrega.sh --skip-tests                                          # sección secretos: OK
```

El escaneo de patrones de credenciales (claves de API de Google, bloques de
clave privada PEM y campos de cuenta de servicio) sobre `lib/`, `android/`,
`docs/`, `README.md` y `firestore.rules` no arroja coincidencias.

## 5. OWASP MASVS (revisión académica)

| Control MASVS | Aplica | Evidencia / decisión |
|---|---|---|
| AUT-1: autenticación consistente | Sí | Firebase Auth / repo demo tras un mismo contrato `AuthRepository` |
| AUT-2: gestión de sesiones | Sí | Estado de sesión reactivo (`authStateChanges`) y guardián de rutas |
| NET-1: TLS y comunicación segura | Sí | Open-Meteo y Firebase sobre HTTPS; `INTERNET` declarado |
| NET-2: configuración de red | Parcial | Sin tráfico en texto plano; `cleartextTraffic` no habilitado |
| STORAGE-1: almacenamiento de credenciales | Sí | No se persisten contraseñas; la sesión la gestiona Firebase Auth |
| STORAGE-2: datos sensibles | Sí | Datos financieros aislados por uid en Firestore |
| PRIVACY-1: minimización de datos | Sí | Solo correo, uid y movimientos propios |
| RESILIENCE-1: manejo de errores | Sí | Excepciones de dominio sin filtrar detalles (`WeatherException`, `AuthErrorMapper`) |
| CODE-1: calidad y análisis estático | Sí | `flutter analyze` sin observaciones; `flutter_lints` |
| PLATFORM-1: configuración de plataforma | Sí | Permiso mínimo (`INTERNET`); firma de release condicional |

## 6. Hallazgos

| N.º | Hallazgo | Riesgo | Acción tomada | Estado |
|---|---|---|---|---|
| 1 | Reglas de Firestore abiertas (`if true`) en la base | Alto | Reescritas con aislamiento por uid | Cerrado |
| 2 | Falta `android.permission.INTERNET` en el manifiesto principal | Medio | Permiso agregado | Cerrado |
| 3 | Release firmado con claves de depuración | Medio | Firma de release condicional + ofuscación (R8/ProGuard) | Mitigado (firma real queda local) |

## 7. Conclusión

- **Riesgo residual:** bajo para el alcance académico. La autorización efectiva
  vive en Firebase Auth y en las reglas; el cliente no es una frontera de
  confianza.
- **Limitaciones aceptadas:** la verificación con el emulador de Firebase y la
  generación del AAB firmado se documentan como evidencia; no se versiona ningún
  secreto ni se publica en Google Play.
- **Responsable de la revisión:** Condori Contreras, Alain Armando (021501).
