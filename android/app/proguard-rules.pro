# Flutter specific rules
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }

# SQLite / sqflite
-keep class com.tekartik.sqflite.** { *; }

# just_audio
-keep class com.ryanheise.just_audio.** { *; }

# speech_to_text
-keep class com.dexterous.** { *; }

# flutter_local_notifications
-keep class com.dexterous.flutterlocalnotifications.** { *; }

# flutter_foreground_task
-keep class com.pravbeatrice.flutter_foreground_task.** { *; }

# Riverpod / Dart reflection
-keepattributes *Annotation*
-keepattributes Signature
-keepattributes Exceptions

# General
-dontwarn **
