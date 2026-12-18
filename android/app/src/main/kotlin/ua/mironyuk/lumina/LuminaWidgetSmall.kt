package ua.mironyuk.lumina

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.net.Uri
import android.view.View
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import es.antonborri.home_widget.HomeWidgetProvider

/** 2×2: "Safe to spend today", the amount, a bar and days left. */
class LuminaWidgetSmall : HomeWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences,
    ) {
        val s = LuminaWidgetData.read(widgetData)
        for (id in appWidgetIds) {
            val views = RemoteViews(context.packageName, R.layout.lw_small)
            views.setOnClickPendingIntent(
                R.id.lw_root,
                HomeWidgetLaunchIntent.getActivity(context, MainActivity::class.java, Uri.parse("lumina://open")),
            )
            when {
                !s.ready -> {
                    views.setTextViewText(R.id.lw_title, "Lumina")
                    views.setTextViewText(R.id.lw_amount, "—")
                    views.setTextViewText(R.id.lw_caption, LuminaWidgetData.openAppLabel(s.lang))
                    views.setViewVisibility(R.id.lw_progress, View.GONE)
                }
                s.hasLimit -> {
                    views.setTextViewText(R.id.lw_title, LuminaWidgetData.safeTodayLabel(s.lang))
                    views.setTextViewText(R.id.lw_amount, LuminaWidgetData.money(s.safeToday, s.currency))
                    views.setTextViewText(R.id.lw_caption, LuminaWidgetData.daysLeftLabel(s.lang, s.daysLeft))
                    views.setViewVisibility(R.id.lw_progress, View.VISIBLE)
                    views.setProgressBar(R.id.lw_progress, 100, s.progress, false)
                }
                else -> {
                    views.setTextViewText(R.id.lw_title, LuminaWidgetData.monthSpentLabel(s.lang))
                    views.setTextViewText(R.id.lw_amount, LuminaWidgetData.money(s.spentMonth, s.currency))
                    views.setTextViewText(R.id.lw_caption, "")
                    views.setViewVisibility(R.id.lw_progress, View.GONE)
                }
            }
            appWidgetManager.updateAppWidget(id, views)
        }
    }
}
