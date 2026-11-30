import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../dominio/boleto.dart';

class TelaLeitor extends StatefulWidget {
  const TelaLeitor({super.key});

  @override
  State<TelaLeitor> createState() => _TelaLeitorState();
}

class _TelaLeitorState extends State<TelaLeitor> {
  final _controle = MobileScannerController(
    formats: const [
      BarcodeFormat.itf2of5,
      BarcodeFormat.itf2of5WithChecksum,
      BarcodeFormat.itf14,
    ],
  );
  bool _lido = false;

  @override
  void dispose() {
    _controle.dispose();
    super.dispose();
  }

  void _aoLer(BarcodeCapture captura) {
    if (_lido) return;
    for (final codigo in captura.barcodes) {
      final texto = codigo.rawValue;
      if (texto == null || lerCodigoBoleto(texto, DateTime.now()) == null) {
        continue;
      }
      _lido = true;
      Navigator.of(context).pop(texto);
      return;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Ler código'),
        actions: [
          IconButton(
            tooltip: 'Lanterna',
            onPressed: _controle.toggleTorch,
            icon: const Icon(Icons.flashlight_on),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: MobileScanner(
                controller: _controle,
                onDetect: _aoLer,
                errorBuilder: (_, _) => const Center(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Text(
                      'Não foi possível usar a câmera. Permita o acesso nas '
                      'configurações do Android.',
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              ),
            ),
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'Deite o celular e enquadre todo o código de barras.',
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
