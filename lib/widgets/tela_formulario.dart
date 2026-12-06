import 'package:flutter/material.dart';

import 'cabecalho_voltar.dart';

/// Esqueleto das telas de cadastro: seta de voltar + título,
/// Form com autofill e rolagem. Cada tela só passa os campos.
class TelaFormulario extends StatelessWidget {
  final GlobalKey<FormState> formKey;
  final String titulo;
  final String? subtitulo;
  final List<Widget> children;

  const TelaFormulario({
    super.key,
    required this.formKey,
    required this.titulo,
    this.subtitulo,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Form(
          key: formKey,
          child: AutofillGroup(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CabecalhoVoltar(titulo: titulo, subtitulo: subtitulo),
                  const SizedBox(height: 40),
                  ...children,
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
