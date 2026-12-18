package com.abracadabra.burrfykitchentest

import android.os.Build
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import android.view.View
import android.view.ViewGroup
import androidx.core.splashscreen.SplashScreen.Companion.installSplashScreen
import androidx.core.view.WindowCompat
import androidx.core.view.WindowInsetsControllerCompat
import io.flutter.embedding.android.FlutterActivity

class MainActivity : FlutterActivity() {

    private var splashOverlay: View? = null
    private var isFlutterReady = false
    private var isMinDurationElapsed = false
    private val handler = Handler(Looper.getMainLooper())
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
    }
}
