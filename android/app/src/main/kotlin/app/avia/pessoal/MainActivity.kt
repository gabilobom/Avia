package app.avia.pessoal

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
                    else -> resposta.notImplemented()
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
