import 'package:flutter/material.dart';

import '../tema/cores.dart';

/// Dropdown com o mesmo visual do CampoTexto ("Todas as Modalidades", "Cargo").
/// [valor] pode ser null quando nada foi escolhido ainda; aí aparece a [dica].
/// Por ser um FormField, participa do `validate()` do Form.
class CampoSelecao<T> extends StatelessWidget {
  final String? label;
  final String? dica;
  final T? valor;
  final Map<T, String> opcoes;
  final ValueChanged<T> onChanged;
  final String? Function(T?)? validator;

  const CampoSelecao({
    super.key,
    this.label,
    this.dica,
    required this.valor,
    required this.opcoes,
    required this.onChanged,
    this.validator,
  });

  OutlineInputBorder _borda(Color cor) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(raioPadrao),
    borderSide: BorderSide(color: cor),
  );

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label != null) ...[
          Text(label!, style: const TextStyle(fontSize: 14, color: corCinza)),
          const SizedBox(height: 8),
        ],
        DropdownButtonFormField<T>(
          // initialValue só é lido na criação; a key recria o campo
          // quando a tela muda o valor por fora (ex.: filtro voltando pra "Todas")
          key: ValueKey(valor),
          initialValue: valor,
          isExpanded: true,
          validator: validator,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          borderRadius: BorderRadius.circular(raioPadrao),
          dropdownColor: Colors.white,
          icon: const Icon(Icons.keyboard_arrow_down, color: corCinzaClaro),
          style: const TextStyle(fontSize: 16, color: corTexto),
          hint: dica == null ? null : Text(dica!, style: const TextStyle(color: corCinzaClaro)),
          decoration: InputDecoration(
            filled: true,
            fillColor: corFundoCard,
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            border: _borda(corBorda),
            enabledBorder: _borda(corBorda),
            focusedBorder: _borda(corTexto),
            errorBorder: _borda(corVermelho),
            focusedErrorBorder: _borda(corVermelho),
          ),
          items: [
            for (final o in opcoes.entries) DropdownMenuItem(value: o.key, child: Text(o.value)),
          ],
          onChanged: (v) {
            if (v != null) onChanged(v);
          },
        ),
      ],
    );
  }
}
