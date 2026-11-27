package com.lueur.app

import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.widget.RemoteViews

class CountdownFocusWidgetProvider : AppWidgetProvider() {
    companion object {
        const val ACTION_TOGGLE_TIMER = "com.lueur.app.ACTION_TOGGLE_TIMER"
        const val ACTION_RESET_TIMER = "com.lueur.app.ACTION_RESET_TIMER"
    }

    override fun onReceive(context: Context, intent: Intent) {
        super.onReceive(context, intent)
        val payload = MomentumWidgetStorage.getPayload(context)
        val pomo = payload.optJSONObject("pomodoro") ?: return

        when (intent.action) {
            ACTION_TOGGLE_TIMER -> {
                val running = pomo.optBoolean("running", false)
                val now = System.currentTimeMillis()
                if (running) {
                    val startedAt = MomentumWidgetStorage.getPomodoroStartedAt(context)
                    val elapsedSec = if (startedAt > 0L) ((now - startedAt) / 1000L).toInt() else 0
                    val remaining = (pomo.optInt("remainingSeconds", 1500) - elapsedSec).coerceAtLeast(0)
                    pomo.put("remainingSeconds", remaining)
                    pomo.put("running", false)
                    MomentumWidgetStorage.setPomodoroStartedAt(context, 0L)
                } else {
                    pomo.put("running", true)
                    MomentumWidgetStorage.setPomodoroStartedAt(context, now)
                }
                MomentumWidgetStorage.updatePayloadAndRecordMutation(context, payload) {}
                updateAll(context)
            }

            ACTION_RESET_TIMER -> {
                val duration = pomo.optInt("durationSeconds", 1500)
                pomo.put("remainingSeconds", duration)
                pomo.put("running", false)
                MomentumWidgetStorage.setPomodoroStartedAt(context, 0L)
                MomentumWidgetStorage.updatePayloadAndRecordMutation(context, payload) {}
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
        val ids = manager.getAppWidgetIds(
            ComponentName(context, CountdownFocusWidgetProvider::class.java)
        )
        for (id in ids) render(context, manager, id)
    }

    private fun render(context: Context, manager: AppWidgetManager, widgetId: Int) {
        val payload = MomentumWidgetStorage.getPayload(context)
        val style = payload.optJSONObject("style") ?: return
        val pomo = payload.optJSONObject("pomodoro")
        val cd = payload.optJSONObject("countdown")

        val views = RemoteViews(context.packageName, R.layout.widget_countdown_focus)
        MomentumWidgetStorage.applyCardBackground(views, R.id.widget_bg, style)

        val accent = style.optInt("accentColor", 0xFFD97745.toInt())
        val textPrimary = style.optInt("textPrimary", 0xFFF5F2EC.toInt())
        val textSecondary = style.optInt("textSecondary", 0xFF9BA5B0.toInt())

        val running = pomo?.optBoolean("running", false) ?: false
        var remaining = pomo?.optInt("remainingSeconds", 1500) ?: 1500
        if (running) {
            val startedAt = MomentumWidgetStorage.getPomodoroStartedAt(context)
            if (startedAt > 0L) {
                val elapsed = ((System.currentTimeMillis() - startedAt) / 1000L).toInt()
                remaining = (remaining - elapsed).coerceAtLeast(0)
            }
        }
        val mins = (remaining / 60).toString().padStart(2, '0')
        val secs = (remaining % 60).toString().padStart(2, '0')

        views.setTextViewText(R.id.focus_header, if (running) "FOCUS ACTIF" else "POMODORO & JALON")
        views.setTextColor(R.id.focus_header, accent)

        views.setTextViewText(R.id.focus_timer_text, "$mins:$secs")
        views.setTextColor(R.id.focus_timer_text, textPrimary)

        val badge = cd?.optString("badge", "J-30") ?: "J-30"
        val cdTitle = cd?.optString("title", "Objectif") ?: "Objectif"
        views.setTextViewText(R.id.focus_countdown_line, "$badge  |  $cdTitle")
        views.setTextColor(R.id.focus_countdown_line, textSecondary)

        views.setImageViewResource(
            R.id.btn_focus_toggle,
            if (running) R.drawable.ic_widget_pause else R.drawable.ic_widget_play
        )

        views.setOnClickPendingIntent(
            R.id.focus_info_area,
            MomentumWidgetStorage.openAppPendingIntent(context, 400)
        )
        views.setOnClickPendingIntent(
            R.id.btn_focus_toggle,
            MomentumWidgetStorage.actionPendingIntent(
                context,
                CountdownFocusWidgetProvider::class.java,
                ACTION_TOGGLE_TIMER,
                401
            )
        )
        views.setOnClickPendingIntent(
            R.id.btn_focus_reset,
            MomentumWidgetStorage.actionPendingIntent(
                context,
                CountdownFocusWidgetProvider::class.java,
                ACTION_RESET_TIMER,
                402
            )
        )

        manager.updateAppWidget(widgetId, views)
    }
}
