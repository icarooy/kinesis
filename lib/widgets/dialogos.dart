import 'package:flutter/material.dart';

import '../tema/cores.dart';

/// Pergunta antes de uma ação destrutiva. Retorna true se confirmou.
Future<bool> confirmar(
  BuildContext context, {
  required String titulo,
  required String texto,
  String acao = 'Excluir',
}) async {
  final r = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      backgroundColor: Colors.white,
      title: Text(titulo),
      content: Text(texto),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          style: TextButton.styleFrom(foregroundColor: corCinza),
          child: const Text('Cancelar'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, true),
          style: TextButton.styleFrom(foregroundColor: corVermelho),
          child: Text(acao),
        ),
      ],
    ),
  );
  return r ?? false;
}

/// Uma linha do menu de opções.
class Opcao<T> {
  final T valor;
  final IconData icone;
  final String texto;
  final bool perigosa;

  const Opcao(this.valor, this.icone, this.texto, {this.perigosa = false});
}

/// Menu de baixo com opções (Editar / Excluir...). Retorna o valor escolhido.
Future<T?> escolherOpcao<T>(BuildContext context, List<Opcao<T>> opcoes, {String? titulo}) {
  return showModalBottomSheet<T>(
    context: context,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (context) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (titulo != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 8),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(titulo, style: estiloTitulo(18)),
              ),
            ),
          for (final o in opcoes)
            ListTile(
              leading: Icon(o.icone, color: o.perigosa ? corVermelho : corTexto),
              title: Text(o.texto, style: TextStyle(color: o.perigosa ? corVermelho : corTexto)),
              onTap: () => Navigator.pop(context, o.valor),
            ),
          const SizedBox(height: 8),
        ],
      ),
    ),
  );
}
