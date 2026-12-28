# Lindungi kelas Google ML Kit OCR supaya pengecaman teks tidak gagal dalam mod release
-keep class com.google.mlkit.** { *; }
-keep class com.google.android.gms.** { *; }
-dontwarn com.google.mlkit.**

# Lindungi kelas SQLite & Flutter Plugins
-keep class io.flutter.plugins.** { *; }
-keep class com.tekartik.sqflite.** { *; }

-keep class com.tekartik.sqflite.** { *; }
-keep class io.flutter.plugins.sharedpreferences.** { *; }
-keep class io.flutter.plugins.pathprovider.** { *; }
-keep class com.dexterous.** { *; }
-keep class com.google.mlkit.** { *; }
-keep class androidx.camera.** { *; }
