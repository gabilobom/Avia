package app.avia.pessoal

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.util.SizeF
import android.view.View
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import es.antonborri.home_widget.HomeWidgetProvider

/** Mesmo endereço lido em widget_da_tela.dart. */
private val NOVO_GASTO: Uri = Uri.parse("avia://gasto")

/** Mesmo limite de contasNoWidget, em resumo_da_tela.dart. */
private const val MAXIMO_DE_LINHAS = 5

// Medidas em dp, do que está em avia_widget.xml.
private const val LARGURA_MINIMA = 100f
private const val LARGURA_COM_VALORES = 220f
private const val ALTURA_MINIMA = 40f
private const val ALTURA_COM_DETALHE = 88f
private const val ALTURA_DA_LINHA = 28f
private const val ALTURA_SEM_LINHAS = 104f

class AviaWidget : HomeWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences,
    ) {
        for (id in appWidgetIds) {
            val vista =
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                    // O próprio Android troca de desenho enquanto se estica.
                    RemoteViews(
                        tamanhos(context).associateWith {
                            montar(context, widgetData, it.width, it.height)
                        },
                    )
                } else {
                    val opcoes = appWidgetManager.getAppWidgetOptions(id)
                    // Com o celular em pé vale a menor largura e a maior altura.
                    montar(
                        context,
                        widgetData,
                        opcoes.getInt(AppWidgetManager.OPTION_APPWIDGET_MIN_WIDTH, 250).toFloat(),
                        opcoes.getInt(AppWidgetManager.OPTION_APPWIDGET_MAX_HEIGHT, 90).toFloat(),
                    )
                }
            appWidgetManager.updateAppWidget(id, vista)
        }
    }

    override fun onAppWidgetOptionsChanged(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetId: Int,
        newOptions: Bundle,
    ) {
        super.onAppWidgetOptionsChanged(context, appWidgetManager, appWidgetId, newOptions)
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.S) {
            onUpdate(context, appWidgetManager, intArrayOf(appWidgetId))
        }
    }

    /** Letra maior no aparelho pede mais espaço para o mesmo desenho. */
    private fun escala(context: Context): Float =
        context.resources.configuration.fontScale.coerceAtLeast(1f)

    /** Um tamanho para cada desenho diferente. O Android aceita até 16. */
    private fun tamanhos(context: Context): List<SizeF> {
        val escala = escala(context)
        val alturas =
            listOf(ALTURA_MINIMA, ALTURA_COM_DETALHE * escala) +
                (1..MAXIMO_DE_LINHAS).map {
                    (ALTURA_SEM_LINHAS + ALTURA_DA_LINHA * it) * escala
                }
        return listOf(LARGURA_MINIMA, LARGURA_COM_VALORES * escala).flatMap { largura ->
            alturas.map { altura -> SizeF(largura, altura) }
        }
    }

    private fun montar(
        context: Context,
        dados: SharedPreferences,
        largura: Float,
        altura: Float,
    ): RemoteViews {
        val escala = escala(context)
        val largo = largura >= LARGURA_COM_VALORES * escala
        val alto = altura >= ALTURA_COM_DETALHE * escala
        // A folga evita perder uma linha por arredondamento.
        val cabem =
            ((altura / escala - ALTURA_SEM_LINHAS) / ALTURA_DA_LINHA + 0.01f)
                .toInt()
                .coerceIn(0, MAXIMO_DE_LINHAS)
        val contas =
            (dados.getString("proximas", null) ?: "")
                .split("\n")
                .filter { it.isNotEmpty() }
                .take(cabem)

        return RemoteViews(context.packageName, R.layout.avia_widget).apply {
            setTextViewText(
                R.id.widget_titulo,
                dados.getString("titulo", null) ?: "Abra o Avia!",
            )
            setTextViewText(R.id.widget_detalhe, dados.getString("detalhe", null) ?: "")
            mostrar(R.id.widget_marca, alto)
            mostrar(R.id.widget_detalhe, alto)
            mostrar(R.id.widget_gasto, largo)
            mostrar(R.id.widget_gasto_curto, !largo)
            mostrar(R.id.widget_proximas, contas.isNotEmpty())

            removeAllViews(R.id.widget_linhas)
            for (conta in contas) {
                val partes = conta.split("\t")
                val linha =
                    RemoteViews(context.packageName, R.layout.avia_widget_linha).apply {
                        setTextViewText(R.id.linha_data, partes[0])
                        setTextViewText(R.id.linha_nome, partes.getOrElse(1) { "" })
                        setTextViewText(R.id.linha_valor, partes.getOrElse(2) { "" })
                        mostrar(R.id.linha_valor, largo)
                    }
                addView(R.id.widget_linhas, linha)
            }

            setOnClickPendingIntent(
                R.id.widget_raiz,
                HomeWidgetLaunchIntent.getActivity(context, MainActivity::class.java),
            )
            val gasto =
                HomeWidgetLaunchIntent.getActivity(context, MainActivity::class.java, NOVO_GASTO)
            setOnClickPendingIntent(R.id.widget_gasto, gasto)
            setOnClickPendingIntent(R.id.widget_gasto_curto, gasto)
        }
    }

    private fun RemoteViews.mostrar(id: Int, visivel: Boolean) =
        setViewVisibility(id, if (visivel) View.VISIBLE else View.GONE)
}
