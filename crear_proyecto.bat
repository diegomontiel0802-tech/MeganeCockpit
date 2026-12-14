@echo off
chcp 65001 >nul
setlocal

set "ROOT=%~dp0"
if "%ROOT:~-1%"=="\" set "ROOT=%ROOT:~0,-1%"

mkdir "%ROOT%\.github\workflows" 2>nul
mkdir "%ROOT%\gradle\wrapper" 2>nul
mkdir "%ROOT%\app\src\main\java\com\diego\meganecockpit" 2>nul
mkdir "%ROOT%\app\src\main\assets" 2>nul

(
echo rootProject.name = "MeganeCockpit"
echo include ':app'
) > "%ROOT%\settings.gradle"

(
echo plugins {
echo     id 'com.android.application' version '8.2.2' apply false
echo     id 'org.jetbrains.kotlin.android' version '1.9.22' apply false
echo }
) > "%ROOT%\build.gradle"

(
echo org.gradle.jvmargs=-Xmx2048m -Dfile.encoding=UTF-8
echo android.useAndroidX=true
echo kotlin.code.style=official
) > "%ROOT%\gradle.properties"

(
echo distributionUrl=https\://services.gradle.org/distributions/gradle-8.5-bin.zip
) > "%ROOT%\gradle\wrapper\gradle-wrapper.properties"

(
echo name: Build Megane Cockpit APK
echo on:
echo   push:
echo   workflow_dispatch:
echo.
echo jobs:
echo   build:
echo     runs-on: ubuntu-latest
echo     steps:
echo       - uses: actions/checkout@v4
echo       - uses: actions/setup-java@v4
echo         with:
echo           java-version: '17'
echo           distribution: 'temurin'
echo       - uses: android-actions/setup-android@v3
echo       - run: gradle assembleDebug
echo       - uses: actions/upload-artifact@v4
echo         with:
echo           name: MeganeCockpit-Instalable
echo           path: app/build/outputs/apk/debug/app-debug.apk
) > "%ROOT%\.github\workflows\build.yml"

(
echo plugins {
echo     id 'com.android.application'
echo     id 'org.jetbrains.kotlin.android'
echo }
echo.
echo android {
echo     namespace 'com.diego.meganecockpit'
echo     compileSdk 34
echo.
echo     defaultConfig {
echo         applicationId "com.diego.meganecockpit"
echo         minSdk 26
echo         targetSdk 34
echo         versionCode 1
echo         versionName "1.0"
echo     }
echo.
echo     buildTypes {
echo         release {
echo             minifyEnabled false
echo         }
echo     }
echo     compileOptions {
echo         sourceCompatibility JavaVersion.VERSION_17
echo         targetCompatibility JavaVersion.VERSION_17
echo     }
echo     kotlinOptions {
echo         jvmTarget = '17'
echo     }
echo }
echo.
echo dependencies {
echo     implementation 'androidx.core:core-ktx:1.12.0'
echo     implementation 'androidx.appcompat:appcompat:1.6.1'
echo }
) > "%ROOT%\app\build.gradle"

(
echo ^<?xml version="1.0" encoding="utf-8"?^>
echo ^<manifest xmlns:android="http://schemas.android.com/apk/res/android"^>
echo     ^<uses-permission android:name="android.permission.SYSTEM_ALERT_WINDOW" /^>
echo     ^<uses-permission android:name="android.permission.FOREGROUND_SERVICE" /^>
echo     ^<uses-permission android:name="android.permission.FOREGROUND_SERVICE_LOCATION" /^>
echo     ^<uses-permission android:name="android.permission.RECORD_AUDIO" /^>
echo     ^<uses-permission android:name="android.permission.ACCESS_FINE_LOCATION" /^>
echo     ^<uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION" /^>
echo     ^<uses-permission android:name="android.permission.INTERNET" /^>
echo     ^<uses-permission android:name="android.permission.ACCESS_NETWORK_STATE" /^>
echo     ^<uses-permission android:name="android.permission.ACCESS_WIFI_STATE" /^>
echo     ^<uses-permission android:name="android.permission.BLUETOOTH" /^>
echo     ^<uses-permission android:name="android.permission.BLUETOOTH_ADMIN" /^>
echo     ^<uses-permission android:name="android.permission.BLUETOOTH_CONNECT" /^>
echo     ^<uses-permission android:name="android.permission.MODIFY_AUDIO_SETTINGS" /^>
echo     ^<uses-permission android:name="android.permission.QUERY_ALL_PACKAGES" /^>
echo.
echo     ^<application
echo         android:allowBackup="true"
echo         android:hardwareAccelerated="true"
echo         android:label="Mégane Cockpit"
echo         android:theme="@style/Theme.AppCompat.NoActionBar"^>
echo         ^<activity
echo             android:name=".MainActivity"
echo             android:exported="true"
echo             android:launchMode="singleTask"
echo             android:screenOrientation="landscape"
echo             android:stateNotNeeded="true"^>
echo             ^<intent-filter^>
echo                 ^<action android:name="android.intent.action.MAIN" /^>
echo                 ^<category android:name="android.intent.category.HOME" /^>
echo                 ^<category android:name="android.intent.category.DEFAULT" /^>
echo                 ^<category android:name="android.intent.category.LAUNCHER" /^>
echo             ^</intent-filter^>
echo         ^</activity^>
echo         ^<service
echo             android:name=".FloatingHudService"
echo             android:enabled="true"
echo             android:exported="false"
echo             android:foregroundServiceType="location" /^>
echo     ^</application^>
echo ^</manifest^>
) > "%ROOT%\app\src\main\AndroidManifest.xml"

