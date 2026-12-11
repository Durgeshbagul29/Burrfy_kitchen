package com.abracadabra.burrfy_kitchen

import android.os.Build
import android.os.Bundle
import android.view.ViewGroup
import android.widget.ImageView
import androidx.core.splashscreen.SplashScreen.Companion.installSplashScreen
import androidx.core.view.WindowCompat
import androidx.core.view.WindowInsetsControllerCompat
import io.flutter.embedding.android.FlutterActivity

class MainActivity : FlutterActivity() {
    private var splashOverlay: ImageView? = null
    private var isFlutterUiReady = false
    private var isMinSplashElapsed = false
    private var isDismissing = false

    override fun onCreate(savedInstanceState: Bundle?) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            val splashScreen = installSplashScreen()
            splashScreen.setOnExitAnimationListener { splashScreenView ->
                splashScreenView.remove()
            }
        }

        super.onCreate(savedInstanceState)

        WindowCompat.setDecorFitsSystemWindows(window, false)
        val controller = WindowInsetsControllerCompat(window, window.decorView)
        controller.isAppearanceLightStatusBars = true
        controller.isAppearanceLightNavigationBars = true

        val overlay = ImageView(this).apply {
            setImageResource(R.drawable.splash_screen)
            scaleType = ImageView.ScaleType.CENTER_CROP
            isClickable = true
            isFocusable = true
        }
        splashOverlay = overlay
        addContentView(
            overlay,
            ViewGroup.LayoutParams(
                ViewGroup.LayoutParams.MATCH_PARENT,
                ViewGroup.LayoutParams.MATCH_PARENT,
            ),
        )

        overlay.postDelayed({
            isMinSplashElapsed = true
            tryDismissSplashOverlay()
        }, 800L)
    }

    override fun onFlutterUiDisplayed() {
        super.onFlutterUiDisplayed()
        isFlutterUiReady = true
        tryDismissSplashOverlay()
    }

    private fun tryDismissSplashOverlay() {
        val overlay = splashOverlay ?: return
        if (!isFlutterUiReady || !isMinSplashElapsed || isDismissing) return

        isDismissing = true
        overlay.animate()
            .alpha(0f)
            .setDuration(250L)
            .withEndAction {
                (overlay.parent as? ViewGroup)?.removeView(overlay)
                splashOverlay = null
            }
            .start()
    }
}
