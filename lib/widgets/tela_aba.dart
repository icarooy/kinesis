import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../tema/cores.dart';

/// Esqueleto das telas internas (abas do AppShell e telas abertas a partir delas):
/// título + subtítulo + ação opcional, conteúdo rolável com o padding padrão.
/// Se a tela foi empilhada (Navigator.push), mostra a seta de voltar.
class TelaAba extends StatelessWidget {
  final String? titulo;
  final String? subtitulo;

  /// Botão à direita do título (ex.: "+ Novo Atleta").
  final Widget? acao;

  /// Substitui o cabeçalho padrão (ex.: saudação da Home, cabeçalho escuro).
  final Widget? cabecalho;

  final List<Widget> children;
  final EdgeInsets padding;
  final Future<void> Function()? onAtualizar;

  const TelaAba({
    super.key,
    this.titulo,
    this.subtitulo,
    this.acao,
    this.cabecalho,
    required this.children,
    this.padding = const EdgeInsets.fromLTRB(24, 24, 24, 32),
    this.onAtualizar,
  });

  @override
  Widget build(BuildContext context) {
    // abas principais nunca mostram "voltar"; telas empilhadas a partir delas sim
    final podeVoltar = !EscopoAba.dentro(context) && (ModalRoute.of(context)?.canPop ?? false);

    final escuro = cabecalho is CabecalhoEscuro;

    Widget lista = ListView(
      padding: EdgeInsets.zero,
      children: [
        ?cabecalho,
        Padding(
          padding: padding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (titulo != null) ...[_cabecalhoPadrao(), const SizedBox(height: 24)],
              ...children,
            ],
          ),
        ),
      ],
    );

    if (onAtualizar != null) {
      lista = RefreshIndicator(color: corTexto, onRefresh: onAtualizar!, child: lista);
    }

    return Scaffold(
      appBar: podeVoltar
          ? AppBar(
              // continua o cabeçalho preto (Pagamentos, Ranking) sem faixa branca
              backgroundColor: escuro ? Colors.black : Colors.white,
              surfaceTintColor: Colors.transparent,
              foregroundColor: escuro ? Colors.white : corTexto,
              systemOverlayStyle: escuro ? barrasEscuras : null,
            )
          : null,
      body: SafeArea(top: !podeVoltar, child: lista),
    );
  }

  Widget _cabecalhoPadrao() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(titulo!, style: estiloTitulo(24)),
              if (subtitulo != null) ...[
                const SizedBox(height: 4),
                Text(subtitulo!, style: const TextStyle(fontSize: 15, color: corCinza)),
              ],
            ],
          ),
        ),
        if (acao != null) ...[const SizedBox(width: 12), acao!],
      ],
    );
  }
}

/// Faixa preta com ícone, título e subtítulo (Pagamentos, Ranking).
class CabecalhoEscuro extends StatelessWidget {
  final IconData icone;
  final String titulo;
  final String subtitulo;

  const CabecalhoEscuro({
    super.key,
    required this.icone,
    required this.titulo,
    required this.subtitulo,
  });

  @override
  Widget build(BuildContext context) {
    // topo preto: barra de status preta com ícones claros
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: barrasEscuras,
      child: Container(
        color: Colors.black,
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 28),
        child: SafeArea(
          bottom: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(icone, color: Colors.white, size: 30),
                  const SizedBox(width: 12),
                  Flexible(
                    child: Text(titulo, style: estiloTitulo(24).copyWith(color: Colors.white)),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(subtitulo, style: const TextStyle(fontSize: 15, color: Colors.white70)),
            ],
          ),
        ),
      ),
    );
  }
}

/// Barras do sistema para telas de topo preto (ícones claros).
const barrasEscuras = SystemUiOverlayStyle(
  statusBarColor: Colors.black,
  statusBarIconBrightness: Brightness.light,
  statusBarBrightness: Brightness.dark,
  systemNavigationBarColor: Colors.white,
  systemNavigationBarIconBrightness: Brightness.dark,
);

/// Marca as telas que são abas do AppShell (sem seta de voltar).
/// Telas abertas com Navigator.push ficam fora dele e mostram a seta.
class EscopoAba extends InheritedWidget {
  const EscopoAba({super.key, required super.child});

  static bool dentro(BuildContext context) =>
      context.getInheritedWidgetOfExactType<EscopoAba>() != null;

  @override
  bool updateShouldNotify(EscopoAba oldWidget) => false;
}
