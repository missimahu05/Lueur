package com.lueur.app

import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.view.View
import android.widget.RemoteViews

class HabitStreakWidgetProvider : AppWidgetProvider() {
    companion object {
        const val ACTION_TOGGLE_HABIT_0 = "com.lueur.app.ACTION_TOGGLE_HABIT_0"
        const val ACTION_TOGGLE_HABIT_1 = "com.lueur.app.ACTION_TOGGLE_HABIT_1"
        const val ACTION_TOGGLE_HABIT_2 = "com.lueur.app.ACTION_TOGGLE_HABIT_2"
    }

    override fun onReceive(context: Context, intent: Intent) {
        super.onReceive(context, intent)
        val index = when (intent.action) {
            ACTION_TOGGLE_HABIT_0 -> 0
            ACTION_TOGGLE_HABIT_1 -> 1
            ACTION_TOGGLE_HABIT_2 -> 2
            else -> -1
        }
        if (index >= 0) {
            val payload = MomentumWidgetStorage.getPayload(context)
            val habits = payload.optJSONArray("habits")
            if (habits != null && index < habits.length()) {
                val h = habits.getJSONObject(index)
                val nextDone = !h.optBoolean("completed", false)
                val currentStreak = h.optInt("streak", 0)
                val nextStreak = if (nextDone) currentStreak + 1 else (currentStreak - 1).coerceAtLeast(0)
                h.put("completed", nextDone)
                h.put("streak", nextStreak)

                var doneCount = 0
                for (i in 0 until habits.length()) {
                    if (habits.getJSONObject(i).optBoolean("completed", false)) doneCount++
                }
                payload.put("habitsCompletedCount", doneCount)

                MomentumWidgetStorage.updatePayloadAndRecordMutation(context, payload) { m ->
                    m.put("habit_states", habits)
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
        val ids = manager.getAppWidgetIds(ComponentName(context, HabitStreakWidgetProvider::class.java))
        for (id in ids) render(context, manager, id)
    }

    private fun render(context: Context, manager: AppWidgetManager, widgetId: Int) {
        val payload = MomentumWidgetStorage.getPayload(context)
        val style = payload.optJSONObject("style") ?: return
        val habits = payload.optJSONArray("habits")

        val views = RemoteViews(context.packageName, R.layout.widget_habits)
        MomentumWidgetStorage.applyCardBackground(views, R.id.widget_bg, style)

        val accent = style.optInt("accentColor", 0xFFD97745.toInt())
        val textPrimary = style.optInt("textPrimary", 0xFFF5F2EC.toInt())
        val textSecondary = style.optInt("textSecondary", 0xFF9BA5B0.toInt())

        views.setTextColor(R.id.habits_header, accent)
        val doneCount = payload.optInt("habitsCompletedCount", 0)
        val totalCount = payload.optInt("habitsTotalCount", habits?.length() ?: 0)
        views.setTextViewText(R.id.habits_counter, "$doneCount/$totalCount")
        views.setTextColor(R.id.habits_counter, textPrimary)

        val rowIds = listOf(R.id.habit_row_0, R.id.habit_row_1, R.id.habit_row_2)
        val iconIds = listOf(R.id.habit_icon_0, R.id.habit_icon_1, R.id.habit_icon_2)
        val titleIds = listOf(R.id.habit_title_0, R.id.habit_title_1, R.id.habit_title_2)
        val streakIds = listOf(R.id.habit_streak_0, R.id.habit_streak_1, R.id.habit_streak_2)
        val actions = listOf(ACTION_TOGGLE_HABIT_0, ACTION_TOGGLE_HABIT_1, ACTION_TOGGLE_HABIT_2)

        for (i in 0..2) {
            if (habits != null && i < habits.length()) {
                val h = habits.getJSONObject(i)
                val done = h.optBoolean("completed", false)
                views.setViewVisibility(rowIds[i], View.VISIBLE)
                views.setImageViewResource(
                    iconIds[i],
                    if (done) R.drawable.ic_widget_check_on else R.drawable.ic_widget_check_off
                )
                views.setTextViewText(titleIds[i], h.optString("title", ""))
                views.setTextColor(titleIds[i], if (done) textSecondary else textPrimary)
                views.setTextViewText(streakIds[i], "${h.optInt("streak", 0)} j")
                views.setTextColor(streakIds[i], accent)
                views.setOnClickPendingIntent(
                    rowIds[i],
                    MomentumWidgetStorage.actionPendingIntent(
                        context,
                        HabitStreakWidgetProvider::class.java,
                        actions[i],
                        200 + i
                    )
                )
            } else {
                views.setViewVisibility(rowIds[i], View.GONE)
            }
        }

        views.setOnClickPendingIntent(
            R.id.habits_header_row,
            MomentumWidgetStorage.openAppPendingIntent(context, 210)
        )

        manager.updateAppWidget(widgetId, views)
    }
}
