package com.mazpet.subtrack

import android.content.ActivityNotFoundException
import android.content.Intent
import android.graphics.BitmapFactory
import androidx.activity.result.contract.ActivityResultContracts
import java.io.File
import kotlin.concurrent.thread
import android.provider.Settings
import android.view.WindowManager
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

// FragmentActivity is required by local_auth's BiometricPrompt integration.
class MainActivity : FlutterFragmentActivity() {

    private data class Pick(val result: MethodChannel.Result, val limit: Int, val image: Boolean)
    private var pending: Pick? = null
    private val picker = registerForActivityResult(ActivityResultContracts.OpenDocument()) { uri ->
        val pick = pending ?: return@registerForActivityResult
        if (uri == null) {
            pending = null
            pick.result.success(null)
            return@registerForActivityResult
        }
        thread {
            var temp: File? = null
            var failure = "invalid"
            try {
                require(uri.scheme == "content")
                val file = File.createTempFile("pick-", ".tmp", cacheDir)
                temp = file
                val fits = contentResolver.openInputStream(uri)!!.use { input ->
                    file.outputStream().use { BoundedCopy.copy(input, it, pick.limit) }
                }
                if (!fits) {
                    failure = "too_large"
                } else {
                    val extension = if (pick.image) {
                        val bounds = BitmapFactory.Options().apply { inJustDecodeBounds = true }
                        BitmapFactory.decodeFile(file.path, bounds)
                        require(bounds.outWidth > 0 && bounds.outHeight > 0)
                        when (bounds.outMimeType) {
                            "image/jpeg" -> "jpg"
                            "image/webp" -> "webp"
                            "image/png" -> "png"
                            else -> error("Invalid image")
                        }
                    } else "json"
                    runOnUiThread {
                        pending = null
                        if (isDestroyed) file.delete()
                        else pick.result.success(listOf(file.path, extension))
                    }
                    return@thread
                }
            } catch (_: Exception) {
                // Do not expose the provider URI or private path.
            }
            temp?.delete()
            runOnUiThread {
                pending = null
                pick.result.error(failure, null, null)
            }
        }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        // Copies of financial backups survive if Android kills the app mid-pick.
        cacheDir.listFiles { file -> file.name.startsWith("pick-") }?.forEach { it.delete() }

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "subtrack/files")
            .setMethodCallHandler { call, result ->
                val limit = call.argument<Int>("limit")
                if (call.method != "pick" || limit == null || limit <= 0 || pending != null) {
                    result.error("unavailable", null, null)
                    return@setMethodCallHandler
                }
                val image = call.argument<Boolean>("image") == true
                pending = Pick(result, limit, image)
                try {
                    picker.launch(if (image) arrayOf("image/jpeg", "image/png", "image/webp")
                                  // Many providers do not label .json files as JSON.
                                  // The backup codec validates the contents.
                                  else arrayOf("application/json", "application/octet-stream", "text/*"))
                } catch (_: Exception) {
                    pending = null
                    result.error("unavailable", null, null)
                }
            }

        // FLAG_SECURE keeps the app's financial data out of the Recents
        // thumbnail and out of screenshots/screen recordings. Toggled from
        // Dart so it follows the "App lock" setting.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, SECURE_CHANNEL)
            .setMethodCallHandler { call, result ->
                if (call.method == "setSecure") {
                    val enable = call.argument<Boolean>("enable") ?: false
                    runOnUiThread {
                        if (enable) {
                            window.addFlags(WindowManager.LayoutParams.FLAG_SECURE)
                        } else {
                            window.clearFlags(WindowManager.LayoutParams.FLAG_SECURE)
                        }
                    }
                    result.success(null)
                } else if (call.method == "openNotificationSettings") {
                    val intent = Intent(Settings.ACTION_APP_NOTIFICATION_SETTINGS)
                        .putExtra(Settings.EXTRA_APP_PACKAGE, packageName)
                    // resolveActivity can wrongly return null on Android 11+.
                    try {
                        startActivity(intent)
                        result.success(null)
                    } catch (_: ActivityNotFoundException) {
                        result.error("unavailable", null, null)
                    }
                } else {
                    result.notImplemented()
                }
            }
    }

    private companion object {
        const val SECURE_CHANNEL = "subtrack/secure_window"
    }
}
