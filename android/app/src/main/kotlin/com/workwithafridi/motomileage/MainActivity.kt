package com.workwithafridi.motomileage

import android.appwidget.AppWidgetManager
import android.content.ComponentName
import android.content.Intent
import android.os.Build
import android.os.Bundle
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private var channel: MethodChannel? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        // Android repeats the first intent when it restores a closed app.
        if (savedInstanceState != null) takeLogFuel()
        super.onCreate(savedInstanceState)
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        channel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).apply {
            setMethodCallHandler { call, result ->
                when (call.method) {
                    "sync" -> {
                        val json = call.arguments as? String
                        if (json == null) {
                            result.error("bad_payload", "Expected a JSON string.", null)
                        } else {
                            WidgetStore.save(this@MainActivity, json)
                            WidgetUpdater.updateAll(this@MainActivity)
                            result.success(null)
                        }
                    }
                    "pin" -> result.success(pin(call.arguments as? String))
                    "takeLaunchAction" -> result.success(takeLogFuel())
                    else -> result.notImplemented()
                }
            }
        }
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        if (takeLogFuel()) channel?.invokeMethod("logFuel", null)
    }

    /** True once for a launch from the widget button or the icon shortcut. */
    private fun takeLogFuel(): Boolean {
        val current = intent ?: return false
        if (current.action != ACTION_LOG_FUEL) return false
        // Reopening from recents repeats the old intent; that is not a request.
        val fromRecents = current.flags and Intent.FLAG_ACTIVITY_LAUNCHED_FROM_HISTORY != 0
        setIntent(Intent(current).setAction(Intent.ACTION_MAIN))
        return !fromRecents
    }

    private fun pin(kind: String?): Boolean {
        val manager = AppWidgetManager.getInstance(this)
        if (Build.VERSION.SDK_INT < 26 || !manager.isRequestPinAppWidgetSupported) return false
        val provider = if (kind == "mileage") {
            MileageWidgetProvider::class.java
        } else {
            ServiceWidgetProvider::class.java
        }
        return manager.requestPinAppWidget(ComponentName(this, provider), null, null)
    }

    companion object {
        private const val CHANNEL = "com.workwithafridi.motomileage/home"

        /** Also named in res/xml/shortcuts.xml. */
        const val ACTION_LOG_FUEL = "com.workwithafridi.motomileage.LOG_FUEL"
    }
}
