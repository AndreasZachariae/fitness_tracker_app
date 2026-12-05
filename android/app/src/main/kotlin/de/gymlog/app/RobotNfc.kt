package de.gymlog.app

import android.app.Activity
import android.content.ComponentName
import android.content.Intent
import android.content.pm.PackageManager
import android.nfc.NfcAdapter
import android.nfc.Tag
import android.nfc.cardemulation.CardEmulation
import android.nfc.cardemulation.HostApduService
import android.nfc.tech.IsoDep
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import android.provider.Settings
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel

/**
 * Robot battles over NFC (2.0.0, docs/ROBOTER.md §5.3). Android Beam is gone, so one phone emulates a card
 * ([RobotHceService], "bereit") and the other reads it (reader mode, "Ich scanne"). One touch swaps both robot codes:
 * the reader sends its code, the card answers with its own. Only robot values travel, no training data.
 *
 * The card answers only while the exchange screen is open ([RobotNfc.readyCode] set); otherwise "not found", so a
 * payment terminal or any other reader never gets anything.
 */
object RobotNfc {
    const val CHANNEL = "de.gymlog.app/nfc"

    /** Private AID: F0 + "BODYFIT". Must match res/xml/apduservice.xml. */
    val AID = byteArrayOf(0xF0.toByte(), 0x42, 0x4F, 0x44, 0x59, 0x46, 0x49, 0x54)

    private val SW_OK = byteArrayOf(0x90.toByte(), 0x00)
    private val SW_NOT_FOUND = byteArrayOf(0x6A, 0x82.toByte())
    private val SW_UNKNOWN = byteArrayOf(0x6D, 0x00)
    private const val INS_SWAP: Byte = 0x10

    /** The own code while this phone is "bereit"; null: the card does not answer. */
    @Volatile
    var readyCode: String? = null

    private var channel: MethodChannel? = null
    private val main = Handler(Looper.getMainLooper())

    /** Wanted mode, restored when the activity comes back to the foreground. */
    private var wanted: Pair<String, String>? = null // (mode, code)

    fun register(activity: Activity, messenger: BinaryMessenger) {
        val ch = MethodChannel(messenger, CHANNEL)
        channel = ch
        ch.setMethodCallHandler { call, result ->
            when (call.method) {
                "status" -> {
                    val adapter = NfcAdapter.getDefaultAdapter(activity)
                    val hce = activity.packageManager.hasSystemFeature(
                        PackageManager.FEATURE_NFC_HOST_CARD_EMULATION,
                    )
                    result.success(
                        mapOf("supported" to (adapter != null && hce), "enabled" to (adapter?.isEnabled == true)),
                    )
                }
                "ready" -> {
                    val code = call.argument<String>("code")!!
                    wanted = "ready" to code
                    startReady(activity, code)
                    result.success(null)
                }
                "scan" -> {
                    val code = call.argument<String>("code")!!
                    wanted = "scan" to code
                    startScan(activity, code)
                    result.success(null)
                }
                "stop" -> {
                    wanted = null
                    stopAll(activity)
                    result.success(null)
                }
                "settings" -> {
                    activity.startActivity(
                        Intent(Settings.ACTION_NFC_SETTINGS).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK),
                    )
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }
    }

    /** The activity went to the background: answer and read nothing. */
    fun onPause(activity: Activity) = stopAll(activity)

    /** Back in the foreground: the screen is still open, arm again. */
    fun onResume(activity: Activity) {
        val (mode, code) = wanted ?: return
        if (mode == "ready") startReady(activity, code) else startScan(activity, code)
    }

    private fun startReady(activity: Activity, code: String) {
        NfcAdapter.getDefaultAdapter(activity)?.disableReaderMode(activity)
        readyCode = code
        preferOurService(activity, true)
    }

    private fun startScan(activity: Activity, code: String) {
        readyCode = null
        preferOurService(activity, false)
        val adapter = NfcAdapter.getDefaultAdapter(activity) ?: return
        adapter.enableReaderMode(
            activity,
            { tag -> readTag(tag, code) },
            NfcAdapter.FLAG_READER_NFC_A or NfcAdapter.FLAG_READER_SKIP_NDEF_CHECK,
            null,
        )
    }

    private fun stopAll(activity: Activity) {
        readyCode = null
        preferOurService(activity, false)
        NfcAdapter.getDefaultAdapter(activity)?.disableReaderMode(activity)
    }

    /** While "bereit", our card wins over other apps with overlapping AIDs. */
    private fun preferOurService(activity: Activity, on: Boolean) {
        val adapter = NfcAdapter.getDefaultAdapter(activity) ?: return
        try {
            val emulation = CardEmulation.getInstance(adapter)
            if (on) {
                emulation.setPreferredService(activity, ComponentName(activity, RobotHceService::class.java))
            } else {
                emulation.unsetPreferredService(activity)
            }
        } catch (e: Exception) {
            // Not available on every phone; the unique AID works without it.
        }
    }

    /** Reader side: SELECT our AID, send the own code, get the other one back. */
    private fun readTag(tag: Tag, code: String) {
        val iso = IsoDep.get(tag) ?: return
        try {
            iso.connect()
            iso.timeout = 3000
            val select = byteArrayOf(0x00, 0xA4.toByte(), 0x04, 0x00, AID.size.toByte()) + AID + byteArrayOf(0x00)
            if (!iso.transceive(select).endsWith(SW_OK)) return
            val payload = code.toByteArray(Charsets.UTF_8)
            val swap = byteArrayOf(0x80.toByte(), INS_SWAP, 0x00, 0x00, payload.size.toByte()) + payload +
                byteArrayOf(0x00)
            val answer = iso.transceive(swap)
            if (!answer.endsWith(SW_OK)) return
            deliver(String(answer.copyOfRange(0, answer.size - 2), Charsets.UTF_8))
        } catch (e: Exception) {
            // Moved apart too early: the user simply tries again.
        } finally {
            try {
                iso.close()
            } catch (e: Exception) {
            }
        }
    }

    /** Card side (called by [RobotHceService]). */
    fun processApdu(apdu: ByteArray): ByteArray {
        val code = readyCode ?: return SW_NOT_FOUND
        if (apdu.size >= 4 && apdu[1] == 0xA4.toByte()) {
            val aid = if (apdu.size >= 5 + AID.size) apdu.copyOfRange(5, 5 + AID.size) else ByteArray(0)
            return if (aid.contentEquals(AID)) SW_OK else SW_NOT_FOUND
        }
        if (apdu.size >= 5 && apdu[1] == INS_SWAP) {
            val length = apdu[4].toInt() and 0xFF
            if (apdu.size < 5 + length) return SW_UNKNOWN
            deliver(String(apdu.copyOfRange(5, 5 + length), Charsets.UTF_8))
            return code.toByteArray(Charsets.UTF_8) + SW_OK
        }
        return SW_UNKNOWN
    }

    private fun deliver(code: String) {
        main.post { channel?.invokeMethod("received", code) }
    }

    private fun ByteArray.endsWith(suffix: ByteArray): Boolean =
        size >= suffix.size && copyOfRange(size - suffix.size, size).contentEquals(suffix)
}

/** The emulated card; answers only while the exchange screen is open. */
class RobotHceService : HostApduService() {
    override fun processCommandApdu(commandApdu: ByteArray, extras: Bundle?): ByteArray =
        RobotNfc.processApdu(commandApdu)

    override fun onDeactivated(reason: Int) {}
}
