import 'package:barcode_widget/barcode_widget.dart';
import 'package:material_ui/material_ui.dart';

class TelaCodigoDeBarras extends StatelessWidget {
  const TelaCodigoDeBarras({super.key, required this.codigoBarras});

  final String codigoBarras;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
      ),
      body: SafeArea(
        child: Center(
          child: RotatedBox(
            quarterTurns: 1,
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: BarcodeWidget(
                barcode: Barcode.itf(),
                data: codigoBarras,
                height: 140,
                color: Colors.black,
                drawText: false,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
