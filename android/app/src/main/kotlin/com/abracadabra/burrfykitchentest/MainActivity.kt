package com.abracadabra.burrfykitchentest

import android.Manifest
import android.content.ContentValues
import android.content.pm.PackageManager
import android.os.Build
import android.os.Bundle
import android.os.Environment
import android.os.Handler
import android.os.Looper
import android.provider.MediaStore
import android.view.View
import android.view.ViewGroup
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat
import androidx.core.splashscreen.SplashScreen.Companion.installSplashScreen
import androidx.core.view.WindowCompat
import androidx.core.view.WindowInsetsControllerCompat
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File

class MainActivity : FlutterActivity() {

    private var splashOverlay: View? = null
    private var isFlutterReady = false
    private var isMinDurationElapsed = false
    private var pendingPermissionResult: MethodChannel.Result? = null
    private val handler = Handler(Looper.getMainLooper())

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, STORAGE_CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "requestStoragePermission" -> handleStoragePermission(result)
                    "saveToDownloads" -> {
                        val fileName = call.argument<String>("fileName")
                        val mimeType = call.argument<String>("mimeType") ?: "application/octet-stream"
                        val bytes = call.argument<ByteArray>("bytes")
                        if (fileName == null || bytes == null) {
                            result.error("INVALID_ARGS", "Missing fileName or bytes", null)
                        } else {
                            saveToDownloads(fileName, mimeType, bytes, result)
                        }
                    }
                    else -> result.notImplemented()
                }
            }
    }

    private fun handleStoragePermission(result: MethodChannel.Result) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            result.success(true)
            return
        }
        val granted = ContextCompat.checkSelfPermission(
            this,
            Manifest.permission.WRITE_EXTERNAL_STORAGE,
        ) == PackageManager.PERMISSION_GRANTED
        if (granted) {
            result.success(true)
        } else {
            pendingPermissionResult = result
            ActivityCompat.requestPermissions(
                this,
                arrayOf(Manifest.permission.WRITE_EXTERNAL_STORAGE),
                STORAGE_PERMISSION_REQUEST_CODE,
            )
        }
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray,
    ) {
        if (requestCode == STORAGE_PERMISSION_REQUEST_CODE) {
            val granted = grantResults.isNotEmpty() &&
                grantResults[0] == PackageManager.PERMISSION_GRANTED
            pendingPermissionResult?.success(granted)
            pendingPermissionResult = null
            return
        }
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
    }

    private fun saveToDownloads(
        fileName: String,
        mimeType: String,
        bytes: ByteArray,
        result: MethodChannel.Result,
    ) {
        try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                val values = ContentValues().apply {
                    put(MediaStore.Downloads.DISPLAY_NAME, fileName)
                    put(MediaStore.Downloads.MIME_TYPE, mimeType)
                    put(MediaStore.Downloads.RELATIVE_PATH, Environment.DIRECTORY_DOWNLOADS)
                    put(MediaStore.Downloads.IS_PENDING, 1)
                }
                val uri = contentResolver.insert(MediaStore.Downloads.EXTERNAL_CONTENT_URI, values)
                    ?: throw IllegalStateException("Failed to create Downloads entry")
                contentResolver.openOutputStream(uri)?.use { it.write(bytes) }
                    ?: throw IllegalStateException("Failed to open output stream")
                values.clear()
                values.put(MediaStore.Downloads.IS_PENDING, 0)
                contentResolver.update(uri, values, null, null)
                result.success("Downloads/$fileName")
            } else {
                val downloadsDir = Environment.getExternalStoragePublicDirectory(
                    Environment.DIRECTORY_DOWNLOADS,
                )
                if (!downloadsDir.exists()) downloadsDir.mkdirs()
                val outFile = File(downloadsDir, fileName)
                outFile.writeBytes(bytes)
                result.success(outFile.absolutePath)
            }
        } catch (e: Exception) {
            result.error("SAVE_FAILED", e.message, null)
        }
    }
    private val minDurationRunnable = Runnable {
        isMinDurationElapsed = true
        dismissSplashIfReady()
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        var hasSystemSplashExitListener = false
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            val splashScreen = installSplashScreen()
            hasSystemSplashExitListener = true
            splashScreen.setOnExitAnimationListener { splashScreenView ->
                splashScreenView.remove()
                startMinSplashTimer()
            }
        }

        super.onCreate(savedInstanceState)

        WindowCompat.setDecorFitsSystemWindows(window, false)
        val controller = WindowInsetsControllerCompat(window, window.decorView)
        controller.isAppearanceLightStatusBars = true
        controller.isAppearanceLightNavigationBars = true

        val overlay = layoutInflater.inflate(R.layout.activity_splash, null).apply {
            isClickable = true
            isFocusable = true
        }
        addContentView(
            overlay,
            ViewGroup.LayoutParams(
                ViewGroup.LayoutParams.MATCH_PARENT,
                ViewGroup.LayoutParams.MATCH_PARENT,
            ),
        )
        overlay.bringToFront()
        splashOverlay = overlay

        if (!hasSystemSplashExitListener) {
            overlay.post { startMinSplashTimer() }
        }
    }

    private fun startMinSplashTimer() {
        handler.removeCallbacks(minDurationRunnable)
        handler.postDelayed(minDurationRunnable, SPLASH_DURATION_MS)
    }

    override fun onFlutterUiDisplayed() {
        super.onFlutterUiDisplayed()
        isFlutterReady = true
        dismissSplashIfReady()
    }

    private fun dismissSplashIfReady() {
        if (!isFlutterReady || !isMinDurationElapsed) return
        val overlay = splashOverlay ?: return
        splashOverlay = null
        overlay.post {
            overlay.animate()
                .alpha(0f)
                .setDuration(200L)
                .withEndAction {
                    (overlay.parent as? ViewGroup)?.removeView(overlay)
                }
                .start()
        }
    }

    override fun onDestroy() {
        handler.removeCallbacks(minDurationRunnable)
        splashOverlay?.animate()?.cancel()
        splashOverlay = null
        super.onDestroy()
    }

    companion object {
        private const val SPLASH_DURATION_MS = 2000L
        private const val STORAGE_CHANNEL = "burrfy_kitchen/storage"
        private const val STORAGE_PERMISSION_REQUEST_CODE = 4102
    }
}
