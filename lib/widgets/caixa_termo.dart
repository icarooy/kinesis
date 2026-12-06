import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import '../tema/cores.dart';
import 'botao_primario.dart';

/// Caixa "Li e aceito o [nomeTermo] [complemento]",
/// com checkbox. Tocar no nome do termo abre o texto numa folha de baixo.
class CaixaTermo extends StatelessWidget {
  final String nomeTermo;
  final String textoTermo;
  final String complemento;
  final bool aceito;
  final ValueChanged<bool> onChanged;

  const CaixaTermo({
    super.key,
    required this.nomeTermo,
    required this.textoTermo,
    this.complemento = 'para a prestação de serviços do clube',
    required this.aceito,
    required this.onChanged,
  });

  void _abrirTermo(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.7,
        builder: (context, scroll) => ListView(
          controller: scroll,
          padding: const EdgeInsets.all(24),
          children: [
            Text(nomeTermo, style: estiloTitulo(20)),
            const SizedBox(height: 16),
            Text(textoTermo, style: const TextStyle(fontSize: 14, color: corCinza, height: 1.5)),
            const SizedBox(height: 24),
            BotaoPrimario(
              texto: 'Li e aceito',
              onPressed: () {
                onChanged(true);
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(raioPadrao),
        onTap: () => onChanged(!aceito),
        child: Ink(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
          decoration: decoracaoCard(),
          child: Row(
            children: [
              Checkbox(
                value: aceito,
                activeColor: Colors.black,
                side: const BorderSide(color: corCinzaClaro, width: 1.5),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                onChanged: (v) => onChanged(v ?? false),
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Text.rich(
                  TextSpan(
                    style: const TextStyle(fontSize: 14, color: corCinza, height: 1.5),
                    children: [
                      const TextSpan(text: 'Li e aceito o '),
                      TextSpan(
                        text: nomeTermo,
                        style: const TextStyle(
                          color: corTexto,
                          fontWeight: FontWeight.w600,
                          decoration: TextDecoration.underline,
                        ),
                        recognizer: TapGestureRecognizer()..onTap = () => _abrirTermo(context),
                      ),
                      TextSpan(text: ' $complemento'),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
