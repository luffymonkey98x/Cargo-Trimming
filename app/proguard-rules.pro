# Keep WebView @JavascriptInterface methods and bridge class if R8/ProGuard minification is enabled
-keepattributes JavascriptInterface,AnnotationDefault,*Annotation*

-keepclassmembers class * {
    @android.webkit.JavascriptInterface <methods>;
}

-keep class com.maritime.cargotrimming.MainActivity$AndroidBridge {
    <methods>;
}
