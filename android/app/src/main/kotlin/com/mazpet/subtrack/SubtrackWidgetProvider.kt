package com.mazpet.subtrack

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetProvider
import java.time.LocalDate
import org.json.JSONObject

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
        // Missing (locked) or unreadable snapshot: never fall back to legacy
        // preferences, which can contain names and amounts.
        val snapshot = runCatching {
            JSONObject(widgetData.getString("snapshot", null) ?: "{}")
        }.getOrNull()
        val renewals = snapshot?.optJSONObject("renewals")
        val next = renewals?.let { entries ->
            nextWidgetDate(entries.keys(), LocalDate.now())?.let { entries.optString(it) }
        }
        for (widgetId in appWidgetIds) {
            val views = RemoteViews(context.packageName, R.layout.subtrack_widget).apply {
                setTextViewText(
                    R.id.widget_title,
                    snapshot?.optString("title", "Subtrack") ?: "Subtrack",
                )
                setTextViewText(
                    R.id.widget_total,
                    snapshot?.optString("total", "—") ?: "—",
                )
                // A bare dash says nothing to a screen reader.
                setContentDescription(
                    R.id.widget_total,
                    if (snapshot?.has("total") == true) null
                    else context.getString(R.string.widget_hidden),
                )
                setTextViewText(
                    R.id.widget_next,
                    next.orEmpty(),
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
