package com.gaurav.feedback.user_feedback_app

import android.content.ContentValues
import android.net.Uri
import android.os.Build
import android.os.Environment
import android.provider.MediaStore
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.FileInputStream
import java.io.FileOutputStream

class MainActivity : FlutterFragmentActivity() {

    private val channelName = "com.gaurav.feedback/media_store"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "saveFileToDownloads" -> {
                        val sourcePath = call.argument<String>("sourcePath")
                        val fileName = call.argument<String>("fileName")
                        val mimeType = call.argument<String>("mimeType")
                        val subFolder = call.argument<String>("subFolder") ?: "UserFeedbackApp"

                        if (sourcePath.isNullOrBlank() || fileName.isNullOrBlank() || mimeType.isNullOrBlank()) {
                            result.error("INVALID_ARGS", "Missing file arguments.", null)
                            return@setMethodCallHandler
                        }

                        Thread {
                            try {
                                val saved = saveToDownloads(
                                    fileName = fileName,
                                    mimeType = mimeType,
                                    subFolder = subFolder
                                ) { outStream ->
                                    FileInputStream(File(sourcePath)).use { input ->
                                        input.copyTo(outStream)
                                    }
                                }
                                runOnUiThread { result.success(saved) }
                            } catch (e: Exception) {
                                runOnUiThread {
                                    result.error("SAVE_FAILED", e.message ?: "Failed to save file.", null)
                                }
                            }
                        }.start()
                    }

                    "saveBytesToDownloads" -> {
                        val bytes = call.argument<ByteArray>("bytes")
                        val fileName = call.argument<String>("fileName")
                        val mimeType = call.argument<String>("mimeType")
                        val subFolder = call.argument<String>("subFolder") ?: "UserFeedbackApp"

                        if (bytes == null || fileName.isNullOrBlank() || mimeType.isNullOrBlank()) {
                            result.error("INVALID_ARGS", "Missing byte arguments.", null)
                            return@setMethodCallHandler
                        }

                        Thread {
                            try {
                                val saved = saveToDownloads(
                                    fileName = fileName,
                                    mimeType = mimeType,
                                    subFolder = subFolder
                                ) { outStream ->
                                    outStream.write(bytes)
                                    outStream.flush()
                                }
                                runOnUiThread { result.success(saved) }
                            } catch (e: Exception) {
                                runOnUiThread {
                                    result.error("SAVE_FAILED", e.message ?: "Failed to save bytes.", null)
                                }
                            }
                        }.start()
                    }

                    else -> result.notImplemented()
                }
            }
    }

    private fun saveToDownloads(
        fileName: String,
        mimeType: String,
        subFolder: String,
        writeBlock: (java.io.OutputStream) -> Unit
    ): Map<String, String> {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            val relativePath = "${Environment.DIRECTORY_DOWNLOADS}/$subFolder"
            val values = ContentValues().apply {
                put(MediaStore.MediaColumns.DISPLAY_NAME, fileName)
                put(MediaStore.MediaColumns.MIME_TYPE, mimeType)
                put(MediaStore.MediaColumns.RELATIVE_PATH, relativePath)
                put(MediaStore.MediaColumns.IS_PENDING, 1)
            }

            val resolver = applicationContext.contentResolver
            val itemUri: Uri = resolver.insert(MediaStore.Downloads.EXTERNAL_CONTENT_URI, values)
                ?: throw IllegalStateException("MediaStore returned a null URI.")

            try {
                resolver.openOutputStream(itemUri)?.use { out ->
                    writeBlock(out)
                } ?: throw IllegalStateException("Unable to open MediaStore output stream.")

                val publishValues = ContentValues().apply {
                    put(MediaStore.MediaColumns.IS_PENDING, 0)
                }
                resolver.update(itemUri, publishValues, null, null)

                val actualName = resolver.query(
                    itemUri,
                    arrayOf(MediaStore.MediaColumns.DISPLAY_NAME),
                    null,
                    null,
                    null
                )?.use { cursor ->
                    if (cursor.moveToFirst()) cursor.getString(0) else fileName
                } ?: fileName

                return mapOf(
                    "uri" to itemUri.toString(),
                    "displayPath" to "Downloads/$subFolder/$actualName"
                )
            } catch (e: Exception) {
                resolver.delete(itemUri, null, null)
                throw e
            }
        } else {
            @Suppress("DEPRECATION")
            val downloadsDir = Environment.getExternalStoragePublicDirectory(Environment.DIRECTORY_DOWNLOADS)
            val targetDir = File(downloadsDir, subFolder)
            if (!targetDir.exists() && !targetDir.mkdirs()) {
                throw IllegalStateException("Could not create folder: ${targetDir.absolutePath}")
            }
            val destFile = File(targetDir, fileName)
            FileOutputStream(destFile).use { out ->
                writeBlock(out)
            }
            return mapOf(
                "uri" to Uri.fromFile(destFile).toString(),
                "displayPath" to "Downloads/$subFolder/$fileName"
            )
        }
    }
}