package com.abracadabra.burrfykitchentest

import android.app.Application
import android.app.NotificationChannel
import android.app.NotificationManager
import android.content.ContentResolver
import android.media.AudioAttributes
import android.net.Uri
import android.os.Build

/**
 * Creates the high-importance `stackfood` notification channel as early as
 * possible on Android 8+ (before login and before the first FCM push arrives).
 */
class KitchenApplication : Application() {

    override fun onCreate() {
        super.onCreate()
        createStackfoodNotificationChannel()
    }

    private fun createStackfoodNotificationChannel() {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return

        val manager = getSystemService(NotificationManager::class.java) ?: return
        val soundUri = Uri.parse(
            "${ContentResolver.SCHEME_ANDROID_RESOURCE}://$packageName/${R.raw.notification}",
        )
        val audioAttributes = AudioAttributes.Builder()
            .setUsage(AudioAttributes.USAGE_NOTIFICATION)
            .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
            .build()

        val channel = NotificationChannel(
            CHANNEL_ID,
            CHANNEL_NAME,
            NotificationManager.IMPORTANCE_HIGH,
        ).apply {
            description = CHANNEL_DESCRIPTION
            enableVibration(true)
            enableLights(true)
            setShowBadge(true)
            setSound(soundUri, audioAttributes)
        }

        manager.createNotificationChannel(channel)
    }

    companion object {
        const val CHANNEL_ID = "stackfood"
        const val CHANNEL_NAME = "Kitchen Alerts & Orders"
        const val CHANNEL_DESCRIPTION =
            "High-priority alerts for incoming orders, tiffin updates, and kitchen notices."
    }
}
