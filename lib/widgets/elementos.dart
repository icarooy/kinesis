import 'package:flutter/material.dart';

import '../tema/cores.dart';

/// Pequenos blocos visuais repetidos em várias telas.

/// Título de seção com ação opcional à direita ("Suas Turmas ........ Ver todas >").
class TituloSecao extends StatelessWidget {
  final String texto;
  final String? acao;
  final VoidCallback? onAcao;

  const TituloSecao(this.texto, {super.key, this.acao, this.onAcao});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Expanded(child: Text(texto, style: estiloTitulo(18))),
          if (acao != null)
            TextButton(
              onPressed: onAcao,
              style: TextButton.styleFrom(
                foregroundColor: corCinza,
                padding: const EdgeInsets.symmetric(horizontal: 4),
                visualDensity: VisualDensity.compact,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(acao!, style: const TextStyle(fontSize: 14)),
                  const SizedBox(width: 4),
                  const Icon(Icons.chevron_right, size: 18),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// Círculo (ou quadrado arredondado) com a inicial do nome.
class AvatarInicial extends StatelessWidget {
  final String nome;
  final double tamanho;
  final bool escuro;
  final bool quadrado;

  const AvatarInicial(
    this.nome, {
    super.key,
    this.tamanho = 48,
    this.escuro = true,
    this.quadrado = false,
  });

  /// "Carlos Mendes" -> "CM"; "João" -> "J"
  static String iniciais(String nome, {int max = 1}) {
    final partes = nome.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty);
    if (partes.isEmpty) return '?';
    return partes.take(max).map((p) => p[0].toUpperCase()).join();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: tamanho,
      height: tamanho,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: escuro ? Colors.black : const Color(0xFFF3F4F6),
        shape: quadrado ? BoxShape.rectangle : BoxShape.circle,
        borderRadius: quadrado ? BorderRadius.circular(tamanho * 0.28) : null,
      ),
      child: Text(
        iniciais(nome),
        style: TextStyle(
          fontSize: tamanho * 0.38,
          fontWeight: FontWeight.w600,
          color: escuro ? Colors.white : corTexto,
        ),
      ),
    );
  }
}

/// Etiqueta arredondada ("15 anos", "Em dia", "Pendente", "Amanhã").
class Etiqueta extends StatelessWidget {
  final String texto;
  final Tom tom;
  final IconData? icone;

  const Etiqueta(this.texto, {super.key, this.tom = Tom.neutro, this.icone});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: tom.fundo,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: tom.borda),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icone != null) ...[Icon(icone, size: 14, color: tom.texto), const SizedBox(width: 4)],
          Text(
            texto,
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: tom.texto),
          ),
        ],
      ),
    );
  }
}

/// Ícone pequeno + texto cinza ("📍 Campo Principal", "✉ email").
class IconeTexto extends StatelessWidget {
  final IconData icone;
  final String texto;
  final double tamanho;
  final int maxLinhas;

  const IconeTexto(this.icone, this.texto, {super.key, this.tamanho = 14, this.maxLinhas = 1});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icone, size: tamanho + 2, color: corCinza),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            texto,
            maxLines: maxLinhas,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: tamanho, color: corCinza),
          ),
        ),
      ],
    );
  }
}

/// Card de número em destaque ("4 Atletas", "88% Frequência").
/// [escuro] = versão preta do figma; [tom] colore valor/borda (Em dia, Atrasado...).
class CardNumero extends StatelessWidget {
  final String valor;
  final String rotulo;
  final IconData? icone;
  final bool escuro;
  final Tom? tom;
  final VoidCallback? onTap;

  /// Versão menor pra grades de 4 colunas: o rótulo encolhe em vez de quebrar a palavra.
  final bool compacto;

  const CardNumero({
    super.key,
    required this.valor,
    required this.rotulo,
    this.icone,
    this.escuro = false,
    this.tom,
    this.onTap,
    this.compacto = false,
  });

