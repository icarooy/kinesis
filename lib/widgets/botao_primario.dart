import 'package:flutter/material.dart';

import '../tema/cores.dart';

// [Slide Reuso] Botão padrão do app, com estado de carregando.
/// Botão preto do figma ("Criar Conta", "Entrar", "Nova Turma"...).
/// Se [onPressed] for null o botão fica desabilitado (cinza).
class BotaoPrimario extends StatelessWidget {
  final String texto;
  final VoidCallback? onPressed;
  final IconData? icone;
  final bool carregando;
  final bool larguraTotal;

  const BotaoPrimario({
    super.key,
    required this.texto,
    required this.onPressed,
    this.icone,
    this.carregando = false,
    this.larguraTotal = true,
  });

  @override
  Widget build(BuildContext context) {
    final conteudo = carregando
        ? const SizedBox(
            width: 22,
            height: 22,
            child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icone != null) ...[Icon(icone, size: 20), const SizedBox(width: 12)],
              Flexible(child: Text(texto, maxLines: 1, overflow: TextOverflow.ellipsis)),
            ],
          );

    final botao = FilledButton(
      onPressed: carregando ? null : onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        disabledBackgroundColor: corCinzaClaro,
        disabledForegroundColor: Colors.white,
        minimumSize: const Size(0, 56),
        padding: const EdgeInsets.symmetric(horizontal: 20),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(raioPadrao)),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
      ),
      child: conteudo,
    );

    return larguraTotal ? SizedBox(width: double.infinity, child: botao) : botao;
  }
}

/// Botão branco com borda ("Criar nova conta").
class BotaoSecundario extends StatelessWidget {
  final String texto;
  final VoidCallback? onPressed;

  const BotaoSecundario({super.key, required this.texto, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          foregroundColor: corTexto,
          minimumSize: const Size(0, 56),
          side: const BorderSide(color: Color(0xFFD1D5DC), width: 1.5),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(raioPadrao)),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
        child: Text(texto),
      ),
    );
  }
}
