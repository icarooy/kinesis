import 'package:flutter/material.dart';

import '../tema/cores.dart';

const corFundoSeletor = Color(0xFFF3F4F6);

/// Seletor em "pílulas" (preta = selecionada). Usado no login
/// (Atleta | Clube) e no cadastro (CPF | RG).
class SeletorSegmentado<T> extends StatelessWidget {
  /// valor -> texto mostrado
  final Map<T, String> opcoes;
  final T valor;
  final ValueChanged<T> onChanged;

  const SeletorSegmentado({
    super.key,
    required this.opcoes,
    required this.valor,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final itens = <Widget>[];
    for (final entrada in opcoes.entries) {
      final selecionado = entrada.key == valor;
      if (itens.isNotEmpty) itens.add(const SizedBox(width: 4));
      itens.add(
        Expanded(
          child: GestureDetector(
            onTap: () => onChanged(entrada.key),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              height: 48,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: selecionado ? Colors.black : Colors.transparent,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                entrada.value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  color: selecionado ? Colors.white : corCinza,
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: corFundoSeletor,
        borderRadius: BorderRadius.circular(raioPadrao),
      ),
      child: Row(children: itens),
    );
  }
}
