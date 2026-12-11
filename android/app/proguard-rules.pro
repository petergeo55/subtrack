# flutter_local_notifications — keeps scheduled notification payloads
# (serialized with Gson) intact under R8.
-keep class com.dexterous.** { *; }
-keep class com.google.gson.reflect.TypeToken { *; }
-keep class * extends com.google.gson.reflect.TypeToken
-keepattributes Signature
-keepattributes *Annotation*

# Google Play Billing
-keep class com.android.billingclient.** { *; }

# Flutter deferred components stubs (not used, silence R8 warnings)
-dontwarn com.google.android.play.core.**
