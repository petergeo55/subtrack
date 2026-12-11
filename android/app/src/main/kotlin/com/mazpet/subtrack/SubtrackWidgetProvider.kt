package com.mazpet.subtrack

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetProvider

/**
 * Home-screen widget: monthly total + the next renewal line.
 * Data is written by the Flutter side (WidgetSync) through home_widget's
 * shared preferences — no network, updates whenever app data changes.
 */
class SubtrackWidgetProvider : HomeWidgetProvider() {

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences,
    ) {
        for (widgetId in appWidgetIds) {
            val views = RemoteViews(context.packageName, R.layout.subtrack_widget).apply {
                setTextViewText(
                    R.id.widget_title,
                    widgetData.getString("title", "Subtrack"),
                )
                setTextViewText(
                    R.id.widget_total,
                    widgetData.getString("total", "—"),
                )
                setTextViewText(
                    R.id.widget_next,
                    widgetData.getString("next", ""),
                )

                // Tapping the widget opens the app.
                val launch = context.packageManager
                    .getLaunchIntentForPackage(context.packageName)
                if (launch != null) {
                    val pending = PendingIntent.getActivity(
                        context,
                        0,
                        launch,
                        PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
                    )
                    setOnClickPendingIntent(R.id.widget_root, pending)
                }
            }
            appWidgetManager.updateAppWidget(widgetId, views)
        }
    }
}
