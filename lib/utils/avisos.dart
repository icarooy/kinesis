import 'package:flutter/material.dart';

/// Mostra um SnackBar substituindo o anterior (evita fila de avisos).
void mostrarAviso(BuildContext context, String mensagem) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(mensagem)));
}

/// Aviso padrão para funções que ainda não foram implementadas.
void avisoEmBreve(BuildContext context, String funcionalidade) =>
    mostrarAviso(context, '$funcionalidade em breve');
