import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

// cores tiradas do figma (compartilhadas por todas as telas)
const corTexto = Color(0xFF0A0A0A);
const corCinza = Color(0xFF4A5565);
const corCinzaClaro = Color(0xFF99A1AF);
const corFundoCard = Color(0xFFF9FAFB);
const corBorda = Color(0xFFE5E7EB);
const corVermelho = Color(0xFFFB2C36);

// raio padrão dos cards/campos/botões do figma
const raioPadrao = 16.0;

TextStyle estiloTitulo(double tamanho) {
  return GoogleFonts.exo2(fontSize: tamanho, fontWeight: FontWeight.w800, color: corTexto);
}

// decoração usada nos cards, campos e no box do termo
BoxDecoration decoracaoCard({Color borda = corBorda}) {
  return BoxDecoration(
    color: corFundoCard,
    borderRadius: BorderRadius.circular(raioPadrao),
    border: Border.all(color: borda),
  );
}

/// Tons usados em etiquetas e cards de status (Em dia / Pendente / Atrasado...).
enum Tom {
  neutro(Colors.white, corBorda, corTexto),
  sucesso(Color(0xFFF0FDF4), Color(0xFFB9F8CF), Color(0xFF008236)),
  aviso(Color(0xFFFEFCE8), Color(0xFFFFF085), Color(0xFFA65F00)),
  erro(Color(0xFFFEF2F2), Color(0xFFFFC9C9), Color(0xFFC10007));

  final Color fundo;
  final Color borda;
  final Color texto;
  const Tom(this.fundo, this.borda, this.texto);
}
