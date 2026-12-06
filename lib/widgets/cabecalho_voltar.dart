import 'package:flutter/material.dart';

import '../tema/cores.dart';

/// Seta de voltar + título centralizado (+ subtítulo opcional).
/// Usado nas telas de cadastro/criar conta.
class CabecalhoVoltar extends StatelessWidget {
  final String titulo;
  final String? subtitulo;

  const CabecalhoVoltar({super.key, required this.titulo, this.subtitulo});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        IconButton(
          icon: const Icon(Icons.arrow_back, color: corCinza),
          onPressed: () => Navigator.maybePop(context),
          padding: EdgeInsets.zero,
          alignment: Alignment.centerLeft,
        ),
        const SizedBox(height: 24),
        Center(
          child: Text(titulo, textAlign: TextAlign.center, style: estiloTitulo(28)),
        ),
        if (subtitulo != null) ...[
          const SizedBox(height: 8),
          Center(
            child: Text(
              subtitulo!,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 14, color: corCinza),
            ),
          ),
        ],
      ],
    );
  }
}
