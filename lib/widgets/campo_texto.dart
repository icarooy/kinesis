import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../tema/cores.dart';

// [Slide Reuso] Componente reutilizável de campo de texto, usado em todos os formulários.
/// Campo do figma: label em cima + input cinza arredondado com ícone.
/// Reaproveitado em cadastro, login e qualquer formulário.
class CampoTexto extends StatefulWidget {
  final String? label;
  final String dica;
  final IconData? icone;
  final TextEditingController? controller;
  final String? Function(String?)? validator;
  final TextInputType? teclado;
  final List<TextInputFormatter>? formatadores;
  final bool senha;
  final TextInputAction acao;
  final TextCapitalization capitalizacao;
  final Iterable<String>? autofill;
  final ValueChanged<String>? onChanged;

  /// > 1 vira um campo de texto longo (ex.: "Descrição do Clube").
  final int linhas;
  final bool habilitado;

  /// Campo que abre um seletor ao tocar (data, hora) em vez do teclado.
  final VoidCallback? onTap;

  /// Ícone à direita (ex.: seta do seletor).
  final IconData? iconeFinal;

  const CampoTexto({
    super.key,
    this.label,
    required this.dica,
    this.icone,
    this.controller,
    this.validator,
    this.teclado,
    this.formatadores,
    this.senha = false,
    this.acao = TextInputAction.next,
    this.capitalizacao = TextCapitalization.none,
    this.autofill,
    this.onChanged,
    this.linhas = 1,
    this.habilitado = true,
    this.onTap,
    this.iconeFinal,
  });

  @override
  State<CampoTexto> createState() => _CampoTextoState();
}

class _CampoTextoState extends State<CampoTexto> {
  late bool escondido = widget.senha;

  OutlineInputBorder _borda(Color cor) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(raioPadrao),
    borderSide: BorderSide(color: cor),
  );

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.label != null) ...[
          Text(widget.label!, style: const TextStyle(fontSize: 14, color: corCinza)),
          const SizedBox(height: 8),
        ],
        TextFormField(
          controller: widget.controller,
          enabled: widget.habilitado,
          readOnly: widget.onTap != null,
          onTap: widget.onTap,
          validator: widget.validator,
          keyboardType: widget.teclado,
          inputFormatters: widget.formatadores,
          obscureText: escondido,
          textInputAction: widget.acao,
          textCapitalization: widget.capitalizacao,
          autofillHints: widget.autofill,
          onChanged: widget.onChanged,
          minLines: widget.linhas,
          maxLines: widget.senha ? 1 : widget.linhas,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          style: const TextStyle(fontSize: 16, color: corTexto),
          decoration: InputDecoration(
            hintText: widget.dica,
            hintStyle: const TextStyle(color: corCinzaClaro),
            filled: true,
            fillColor: corFundoCard,
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
            prefixIcon: widget.icone == null
                ? null
                : Icon(widget.icone, color: corCinzaClaro, size: 22),
            suffixIcon: widget.senha
                ? IconButton(
                    icon: Icon(
                      escondido ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                      color: corCinzaClaro,
                    ),
                    onPressed: () => setState(() => escondido = !escondido),
                  )
                : widget.iconeFinal == null
                ? null
                : Icon(widget.iconeFinal, color: corCinzaClaro),
            border: _borda(corBorda),
            enabledBorder: _borda(corBorda),
            focusedBorder: _borda(corTexto),
            errorBorder: _borda(corVermelho),
            focusedErrorBorder: _borda(corVermelho),
            disabledBorder: _borda(corBorda),
            errorMaxLines: 3,
          ),
        ),
      ],
    );
  }
}