(
echo package com.diego.meganecockpit
echo.
echo import android.annotation.SuppressLint
echo import android.app.Notification
echo import android.app.NotificationChannel
echo import android.app.NotificationManager
echo import android.app.Service
echo import android.content.Context
echo import android.content.Intent
echo import android.content.pm.PackageManager
echo import android.graphics.BitmapFactory
echo import android.graphics.Color
echo import android.graphics.PixelFormat
echo import android.graphics.Typeface
echo import android.graphics.drawable.GradientDrawable
echo import android.location.Location
echo import android.location.LocationListener
echo import android.location.LocationManager
echo import android.os.Build
echo import android.os.IBinder
echo import android.view.Gravity
echo import android.view.MotionEvent
echo import android.view.View
echo import android.view.WindowManager
echo import android.widget.ImageView
echo import android.widget.LinearLayout
echo import android.widget.TextView
echo import androidx.core.app.ActivityCompat
echo.
echo class FloatingHudService : Service^(^), LocationListener {
echo.
echo     private lateinit var windowManager: WindowManager
echo     private lateinit var hudView: LinearLayout
echo     private lateinit var speedText: TextView
echo     private lateinit var locationManager: LocationManager
echo.
echo     override fun onBind^(intent: Intent?^): IBinder? = null
echo.
echo     @SuppressLint^("ClickableViewAccessibility"^)
echo     override fun onCreate^(^) {
echo         super.onCreate^(^)
echo         startForegroundNotification^(^)
echo         windowManager = getSystemService^(WINDOW_SERVICE^) as WindowManager
echo.
echo         hudView = LinearLayout^(this^).apply {
echo             orientation = LinearLayout.VERTICAL
echo             gravity = Gravity.CENTER
echo             setPadding^(24, 16, 24, 16^)
echo             background = GradientDrawable^(^).apply {
echo                 setColor^(Color.parseColor^("#E60B0D14"^)^)
echo                 cornerRadius = 32f
echo                 setStroke^(4, Color.parseColor^("#FF1E27"^)^)
echo             }
echo         }
echo.
echo         val carImage = ImageView^(this^).apply {
echo             try {
echo                 val inputStream = assets.open^("car_bg.png"^)
echo                 val bmp = BitmapFactory.decodeStream^(inputStream^)
echo                 setImageBitmap^(bmp^)
echo                 scaleType = ImageView.ScaleType.CENTER_CROP
echo             } catch ^(_: Exception^) { }
echo             layoutParams = LinearLayout.LayoutParams^(190, 95^).apply {
echo                 bottomMargin = 8
echo             }
echo         }
echo.
echo         speedText = TextView^(this^).apply {
echo             text = "0 km/h"
echo             setTextColor^(Color.WHITE^)
echo             textSize = 26f
echo             typeface = Typeface.create^(Typeface.DEFAULT, Typeface.BOLD_ITALIC^)
echo             gravity = Gravity.CENTER
echo         }
echo.
echo         val backBtn = TextView^(this^).apply {
echo             text = "Volver al Tablero"
echo             setTextColor^(Color.parseColor^("#FF4D55"^)^)
echo             textSize = 12f
echo             gravity = Gravity.CENTER
echo             setPadding^(0, 6, 0, 0^)
echo             setOnClickListener {
echo                 val launch = Intent^(this@FloatingHudService, MainActivity::class.java^).apply {
echo                     addFlags^(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_SINGLE_TOP^)
echo                 }
echo                 startActivity^(launch^)
echo                 stopSelf^(^)
echo             }
echo         }
echo.
echo         hudView.addView^(carImage^)
echo         hudView.addView^(speedText^)
echo         hudView.addView^(backBtn^)
echo.
echo         val layoutFlag = if ^(Build.VERSION.SDK_INT ^>= Build.VERSION_CODES.O^) {
echo             WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY
echo         } else {
echo             @Suppress^("DEPRECATION"^)
echo             WindowManager.LayoutParams.TYPE_PHONE
echo         }
echo.
echo         val params = WindowManager.LayoutParams^(
echo             WindowManager.LayoutParams.WRAP_CONTENT,
echo             WindowManager.LayoutParams.WRAP_CONTENT,
echo             layoutFlag,
echo             WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE,
echo             PixelFormat.TRANSLUCENT
echo         ^).apply {
echo             gravity = Gravity.TOP or Gravity.END
echo             x = 24
echo             y = 90
echo         }
echo.
echo         hudView.setOnTouchListener^(object : View.OnTouchListener {
echo             private var initialX = 0
echo             private var initialY = 0
echo             private var initialTouchX = 0f
echo             private var initialTouchY = 0f
echo.
echo             override fun onTouch^(v: View, event: MotionEvent^): Boolean {
echo                 when ^(event.action^) {
echo                     MotionEvent.ACTION_DOWN -^> {
echo                         initialX = params.x
echo                         initialY = params.y
echo                         initialTouchX = event.rawX
echo                         initialTouchY = event.rawY
echo                         return false
echo                     }
echo                     MotionEvent.ACTION_MOVE -^> {
echo                         params.x = initialX - ^(event.rawX - initialTouchX^).toInt^(^)
echo                         params.y = initialY + ^(event.rawY - initialTouchY^).toInt^(^)
echo                         windowManager.updateViewLayout^(hudView, params^)
echo                         return true
echo                     }
echo                 }
echo                 return false
echo             }
echo         }^)
echo.
echo         windowManager.addView^(hudView, params^)
echo         startGps^(^)
echo     }
echo.
echo     private fun startGps^(^) {
echo         locationManager = getSystemService^(Context.LOCATION_SERVICE^) as LocationManager
echo         if ^(ActivityCompat.checkSelfPermission^(this, android.Manifest.permission.ACCESS_FINE_LOCATION^) == PackageManager.PERMISSION_GRANTED^) {
echo             locationManager.requestLocationUpdates^(LocationManager.GPS_PROVIDER, 400L, 0.5f, this^)
echo         }
echo     }
echo.
echo     override fun onLocationChanged^(location: Location^) {
echo         val kmh = if ^(location.hasSpeed^(^)^) ^(location.speed * 3.6f^).toInt^(^) else 0
echo         speedText.text = "$kmh km/h"
echo     }
echo.
echo     private fun startForegroundNotification^(^) {
echo         val channelId = "megane_hud_channel"
echo         if ^(Build.VERSION.SDK_INT ^>= Build.VERSION_CODES.O^) {
echo             val channel = NotificationChannel^(channelId, "HUD Velocímetro", NotificationManager.IMPORTANCE_LOW^)
echo             getSystemService^(NotificationManager::class.java^).createNotificationChannel^(channel^)
echo         }
echo         val builder = if ^(Build.VERSION.SDK_INT ^>= Build.VERSION_CODES.O^) {
echo             Notification.Builder^(this, channelId^)
echo         } else {
echo             @Suppress^("DEPRECATION"^)
echo             Notification.Builder^(this^)
echo         }
echo         val notification = builder
echo             .setContentTitle^("Mégane Cockpit Activo"^)
echo             .setContentText^("Velocímetro flotante en ejecución"^)
echo             .setSmallIcon^(android.R.drawable.ic_menu_compass^)
echo             .build^(^)
echo         startForeground^(1001, notification^)
echo     }
echo.
echo     override fun onDestroy^(^) {
echo         super.onDestroy^(^)
echo         if ^(::locationManager.isInitialized^) locationManager.removeUpdates^(this^)
echo         if ^(::hudView.isInitialized^) windowManager.removeView^(hudView^)
echo     }
echo }
) > "%ROOT%\app\src\main\java\com\diego\meganecockpit\FloatingHudService.kt"

