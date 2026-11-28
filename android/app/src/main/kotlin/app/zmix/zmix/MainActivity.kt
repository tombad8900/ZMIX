package app.zmix.zmix

import android.content.ActivityNotFoundException
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "app.zmix.zmix/external_video",
        ).setMethodCallHandler { call, result ->
            if (call.method != "openVideo") {
                result.notImplemented()
                return@setMethodCallHandler
            }

            val videoUrl = call.argument<String>("url")
            if (videoUrl.isNullOrBlank()) {
                result.error("invalid_url", "A video URL is required.", null)
                return@setMethodCallHandler
            }

            val videoUri = Uri.parse(videoUrl)
            if (videoUri.scheme != "https" || videoUri.host.isNullOrBlank()) {
                result.error("invalid_url", "Only HTTPS video URLs are supported.", null)
                return@setMethodCallHandler
            }

            val viewIntent = Intent(Intent.ACTION_VIEW).apply {
                setDataAndType(videoUri, "video/*")
            }
            if (packageManager.resolveActivity(
                    viewIntent,
                    PackageManager.MATCH_DEFAULT_ONLY,
                ) == null
            ) {
                result.success(false)
                return@setMethodCallHandler
            }

            try {
                startActivity(Intent.createChooser(viewIntent, "فتح الفيديو باستخدام"))
                result.success(true)
            } catch (_: ActivityNotFoundException) {
                result.success(false)
            }
        }
    }
}
