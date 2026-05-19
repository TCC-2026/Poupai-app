package com.example.poupai

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.Intent
import android.content.SharedPreferences
import android.net.Uri
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetProvider

class CustomHomeWidget : HomeWidgetProvider() {

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences
    ) {
        for (appWidgetId in appWidgetIds) {
            val views = RemoteViews(context.packageName, R.layout.widget_layout)

            // 1. Recupera o resumo financeiro enviado pelo Flutter via SharedPreferences
            val balanceSummary = widgetData.getString("balance_summary", "Poupai: Tudo certo!")
            views.setTextViewText(R.id.weather_text, balanceSummary)

            // 2. Configura o Deep Link do WhatsApp — número lido do widgetData para permitir
            //    troca para produção sem recompilar (definido via HomeWidgetService.setWhatsappPhone)
            val phoneNumber = widgetData.getString("whatsapp_phone", "") ?: ""
            if (phoneNumber.isNotEmpty()) {
                val whatsappUrl = "https://api.whatsapp.com/send?phone=$phoneNumber"
                val intent = Intent(Intent.ACTION_VIEW).apply {
                    data = Uri.parse(whatsappUrl)
                    flags = Intent.FLAG_ACTIVITY_NEW_TASK
                }

                // 3. PendingIntent com flags de segurança Android 12+ (FLAG_IMMUTABLE)
                val pendingIntent = PendingIntent.getActivity(
                    context,
                    0,
                    intent,
                    PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
                )

                // 4. Atribui o clique ao botão
                views.setOnClickPendingIntent(R.id.whatsapp_button, pendingIntent)
            }

            // 5. Notifica o manager sobre as mudanças
            appWidgetManager.updateAppWidget(appWidgetId, views)
        }
    }
}
