package com.workwithafridi.motomileage

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.res.Configuration
import android.os.Bundle
import android.util.Log
import android.view.View
import android.widget.RemoteViews

/** Draws and pushes widget images. Everything comes from [WidgetStore]. */
object WidgetUpdater {
    private const val TAG = "MotoMileageWidgets"

    fun updateAll(context: Context) {
        val manager = AppWidgetManager.getInstance(context)
        for (provider in listOf(ServiceWidgetProvider::class.java, MileageWidgetProvider::class.java)) {
            manager.getAppWidgetIds(ComponentName(context, provider)).forEach { update(context, manager, it) }
        }
    }

    fun update(context: Context, manager: AppWidgetManager, id: Int) {
        try {
            val info = manager.getAppWidgetInfo(id) ?: return
            val isService = info.provider.className == ServiceWidgetProvider::class.java.name
            val (width, height) = size(context, manager, id, if (isService) 250f else 150f)
            val data = WidgetStore.load(context)
            val palette = data?.palette(context) ?: Palette.from(null, isNight(context))
            val hasBike = data?.text("bike") != null
            val appName = context.getString(R.string.app_name)

            val description: String
            val bitmap = when {
                data == null || !hasBike -> {
                    val body = data?.text("empty") ?: context.getString(R.string.widget_open_app)
                    description = "$appName. $body"
                    WidgetRenderer.message(context, palette, appName, body, width, height)
                }
                isService -> {
                    description = (listOf(data.text("bike"), data.text("odometer")) +
                        data.services.map { "${it.title}, ${it.detail}" } +
                        listOf(data.text("noServices").takeIf { data.services.isEmpty() }))
                        .filterNotNull().joinToString(". ")
                    WidgetRenderer.service(context, palette, data, width, height)
                }
                else -> {
                    val average = data.text("average")
                    description = listOfNotNull(
                        data.text("averageLabel"),
                        average?.let { "$it ${data.text("mileageUnit")}" } ?: data.text("noAverage"),
                        data.text("range"),
                    ).joinToString(". ")
                    WidgetRenderer.mileage(context, palette, data, width, height)
                }
            }
            val views = RemoteViews(context.packageName, R.layout.widget_image)
            views.setImageViewBitmap(R.id.widget_image, bitmap)
            views.setContentDescription(R.id.widget_image, description)
            views.setOnClickPendingIntent(R.id.widget_image, open(context, Intent.ACTION_MAIN))
            val button = isService && hasBike
            views.setViewVisibility(R.id.widget_log_fuel, if (button) View.VISIBLE else View.GONE)
            if (button) {
                views.setContentDescription(R.id.widget_log_fuel, data?.text("logFuel"))
                views.setOnClickPendingIntent(R.id.widget_log_fuel, open(context, MainActivity.ACTION_LOG_FUEL))
            }
            manager.updateAppWidget(id, views)
        } catch (error: Exception) {
            Log.e(TAG, "Could not update widget $id", error)
        }
    }

    private fun size(context: Context, manager: AppWidgetManager, id: Int, fallback: Float): Pair<Float, Float> {
        val options = manager.getAppWidgetOptions(id)
        val landscape = context.resources.configuration.orientation == Configuration.ORIENTATION_LANDSCAPE
        val width = options.getInt(
            if (landscape) AppWidgetManager.OPTION_APPWIDGET_MAX_WIDTH else AppWidgetManager.OPTION_APPWIDGET_MIN_WIDTH, 0,
        )
        val height = options.getInt(
            if (landscape) AppWidgetManager.OPTION_APPWIDGET_MIN_HEIGHT else AppWidgetManager.OPTION_APPWIDGET_MAX_HEIGHT, 0,
        )
        return if (width > 0 && height > 0) Pair(width.toFloat(), height.toFloat()) else Pair(fallback, 150f)
    }

    private fun open(context: Context, action: String): PendingIntent = PendingIntent.getActivity(
        context, 0,
        Intent(context, MainActivity::class.java).setAction(action).addFlags(
            Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP or Intent.FLAG_ACTIVITY_SINGLE_TOP,
        ),
        PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
    )
}

abstract class BaseWidgetProvider : AppWidgetProvider() {
    override fun onUpdate(context: Context, manager: AppWidgetManager, ids: IntArray) {
        ids.forEach { WidgetUpdater.update(context, manager, it) }
    }

    override fun onAppWidgetOptionsChanged(context: Context, manager: AppWidgetManager, id: Int, options: Bundle) {
        WidgetUpdater.update(context, manager, id)
    }
}

/** The next services of the active bike, with a fuel button. */
class ServiceWidgetProvider : BaseWidgetProvider()

/** Average mileage and range of the active bike. */
class MileageWidgetProvider : BaseWidgetProvider()
