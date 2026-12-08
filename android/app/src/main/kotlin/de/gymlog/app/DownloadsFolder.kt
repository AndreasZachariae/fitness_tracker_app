package de.gymlog.app

import android.content.ContentUris
import android.content.ContentValues
import android.content.Context
import android.content.Intent
import android.os.Build
import android.os.Environment
import android.provider.DocumentsContract
import android.provider.MediaStore
import java.io.File

/**
 * Backups and exports straight into Download/GymLog (1.6.1), without a folder dialog and without a
 * storage permission (MediaStore, Android 10+). The files stay when GymLog is uninstalled. Before
 * Android 10 the app's own download folder.
 */
object DownloadsFolder {
    const val CHANNEL = "de.gymlog.app/files"

    /**
     * The system dialog to pick a backup, opened in Download/GymLog (2.1.1). Any type: some providers do not
     * call .json files JSON.
     */
    fun pickIntent(): Intent {
        val intent = Intent(Intent.ACTION_OPEN_DOCUMENT)
            .addCategory(Intent.CATEGORY_OPENABLE)
            .setType("*/*")
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            intent.putExtra(
                DocumentsContract.EXTRA_INITIAL_URI,
                DocumentsContract.buildDocumentUri(
                    "com.android.externalstorage.documents",
                    "primary:${Environment.DIRECTORY_DOWNLOADS}/${ApkDownloads.FOLDER}",
                ),
            )
        }
        return intent
    }

    /**
     * Deletes the app's own files in Download/GymLog whose names start with [prefix], except the [keep] newest
     * (2.1.1: automatic backups). Without a storage permission MediaStore shows only the app's own files, so
     * nothing the user saved by other means is touched; after a reinstall older files are no longer the app's
     * and simply stay.
     */
    fun prune(context: Context, prefix: String, keep: Int) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.Q) {
            val dir = context.getExternalFilesDir(Environment.DIRECTORY_DOWNLOADS) ?: return
            dir.listFiles { f -> f.name.startsWith(prefix) }
                ?.sortedByDescending { it.lastModified() }
                ?.drop(keep)
                ?.forEach { it.delete() }
            return
        }
        val resolver = context.contentResolver
        val collection = MediaStore.Downloads.EXTERNAL_CONTENT_URI
        val ids = mutableListOf<Long>()
        resolver.query(
            collection,
            arrayOf(MediaStore.Downloads._ID),
            "${MediaStore.Downloads.RELATIVE_PATH} = ? AND ${MediaStore.Downloads.DISPLAY_NAME} LIKE ?",
            arrayOf("${Environment.DIRECTORY_DOWNLOADS}/${ApkDownloads.FOLDER}/", "$prefix%"),
            "${MediaStore.Downloads.DATE_ADDED} DESC",
        )?.use { c ->
            while (c.moveToNext()) ids += c.getLong(0)
        }
        for (id in ids.drop(keep)) {
            resolver.delete(ContentUris.withAppendedId(collection, id), null, null)
        }
    }

    /** Saves [bytes] as [name]; returns where it lies, as the user sees it. */
    fun save(context: Context, name: String, mimeType: String, bytes: ByteArray): String {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.Q) {
            val dir = context.getExternalFilesDir(Environment.DIRECTORY_DOWNLOADS)
                ?: throw IllegalStateException("no storage")
            val file = File(dir, name)
            file.writeBytes(bytes)
            return file.absolutePath
        }
        val resolver = context.contentResolver
        val values = ContentValues().apply {
            put(MediaStore.Downloads.DISPLAY_NAME, name)
            put(MediaStore.Downloads.MIME_TYPE, mimeType)
            put(MediaStore.Downloads.RELATIVE_PATH, "${Environment.DIRECTORY_DOWNLOADS}/${ApkDownloads.FOLDER}")
            put(MediaStore.Downloads.IS_PENDING, 1)
        }
        val uri = resolver.insert(MediaStore.Downloads.EXTERNAL_CONTENT_URI, values)
            ?: throw IllegalStateException("insert failed")
        try {
            resolver.openOutputStream(uri)?.use { it.write(bytes) } ?: throw IllegalStateException("no stream")
            resolver.update(uri, ContentValues().apply { put(MediaStore.Downloads.IS_PENDING, 0) }, null, null)
        } catch (e: Exception) {
            resolver.delete(uri, null, null)
            throw e
        }
        // Android may have added " (1)" to the name.
        val saved = resolver.query(uri, arrayOf(MediaStore.Downloads.DISPLAY_NAME), null, null, null)?.use {
            if (it.moveToFirst()) it.getString(0) else null
        } ?: name
        return "${Environment.DIRECTORY_DOWNLOADS}/${ApkDownloads.FOLDER}/$saved"
    }
}
