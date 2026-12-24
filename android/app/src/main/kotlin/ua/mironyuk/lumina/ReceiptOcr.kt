package ua.mironyuk.lumina

import android.content.Context
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.Matrix
import android.media.ExifInterface
import android.os.Handler
import android.os.Looper
import com.googlecode.tesseract.android.TessBaseAPI
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.util.concurrent.Executors

/**
 * Reads receipt photos on the device with Tesseract: ML Kit has no Cyrillic.
 * The Android side of the `lumina/ocr` channel (iOS uses Apple Vision).
 */
class ReceiptOcr(private val context: Context) : MethodChannel.MethodCallHandler {
    private val main = Handler(Looper.getMainLooper())

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        if (call.method != "recognize") return result.notImplemented()
        val path = call.argument<String>("path")
            ?: return result.error("bad_args", "path is missing", null)

        worker.execute {
            val outcome = runCatching { recognize(path) }
            main.post {
                outcome.fold(
                    { result.success(it) },
                    { result.error("ocr_failed", it.message, null) },
                )
            }
        }
    }

    private fun recognize(path: String): String {
        val image = loadUpright(path) ?: return ""
        val api = TessBaseAPI()
        try {
            check(api.init(installModels().path, LANGUAGES.joinToString("+"))) {
                "Tesseract init failed"
            }
            // One block of rows keeps a name and its price on the same line.
            api.pageSegMode = TessBaseAPI.PageSegMode.PSM_SINGLE_BLOCK
            // Sauvola: a local threshold that copes with shadows on photos.
            api.setVariable("thresholding_method", "2")
            api.setImage(image)
            return api.utF8Text.orEmpty()
        } finally {
            api.recycle()
            image.recycle()
        }
    }

    /** Camera photos are often stored sideways with a rotation tag. */
    private fun loadUpright(path: String): Bitmap? {
        val image = BitmapFactory.decodeFile(path) ?: return null
        val degrees = when (
            ExifInterface(path).getAttributeInt(ExifInterface.TAG_ORIENTATION, 0)
        ) {
            ExifInterface.ORIENTATION_ROTATE_90 -> 90f
            ExifInterface.ORIENTATION_ROTATE_180 -> 180f
            ExifInterface.ORIENTATION_ROTATE_270 -> 270f
            else -> return image
        }
        val rotation = Matrix().apply { postRotate(degrees) }
        return Bitmap.createBitmap(image, 0, 0, image.width, image.height, rotation, true)
            .also { image.recycle() }
    }

    /** Tesseract reads models from files only, so assets are unpacked once. */
    private fun installModels(): File {
        val root = context.noBackupFilesDir
        val folder = File(root, "tessdata").apply { mkdirs() }
        for (language in LANGUAGES) {
            val name = "$language.traineddata"
            val target = File(folder, name)
            if (target.exists()) continue
            // Renamed when complete: an interrupted copy is never used.
            val partial = File(folder, "$name.part")
            context.assets.open("tessdata/$name").use { input ->
                partial.outputStream().use(input::copyTo)
            }
            check(partial.renameTo(target)) { "Cannot install $name" }
        }
        return root
    }

    private companion object {
        val LANGUAGES = listOf("ukr", "rus", "eng")

        // Shared: a recreated activity gets a new instance while the old one
        // may still be unpacking the same model files.
        val worker = Executors.newSingleThreadExecutor()
    }
}
