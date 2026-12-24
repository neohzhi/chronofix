package com.chronofix.app

import android.media.MediaScannerConnection
import android.os.Environment
import android.os.Handler
import android.os.Looper
import androidx.exifinterface.media.ExifInterface
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.util.concurrent.Executors

class MainActivity : FlutterActivity() {
    // EXIF rewrites the whole file, so it must stay off the UI thread.
    private val io = Executors.newSingleThreadExecutor()
    private val main = Handler(Looper.getMainLooper())

    private val dateTags = listOf(
        ExifInterface.TAG_DATETIME,
        ExifInterface.TAG_DATETIME_ORIGINAL,
        ExifInterface.TAG_DATETIME_DIGITIZED,
        ExifInterface.TAG_OFFSET_TIME,
        ExifInterface.TAG_OFFSET_TIME_ORIGINAL,
        ExifInterface.TAG_OFFSET_TIME_DIGITIZED,
    )

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "chronofix/media")
            .setMethodCallHandler(::handle)
    }

    private fun handle(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "storageRoot" -> result.success(Environment.getExternalStorageDirectory().path)
            "indexFile" -> {
                val path = call.argument<String>("path")!!
                MediaScannerConnection.scanFile(applicationContext, arrayOf(path), null) { _, uri ->
                    runOnUiThread {
                        if (uri != null) result.success(null)
                        else result.error("index", "Not added to the media library", null)
                    }
                }
            }
            "scanFiles" -> {
                val paths = call.argument<List<String>>("paths").orEmpty()
                MediaScannerConnection.scanFile(applicationContext, paths.toTypedArray(), null, null)
                result.success(null)
            }
            "readExif" -> background(result) {
                val exif = ExifInterface(call.argument<String>("path")!!)
                dateTags.associateWith { exif.getAttribute(it) }
            }
            "writeExif" -> background(result) {
                val exif = ExifInterface(call.argument<String>("path")!!)
                call.argument<Map<String, String?>>("tags")!!.forEach { (tag, value) ->
                    require(tag in dateTags) { "Unexpected tag $tag" }
                    exif.setAttribute(tag, value)
                }
                exif.saveAttributes()
                null
            }
            else -> result.notImplemented()
        }
    }

    private fun background(result: MethodChannel.Result, work: () -> Any?) {
        io.execute {
            try {
                val value = work()
                main.post { result.success(value) }
            } catch (e: Exception) {
                main.post { result.error("exif_failed", e.message, null) }
            }
        }
    }

    override fun onDestroy() {
        io.shutdown()
        super.onDestroy()
    }
}
