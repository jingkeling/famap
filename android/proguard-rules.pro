# 高德地图 SDK ProGuard 混淆规则
# 保护高德地图 SDK 的所有类、方法和字段不被混淆

# 高德地图 3D 地图 SDK
-keep class com.amap.api.maps.** { *; }
-keep class com.autonavi.** { *; }
-keep class com.amap.api.mapcore.** { *; }

# 高德定位 SDK
-keep class com.amap.api.location.** { *; }

# 高德搜索 SDK
-keep class com.amap.api.services.** { *; }

# 高德地图基础 SDK
-keep class com.amap.api.fence.** { *; }

# 保护高德地图 SDK 中的 native 方法
-keepclasseswithmembernames class * {
    native <methods>;
}

# 保护高德地图 SDK 中的枚举类
-keepclassmembers enum * {
    public static **[] values();
    public static ** valueOf(java.lang.String);
}

# 保护高德地图 SDK 中的 Parcelable 实现
-keep class * implements android.os.Parcelable {
    public static final android.os.Parcelable$Creator *;
}

# 保护高德地图 SDK 中的 Serializable 实现
-keepclassmembers class * implements java.io.Serializable {
    static final long serialVersionUID;
    private static final java.io.ObjectStreamField[] serialPersistentFields;
    private void writeObject(java.io.ObjectOutputStream);
    private void readObject(java.io.ObjectInputStream);
    java.lang.Object writeReplace();
    java.lang.Object readResolve();
}

# 保护插件中的类
-keep class com.yesxno.famap.** { *; }

# 保护 Flutter 插件相关类
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.embedding.** { *; }

# 保护反射调用的类
-keepattributes Signature
-keepattributes *Annotation*
-keepattributes EnclosingMethod
-keepattributes InnerClasses

# 保护异常信息
-keepattributes SourceFile,LineNumberTable
-keep public class * extends java.lang.Exception

# 不混淆泛型
-keepattributes Signature
-keepattributes Exceptions

# 忽略 Flutter Play Core 库的警告（如果应用不使用动态功能模块）
-dontwarn com.google.android.play.core.splitcompat.**
-dontwarn com.google.android.play.core.splitinstall.**
-dontwarn com.google.android.play.core.tasks.**

