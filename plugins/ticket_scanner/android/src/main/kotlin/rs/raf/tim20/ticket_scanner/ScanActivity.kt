package rs.raf.tim20.ticket_scanner

import android.Manifest
import android.content.Intent
import android.content.pm.PackageManager
import android.os.Bundle
import android.view.Gravity
import android.widget.Button
import android.widget.FrameLayout
import androidx.activity.ComponentActivity
import androidx.activity.result.contract.ActivityResultContracts
import androidx.camera.core.CameraSelector
import androidx.camera.core.ImageAnalysis
import androidx.camera.core.ImageProxy
import androidx.camera.core.Preview
import androidx.camera.lifecycle.ProcessCameraProvider
import androidx.camera.view.PreviewView
import androidx.core.content.ContextCompat
import androidx.core.view.ViewCompat
import androidx.core.view.WindowInsetsCompat
import androidx.core.view.updateLayoutParams
import com.google.zxing.BinaryBitmap
import com.google.zxing.PlanarYUVLuminanceSource
import com.google.zxing.ReaderException
import com.google.zxing.common.HybridBinarizer
import com.google.zxing.qrcode.QRCodeReader
import java.util.concurrent.Executors

class ScanActivity : ComponentActivity() {
    private val worker = Executors.newSingleThreadExecutor()
    private val reader = QRCodeReader()
    private lateinit var preview: PreviewView
    private val permission = registerForActivityResult(ActivityResultContracts.RequestPermission()) { granted ->
        if (granted) startCamera() else finishWith(DENIED)
    }

    override fun onCreate(state: Bundle?) {
        super.onCreate(state)
        preview = PreviewView(this)
        val cancel = Button(this).apply {
            text = "Odustani"
            setOnClickListener { finishWith(RESULT_CANCELED) }
        }
        setContentView(FrameLayout(this).apply {
            addView(preview)
            addView(cancel, FrameLayout.LayoutParams(-2, -2, Gravity.BOTTOM or Gravity.CENTER_HORIZONTAL))
            ViewCompat.setOnApplyWindowInsetsListener(this) { _, insets ->
                cancel.updateLayoutParams<FrameLayout.LayoutParams> {
                    bottomMargin = insets.getInsets(WindowInsetsCompat.Type.systemBars()).bottom
                }
                insets
            }
        })
        when {
            !packageManager.hasSystemFeature(PackageManager.FEATURE_CAMERA_ANY) -> finishWith(UNAVAILABLE)
            checkSelfPermission(Manifest.permission.CAMERA) == PackageManager.PERMISSION_GRANTED -> startCamera()
            state == null -> permission.launch(Manifest.permission.CAMERA)
        }
    }

    private fun startCamera() {
        val future = ProcessCameraProvider.getInstance(this)
        future.addListener({
            if (isFinishing || isDestroyed) return@addListener
            try {
                val provider = future.get()
                val camera = listOf(CameraSelector.DEFAULT_BACK_CAMERA, CameraSelector.DEFAULT_FRONT_CAMERA)
                    .firstOrNull { provider.hasCamera(it) }
                if (camera == null) {
                    finishWith(UNAVAILABLE)
                    return@addListener
                }
                val stream = Preview.Builder().build().also { it.surfaceProvider = preview.surfaceProvider }
                val analysis = ImageAnalysis.Builder().setBackpressureStrategy(ImageAnalysis.STRATEGY_KEEP_ONLY_LATEST).build()
                analysis.setAnalyzer(worker, ::readFrame)
                val bound = provider.bindToLifecycle(this, camera, stream, analysis)
                bound.cameraInfo.cameraState.observe(this) { if (it.error != null) finishWith(UNAVAILABLE) }
            } catch (_: Exception) {
                finishWith(UNAVAILABLE)
            }
        }, ContextCompat.getMainExecutor(this))
    }

    private fun readFrame(frame: ImageProxy) {
        try {
            val plane = frame.planes[0]
            val buffer = plane.buffer
            val width = frame.width
            val height = frame.height
            // Y rows can include padding. ZXing expects tightly packed luminance.
            val pixels = ByteArray(width * height)
            for (row in 0 until height) {
                buffer.position(row * plane.rowStride)
                buffer.get(pixels, row * width, width)
            }
            val source = PlanarYUVLuminanceSource(pixels, width, height, 0, 0, width, height, false)
            val code = reader.decode(BinaryBitmap(HybridBinarizer(source))).text
            runOnUiThread { finishWith(RESULT_OK, Intent().putExtra(CODE, code)) }
        } catch (_: ReaderException) {
            // No readable QR in this frame. The next camera frame is another attempt.
        } finally {
            reader.reset()
            frame.close()
        }
    }

    private fun finishWith(result: Int, data: Intent? = null) {
        if (isFinishing || isDestroyed) return
        setResult(result, data)
        finish()
    }

    override fun onDestroy() {
        super.onDestroy()
        worker.shutdown()
    }

    companion object {
        const val DENIED = RESULT_FIRST_USER
        const val UNAVAILABLE = RESULT_FIRST_USER + 1
        const val CODE = "ticketCode"
    }
}
