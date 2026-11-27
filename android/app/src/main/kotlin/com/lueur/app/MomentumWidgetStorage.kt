package com.lueur.app

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.Canvas
import android.graphics.Color
import android.graphics.Paint
import android.graphics.PorterDuff
import android.graphics.PorterDuffXfermode
import android.graphics.Rect
import android.graphics.RectF
import android.widget.RemoteViews
import org.json.JSONArray
import org.json.JSONObject
import java.io.File
import java.util.Calendar
import kotlin.math.roundToInt

object MomentumWidgetStorage {
    private const val PREFS_NAME = "lueur_widget_prefs"
    private const val KEY_PAYLOAD = "payload_json"
    private const val KEY_MUTATIONS = "mutations_json"
    private const val KEY_POMODORO_STARTED_AT = "pomodoro_started_at"

    private fun prefs(context: Context) =
        context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)

    fun savePayload(context: Context, payloadJson: String) {
        prefs(context).edit()
            .putString(KEY_PAYLOAD, payloadJson)
            .remove(KEY_MUTATIONS)
            .apply()
    }

    fun getPayload(context: Context): JSONObject {
        val raw = prefs(context).getString(KEY_PAYLOAD, null)
        return try {
            if (raw.isNullOrEmpty()) defaultPayload() else JSONObject(raw)
        } catch (_: Exception) {
            defaultPayload()
        }
    }

    fun updatePayloadAndRecordMutation(
        context: Context,
        payload: JSONObject,
        mutationUpdater: (JSONObject) -> Unit
    ) {
        val mutations = getMutations(context)
        mutationUpdater(mutations)
        prefs(context).edit()
            .putString(KEY_PAYLOAD, payload.toString())
            .putString(KEY_MUTATIONS, mutations.toString())
            .apply()
    }

    fun getMutations(context: Context): JSONObject {
        val raw = prefs(context).getString(KEY_MUTATIONS, null)
        return try {
            if (raw.isNullOrEmpty()) JSONObject() else JSONObject(raw)
        } catch (_: Exception) {
            JSONObject()
        }
    }

    fun pullAndClearMutations(context: Context): String {
        val raw = prefs(context).getString(KEY_MUTATIONS, "") ?: ""
        if (raw.isNotEmpty()) {
            prefs(context).edit().remove(KEY_MUTATIONS).apply()
        }
        return raw
    }

    fun getPomodoroStartedAt(context: Context): Long =
        prefs(context).getLong(KEY_POMODORO_STARTED_AT, 0L)

    fun setPomodoroStartedAt(context: Context, ts: Long) {
        prefs(context).edit().putLong(KEY_POMODORO_STARTED_AT, ts).apply()
    }

    fun refreshAllWidgets(context: Context) {
        val providers = listOf(
            QuoteWidgetProvider::class.java,
            HabitStreakWidgetProvider::class.java,
            ProgressWidgetProvider::class.java,
            CountdownFocusWidgetProvider::class.java,
            SocialChallengeWidgetProvider::class.java,
            PhotoMotivationWidgetProvider::class.java,
        )
        val manager = AppWidgetManager.getInstance(context)
        for (provider in providers) {
            val ids = manager.getAppWidgetIds(ComponentName(context, provider))
            if (ids.isNotEmpty()) {
                val intent = Intent(context, provider).apply {
                    action = AppWidgetManager.ACTION_APPWIDGET_UPDATE
                    putExtra(AppWidgetManager.EXTRA_APPWIDGET_IDS, ids)
                }
                context.sendBroadcast(intent)
            }
        }
    }

    fun openAppPendingIntent(context: Context, requestCode: Int): PendingIntent {
        val intent = Intent(context, MainActivity::class.java).apply {
            flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
        }
        return PendingIntent.getActivity(
            context,
            requestCode,
            intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )
    }

    fun actionPendingIntent(
        context: Context,
        providerClass: Class<*>,
        action: String,
        requestCode: Int
    ): PendingIntent {
        val intent = Intent(context, providerClass).apply {
            this.action = action
        }
        return PendingIntent.getBroadcast(
            context,
            requestCode,
            intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )
    }

    fun applyCardBackground(
        views: RemoteViews,
        bgImageViewId: Int,
        styleObj: JSONObject
    ) {
        val bgColor = styleObj.optInt("bgColor", 0xFFF6F2EB.toInt())
        val borderColor = styleObj.optInt("surfaceColor", 0xFFEBE4D7.toInt())
        val opacity = styleObj.optDouble("opacity", 0.98).coerceIn(0.55, 1.0)
        val radiusDp = styleObj.optDouble("cornerRadius", 22.0).toFloat()

        val width = 560
        val height = 280
        val bmp = Bitmap.createBitmap(width, height, Bitmap.Config.ARGB_8888)
        val canvas = Canvas(bmp)

        val alpha = (opacity * 255.0).roundToInt().coerceIn(130, 255)
        val fillColor = Color.argb(
            alpha,
            Color.red(bgColor),
            Color.green(bgColor),
            Color.blue(bgColor)
        )

        val radiusPx = (radiusDp * 2.2f).coerceIn(14f, 68f)
        val rect = RectF(2f, 2f, width - 2f, height - 2f)

        val fillPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            color = fillColor
            this.style = Paint.Style.FILL
        }
        canvas.drawRoundRect(rect, radiusPx, radiusPx, fillPaint)

        val borderPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            color = Color.argb(
                75,
                Color.red(borderColor),
                Color.green(borderColor),
                Color.blue(borderColor)
            )
            this.style = Paint.Style.STROKE
            strokeWidth = 2f
        }
        canvas.drawRoundRect(rect, radiusPx, radiusPx, borderPaint)

        views.setImageViewBitmap(bgImageViewId, bmp)
    }

    fun createPhotoScrimBitmap(
        photoPath: String,
        fallbackColor: Int,
        scrimOpacity: Double,
        cornerRadiusDp: Float
    ): Bitmap {
        val width = 560
        val height = 320
        val output = Bitmap.createBitmap(width, height, Bitmap.Config.ARGB_8888)
        val canvas = Canvas(output)
        val radiusPx = (cornerRadiusDp * 2.2f).coerceIn(12f, 64f)
        val rect = RectF(0f, 0f, width.toFloat(), height.toFloat())

        val maskPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply { color = Color.WHITE }
        canvas.drawRoundRect(rect, radiusPx, radiusPx, maskPaint)

        val contentPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            xfermode = PorterDuffXfermode(PorterDuff.Mode.SRC_IN)
        }

        val file = if (photoPath.isNotEmpty()) File(photoPath) else null
        if (file != null && file.exists()) {
            val opts = BitmapFactory.Options().apply { inSampleSize = 2 }
            val decoded = BitmapFactory.decodeFile(file.absolutePath, opts)
            if (decoded != null) {
                val srcRatio = decoded.width.toFloat() / decoded.height.toFloat()
                val dstRatio = width.toFloat() / height.toFloat()
                val srcRect = if (srcRatio > dstRatio) {
                    val cropW = (decoded.height * dstRatio).toInt()
                    val left = (decoded.width - cropW) / 2
                    Rect(left, 0, left + cropW, decoded.height)
                } else {
                    val cropH = (decoded.width / dstRatio).toInt()
                    val top = (decoded.height - cropH) / 2
                    Rect(0, top, decoded.width, top + cropH)
                }
                canvas.drawBitmap(decoded, srcRect, Rect(0, 0, width, height), contentPaint)
                decoded.recycle()
            } else {
                contentPaint.color = fallbackColor
                canvas.drawRect(rect, contentPaint)
            }
        } else {
            contentPaint.color = fallbackColor
            canvas.drawRect(rect, contentPaint)
        }

        val scrimAlpha = (scrimOpacity.coerceIn(0.25, 0.85) * 255).roundToInt()
        val scrimPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            xfermode = PorterDuffXfermode(PorterDuff.Mode.SRC_ATOP)
            color = Color.argb(scrimAlpha, 12, 16, 20)
        }
        canvas.drawRect(rect, scrimPaint)
        return output
    }

    fun contextualSlotHeader(smartEnabled: Boolean, capsuleExcerpt: String): String {
        if (!smartEnabled) return "CITATION DU JOUR"
        val hour = Calendar.getInstance().get(Calendar.HOUR_OF_DAY)
        return when {
            hour in 5..11 -> "MATIN · ROUTINE"
            hour in 12..17 -> "APRÈS-MIDI · FOCUS"
            capsuleExcerpt.isNotEmpty() -> "SOIR · CAPSULE"
            else -> "SOIR · GRATITUDE"
        }
    }

    private fun defaultPayload(): JSONObject {
        val style = JSONObject().apply {
            put("bgColor", 0xFFF6F2EB.toInt())
            put("surfaceColor", 0xFFEBE4D7.toInt())
            put("accentColor", 0xFFC2592B.toInt())
            put("textPrimary", 0xFF191714.toInt())
            put("textSecondary", 0xFF615B52.toInt())
            put("opacity", 0.98)
            put("cornerRadius", 22.0)
            put("smartContextual", true)
            put("showAuthor", true)
            put("photoPath", "")
            put("photoMantra", "Chaque effort silencieux façonne la personne que je deviens.")
            put("photoScrimOpacity", 0.48)
        }
        val quotes = JSONArray().apply {
            put(JSONObject().apply {
                put("id", "q1")
                put("text", "La clarté ne naît pas d’une attente parfaite, mais du premier pas posé dans le calme.")
                put("author", "Sénèque")
                put("pillar", "Mental")
                put("isFavorite", false)
            })
        }
        val habits = JSONArray().apply {
            put(JSONObject().apply {
                put("id", "h1"); put("title", "Boire 500 ml d’eau"); put("streak", 12); put("completed", true)
            })
            put(JSONObject().apply {
                put("id", "h2"); put("title", "Lire 20 pages"); put("streak", 8); put("completed", false)
            })
            put(JSONObject().apply {
                put("id", "h3"); put("title", "10 min de respiration"); put("streak", 6); put("completed", false)
            })
        }
        val goal = JSONObject().apply {
            put("id", "g1"); put("title", "Hydratation"); put("unit", "L")
            put("current", 1.5); put("target", 2.5); put("step", 0.25); put("percent", 60)
        }
        return JSONObject().apply {
            put("style", style)
            put("quotes", quotes)
            put("currentQuoteIndex", 0)
            put("habits", habits)
            put("habitsCompletedCount", 1)
            put("habitsTotalCount", 3)
            put("activeGoal", goal)
            put("goals", JSONArray().put(goal))
            put("activeGoalIndex", 0)
            put("countdown", JSONObject().apply {
                put("title", "Semi-marathon d’automne")
                put("badge", "J-42")
                put("subtitle", "42 jours restants")
            })
            put("pomodoro", JSONObject().apply {
                put("formatted", "25:00")
                put("remainingSeconds", 1500)
                put("durationSeconds", 1500)
                put("running", false)
                put("sessions", 2)
            })
            put("social", JSONObject().apply {
                put("title", "Marche de la semaine")
                put("unit", "pas")
                put("target", 50000)
                put("stepBoost", 1000)
                put("userRank", 2)
                put("top3", JSONArray().apply {
                    put(JSONObject().apply { put("name", "Amina"); put("score", 38900); put("isUser", false) })
                    put(JSONObject().apply { put("name", "Vous"); put("score", 34200); put("isUser", true) })
                    put(JSONObject().apply { put("name", "Lucas"); put("score", 31400); put("isUser", false) })
                })
            })
            put("context", JSONObject().apply {
                put("moodLabel", "Déterminé")
                put("headline", "Lueur du jour")
                put("subtext", "Avancez sur votre priorité.")
                put("capsuleExcerpt", "")
            })
        }
    }
}
