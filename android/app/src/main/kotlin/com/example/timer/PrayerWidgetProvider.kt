package com.example.timer

import android.appwidget.AppWidgetManager
import android.content.Context
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetProvider

class PrayerWidgetProvider : HomeWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: android.content.SharedPreferences
    ) {
        for (id in appWidgetIds) {
            try {
                val views = RemoteViews(context.packageName, R.layout.prayer_widget_layout).apply {
                    setTextViewText(
                        R.id.tv_current_prayer,
                        widgetData.getString("current_prayer", "\u2014") ?: "\u2014"
                    )
                    setTextViewText(
                        R.id.tv_time_left,
                        widgetData.getString("time_left", "Open app to load") ?: "Open app to load"
                    )
                    setTextViewText(
                        R.id.tv_next_prayer,
                        widgetData.getString("next_prayer", "\u2014") ?: "\u2014"
                    )
                }
                appWidgetManager.updateAppWidget(id, views)
            } catch (e: Exception) {
                e.printStackTrace()
            }
        }
    }
}