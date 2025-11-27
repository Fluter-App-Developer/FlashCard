# --- Flutter core classes ---
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }

# --- Firebase & Google Play Services ---
-keep class com.google.firebase.** { *; }
-keep class com.google.android.gms.** { *; }

# --- Provider, GetX, and reflection-heavy libs ---
-keep class androidx.lifecycle.** { *; }
-keep class com.example.ebook_app.** { *; }

# --- ML Kit ---
-keep class com.google.mlkit.** { *; }

# --- Play Core Split & Deferred Components (fixes your R8 error) ---
-keep class com.google.android.play.core.splitcompat.** { *; }
-keep class com.google.android.play.core.splitinstall.** { *; }
-keep class com.google.android.play.core.tasks.** { *; }
-keep class io.flutter.embedding.engine.deferredcomponents.** { *; }

# --- General cleanup ---
-dontwarn org.jetbrains.annotations.**
-dontwarn kotlin.**
-dontwarn com.google.android.play.core.**
