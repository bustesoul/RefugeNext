package vip.kirakira.starcitizenlite

import android.view.WindowManager
import com.journeyapps.barcodescanner.ScanContract
import com.journeyapps.barcodescanner.ScanOptions
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

internal fun registerLanBridge(activity: MainActivity, engine: FlutterEngine) {
    var pending: MethodChannel.Result? = null
    val scan = activity.registerForActivityResult(ScanContract()) {
        pending?.success(it.contents)
        pending = null
    }
    MethodChannel(engine.dartExecutor.binaryMessenger, "refuge/lan").setMethodCallHandler { call, result ->
        when (call.method) {
            "awake" -> {
                val flag = WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON
                if (call.arguments == true) activity.window.addFlags(flag)
                else activity.window.clearFlags(flag)
                result.success(null)
            }
            "scan" -> {
                if (pending != null) {
                    result.error("busy", "正在扫码", null)
                } else {
                    pending = result
                    try {
                        scan.launch(ScanOptions().setDesiredBarcodeFormats(ScanOptions.QR_CODE)
                            .setBeepEnabled(false).setOrientationLocked(false)
                            .setPrompt("扫描电脑上的避难所配对码"))
                    } catch (e: Exception) {
                        pending = null
                        result.error("camera", "相机不可用", null)
                    }
                }
            }
            else -> result.notImplemented()
        }
    }
}
