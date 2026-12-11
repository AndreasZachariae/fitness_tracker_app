package de.gymlog.app

import android.app.Activity
import com.google.android.gms.common.moduleinstall.ModuleInstall
import com.google.android.gms.common.moduleinstall.ModuleInstallRequest
import com.google.mlkit.common.MlKitException
import com.google.mlkit.vision.barcode.common.Barcode
import com.google.mlkit.vision.codescanner.GmsBarcodeScanner
import com.google.mlkit.vision.codescanner.GmsBarcodeScannerOptions
import com.google.mlkit.vision.codescanner.GmsBarcodeScanning
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel

/**
 * Reads the robot code of another phone from its QR code (2.0.0, docs/ROBOTER.md §5.2) with the code scanner of the
 * Google Play services: they show the camera themselves and only return the text, so GymLog needs no camera
 * permission. The Play services fetch the scanner module on first use (approved by the human, CLAUDE.md rule 6).
 *
 * 2.2.1: the scanner failed silently when its module was missing or the Play services lacked the camera. Now the
 * module is requested first (error code "loading"), and every failure goes to Dart with the ML Kit error code as
 * details, so the app can say what is wrong.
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
            val scanner = GmsBarcodeScanning.getClient(activity, options)
            val modules = ModuleInstall.getClient(activity)
            modules.areModulesAvailable(scanner)
                .addOnSuccessListener { response ->
                    if (response.areModulesAvailable()) {
                        scan(scanner, result)
                    } else {
                        // The Play services download it in the background; the next tap scans.
                        modules.installModules(ModuleInstallRequest.newBuilder().addApi(scanner).build())
                        result.error("loading", "Scanner module is being downloaded", null)
                    }
                }
                // Unknown availability: try anyway, the scanner reports its own error.
                .addOnFailureListener { scan(scanner, result) }
        }
    }

    private fun scan(scanner: GmsBarcodeScanner, result: MethodChannel.Result) {
        scanner.startScan()
            .addOnSuccessListener { result.success(it.rawValue) }
            .addOnCanceledListener { result.success(null) }
            .addOnFailureListener {
                val code = (it as? MlKitException)?.errorCode
                if (code == MlKitException.CODE_SCANNER_CANCELLED) {
                    result.success(null)
                } else {
                    result.error("scan", it.message, code)
                }
            }
    }
}
