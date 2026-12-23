package com.khulladigitallibrary.app

import android.app.UiModeManager
import android.content.Context
import android.os.Build
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel

/**
 * Tells the OS which night mode this app uses, so the native splash (drawn
 * before Flutter starts) matches the in-app theme choice instead of the
 * phone's. Android 12+ only: the system remembers the value across launches.
 * Older versions draw the splash from the system theme and cannot be changed.
 */
class NightModeChannel(messenger: BinaryMessenger, private val context: Context) {
    init {
        MethodChannel(messenger, "app.native/night_mode").setMethodCallHandler { call, result ->
            if (call.method != "setNightMode") {
                result.notImplemented()
                return@setMethodCallHandler
            }
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                val manager = context.getSystemService(Context.UI_MODE_SERVICE) as UiModeManager
                manager.setApplicationNightMode(
                    when (call.argument<String>("mode")) {
                        "dark" -> UiModeManager.MODE_NIGHT_YES
                        "light" -> UiModeManager.MODE_NIGHT_NO
                        else -> UiModeManager.MODE_NIGHT_AUTO
                    },
                )
            }
            result.success(null)
        }
    }
}
