package de.gymlog.app

import android.content.Intent
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel

/**
 * Why the app was opened (2.0.0): a tap on a home screen widget; a text with a robot code (EXTRA_SHARED_TEXT) is
 * understood as well, for a later way into a battle.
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
        const val EXTRA_SHARED_TEXT = "de.gymlog.app.SHARED_TEXT"
        const val EXTRA_OPEN = "de.gymlog.app.OPEN"

        /** Reads and removes the extras, so that a recreated activity does not handle them twice. */
        private fun take(intent: Intent?): Map<String, Any?>? {
            if (intent == null) return null
            val text = intent.getStringExtra(EXTRA_SHARED_TEXT)
            val open = intent.getStringExtra(EXTRA_OPEN)
            intent.removeExtra(EXTRA_SHARED_TEXT)
            intent.removeExtra(EXTRA_OPEN)
            return when {
                text != null -> mapOf("type" to "share", "text" to text)
                open != null -> mapOf("type" to "open", "target" to open)
                else -> null
            }
        }
    }
}
