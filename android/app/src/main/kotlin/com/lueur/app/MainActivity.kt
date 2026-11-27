package com.lueur.app

import android.appwidget.AppWidgetManager
import android.content.ComponentName
import android.os.Build
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    companion object {
        private const val CHANNEL = "com.lueur.app/widgets"
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "syncWidgets" -> {
                        val payload = call.arguments as? String
                        if (payload != null) {
                            MomentumWidgetStorage.savePayload(applicationContext, payload)
                            MomentumWidgetStorage.refreshAllWidgets(applicationContext)
                            result.success(true)
                        } else {
                            result.success(false)
                        }
                    }

                    "pullMutations" -> {
                        val mutations = MomentumWidgetStorage.pullAndClearMutations(applicationContext)
                        result.success(mutations)
                    }

                    "isPinSupported" -> {
                        val supported = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                            AppWidgetManager.getInstance(applicationContext).isRequestPinAppWidgetSupported
                        } else {
                            false
                        }
                        result.success(supported)
                    }

                    "requestPinWidget" -> {
                        val args = call.arguments as? Map<*, *>
                        val typeKey = args?.get("widgetType") as? String ?: "quote"
                        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                            val manager = AppWidgetManager.getInstance(applicationContext)
                            if (manager.isRequestPinAppWidgetSupported) {
                                val providerClass = when (typeKey) {
                                    "habits" -> HabitStreakWidgetProvider::class.java
                                    "progress" -> ProgressWidgetProvider::class.java
                                    "countdown_focus" -> CountdownFocusWidgetProvider::class.java
                                    "social" -> SocialChallengeWidgetProvider::class.java
                                    "photo_why" -> PhotoMotivationWidgetProvider::class.java
                                    else -> QuoteWidgetProvider::class.java
                                }
                                val component = ComponentName(applicationContext, providerClass)
                                val ok = manager.requestPinAppWidget(component, null, null)
                                result.success(ok)
                            } else {
                                result.success(false)
                            }
                        } else {
                            result.success(false)
                        }
                    }

                    else -> result.notImplemented()
                }
            }
    }
}
