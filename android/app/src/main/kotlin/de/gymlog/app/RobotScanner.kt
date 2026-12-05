package de.gymlog.app

import android.app.Activity
import com.google.mlkit.vision.barcode.common.Barcode
import com.google.mlkit.vision.codescanner.GmsBarcodeScannerOptions
import com.google.mlkit.vision.codescanner.GmsBarcodeScanning
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel

/**
 * Reads the robot code of another phone from its QR code (2.0.0, docs/ROBOTER.md §5.2) with the code scanner of the
 * Google Play services: they show the camera themselves and only return the text, so GymLog needs no camera
 * permission. The Play services fetch the scanner module on first use (approved by the human, CLAUDE.md rule 6).
 */
object RobotScanner {
    const val CHANNEL = "de.gymlog.app/scanner"

    fun register(activity: Activity, messenger: BinaryMessenger) {
        MethodChannel(messenger, CHANNEL).setMethodCallHandler { call, result ->
            if (call.method != "scan") {
                result.notImplemented()
                return@setMethodCallHandler
            }
            val options = GmsBarcodeScannerOptions.Builder()
                .setBarcodeFormats(Barcode.FORMAT_QR_CODE)
                .build()
            GmsBarcodeScanning.getClient(activity, options).startScan()
                .addOnSuccessListener { result.success(it.rawValue) }
                .addOnCanceledListener { result.success(null) }
                .addOnFailureListener { result.error("scan", it.message, null) }
        }
    }
}
