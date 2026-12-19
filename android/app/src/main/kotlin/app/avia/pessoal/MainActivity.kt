package app.avia.pessoal

import android.content.ActivityNotFoundException
import android.app.NotificationManager
import android.content.Intent
import android.net.Uri
import android.os.Bundle
import android.os.PowerManager
import android.provider.Settings
import android.view.WindowManager
import com.tom_roush.pdfbox.android.PDFBoxResourceLoader
import com.tom_roush.pdfbox.pdmodel.PDDocument
import com.tom_roush.pdfbox.pdmodel.encryption.InvalidPasswordException
import com.tom_roush.pdfbox.text.PDFTextStripper
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import kotlin.concurrent.thread

private const val MAXIMO_DE_PAGINAS = 10

class MainActivity : FlutterFragmentActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        // Reabrir pelos apps recentes repete o toque antigo no "+ Gasto".
        val doHistorico = intent.flags and Intent.FLAG_ACTIVITY_LAUNCHED_FROM_HISTORY != 0
        if (intent.data?.scheme == "avia" && (doHistorico || savedInstanceState != null)) {
            intent = Intent(this, MainActivity::class.java).setAction(Intent.ACTION_MAIN)
        }
        super.onCreate(savedInstanceState)
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "avia/aparelho")
            .setMethodCallHandler { chamada, resposta ->
                when (chamada.method) {
                    "textoDoPdf" -> extrairTexto(chamada.arguments as ByteArray, resposta)
                    "ocultarNaPrevia" -> {
                        if (chamada.arguments as Boolean) {
                            window.addFlags(WindowManager.LayoutParams.FLAG_SECURE)
                        } else {
                            window.clearFlags(WindowManager.LayoutParams.FLAG_SECURE)
                        }
                        resposta.success(null)
                    }
                    "versao" -> {
                        val info = packageManager.getPackageInfo(packageName, 0)
                        resposta.success(info.versionName ?: "")
                    }
                    "estadoDosAvisos" -> {
                        val gerente = getSystemService(NotificationManager::class.java)
                        val energia = getSystemService(PowerManager::class.java)
                        val filtro = gerente.currentInterruptionFilter
                        resposta.success(
                            mapOf(
                                "naoPerturbe" to (
                                    filtro != NotificationManager.INTERRUPTION_FILTER_ALL &&
                                        filtro != NotificationManager.INTERRUPTION_FILTER_UNKNOWN
                                    ),
                                "bateriaLivre" to energia.isIgnoringBatteryOptimizations(packageName),
                            ),
                        )
                    }
                    "abrirCanalDeAvisos" -> {
                        abrirCanalDeAvisos(chamada.arguments as String)
                        resposta.success(null)
                    }
                    "ajusteDeBateria" -> {
                        abrirAjusteDeBateria()
                        resposta.success(null)
                    }
                    else -> resposta.notImplemented()
                }
            }
    }

    private fun abrirCanalDeAvisos(canal: String) {
        val intencoes = listOf(
            Intent(Settings.ACTION_CHANNEL_NOTIFICATION_SETTINGS)
                .putExtra(Settings.EXTRA_APP_PACKAGE, packageName)
                .putExtra(Settings.EXTRA_CHANNEL_ID, canal),
            Intent(Settings.ACTION_APP_NOTIFICATION_SETTINGS)
                .putExtra(Settings.EXTRA_APP_PACKAGE, packageName),
        )
        for (intencao in intencoes) {
            try {
                startActivity(intencao)
                return
            } catch (erro: ActivityNotFoundException) {
                continue
            }
        }
    }

    private fun abrirAjusteDeBateria() {
        val intencoes = listOf(
            Intent(Settings.ACTION_IGNORE_BATTERY_OPTIMIZATION_SETTINGS),
            Intent(
                Settings.ACTION_APPLICATION_DETAILS_SETTINGS,
                Uri.fromParts("package", packageName, null),
            ),
        )
        for (intencao in intencoes) {
            try {
                startActivity(intencao)
                return
            } catch (erro: ActivityNotFoundException) {
                continue
            }
        }
    }

    private fun extrairTexto(dados: ByteArray, resposta: MethodChannel.Result) {
        PDFBoxResourceLoader.init(applicationContext)
        thread {
            try {
                val texto = PDDocument.load(dados).use { documento ->
                    PDFTextStripper()
                        .apply { endPage = MAXIMO_DE_PAGINAS }
                        .getText(documento)
                }
                runOnUiThread { resposta.success(texto) }
            } catch (erro: InvalidPasswordException) {
                runOnUiThread { resposta.error("protegido", null, null) }
            } catch (erro: Throwable) {
                runOnUiThread { resposta.error("falha", erro.message, null) }
            }
        }
    }
}
