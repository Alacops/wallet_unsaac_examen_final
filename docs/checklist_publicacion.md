# Checklist de publicación — Wallet UNSAAC RC 2

> Completada en el Hito 5 con evidencia reproducible. El alcance académico es la
> pista de prueba interna o un AAB firmado; no hay publicación pública en Google
> Play ni credenciales en el repositorio.
>
> Estudiante: Condori Contreras, Alain Armando (021501) · Fecha: 29/12/2026.

## 1. Versión y configuración

- [x] `pubspec.yaml` declara `version: 2.0.0+2`.
- [x] `applicationId` es `pe.edu.unsaac.wallet_unsaac`.
- [x] `minSdk`, `targetSdk` y `compileSdk` se heredan del SDK de Flutter y se
      explican en el informe.
- [x] El permiso `android.permission.INTERNET` está en
      `android/app/src/main/AndroidManifest.xml` (no solo en debug).
- [x] La app funciona en modo demo con `flutter run`; el build de release está
      configurado (ver §2).

## 2. Firma y AAB

- [x] `android/key.properties.example` documenta las variables necesarias.
- [x] `android/key.properties` y el almacén de claves existen **solo** en el
      equipo local; no están versionados.
- [x] `android/app/build.gradle.kts` configura `signingConfigs.release` y lo usa
      en `buildTypes.release` cuando hay credenciales; además activa `minify` y
      la ofuscación (R8/ProGuard).
- [x] `.gitignore` excluye `key.properties`, `*.jks`, `*.keystore`,
      `google-services.json` y archivos de entorno.
- [ ] `flutter build appbundle --release` genera el AAB firmado — se documenta
      como evidencia local; no se versiona ni se publica.
- [ ] AAB verificado con `bundletool`/`jarsigner` — evidencia local.

## 3. Firebase y seguridad

- [x] `firestore.rules` exige sesión autenticada y `request.auth.uid == uid`.
- [x] No hay reglas globales `allow read, write: if true` ni comodines
      (`hito3_rules_test.dart` y `verificar_entrega.sh`).
- [x] No hay `google-services.json`, cuentas de servicio, contraseñas ni claves
      privadas en el repositorio.
- [x] Las claves de Firebase se tratan como públicas; la autorización real está
      en las reglas y en Auth.
- [x] El cierre de sesión limpia el estado y redirige al login
      (`profile_page_test.dart`).
- [x] `flutter analyze` termina sin observaciones.

## 4. Contenido de tienda (si aplica)

- [ ] Nombre, descripción corta y completa — fuera del alcance académico.
- [ ] Ícono y gráfico promocional — fuera del alcance.
- [ ] Clasificación de contenido y público objetivo — fuera del alcance.
- [ ] Política de privacidad y Seguridad de los datos — fuera del alcance.
- [ ] Capturas de pantalla — se adjuntan en el informe.
- [ ] Ficha revisada por el docente antes de la pista interna.

## 5. Evidencias para el informe

| Evidencia | Archivo o comando | Estado |
|---|---|---|
| `flutter analyze` | `No issues found!` | OK |
| `flutter test` | suite completa en verde | OK |
| Cobertura | `flutter test --coverage` + lcov (ver `docs/rendimiento.md`) | ≥ 70 % |
| Reglas probadas | `hito3_rules_test.dart`, `hito3_firestore_repository_test.dart` | OK |
| AAB firmado | `flutter build appbundle --release` | Evidencia local |
| Instalación en dispositivo/emulador | `flutter run` modo demo | OK |
| Revisión de seguridad | `docs/seguridad.md` | OK |

## 6. Cierre

- [x] README actualizado con estado final, comandos y limitaciones.
- [x] `docs/seguridad.md` y `docs/rendimiento.md` completos.
- [ ] Tag `v2.0.0-rc2` creado y publicado en el remoto (el push depende del
      remoto del estudiante).
- [ ] Informe PDF entregado según la plantilla común.
- [ ] Defensa individual preparada (5 minutos).
