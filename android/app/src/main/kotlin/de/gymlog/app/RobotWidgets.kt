package de.gymlog.app

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.graphics.BitmapFactory
import android.os.Handler
import android.os.Looper
import android.view.View
import android.widget.RemoteViews
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel
import java.io.File

/**
 * Home screen widgets in three sizes (2.0.0). The app renders their pictures in its own style (light and dark) into
 * files/widgets; Android only shows them. They change whenever the app runs; a tap opens the robot tab.
 */
object RobotWidgets {
    const val CHANNEL = "de.gymlog.app/widgets"

    private val providers = mapOf(
        "small" to RobotWidgetSmall::class.java,
        "medium" to RobotWidgetMedium::class.java,
        "large" to RobotWidgetLarge::class.java,
    )

    private fun dir(context: Context) = File(context.filesDir, "widgets")

    fun register(context: Context, messenger: BinaryMessenger) {
        MethodChannel(messenger, CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                // Sizes with at least one widget on the home screen, each with the size of its first widget in dp
                // (portrait: smallest width, largest height; 0 if the launcher does not tell).
                "placed" -> {
                    val manager = AppWidgetManager.getInstance(context)
                    val placed = mutableMapOf<String, List<Int>>()
                    for ((name, cls) in providers) {
                        val ids = manager.getAppWidgetIds(ComponentName(context, cls))
                        if (ids.isEmpty()) continue
                        val options = manager.getAppWidgetOptions(ids.first())
                        placed[name] = listOf(
                            options.getInt(AppWidgetManager.OPTION_APPWIDGET_MIN_WIDTH),
                            options.getInt(AppWidgetManager.OPTION_APPWIDGET_MAX_HEIGHT),
                        )
                    }
                    result.success(placed)
                }
                "update" -> {
                    val images = call.argument<Map<String, ByteArray>>("images") ?: emptyMap()
                    val main = Handler(Looper.getMainLooper())
                    Thread {
                        try {
                            val folder = dir(context).apply { mkdirs() }
                            for ((name, bytes) in images) {
                                // Only our own names: size_light.png / size_dark.png.
                                if (!Regex("[a-z]+_(light|dark)").matches(name)) continue
                                val tmp = File(folder, "$name.tmp")
                                tmp.writeBytes(bytes)
                                tmp.renameTo(File(folder, "$name.png"))
                            }
                            main.post {
                                updateAll(context)
                                result.success(null)
                            }
                        } catch (e: Exception) {
                            main.post { result.error("widgets", e.message, null) }
                        }
                    }.start()
                }
                else -> result.notImplemented()
            }
        }
    }

    private fun updateAll(context: Context) {
        val manager = AppWidgetManager.getInstance(context)
        for ((size, cls) in providers) {
            val ids = manager.getAppWidgetIds(ComponentName(context, cls))
            if (ids.isNotEmpty()) update(context, manager, ids, size)
        }
    }

    fun update(context: Context, manager: AppWidgetManager, ids: IntArray, size: String) {
        val views = RemoteViews(context.packageName, R.layout.robot_widget)
        val folder = dir(context)
        val light = BitmapFactory.decodeFile(File(folder, "${size}_light.png").path)
        val dark = BitmapFactory.decodeFile(File(folder, "${size}_dark.png").path)
        if (light != null && dark != null) {
            // layout-night shows the dark picture, so the widget follows the system theme.
            views.setImageViewBitmap(R.id.widget_light, light)
            views.setImageViewBitmap(R.id.widget_dark, dark)
            views.setViewVisibility(R.id.widget_empty, View.GONE)
        } else {
            views.setViewVisibility(R.id.widget_empty, View.VISIBLE)
        }
        val open = Intent(context, MainActivity::class.java)
            .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP or Intent.FLAG_ACTIVITY_SINGLE_TOP)
            .putExtra(AppIntents.EXTRA_OPEN, "robot")
        views.setOnClickPendingIntent(
            R.id.widget_root,
            PendingIntent.getActivity(
                context,
                REQUEST_OPEN,
                open,
                PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
            ),
        )
        manager.updateAppWidget(ids, views)
    }

    private const val REQUEST_OPEN = 7301
}

abstract class RobotWidgetProvider(private val size: String) : AppWidgetProvider() {
    override fun onUpdate(context: Context, manager: AppWidgetManager, ids: IntArray) {
        RobotWidgets.update(context, manager, ids, size)
    }
}

class RobotWidgetSmall : RobotWidgetProvider("small")

class RobotWidgetMedium : RobotWidgetProvider("medium")

class RobotWidgetLarge : RobotWidgetProvider("large")
