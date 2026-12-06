import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../tema/cores.dart';
import '../utils/avisos.dart';
import 'botao_primario.dart';

/// Prefixo do conteúdo do QR. O leitor aceita "kinesis:483921" ou só "483921".
const prefixoQr = 'kinesis:';

/// Extrai o código de 6 dígitos lido de um QR (ou null se não for do Kinesis).
String? codigoDoQr(String? lido) {
  final texto = (lido ?? '').trim().replaceFirst(prefixoQr, '');
  return RegExp(r'^\d{6}$').hasMatch(texto) ? texto : null;
}

/// Folha com o QR Code do clube, para novos membros escanearem.
Future<void> mostrarQrCodigo(
  BuildContext context, {
  required String codigo,
  required String clube,
}) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.white,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (context) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Entrar no $clube', textAlign: TextAlign.center, style: estiloTitulo(20)),
            const SizedBox(height: 8),
            const Text(
              'Peça para o novo membro escanear em "Conectar ao Clube"',
              textAlign: TextAlign.center,
              style: TextStyle(color: corCinza),
            ),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(raioPadrao),
                border: Border.all(color: corBorda),
              ),
              child: QrImageView(
                data: '$prefixoQr$codigo',
                size: 220,
                eyeStyle: const QrEyeStyle(eyeShape: QrEyeShape.square, color: Colors.black),
                dataModuleStyle: const QrDataModuleStyle(
                  dataModuleShape: QrDataModuleShape.square,
                  color: Colors.black,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(codigo, style: estiloTitulo(28).copyWith(letterSpacing: 8)),
            const SizedBox(height: 24),
            BotaoSecundario(
              texto: 'Copiar código',
              onPressed: () {
                Clipboard.setData(ClipboardData(text: codigo));
                mostrarAviso(context, 'Código copiado!');
              },
            ),
          ],
        ),
      ),
    ),
  );
}