  @override
  Widget build(BuildContext context) {
    final corFrente = escuro ? Colors.white : (tom?.texto ?? corTexto);
    final corRotulo = escuro ? Colors.white70 : (tom?.texto ?? corCinza);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(raioPadrao),
        child: Ink(
          padding: EdgeInsets.all(compacto ? 12 : 16),
          decoration: BoxDecoration(
            color: escuro ? Colors.black : (tom?.fundo ?? corFundoCard),
            borderRadius: BorderRadius.circular(raioPadrao),
            border: Border.all(color: escuro ? Colors.black : (tom?.borda ?? corBorda)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (icone != null) ...[
                Icon(icone, size: 22, color: corFrente),
                const SizedBox(height: 12),
              ],
              Text(
                valor,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: estiloTitulo(24).copyWith(color: corFrente),
              ),
              const SizedBox(height: 2),
              compacto
                  ? FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(rotulo, style: TextStyle(fontSize: 12, color: corRotulo)),
                    )
                  : Text(rotulo, style: TextStyle(fontSize: 13, color: corRotulo)),
            ],
          ),
        ),
      ),
    );
  }
}

/// Grade de cards em N colunas com espaçamento uniforme
/// (evita repetir Row + Expanded + SizedBox em toda tela).
class Grade extends StatelessWidget {
  final int colunas;
  final double espaco;
  final List<Widget> children;

  const Grade({super.key, this.colunas = 2, this.espaco = 12, required this.children});

  @override
  Widget build(BuildContext context) {
    final linhas = <Widget>[];
    for (var i = 0; i < children.length; i += colunas) {
      if (i > 0) linhas.add(SizedBox(height: espaco));
      linhas.add(
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var j = 0; j < colunas; j++) ...[
                if (j > 0) SizedBox(width: espaco),
                Expanded(child: i + j < children.length ? children[i + j] : const SizedBox()),
              ],
            ],
          ),
        ),
      );
    }
    return Column(children: linhas);
  }
}

/// Mensagem centralizada para listas vazias.
class EstadoVazio extends StatelessWidget {
  final IconData icone;
  final String texto;
  final Widget? acao;

  const EstadoVazio({super.key, required this.icone, required this.texto, this.acao});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 16),
      decoration: BoxDecoration(
        color: corFundoCard,
        borderRadius: BorderRadius.circular(raioPadrao),
      ),
      child: Column(
        children: [
          Icon(icone, size: 40, color: corCinzaClaro),
          const SizedBox(height: 12),
          Text(
            texto,
            textAlign: TextAlign.center,
            style: const TextStyle(color: corCinza),
          ),
          if (acao != null) ...[const SizedBox(height: 16), acao!],
        ],
      ),
    );
  }
}

/// Número pequeno dentro de outro card ("24 Atletas", "5 Gols").
class MiniNumero extends StatelessWidget {
  final String valor;
  final String rotulo;
  final bool centralizado;

  const MiniNumero({
    super.key,
    required this.valor,
    required this.rotulo,
    this.centralizado = true,
  });

  @override
  Widget build(BuildContext context) {
    final alinhamento = centralizado ? CrossAxisAlignment.center : CrossAxisAlignment.start;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: corBorda),
      ),
      child: Column(
        crossAxisAlignment: alinhamento,
        children: [
          Text(valor, style: estiloTitulo(20)),
          const SizedBox(height: 2),
          // encolhe em vez de quebrar a palavra ("Assistências") em telas estreitas
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(rotulo, style: const TextStyle(fontSize: 12, color: corCinza)),
          ),
        ],
      ),
    );
  }
}

/// Linha com ícone num quadrado preto + título + texto ("Horário de Treino", "Local").
class LinhaInfo extends StatelessWidget {
  final IconData icone;
  final String titulo;
  final String texto;

  const LinhaInfo({super.key, required this.icone, required this.titulo, required this.texto});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: decoracaoCard(),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(color: Colors.black, borderRadius: BorderRadius.circular(10)),
            child: Icon(icone, size: 20, color: Colors.white),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  titulo,
                  style: const TextStyle(fontWeight: FontWeight.w600, color: corTexto),
                ),
                const SizedBox(height: 2),
                Text(texto, style: const TextStyle(fontSize: 13, color: corCinza)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