(
echo package com.diego.meganecockpit
echo.
echo import android.Manifest
echo import android.annotation.SuppressLint
echo import android.content.Context
echo import android.content.Intent
echo import android.content.pm.PackageManager
echo import android.location.Location
echo import android.location.LocationListener
echo import android.location.LocationManager
echo import android.media.AudioManager
echo import android.net.Uri
echo import android.os.Bundle
echo import android.os.SystemClock
echo import android.provider.Settings
echo import android.speech.RecognitionListener
echo import android.speech.RecognizerIntent
echo import android.speech.SpeechRecognizer
echo import android.view.KeyEvent
echo import android.view.View
echo import android.webkit.JavascriptInterface
echo import android.webkit.WebChromeClient
echo import android.webkit.WebSettings
echo import android.webkit.WebView
echo import android.webkit.WebViewClient
echo import android.widget.Toast
echo import androidx.appcompat.app.AppCompatActivity
echo import androidx.core.app.ActivityCompat
echo import androidx.core.content.ContextCompat
echo import org.json.JSONArray
echo import org.json.JSONObject
echo import java.util.Locale
echo.
echo class MainActivity : AppCompatActivity^(^), LocationListener {
echo.
echo     private lateinit var webView: WebView
echo     private lateinit var locationManager: LocationManager
echo     private var speechRecognizer: SpeechRecognizer? = null
echo     private lateinit var carBridge: CarBridge
echo.
echo     @SuppressLint^("SetJavaScriptEnabled"^)
echo     override fun onCreate^(savedInstanceState: Bundle?^) {
echo         super.onCreate^(savedInstanceState^)
echo         hideSystemUI^(^)
echo.
echo         webView = WebView^(this^)
echo         setContentView^(webView^)
echo.
echo         val settings: WebSettings = webView.settings
echo         settings.javaScriptEnabled = true
echo         settings.domStorageEnabled = true
echo         settings.allowFileAccess = true
echo         settings.mediaPlaybackRequiresUserGesture = false
echo.
echo         webView.webViewClient = WebViewClient^(^)
echo         webView.webChromeClient = WebChromeClient^(^)
echo.
echo         carBridge = CarBridge^(this^)
echo         webView.addJavascriptInterface^(carBridge, "AndroidCar"^)
echo.
echo         webView.loadUrl^("file:///android_asset/index.html"^)
echo         requestAllPermissions^(^)
echo         initGps^(^)
echo     }
echo.
echo     override fun onResume^(^) {
echo         super.onResume^(^)
echo         stopService^(Intent^(this, FloatingHudService::class.java^)^)
echo     }
echo.
echo     private fun requestAllPermissions^(^) {
echo         val needed = mutableListOf^<String^>^(^)
echo         if ^(ContextCompat.checkSelfPermission^(this, Manifest.permission.ACCESS_FINE_LOCATION^) != PackageManager.PERMISSION_GRANTED^) {
echo             needed.add^(Manifest.permission.ACCESS_FINE_LOCATION^)
echo         }
echo         if ^(ContextCompat.checkSelfPermission^(this, Manifest.permission.RECORD_AUDIO^) != PackageManager.PERMISSION_GRANTED^) {
echo             needed.add^(Manifest.permission.RECORD_AUDIO^)
echo         }
echo         if ^(needed.isNotEmpty^(^)^) {
echo             ActivityCompat.requestPermissions^(this, needed.toTypedArray^(^), 202^)
echo         }
echo         if ^(!Settings.canDrawOverlays^(this^)^) {
echo             Toast.makeText^(this, "Activa 'Mostrar sobre otras apps' para ver el velocímetro en Maps", Toast.LENGTH_LONG^).show^(^)
echo             val intent = Intent^(Settings.ACTION_MANAGE_OVERLAY_PERMISSION, Uri.parse^("package:$packageName"^)^)
echo             startActivity^(intent^)
echo         }
echo     }
echo.
echo     private fun hideSystemUI^(^) {
echo         window.decorView.systemUiVisibility = ^(
echo             View.SYSTEM_UI_FLAG_IMMERSIVE_STICKY
echo                 or View.SYSTEM_UI_FLAG_LAYOUT_STABLE
echo                 or View.SYSTEM_UI_FLAG_LAYOUT_HIDE_NAVIGATION
echo                 or View.SYSTEM_UI_FLAG_LAYOUT_FULLSCREEN
echo                 or View.SYSTEM_UI_FLAG_HIDE_NAVIGATION
echo                 or View.SYSTEM_UI_FLAG_FULLSCREEN
echo         ^)
echo     }
echo.
echo     override fun onWindowFocusChanged^(hasFocus: Boolean^) {
echo         super.onWindowFocusChanged^(hasFocus^)
echo         if ^(hasFocus^) hideSystemUI^(^)
echo     }
echo.
echo     private fun initGps^(^) {
echo         locationManager = getSystemService^(Context.LOCATION_SERVICE^) as LocationManager
echo         if ^(ActivityCompat.checkSelfPermission^(this, Manifest.permission.ACCESS_FINE_LOCATION^) == PackageManager.PERMISSION_GRANTED^) {
echo             locationManager.requestLocationUpdates^(LocationManager.GPS_PROVIDER, 400L, 0.5f, this^)
echo         }
echo     }
echo.
echo     override fun onLocationChanged^(location: Location^) {
echo         val kmh = if ^(location.hasSpeed^(^)^) ^(location.speed * 3.6f^).toInt^(^) else 0
echo         runOnUiThread {
echo             webView.evaluateJavascript^("if^(window.updateSpeed^) window.updateSpeed^($kmh^);", null^)
echo         }
echo     }
echo.
echo     fun startVoiceRecognition^(^) {
echo         if ^(ContextCompat.checkSelfPermission^(this, Manifest.permission.RECORD_AUDIO^) != PackageManager.PERMISSION_GRANTED^) {
echo             ActivityCompat.requestPermissions^(this, arrayOf^(Manifest.permission.RECORD_AUDIO^), 202^)
echo             return
echo         }
echo         runOnUiThread {
echo             speechRecognizer?.destroy^(^)
echo             speechRecognizer = SpeechRecognizer.createSpeechRecognizer^(this^).apply {
echo                 setRecognitionListener^(object : RecognitionListener {
echo                     override fun onReadyForSpeech^(params: Bundle?^) = setVoiceStatus^("listening", "Escuchando..."^)
echo                     override fun onBeginningOfSpeech^(^) {}
echo                     override fun onRmsChanged^(rmsdB: Float^) {}
echo                     override fun onBufferReceived^(buffer: ByteArray?^) {}
echo                     override fun onEndOfSpeech^(^) = setVoiceStatus^("processing", "Procesando..."^)
echo                     override fun onError^(error: Int^) = setVoiceStatus^("idle", "Voz"^)
echo                     override fun onResults^(results: Bundle?^) {
echo                         val spoken = results?.getStringArrayList^(SpeechRecognizer.RESULTS_RECOGNITION^)
echo                             ?.firstOrNull^(^)?.lowercase^(Locale^("es", "CO"^)^) ?: ""
echo                         setVoiceStatus^("idle", "Voz"^)
echo                         if ^(spoken.isNotEmpty^(^)^) handleVoiceCommand^(spoken^)
echo                     }
echo                     override fun onPartialResults^(partialResults: Bundle?^) {
echo                         val partial = partialResults?.getStringArrayList^(SpeechRecognizer.RESULTS_RECOGNITION^)?.firstOrNull^(^)
echo                         if ^(!partial.isNullOrBlank^(^)^) setVoiceStatus^("listening", partial^)
echo                     }
echo                     override fun onEvent^(eventType: Int, params: Bundle?^) {}
echo                 }^)
echo             }
echo             val intent = Intent^(RecognizerIntent.ACTION_RECOGNIZE_SPEECH^).apply {
echo                 putExtra^(RecognizerIntent.EXTRA_LANGUAGE_MODEL, RecognizerIntent.LANGUAGE_MODEL_FREE_FORM^)
echo                 putExtra^(RecognizerIntent.EXTRA_LANGUAGE, "es-CO"^)
echo                 putExtra^(RecognizerIntent.EXTRA_PARTIAL_RESULTS, true^)
echo             }
echo             speechRecognizer?.startListening^(intent^)
echo         }
echo     }
echo.
echo     private fun handleVoiceCommand^(cmd: String^) {
echo         Toast.makeText^(this, "Voz: \"$cmd\"", Toast.LENGTH_SHORT^).show^(^)
echo         when {
echo             cmd.contains^("maps"^) ^|^| cmd.contains^("mapa"^) ^|^| cmd.contains^("navegar"^) ^|^| cmd.contains^("waze"^) -^>
echo                 carBridge.openApp^("maps"^)
echo             cmd.contains^("youtube"^) ^|^| cmd.contains^("video"^) -^>
echo                 carBridge.openApp^("youtube"^)
echo             cmd.contains^("whatsapp"^) ^|^| cmd.contains^("mensaje"^) -^>
echo                 carBridge.openApp^("whatsapp"^)
echo             cmd.contains^("teléfono"^) ^|^| cmd.contains^("telefono"^) ^|^| cmd.contains^("llamar"^) -^>
echo                 carBridge.openApp^("phone"^)
echo             cmd.contains^("spotify"^) ^|^| cmd.contains^("música"^) ^|^| cmd.contains^("musica"^) -^>
echo                 carBridge.openApp^("spotify"^)
echo             cmd.contains^("bluetooth"^) ^|^| cmd.contains^("conectar"^) -^>
echo                 carBridge.openApp^("bluetooth"^)
echo             cmd.contains^("radio"^) -^>
echo                 carBridge.openApp^("radio"^)
echo             cmd.contains^("subir volumen"^) ^|^| cmd.contains^("sube el volumen"^) ^|^| cmd.contains^("más volumen"^) -^>
echo                 carBridge.adjustVolume^("up"^)
echo             cmd.contains^("bajar volumen"^) ^|^| cmd.contains^("baja el volumen"^) ^|^| cmd.contains^("menos volumen"^) -^>
echo                 carBridge.adjustVolume^("down"^)
echo             cmd.contains^("silencio"^) ^|^| cmd.contains^("mutear"^) -^>
echo                 carBridge.adjustVolume^("mute"^)
echo             cmd.contains^("cambiar emisora"^) ^|^| cmd.contains^("siguiente emisora"^) ^|^| cmd.contains^("siguiente canción"^) ^|^| cmd.contains^("siguiente"^) -^>
echo                 carBridge.mediaControl^("next"^)
echo             cmd.contains^("emisora anterior"^) ^|^| cmd.contains^("anterior"^) -^>
echo                 carBridge.mediaControl^("prev"^)
echo             cmd.contains^("pausa"^) ^|^| cmd.contains^("pausar"^) ^|^| cmd.contains^("reproducir"^) ^|^| cmd.contains^("play"^) -^>
echo                 carBridge.mediaControl^("playpause"^)
echo             else -^> Toast.makeText^(this, "Comando no reconocido: $cmd", Toast.LENGTH_SHORT^).show^(^)
echo         }
echo     }
echo.
echo     private fun setVoiceStatus^(state: String, label: String^) {
echo         runOnUiThread {
echo             webView.evaluateJavascript^("if^(window.onVoiceState^) window.onVoiceState^('$state', '$label'^);", null^)
echo         }
echo     }
echo.
echo     override fun onDestroy^(^) {
echo         speechRecognizer?.destroy^(^)
echo         super.onDestroy^(^)
echo     }
echo.
echo     inner class CarBridge^(private val ctx: Context^) {
echo         @JavascriptInterface
echo         fun startVoice^(^) = startVoiceRecognition^(^)
echo.
echo         @JavascriptInterface
echo         fun adjustVolume^(dir: String^) {
echo             val audio = getSystemService^(Context.AUDIO_SERVICE^) as AudioManager
echo             when ^(dir^) {
echo                 "up" -^> {
echo                     audio.adjustStreamVolume^(AudioManager.STREAM_MUSIC, AudioManager.ADJUST_RAISE, AudioManager.FLAG_SHOW_UI^)
echo                     audio.adjustStreamVolume^(AudioManager.STREAM_MUSIC, AudioManager.ADJUST_RAISE, 0^)
echo                 }
echo                 "down" -^> {
echo                     audio.adjustStreamVolume^(AudioManager.STREAM_MUSIC, AudioManager.ADJUST_LOWER, AudioManager.FLAG_SHOW_UI^)
echo                     audio.adjustStreamVolume^(AudioManager.STREAM_MUSIC, AudioManager.ADJUST_LOWER, 0^)
echo                 }
echo                 "mute" -^> audio.adjustStreamVolume^(AudioManager.STREAM_MUSIC, AudioManager.ADJUST_TOGGLE_MUTE, AudioManager.FLAG_SHOW_UI^)
echo             }
echo         }
echo.
echo         @JavascriptInterface
echo         fun openApp^(action: String^) {
echo             runOnUiThread {
echo                 when ^(action^) {
echo                     "maps" -^> {
echo                         if ^(Settings.canDrawOverlays^(ctx^)^) {
echo                             val hudIntent = Intent^(ctx, FloatingHudService::class.java^)
echo                             if ^(android.os.Build.VERSION.SDK_INT ^>= android.os.Build.VERSION_CODES.O^) {
echo                                 startForegroundService^(hudIntent^)
echo                             } else {
echo                                 startService^(hudIntent^)
echo                             }
echo                         }
echo                         launchPackageOrFallback^(listOf^("com.google.android.apps.maps", "com.waze"^), "Maps no instalado"^)
echo                     }
echo                     "youtube" -^> launchPackageOrFallback^(listOf^("com.google.android.youtube", "app.revanced.android.youtube"^), "YouTube no instalado"^)
echo                     "whatsapp" -^> launchPackageOrFallback^(listOf^("com.whatsapp", "com.whatsapp.w4b"^), "WhatsApp no instalado"^)
echo                     "phone" -^> {
echo                         val phonePkgs = listOf^("com.google.android.dialer", "com.android.dialer", "com.tw.phone", "com.syu.bt"^)
echo                         if ^(!tryLaunchList^(phonePkgs^)^) {
echo                             try { startActivity^(Intent^(Intent.ACTION_DIAL^)^) } catch ^(_: Exception^) {}
echo                         }
echo                     }
echo                     "spotify" -^> launchPackageOrFallback^(listOf^("com.spotify.music"^), "Spotify no instalado"^)
echo                     "bluetooth" -^> {
echo                         val btPackages = listOf^("com.tw.bt", "com.syu.bt", "com.microntek.bt", "com.android.bluetooth"^)
echo                         if ^(!tryLaunchList^(btPackages^)^) startActivity^(Intent^(Settings.ACTION_BLUETOOTH_SETTINGS^)^)
echo                     }
echo                     "radio" -^> {
echo                         val radioPackages = listOf^("com.tw.radio", "com.syu.radio", "com.microntek.radio", "com.android.fmradio"^)
echo                         if ^(!tryLaunchList^(radioPackages^)^) Toast.makeText^(ctx, "Radio FM nativa no encontrada", Toast.LENGTH_SHORT^).show^(^)
echo                     }
echo                     "settings" -^> startActivity^(Intent^(Settings.ACTION_SETTINGS^)^)
echo                     "home_system" -^> startActivity^(Intent^(Settings.ACTION_HOME_SETTINGS^)^)
echo                 }
echo             }
echo         }
echo.
echo         @JavascriptInterface
echo         fun launchPackage^(pkg: String^) {
echo             runOnUiThread {
echo                 val intent = packageManager.getLaunchIntentForPackage^(pkg^)
echo                 if ^(intent != null^) startActivity^(intent^)
echo             }
echo         }
echo.
echo         @JavascriptInterface
echo         fun getInstalledApps^(^): String {
echo             val pm = packageManager
echo             val mainIntent = Intent^(Intent.ACTION_MAIN, null^).apply { addCategory^(Intent.CATEGORY_LAUNCHER^) }
echo             val apps = pm.queryIntentActivities^(mainIntent, 0^)
echo             val jsonArray = JSONArray^(^)
echo             for ^(info in apps^) {
echo                 val pkg = info.activityInfo.packageName
echo                 if ^(pkg == packageName^) continue
echo                 val obj = JSONObject^(^)
echo                 obj.put^("name", info.loadLabel^(pm^).toString^(^)^)
echo                 obj.put^("pkg", pkg^)
echo                 jsonArray.put^(obj^)
echo             }
echo             return jsonArray.toString^(^)
echo         }
echo.
echo         @JavascriptInterface
echo         fun mediaControl^(cmd: String^) {
echo             val audioManager = getSystemService^(Context.AUDIO_SERVICE^) as AudioManager
echo             val keyCode = when ^(cmd^) {
echo                 "playpause" -^> KeyEvent.KEYCODE_MEDIA_PLAY_PAUSE
echo                 "next" -^> KeyEvent.KEYCODE_MEDIA_NEXT
echo                 "prev" -^> KeyEvent.KEYCODE_MEDIA_PREVIOUS
echo                 else -^> return
echo             }
echo             val eventTime = SystemClock.uptimeMillis^(^)
echo             audioManager.dispatchMediaKeyEvent^(KeyEvent^(eventTime, eventTime, KeyEvent.ACTION_DOWN, keyCode, 0^)^)
echo             audioManager.dispatchMediaKeyEvent^(KeyEvent^(eventTime, eventTime, KeyEvent.ACTION_UP, keyCode, 0^)^)
echo             if ^(cmd == "next"^) sendBroadcast^(Intent^("com.microntek.irkeyDown"^).putExtra^("keyCode", 46^)^)
echo             if ^(cmd == "prev"^) sendBroadcast^(Intent^("com.microntek.irkeyDown"^).putExtra^("keyCode", 45^)^)
echo         }
echo.
echo         private fun launchPackageOrFallback^(packages: List^<String^>, errorMsg: String^) {
echo             if ^(!tryLaunchList^(packages^)^) Toast.makeText^(ctx, errorMsg, Toast.LENGTH_SHORT^).show^(^)
echo         }
echo.
echo         private fun tryLaunchList^(packages: List^<String^>^): Boolean {
echo             for ^(pkg in packages^) {
echo                 val intent = packageManager.getLaunchIntentForPackage^(pkg^)
echo                 if ^(intent != null^) {
echo                     startActivity^(intent^)
echo                     return true
echo                 }
echo             }
echo             return false
echo         }
echo     }
echo }
) > "%ROOT%\app\src\main\java\com\diego\meganecockpit\MainActivity.kt"

