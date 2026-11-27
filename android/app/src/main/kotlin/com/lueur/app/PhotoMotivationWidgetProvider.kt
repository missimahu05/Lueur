package com.lueur.app

import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.Context
import android.graphics.Color
import android.widget.RemoteViews

class PhotoMotivationWidgetProvider : AppWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray
    ) {
        for (id in appWidgetIds) render(context, appWidgetManager, id)
    }

    private fun render(context: Context, manager: AppWidgetManager, widgetId: Int) {
        val payload = MomentumWidgetStorage.getPayload(context)
        val style = payload.optJSONObject("style") ?: return

        val views = RemoteViews(context.packageName, R.layout.widget_photo_why)
        val photoPath = style.optString("photoPath", "")
        val bgColor = style.optInt("bgColor", 0xFF14181D.toInt())
        val accent = style.optInt("accentColor", 0xFFD97745.toInt())
        val scrim = style.optDouble("photoScrimOpacity", 0.52)
        val radius = style.optDouble("cornerRadius", 18.0).toFloat()
        val mantra = style.optString(
            "photoMantra",
            "Chaque effort silencieux construit la personne que je deviens."
        )

        val bmp = MomentumWidgetStorage.createPhotoScrimBitmap(
            photoPath = photoPath,
            fallbackColor = bgColor,
            scrimOpacity = scrim,
            cornerRadiusDp = radius
        )
        views.setImageViewBitmap(R.id.photo_bg, bmp)
        views.setTextColor(R.id.photo_label, accent)
        views.setTextViewText(R.id.photo_mantra, mantra)
        views.setTextColor(R.id.photo_mantra, Color.WHITE)

        views.setOnClickPendingIntent(
            R.id.photo_root,
            MomentumWidgetStorage.openAppPendingIntent(context, 600)
        )

        manager.updateAppWidget(widgetId, views)
    }
}
