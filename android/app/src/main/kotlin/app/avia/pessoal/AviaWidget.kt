package app.avia.pessoal

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.net.Uri
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import es.antonborri.home_widget.HomeWidgetProvider

/** Mesmo endereço lido em widget_da_tela.dart. */
private val NOVO_GASTO: Uri = Uri.parse("avia://gasto")

class AviaWidget : HomeWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences,
    ) {
        for (id in appWidgetIds) {
            val vista = RemoteViews(context.packageName, R.layout.avia_widget).apply {
                setTextViewText(
                    R.id.widget_titulo,
                    widgetData.getString("titulo", null) ?: "Abra o Avia!",
                )
                setTextViewText(
                    R.id.widget_detalhe,
                    widgetData.getString("detalhe", null) ?: "",
                )
                setOnClickPendingIntent(
                    R.id.widget_raiz,
                    HomeWidgetLaunchIntent.getActivity(context, MainActivity::class.java),
                )
                setOnClickPendingIntent(
                    R.id.widget_gasto,
                    HomeWidgetLaunchIntent.getActivity(
                        context,
                        MainActivity::class.java,
                        NOVO_GASTO,
                    ),
                )
            }
            appWidgetManager.updateAppWidget(id, vista)
        }
    }
}