(
echo ^<!DOCTYPE html^>
echo ^<html lang="es"^>
echo ^<head^>
echo ^<meta charset="UTF-8"^>
echo ^<meta name="viewport" content="width=device-width, initial-scale=1.0, user-scalable=no"^>
echo ^<title^>Mégane Cockpit^</title^>
echo ^<style^>
echo   :root { --neon-red: #ff1e27; --neon-glow: rgba^(255, 30, 39, 0.75^); --dock-bg: linear-gradient^(180deg, rgba^(30,33,42,0.88^) 0%%, rgba^(10,11,15,0.96^) 100%^); }
echo   * { box-sizing: border-box; margin: 0; padding: 0; user-select: none; -webkit-tap-highlight-color: transparent; font-family: 'Segoe UI', Roboto, Helvetica, Arial, sans-serif; }
echo   body { width: 100vw; height: 100vh; overflow: hidden; background: #06070a; color: #ffffff; display: flex; flex-direction: column; justify-content: space-between; position: relative; }
echo   .bg-scene { position: absolute; inset: 0; background: linear-gradient^(90deg, rgba^(5,7,12,0.92^) 0%%, rgba^(5,7,12,0.22^) 32%%, rgba^(5,7,12,0.22^) 68%%, rgba^(5,7,12,0.92^) 100%^), linear-gradient^(180deg, rgba^(5,7,12,0.75^) 0%%, rgba^(5,7,12,0.12^) 25%%, rgba^(5,7,12,0.88^) 100%^), url^('car_bg.png'^) center 52%% / cover no-repeat; z-index: 0; }
echo   .neon-frame { position: absolute; inset: 4px; border-radius: 22px; border: 1.5px solid rgba^(255, 255, 255, 0.18^); box-shadow: inset 0 0 28px rgba^(255, 30, 39, 0.35^); pointer-events: none; z-index: 10; }
echo   .top-bar { position: relative; z-index: 5; height: 56px; padding: 0 28px; display: flex; align-items: center; justify-content: space-between; background: linear-gradient^(180deg, rgba^(0,0,0,0.85^) 0%%, rgba^(0,0,0,0^) 100%^); }
echo   .top-left, .top-right { display: flex; align-items: center; gap: 18px; }
echo   .top-btn { background: none; border: none; color: #fff; cursor: pointer; display: flex; align-items: center; justify-content: center; padding: 6px; border-radius: 10px; }
echo   .voice-btn { display: flex; align-items: center; gap: 8px; padding: 6px 14px; border-radius: 999px; background: rgba^(255, 30, 39, 0.18^); border: 1px solid rgba^(255, 42, 50, 0.7^); color: #fff; font-size: 14px; font-weight: 600; cursor: pointer; }
echo   .voice-btn.listening { background: rgba^(255, 30, 39, 0.55^); box-shadow: 0 0 18px var^(--neon-glow^); }
echo   .top-clock { font-size: 23px; font-weight: 500; }
echo   .status-temp { font-size: 21px; font-weight: 500; }
echo   .main-stage { position: relative; z-index: 5; flex: 1; display: flex; align-items: center; justify-content: space-between; padding: 0 34px; }
echo   .left-column { display: flex; flex-direction: column; justify-content: space-between; height: 92%%; width: 335px; }
echo   .hero-time { font-size: 74px; font-weight: 700; font-style: italic; line-height: 0.95; background: linear-gradient^(180deg, #ffffff 35%%, #a8b2c1 100%^); -webkit-background-clip: text; -webkit-text-fill-color: transparent; }
echo   .hero-date { font-size: 20px; color: #e2e8f0; margin-top: 6px; }
echo   .weather-row { display: flex; align-items: center; gap: 14px; margin-top: 14px; }
echo   .weather-divider { width: 1.5px; height: 40px; background: rgba^(255,255,255,0.35^); }
echo   .weather-info .temp { font-size: 27px; font-weight: 600; line-height: 1.1; }
echo   .weather-info .city { font-size: 15px; color: #cbd5e1; }
echo   .music-card { background: linear-gradient^(135deg, rgba^(22, 24, 32, 0.88^) 0%%, rgba^(10, 11, 16, 0.95^) 100%^); border: 1px solid rgba^(255, 255, 255, 0.14^); border-bottom: 1.5px solid var^(--neon-red^); border-radius: 20px; padding: 13px 16px; display: flex; align-items: center; gap: 14px; }
echo   .album-art { width: 58px; height: 58px; border-radius: 14px; background: linear-gradient^(145deg, #2a080c, #120406^); border: 1.5px solid var^(--neon-red^); display: flex; align-items: center; justify-content: center; flex-shrink: 0; }
echo   .music-meta { flex: 1; overflow: hidden; }
echo   .music-title { font-size: 18px; font-weight: 600; }
echo   .music-sub { font-size: 13px; color: #94a3b8; margin-bottom: 8px; }
echo   .music-controls { display: flex; align-items: center; gap: 18px; }
echo   .m-btn { background: none; border: none; color: #fff; cursor: pointer; display: flex; align-items: center; justify-content: center; }
echo   .m-btn.play { width: 36px; height: 36px; border-radius: 50%%; border: 1.5px solid rgba^(255,255,255,0.65^); background: rgba^(255,255,255,0.08^); }
echo   .speedo-wrapper { position: relative; width: 320px; height: 320px; border-radius: 50%%; background: radial-gradient^(circle at 50%% 60%%, rgba^(18, 25, 42, 0.88^) 0%%, rgba^(6, 8, 14, 0.96^) 72%%^); border: 3px solid #ff2a32; box-shadow: 0 0 32px rgba^(255, 30, 39, 0.7^); display: flex; flex-direction: column; align-items: center; justify-content: center; overflow: hidden; }
echo   .speedo-svg { position: absolute; inset: 0; width: 100%%; height: 100%%; }
echo   .speedo-readout { position: relative; z-index: 3; text-align: center; margin-top: -26px; }
echo   .speed-val { font-size: 72px; font-weight: 800; font-style: italic; line-height: 0.9; }
echo   .speed-unit { font-size: 19px; color: #cbd5e1; font-weight: 500; }
echo   .dock-bar { position: relative; z-index: 6; padding: 10px 24px 16px; display: grid; grid-template-columns: repeat^(7, 1fr^); gap: 12px; }
echo   .dock-item { height: 84px; border-radius: 20px; background: var^(--dock-bg^); border: 1px solid rgba^(255, 255, 255, 0.14^); border-bottom: 2px solid rgba^(255, 42, 50, 0.75^); display: flex; flex-direction: column; align-items: center; justify-content: center; gap: 6px; cursor: pointer; }
echo   .dock-label { font-size: 13px; font-weight: 500; color: #f1f5f9; }
echo   .apps-modal { position: fixed; inset: 24px; z-index: 50; background: rgba^(10, 12, 18, 0.96^); border: 1.5px solid var^(--neon-red^); border-radius: 24px; display: none; flex-direction: column; padding: 22px; }
echo   .apps-modal.open { display: flex; }
echo   .modal-header { display: flex; justify-content: space-between; align-items: center; margin-bottom: 16px; padding-bottom: 12px; border-bottom: 1px solid rgba^(255,255,255,0.12^); }
echo   .apps-grid { flex: 1; overflow-y: auto; display: grid; grid-template-columns: repeat^(auto-fill, minmax^(150px, 1fr^)^); gap: 12px; }
echo   .app-tile { background: rgba^(255,255,255,0.06^); border: 1px solid rgba^(255,255,255,0.1^); border-radius: 14px; padding: 16px 12px; text-align: center; font-size: 14px; cursor: pointer; }
echo ^</style^>
echo ^</head^>
echo ^<body^>
echo   ^<div class="bg-scene"^>^</div^>
echo   ^<div class="neon-frame"^>^</div^>
echo   ^<header class="top-bar"^>
echo     ^<div class="top-left"^>
echo       ^<button class="top-btn" onclick="triggerAction^('home_system'^)"^>^<svg width="26" height="26" viewBox="0 0 24 24" fill="#fff"^>^<path d="M10 20v-6h4v6h5v-8h3L12 3 2 12h3v8z"/^>^</svg^>^</button^>
echo       ^<span class="top-clock" id="topClock"^>19:45^</span^>
echo       ^<button class="voice-btn" id="voiceBtn" onclick="startVoice^(^)"^>^<span id="voiceLabel"^>Voz^</span^>^</button^>
echo     ^</div^>
echo     ^<div class="top-right"^>
echo       ^<button class="top-btn" onclick="triggerAction^('bluetooth'^)"^>^<span style="color:#60a5fa;font-weight:700"^>BT^</span^>^</button^>
echo       ^<span class="status-temp"^>24°C^</span^>
echo       ^<button class="top-btn" onclick="closeAppsModal^(^)"^>^<span style="font-size:20px"^>↩^</span^>^</button^>
echo     ^</div^>
echo   ^</header^>
echo   ^<main class="main-stage"^>
echo     ^<div class="left-column"^>
echo       ^<div^>
echo         ^<div class="hero-time" id="heroClock"^>19:45^</div^>
echo         ^<div class="hero-date" id="heroDate"^>Dom, 13 Dic 2026^</div^>
echo         ^<div class="weather-row"^>
echo           ^<div class="weather-divider"^>^</div^>
echo           ^<div class="weather-info"^>^<div class="temp"^>24°C^</div^>^<div class="city"^>Bogotá^</div^>^</div^>
echo         ^</div^>
echo       ^</div^>
echo       ^<div class="music-card"^>
echo         ^<div class="album-art"^>^<span style="color:#ff2a32;font-size:24px"^>♪^</span^>^</div^>
echo         ^<div class="music-meta"^>
echo           ^<div class="music-title"^>Mi Música^</div^>
echo           ^<div class="music-sub"^>Disfruta cada viaje^</div^>
echo           ^<div class="music-controls"^>
echo             ^<button class="m-btn" onclick="mediaCmd^('prev'^)"^>⏮^</button^>
echo             ^<button class="m-btn play" onclick="mediaCmd^('playpause'^)"^>▶^</button^>
echo             ^<button class="m-btn" onclick="mediaCmd^('next'^)"^>⏭^</button^>
echo           ^</div^>
echo         ^</div^>
echo       ^</div^>
echo     ^</div^>
echo     ^<div class="speedo-wrapper"^>
echo       ^<svg class="speedo-svg" viewBox="0 0 300 300" id="speedoSvg"^>^</svg^>
echo       ^<div class="speedo-readout"^>
echo         ^<div class="speed-val" id="speedValue"^>0^</div^>
echo         ^<div class="speed-unit"^>km/h^</div^>
echo       ^</div^>
echo     ^</div^>
echo   ^</main^>
echo   ^<footer class="dock-bar"^>
echo     ^<div class="dock-item" onclick="triggerAction^('maps'^)"^>^<span class="dock-label"^>Maps^</span^>^</div^>
echo     ^<div class="dock-item" onclick="triggerAction^('youtube'^)"^>^<span class="dock-label"^>YouTube^</span^>^</div^>
echo     ^<div class="dock-item" onclick="triggerAction^('whatsapp'^)"^>^<span class="dock-label"^>WhatsApp^</span^>^</div^>
echo     ^<div class="dock-item" onclick="triggerAction^('phone'^)"^>^<span class="dock-label"^>Teléfono^</span^>^</div^>
echo     ^<div class="dock-item" onclick="triggerAction^('spotify'^)"^>^<span class="dock-label"^>Spotify^</span^>^</div^>
echo     ^<div class="dock-item" onclick="triggerAction^('bluetooth'^)"^>^<span class="dock-label"^>Bluetooth^</span^>^</div^>
echo     ^<div class="dock-item" onclick="openAppsModal^(^)"^>^<span class="dock-label"^>Apps^</span^>^</div^>
echo   ^</footer^>
echo   ^<div class="apps-modal" id="appsModal"^>
echo     ^<div class="modal-header"^>^<h2^>Aplicaciones^</h2^>^<button class="top-btn" onclick="closeAppsModal^(^)"^>Cerrar ✕^</button^>^</div^>
echo     ^<div class="apps-grid" id="appsGrid"^>^</div^>
echo   ^</div^>
echo ^<script^>
echo   const dias = ['Dom','Lun','Mar','Mié','Jue','Vie','Sáb'];
echo   const meses = ['Ene','Feb','Mar','Abr','May','Jun','Jul','Ago','Sep','Oct','Nov','Dic'];
echo   function updateClock^(^) {
echo     const now = new Date^(^);
echo     const t = String^(now.getHours^(^)^).padStart^(2,'0'^) + ':' + String^(now.getMinutes^(^)^).padStart^(2,'0'^);
echo     document.getElementById^('topClock'^).textContent = t;
echo     document.getElementById^('heroClock'^).textContent = t;
echo     document.getElementById^('heroDate'^).textContent = dias[now.getDay^(^)] + ', ' + now.getDate^(^) + ' ' + meses[now.getMonth^(^)] + ' ' + now.getFullYear^(^);
echo   }
echo   setInterval^(updateClock, 1000^); updateClock^(^);
echo   const svg = document.getElementById^('speedoSvg'^);
echo   const cx = 150, cy = 150, r = 126, startAngle = 155, endAngle = 385;
echo   function polar^(c, rad, a^) { const rA = ^(a * Math.PI^) / 180; return { x: c + rad * Math.cos^(rA^), y: c + rad * Math.sin^(rA^) }; }
echo   function arc^(x, y, rad, sA, eA^) {
echo     const s = polar^(x, rad, eA^), e = polar^(x, rad, sA^);
echo     const l = eA - sA ^<= 180 ? "0" : "1";
echo     return ["M", s.x, s.y, "A", rad, rad, 0, l, 0, e.x, e.y].join^(" "^);
echo   }
echo   let h = ^`<path d="${arc^(cx, cy, r, startAngle, endAngle^)}" fill="none" stroke="rgba^(255,255,255,0.16^)" stroke-width="8" stroke-linecap="round"/^>^<path id="activeSpeedArc" d="${arc^(cx, cy, r, startAngle, startAngle^)}" fill="none" stroke="#ff1e27" stroke-width="9" stroke-linecap="round"/^>^`;
echo   for ^(let v = 0; v ^<= 200; v += 20^) {
echo     const ang = startAngle + ^(v / 200^) * ^(endAngle - startAngle^);
echo     const p1 = polar^(cx, r - 6, ang^), p2 = polar^(cx, r - 16, ang^), pt = polar^(cx, r - 31, ang^);
echo     h += ^`<line x1="${p1.x}" y1="${p1.y}" x2="${p2.x}" y2="${p2.y}" stroke="#fff" stroke-width="2.5"/^>^<text x="${pt.x}" y="${pt.y + 5}" fill="#f8fafc" font-size="14" font-weight="700" text-anchor="middle"^>${v}^</text^>^`;
echo   }
echo   svg.innerHTML = h;
echo   window.updateSpeed = function^(kmh^) {
echo     const c = Math.max^(0, Math.min^(200, kmh^)^);
echo     document.getElementById^('speedValue'^).textContent = c;
echo     const ang = startAngle + ^(c / 200^) * ^(endAngle - startAngle^);
echo     document.getElementById^('activeSpeedArc'^).setAttribute^('d', arc^(cx, cy, r, startAngle, Math.max^(startAngle + 0.5, ang^)^)^);
echo   };
echo   window.onVoiceState = function^(st, lbl^) {
echo     document.getElementById^('voiceLabel'^).textContent = lbl;
echo     document.getElementById^('voiceBtn'^).classList.toggle^('listening', st === 'listening'^);
echo   };
echo   function startVoice^(^) { if ^(window.AndroidCar^) AndroidCar.startVoice^(^); }
echo   function triggerAction^(a^) { if ^(window.AndroidCar^) AndroidCar.openApp^(a^); }
echo   function mediaCmd^(c^) { if ^(window.AndroidCar^) AndroidCar.mediaControl^(c^); }
echo   function openAppsModal^(^) {
echo     document.getElementById^('appsModal'^).classList.add^('open'^);
echo     if ^(window.AndroidCar^) {
echo       const apps = JSON.parse^(AndroidCar.getInstalledApps^(^)^);
echo       document.getElementById^('appsGrid'^).innerHTML = apps.map^(a =^> ^`<div class="app-tile" onclick="AndroidCar.launchPackage^('${a.pkg}'^)"^>${a.name}^</div^>^`).join^(''^);
echo     }
echo   }
echo   function closeAppsModal^(^) { document.getElementById^('appsModal'^).classList.remove^('open'^); }
echo ^</script^>
echo ^</body^>
echo ^</html^>
) > "%ROOT%\app\src\main\assets\index.html"

echo Listo. Proyecto creado en %ROOT%
pause