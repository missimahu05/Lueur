package com.lueur.app

import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.view.View
import android.widget.RemoteViews

class SocialChallengeWidgetProvider : AppWidgetProvider() {
    companion object {
        const val ACTION_BOOST_SOCIAL = "com.lueur.app.ACTION_BOOST_SOCIAL"
    }

    override fun onReceive(context: Context, intent: Intent) {
        super.onReceive(context, intent)
        if (intent.action == ACTION_BOOST_SOCIAL) {
            val payload = MomentumWidgetStorage.getPayload(context)
            val social = payload.optJSONObject("social") ?: return
            val step = social.optInt("stepBoost", 1000)
            val top3 = social.optJSONArray("top3") ?: return

            for (i in 0 until top3.length()) {
                val item = top3.getJSONObject(i)
                if (item.optBoolean("isUser", false)) {
                    item.put("score", item.optInt("score", 0) + step)
                }
            }
            // Re-sort top3 descending
            val list = (0 until top3.length()).map { top3.getJSONObject(it) }
                .sortedByDescending { it.optInt("score", 0) }
            val sorted = org.json.JSONArray()
            var rank = 1
            list.forEachIndexed { idx, obj ->
                sorted.put(obj)
                if (obj.optBoolean("isUser", false)) rank = idx + 1
            }
            social.put("top3", sorted)
            social.put("userRank", rank)

            MomentumWidgetStorage.updatePayloadAndRecordMutation(context, payload) { m ->
                val prev = m.optInt("social_boost_delta", 0)
                m.put("social_boost_delta", prev + step)
            }
            updateAll(context)
        }
    }

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray
    ) {
        for (id in appWidgetIds) render(context, appWidgetManager, id)
    }

    private fun updateAll(context: Context) {
        val manager = AppWidgetManager.getInstance(context)
        val ids = manager.getAppWidgetIds(
            ComponentName(context, SocialChallengeWidgetProvider::class.java)
        )
        for (id in ids) render(context, manager, id)
    }

    private fun render(context: Context, manager: AppWidgetManager, widgetId: Int) {
        val payload = MomentumWidgetStorage.getPayload(context)
        val style = payload.optJSONObject("style") ?: return
        val social = payload.optJSONObject("social") ?: return

        val views = RemoteViews(context.packageName, R.layout.widget_social)
        MomentumWidgetStorage.applyCardBackground(views, R.id.widget_bg, style)

        val accent = style.optInt("accentColor", 0xFFD97745.toInt())
        val textPrimary = style.optInt("textPrimary", 0xFFF5F2EC.toInt())
        val textSecondary = style.optInt("textSecondary", 0xFF9BA5B0.toInt())

        val title = social.optString("title", "Defi Social")
        val unit = social.optString("unit", "pts")
        val rank = social.optInt("userRank", 1)
        val step = social.optInt("stepBoost", 1000)

        views.setTextViewText(R.id.social_title, title)
        views.setTextColor(R.id.social_title, textPrimary)

        views.setTextViewText(R.id.social_rank, "Rang #$rank")
        views.setTextColor(R.id.social_rank, accent)

        val top3 = social.optJSONArray("top3")
        val lineIds = listOf(R.id.social_line_0, R.id.social_line_1, R.id.social_line_2)
        for (i in 0..2) {
            if (top3 != null && i < top3.length()) {
                val p = top3.getJSONObject(i)
                val isUser = p.optBoolean("isUser", false)
                views.setViewVisibility(lineIds[i], View.VISIBLE)
                views.setTextViewText(
                    lineIds[i],
                    "#${i + 1}  ${p.optString("name")}  -  ${p.optInt("score")} $unit"
                )
                views.setTextColor(lineIds[i], if (isUser) accent else textSecondary)
            } else {
                views.setViewVisibility(lineIds[i], View.GONE)
            }
        }

        views.setTextViewText(R.id.btn_social_boost, "+$step $unit")

        views.setOnClickPendingIntent(
            R.id.social_header_area,
            MomentumWidgetStorage.openAppPendingIntent(context, 500)
        )
        views.setOnClickPendingIntent(
            R.id.btn_social_boost,
            MomentumWidgetStorage.actionPendingIntent(
                context,
                SocialChallengeWidgetProvider::class.java,
                ACTION_BOOST_SOCIAL,
                501
            )
        )

        manager.updateAppWidget(widgetId, views)
    }
}
