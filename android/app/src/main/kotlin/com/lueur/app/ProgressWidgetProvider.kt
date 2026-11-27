package com.lueur.app

import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.widget.RemoteViews
import kotlin.math.roundToInt

class ProgressWidgetProvider : AppWidgetProvider() {
    companion object {
        const val ACTION_INCREMENT_GOAL = "com.lueur.app.ACTION_INCREMENT_GOAL"
        const val ACTION_CYCLE_GOAL = "com.lueur.app.ACTION_CYCLE_GOAL"
    }

    override fun onReceive(context: Context, intent: Intent) {
        super.onReceive(context, intent)
        val payload = MomentumWidgetStorage.getPayload(context)
        val goals = payload.optJSONArray("goals") ?: return
        if (goals.length() == 0) return

        var idx = payload.optInt("activeGoalIndex", 0) % goals.length()
        when (intent.action) {
            ACTION_INCREMENT_GOAL -> {
                val g = goals.getJSONObject(idx)
                val step = g.optDouble("step", 1.0)
                val target = g.optDouble("target", 10.0)
                val nextVal = (g.optDouble("current", 0.0) + step).coerceAtMost(target * 2.0)
                g.put("current", nextVal)
                val percent = if (target <= 0) 0 else ((nextVal / target) * 100.0).roundToInt().coerceIn(0, 100)
                g.put("percent", percent)
                payload.put("activeGoal", g)
                MomentumWidgetStorage.updatePayloadAndRecordMutation(context, payload) { m ->
                    m.put("active_goal_id", g.optString("id"))
                    m.put("active_goal_current", nextVal)
                }
                updateAll(context)
            }

            ACTION_CYCLE_GOAL -> {
                idx = (idx + 1) % goals.length()
                val g = goals.getJSONObject(idx)
                val current = g.optDouble("current", 0.0)
                val target = g.optDouble("target", 10.0)
                val percent = if (target <= 0) 0 else ((current / target) * 100.0).roundToInt().coerceIn(0, 100)
                g.put("percent", percent)
                payload.put("activeGoalIndex", idx)
                payload.put("activeGoal", g)
                MomentumWidgetStorage.updatePayloadAndRecordMutation(context, payload) { m ->
                    m.put("active_goal_id", g.optString("id"))
                    m.put("active_goal_current", current)
                }
                updateAll(context)
            }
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
        val ids = manager.getAppWidgetIds(ComponentName(context, ProgressWidgetProvider::class.java))
        for (id in ids) render(context, manager, id)
    }

    private fun formatNum(v: Double): String =
        if (v == v.toInt().toDouble()) v.toInt().toString() else String.format("%.1f", v)

    private fun render(context: Context, manager: AppWidgetManager, widgetId: Int) {
        val payload = MomentumWidgetStorage.getPayload(context)
        val style = payload.optJSONObject("style") ?: return
        val goal = payload.optJSONObject("activeGoal") ?: return

        val views = RemoteViews(context.packageName, R.layout.widget_progress)
        MomentumWidgetStorage.applyCardBackground(views, R.id.widget_bg, style)

        val accent = style.optInt("accentColor", 0xFFD97745.toInt())
        val textPrimary = style.optInt("textPrimary", 0xFFF5F2EC.toInt())
        val textSecondary = style.optInt("textSecondary", 0xFF9BA5B0.toInt())

        val current = goal.optDouble("current", 0.0)
        val target = goal.optDouble("target", 10.0)
        val step = goal.optDouble("step", 1.0)
        val unit = goal.optString("unit", "")
        val percent = if (target <= 0) 0 else ((current / target) * 100.0).roundToInt().coerceIn(0, 100)

        views.setTextViewText(R.id.progress_title, goal.optString("title", "Objectif"))
        views.setTextColor(R.id.progress_title, textPrimary)

        views.setTextViewText(R.id.progress_percent, "$percent %")
        views.setTextColor(R.id.progress_percent, accent)

        views.setTextViewText(
            R.id.progress_detail,
            "${formatNum(current)} / ${formatNum(target)} $unit"
        )
        views.setTextColor(R.id.progress_detail, textSecondary)
        views.setProgressBar(R.id.progress_bar, 100, percent, false)

        views.setTextViewText(R.id.btn_progress_add, "+${formatNum(step)}")

        views.setOnClickPendingIntent(
            R.id.progress_header_area,
            MomentumWidgetStorage.openAppPendingIntent(context, 300)
        )
        views.setOnClickPendingIntent(
            R.id.btn_progress_add,
            MomentumWidgetStorage.actionPendingIntent(
                context,
                ProgressWidgetProvider::class.java,
                ACTION_INCREMENT_GOAL,
                301
            )
        )
        views.setOnClickPendingIntent(
            R.id.btn_progress_cycle,
            MomentumWidgetStorage.actionPendingIntent(
                context,
                ProgressWidgetProvider::class.java,
                ACTION_CYCLE_GOAL,
                302
            )
        )

        manager.updateAppWidget(widgetId, views)
    }
}
