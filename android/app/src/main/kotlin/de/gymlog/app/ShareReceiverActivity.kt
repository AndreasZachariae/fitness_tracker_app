package de.gymlog.app

import android.app.Activity
import android.content.Intent
import android.os.Bundle

/**
 * "Teilen → body.fit()" (2.0.0): passes the shared text (a message with a robot code) on to the one running app and
 * closes itself. A second Flutter activity in the task of the messenger would open the database a second time.
 */
class ShareReceiverActivity : Activity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        val text = if (intent?.action == Intent.ACTION_SEND) intent.getStringExtra(Intent.EXTRA_TEXT) else null
        if (text != null) {
            startActivity(
                Intent(this, MainActivity::class.java)
                    .addFlags(
                        Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP or
                            Intent.FLAG_ACTIVITY_SINGLE_TOP,
                    )
                    // A robot code is short; nobody needs more than the start of a long text.
                    .putExtra(AppIntents.EXTRA_SHARED_TEXT, text.take(MAX_TEXT)),
            )
        }
        finish()
    }

    private companion object {
        const val MAX_TEXT = 4000
    }
}
