# Reglas de ofuscacion/optimizacion para el release de Wallet UNSAAC.
#
# Flutter y sus plugins aportan sus propias reglas keep mediante el plugin de
# Gradle; aqui solo se refuerzan las de Flutter, Firebase y Play Core para
# evitar que R8 elimine clases necesarias en tiempo de ejecucion.

# Flutter engine y embedding.
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }
-dontwarn io.flutter.embedding.**

# Firebase (Auth y Firestore).
-keep class com.google.firebase.** { *; }
-keep class com.google.android.gms.** { *; }
-dontwarn com.google.firebase.**
-dontwarn com.google.android.gms.**

# Modelos serializados por reflexion (Firestore).
-keepclassmembers class * {
  @com.google.firebase.firestore.PropertyName *;
}
