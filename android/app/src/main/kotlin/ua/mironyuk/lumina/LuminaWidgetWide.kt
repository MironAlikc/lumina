package ua.mironyuk.lumina

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.net.Uri
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import es.antonborri.home_widget.HomeWidgetProvider

/** 4×1: the amount, "spent / limit", days left and a "+" button. */
class LuminaWidgetWide : HomeWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences,
    ) {
        val s = LuminaWidgetData.read(widgetData)
        for (id in appWidgetIds) {
            val views = RemoteViews(context.packageName, R.layout.lw_wide)
            views.setOnClickPendingIntent(
                R.id.lw_root,
                HomeWidgetLaunchIntent.getActivity(context, MainActivity::class.java, Uri.parse("lumina://open")),
            )
            views.setOnClickPendingIntent(
                R.id.lw_add,
                HomeWidgetLaunchIntent.getActivity(context, MainActivity::class.java, Uri.parse("lumina://add")),
            )
            when {
                !s.ready -> {
                    views.setTextViewText(R.id.lw_title, "Lumina")
                    views.setTextViewText(R.id.lw_amount, "—")
                    views.setTextViewText(R.id.lw_side, LuminaWidgetData.openAppLabel(s.lang))
                }
                s.hasLimit -> {
                    views.setTextViewText(R.id.lw_title, LuminaWidgetData.safeTodayLabel(s.lang))
                    views.setTextViewText(R.id.lw_amount, LuminaWidgetData.money(s.safeToday, s.currency))
                    val spent = LuminaWidgetData.money(s.spentMonth, "").trim()
                    val limit = LuminaWidgetData.money(s.limit, s.currency)
                    views.setTextViewText(
                        R.id.lw_side,
                        "$spent / $limit\n${LuminaWidgetData.daysLeftLabel(s.lang, s.daysLeft)}",
                    )
                }
                else -> {
                    views.setTextViewText(R.id.lw_title, LuminaWidgetData.monthSpentLabel(s.lang))
                    views.setTextViewText(R.id.lw_amount, LuminaWidgetData.money(s.spentMonth, s.currency))
                    views.setTextViewText(R.id.lw_side, "")
                }
            }
            appWidgetManager.updateAppWidget(id, views)
        }
    }
}
