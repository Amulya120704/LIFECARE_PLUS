# LifeCare+ ProGuard Rules for App Size Optimization

# Keep Flutter and Dart classes
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }
-keep class io.flutter.embedding.** { *; }

# Keep Android native methods
-keepclasseswithmembernames class * {
    native <methods>;
}

# Keep R classes
-keepclassmembers class **.R$* {
    public static <fields>;
}

# Remove logging in release build
-assumenosideeffects class android.util.Log {
    public static *** d(...);
    public static *** v(...);
    public static *** i(...);
}

# Optimize class merging and aggressive optimization
-optimizationpasses 5
-allowaccessmodification
-mergeinterfacesaggressively
-overloadaggressively

# Keep names for exceptions
-keepnames class * extends java.lang.Exception

# HTTP client optimization
-dontwarn okhttp3.**
-keep class okhttp3.** { *; }

# Gson optimization
-keep class com.google.gson.** { *; }
-dontwarn com.google.gson.**

# General configuration
-verbose
-dontoptimize
-dontpreverify
