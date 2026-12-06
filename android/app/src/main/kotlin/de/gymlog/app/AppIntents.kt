package de.gymlog.app

import android.content.Intent
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel

/**
 * Why the app was opened (2.0.0): a tap on a home screen widget.
 * Dart asks for the reason of the start once ("initial"); later ones arrive as "intent".
 */
class AppIntents(messenger: BinaryMessenger, startIntent: Intent?) {
    private val channel = MethodChannel(messenger, CHANNEL)
    private var pending: Map<String, Any?>? = take(startIntent)

    init {
        channel.setMethodCallHandler { call, result ->
            when (call.method) {
                "initial" -> {
                    result.success(pending)
                    pending = null
                }
                else -> result.notImplemented()
            }
        }
    }

    fun onNewIntent(intent: Intent) {
        val action = take(intent) ?: return
        channel.invokeMethod("intent", action)
    }

    companion object {
        const val CHANNEL = "de.gymlog.app/intents"
        const val EXTRA_OPEN = "de.gymlog.app.OPEN"

        /** Reads and removes the extras, so that a recreated activity does not handle them twice. */
        private fun take(intent: Intent?): Map<String, Any?>? {
            if (intent == null) return null
            val open = intent.getStringExtra(EXTRA_OPEN) ?: return null
            intent.removeExtra(EXTRA_OPEN)
            return mapOf("type" to "open", "target" to open)
        }
    }
}
