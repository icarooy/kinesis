import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../tema/cores.dart';
import '../widgets/qr_codigo.dart';

// [Slide Tecnologias] Leitura do QR Code do clube com o pacote mobile_scanner.
/// Câmera lendo o QR Code do clube. Volta com o código de 6 dígitos.
class EscanearPage extends StatefulWidget {
  const EscanearPage({super.key});

  @override
  State<EscanearPage> createState() => _EscanearPageState();
}

class _EscanearPageState extends State<EscanearPage> {
  final _camera = MobileScannerController(formats: const [BarcodeFormat.qrCode]);
  bool _lido = false;
  String? aviso;

  @override
  void dispose() {
    _camera.dispose();
    super.dispose();
  }

  void _aoLer(BarcodeCapture captura) {
    if (_lido) return;
    for (final b in captura.barcodes) {
      final codigo = codigoDoQr(b.rawValue);
      if (codigo != null) {
        _lido = true; // evita voltar duas vezes com leituras seguidas
        // [Slide Navegação] pop com resultado: devolve o código para a tela anterior.
        Navigator.pop(context, codigo);
        return;
      }
    }
    setState(() => aviso = 'Este QR Code não é de um clube do Kinesis.');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        systemOverlayStyle: SystemUiOverlayStyle.light.copyWith(
          statusBarColor: Colors.black,
          systemNavigationBarColor: Colors.black,
        ),
        title: const Text('Escanear QR Code'),
      ),
      body: Stack(
        children: [
          MobileScanner(
            controller: _camera,
            onDetect: _aoLer,
            errorBuilder: (context, erro) => Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Text(
                  erro.errorCode == MobileScannerErrorCode.permissionDenied
                      ? 'Permita o acesso à câmera nas configurações do celular.'
                      : 'Não foi possível abrir a câmera.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white),
                ),
              ),
            ),
          ),
          // moldura no centro
          Center(
            child: Container(
              width: 240,
              height: 240,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.white, width: 3),
                borderRadius: BorderRadius.circular(raioPadrao),
              ),
            ),
          ),
          Positioned(
            left: 24,
            right: 24,
            bottom: 48,
            child: Text(
              aviso ?? 'Aponte para o QR Code mostrado pelo clube',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white, fontSize: 15),
            ),
          ),
        ],
      ),
    );
  }
}
