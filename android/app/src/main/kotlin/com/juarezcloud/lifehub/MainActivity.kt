package com.juarezcloud.lifehub

import android.content.pm.PackageManager
import android.os.Build
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/**
 * Adds one small bridge: Android 17 (API 37) asks the user before an app may
 * reach devices on the local network (a home server, the PC running the
 * debug server, or the emulator's 10.0.2.2). The Dart side asks only when
 * the chosen server address is on the local network.
 */
class MainActivity : FlutterActivity() {
    private var pending: MethodChannel.Result? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "status" -> result.success(status())
                    "request" -> request(result)
                    else -> result.notImplemented()
                }
            }
    }

    /** "notRequired" before Android 17, otherwise "granted" or "denied". */
    private fun status(): String = when {
        Build.VERSION.SDK_INT < API_LOCAL_NETWORK -> "notRequired"
        checkSelfPermission(PERMISSION) == PackageManager.PERMISSION_GRANTED -> "granted"
        else -> "denied"
    }

    private fun request(result: MethodChannel.Result) {
        val now = status()
        if (now != "denied") {
            result.success(now)
            return
        }
        if (pending != null) {
            result.error("busy", "A permission request is already showing.", null)
            return
        }
        pending = result
        requestPermissions(arrayOf(PERMISSION), REQUEST_CODE)
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray,
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode != REQUEST_CODE) return
        pending?.success(status())
        pending = null
    }

    private companion object {
        const val CHANNEL = "com.juarezcloud.lifehub/local_network"
        const val PERMISSION = "android.permission.ACCESS_LOCAL_NETWORK"
        const val API_LOCAL_NETWORK = 37
        const val REQUEST_CODE = 4107
    }
}
