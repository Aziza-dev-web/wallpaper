package uz.lubboy.walls

import android.app.WallpaperManager
import android.graphics.BitmapFactory
import android.os.Build
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val channelName = "uz.lubboy.walls/wallpaper"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
            .setMethodCallHandler { call, result ->
                if (call.method == "setWallpaper") {
                    val path = call.argument<String>("path")
                    val flag = call.argument<Int>("flag") ?: 3
                    if (path.isNullOrEmpty()) {
                        result.error("INVALID_PATH", "Rasm manzili topilmadi", null)
                        return@setMethodCallHandler
                    }
                    Thread {
                        try {
                            val bitmap = BitmapFactory.decodeFile(path)
                            if (bitmap == null) {
                                runOnUiThread {
                                    result.error("DECODE_ERROR", "Rasmni o'qib bo'lmadi", null)
                                }
                                return@Thread
                            }
                            val wm = WallpaperManager.getInstance(applicationContext)
                            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
                                wm.setBitmap(bitmap, null, true, flag)
                            } else {
                                wm.setBitmap(bitmap)
                            }
                            runOnUiThread { result.success(true) }
                        } catch (e: Exception) {
                            runOnUiThread {
                                result.error("WALLPAPER_ERROR", e.message, null)
                            }
                        }
                    }.start()
                } else {
                    result.notImplemented()
                }
            }
    }
}
