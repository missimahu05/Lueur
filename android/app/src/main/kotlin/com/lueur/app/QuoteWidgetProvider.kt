package com.lueur.app

import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.view.View
import android.widget.RemoteViews

class QuoteWidgetProvider : AppWidgetProvider() {
    companion object {
        const val ACTION_NEXT_QUOTE = "com.lueur.app.ACTION_NEXT_QUOTE"
        const val ACTION_TOGGLE_FAV = "com.lueur.app.ACTION_TOGGLE_FAV"
    }

    override fun onReceive(context: Context, intent: Intent) {
        super.onReceive(context, intent)
        when (intent.action) {
            ACTION_NEXT_QUOTE -> {
                val payload = MomentumWidgetStorage.getPayload(context)
                val quotes = payload.optJSONArray("quotes")
                if (quotes != null && quotes.length() > 0) {
                    val nextIdx = (payload.optInt("currentQuoteIndex", 0) + 1) % quotes.length()
                    payload.put("currentQuoteIndex", nextIdx)
                    MomentumWidgetStorage.updatePayloadAndRecordMutation(context, payload) { m ->
                        m.put("quote_index", nextIdx)
                    }
                    updateAll(context)
                }
            }

            ACTION_TOGGLE_FAV -> {
                val payload = MomentumWidgetStorage.getPayload(context)
                val quotes = payload.optJSONArray("quotes")
                if (quotes != null && quotes.length() > 0) {
                    val idx = payload.optInt("currentQuoteIndex", 0) % quotes.length()
                    val q = quotes.getJSONObject(idx)
                    val nextFav = !q.optBoolean("isFavorite", false)
                    q.put("isFavorite", nextFav)
                    MomentumWidgetStorage.updatePayloadAndRecordMutation(context, payload) { m ->
                        m.put("quote_fav_toggled_id", q.optString("id"))
                        m.put("quote_fav_toggled_val", nextFav)
                    }
                    updateAll(context)
                }
            }
        }
    }

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray
    ) {
        for (id in appWidgetIds) {
            render(context, appWidgetManager, id)
        }
    }

    private fun updateAll(context: Context) {
        val manager = AppWidgetManager.getInstance(context)
        val ids = manager.getAppWidgetIds(ComponentName(context, QuoteWidgetProvider::class.java))
        for (id in ids) render(context, manager, id)
    }

    private fun render(context: Context, manager: AppWidgetManager, widgetId: Int) {
        val payload = MomentumWidgetStorage.getPayload(context)
        val style = payload.optJSONObject("style") ?: return
        val ctxObj = payload.optJSONObject("context")
        val quotes = payload.optJSONArray("quotes")

        val views = RemoteViews(context.packageName, R.layout.widget_quote)
        MomentumWidgetStorage.applyCardBackground(views, R.id.widget_bg, style)

        val accent = style.optInt("accentColor", 0xFFD97745.toInt())
        val textPrimary = style.optInt("textPrimary", 0xFFF5F2EC.toInt())
        val textSecondary = style.optInt("textSecondary", 0xFF9BA5B0.toInt())
        val smart = style.optBoolean("smartContextual", true)
        val showAuthor = style.optBoolean("showAuthor", true)
        val capsuleExcerpt = ctxObj?.optString("capsuleExcerpt", "") ?: ""

        val header = MomentumWidgetStorage.contextualSlotHeader(smart, capsuleExcerpt)
        views.setTextViewText(R.id.quote_header, header)
        views.setTextColor(R.id.quote_header, accent)

        if (quotes != null && quotes.length() > 0) {
            val idx = payload.optInt("currentQuoteIndex", 0) % quotes.length()
            val q = quotes.getJSONObject(idx)
            val isFav = q.optBoolean("isFavorite", false)

            views.setTextViewText(R.id.quote_text, q.optString("text", ""))
            views.setTextColor(R.id.quote_text, textPrimary)

            views.setTextViewText(R.id.quote_author, q.optString("author", "Lueur"))
            views.setTextColor(R.id.quote_author, textSecondary)
            views.setViewVisibility(R.id.quote_author, if (showAuthor) View.VISIBLE else View.GONE)

            views.setImageViewResource(
                R.id.btn_quote_fav,
                if (isFav) R.drawable.ic_widget_heart_on else R.drawable.ic_widget_heart_off
            )
        }

        views.setOnClickPendingIntent(
            R.id.quote_body_container,
            MomentumWidgetStorage.openAppPendingIntent(context, 100)
        )
        views.setOnClickPendingIntent(
            R.id.btn_quote_next,
            MomentumWidgetStorage.actionPendingIntent(context, QuoteWidgetProvider::class.java, ACTION_NEXT_QUOTE, 101)
        )
        views.setOnClickPendingIntent(
            R.id.btn_quote_fav,
            MomentumWidgetStorage.actionPendingIntent(context, QuoteWidgetProvider::class.java, ACTION_TOGGLE_FAV, 102)
        )

        manager.updateAppWidget(widgetId, views)
    }
}
