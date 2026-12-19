package rs.raf.tim20.ticket_scanner

import android.app.Activity
import android.content.ActivityNotFoundException
import android.content.Intent
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.embedding.engine.plugins.activity.ActivityAware
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding
import io.flutter.plugin.common.PluginRegistry

class TicketScannerPlugin : FlutterPlugin, ActivityAware, ScannerApi, PluginRegistry.ActivityResultListener {
    private var binding: ActivityPluginBinding? = null
    private var reply: ((Result<ScanReply>) -> Unit)? = null

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        ScannerApi.setUp(binding.binaryMessenger, this)
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        ScannerApi.setUp(binding.binaryMessenger, null)
        complete(ScanReply(ScanStatus.UNAVAILABLE))
    }

    override fun onAttachedToActivity(binding: ActivityPluginBinding) {
        this.binding = binding
        binding.addActivityResultListener(this)
    }

    override fun onDetachedFromActivityForConfigChanges() {
        binding?.removeActivityResultListener(this)
        binding = null
    }

    override fun onReattachedToActivityForConfigChanges(binding: ActivityPluginBinding) = onAttachedToActivity(binding)

    override fun onDetachedFromActivity() {
        onDetachedFromActivityForConfigChanges()
        complete(ScanReply(ScanStatus.UNAVAILABLE))
    }

    override fun scan(callback: (Result<ScanReply>) -> Unit) {
        val host = binding?.activity
        if (host == null || reply != null) {
            callback(Result.success(ScanReply(ScanStatus.UNAVAILABLE)))
            return
        }
        reply = callback
        try {
            host.startActivityForResult(Intent(host, ScanActivity::class.java), REQUEST_SCAN)
        } catch (_: ActivityNotFoundException) {
            complete(ScanReply(ScanStatus.UNAVAILABLE))
        }
    }

    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?): Boolean {
        if (requestCode != REQUEST_SCAN) return false
        val result = when (resultCode) {
            Activity.RESULT_OK -> ScanReply(ScanStatus.SCANNED, data?.getStringExtra(ScanActivity.CODE))
            ScanActivity.DENIED -> ScanReply(ScanStatus.PERMISSION_DENIED)
            ScanActivity.UNAVAILABLE -> ScanReply(ScanStatus.UNAVAILABLE)
            else -> ScanReply(ScanStatus.CANCELLED)
        }
        complete(result)
        return true
    }

    private fun complete(result: ScanReply) {
        val callback = reply
        reply = null
        callback?.invoke(Result.success(result))
    }

    private companion object { const val REQUEST_SCAN = 0x5420 }
}
