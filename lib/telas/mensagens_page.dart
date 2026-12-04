import 'package:flutter/material.dart';

import '../dados/mensagem.dart';
import '../servicos/repositorio.dart';
import '../tema/cores.dart';
import '../utils/avisos.dart';
import '../utils/formatos.dart';
import '../widgets/elementos.dart';

/// Tela de mensagens em tempo real. Usada pelo chat de uma conversa
/// e pelos comentários de uma publicação (só muda a fonte e o envio).
class MensagensPage extends StatefulWidget {
  final String titulo;
  final String? subtitulo;
  final Stream<List<Mensagem>> mensagens;
  final Future<void> Function(String texto) enviar;
  final String vazio;
  final String dica;

  /// Conteúdo fixo acima da lista (ex.: a publicação comentada).
  final Widget? topo;

  const MensagensPage({
    super.key,
    required this.titulo,
    this.subtitulo,
    required this.mensagens,
    required this.enviar,
    this.vazio = 'Nenhuma mensagem ainda. Diga olá!',
    this.dica = 'Escreva uma mensagem...',
    this.topo,
  });

  @override
  State<MensagensPage> createState() => _MensagensPageState();
}

class _MensagensPageState extends State<MensagensPage> {
  final _texto = TextEditingController();
  bool enviando = false;

  @override
  void dispose() {
    _texto.dispose();
    super.dispose();
  }

  Future<void> _enviar() async {
    final texto = _texto.text.trim();
    if (texto.isEmpty || enviando) return;
    setState(() => enviando = true);
    try {
      await widget.enviar(texto);
      _texto.clear();
    } on ErroApp catch (e) {
      if (mounted) mostrarAviso(context, e.mensagem);
    } finally {
      if (mounted) setState(() => enviando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final meuUid = Repositorio.de(context).uid;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        foregroundColor: corTexto,
        titleSpacing: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.titulo, style: estiloTitulo(18)),
            if (widget.subtitulo != null)
              Text(widget.subtitulo!, style: const TextStyle(fontSize: 12, color: corCinza)),
          ],
        ),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, color: corBorda),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            // [Slide Firebase / Navegação e estado] StreamBuilder escuta o Stream do
            // Firestore (snapshots) e redesenha o chat a cada mensagem nova.
            child: StreamBuilder<List<Mensagem>>(
              stream: widget.mensagens,
              builder: (context, snap) {
                if (snap.hasError) {
                  return Center(
                    child: Text('${snap.error}', style: const TextStyle(color: corCinza)),
                  );
                }
                if (!snap.hasData) {
                  return const Center(child: CircularProgressIndicator(color: Colors.black));
                }
                // mais recentes embaixo; reverse mantém a rolagem colada no fim
                final lista = snap.data!.reversed.toList();
                return ListView.builder(
                  reverse: true,
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                  itemCount: lista.length + (widget.topo == null ? 0 : 1) + (lista.isEmpty ? 1 : 0),
                  itemBuilder: (context, i) {
                    if (i < lista.length) {
                      final m = lista[i];
                      // agrupa mensagens seguidas da mesma pessoa
                      final mostrarAutor =
                          i == lista.length - 1 || lista[i + 1].autorId != m.autorId;
                      return _Balao(
                        mensagem: m,
                        minha: m.autorId == meuUid,
                        mostrarAutor: mostrarAutor,
                      );
                    }
                    if (lista.isEmpty && i == 0) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 32),
                        child: Center(
                          child: Text(widget.vazio, style: const TextStyle(color: corCinza)),
                        ),
                      );
                    }
                    return Padding(padding: const EdgeInsets.only(bottom: 16), child: widget.topo);
                  },
                );
              },
            ),
          ),
          _CampoEnvio(controller: _texto, dica: widget.dica, enviando: enviando, onEnviar: _enviar),
        ],
      ),
    );
  }
}

class _Balao extends StatelessWidget {
  final Mensagem mensagem;
  final bool minha;
  final bool mostrarAutor;

  const _Balao({required this.mensagem, required this.minha, required this.mostrarAutor});

  @override
  Widget build(BuildContext context) {
    final m = mensagem;
    final balao = Container(
      constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * 0.75),
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 8),
      decoration: BoxDecoration(
        color: minha ? Colors.black : corFundoCard,
        border: minha ? null : Border.all(color: corBorda),
        borderRadius: BorderRadius.only(
          topLeft: const Radius.circular(16),
          topRight: const Radius.circular(16),
          bottomLeft: Radius.circular(minha ? 16 : 4),
          bottomRight: Radius.circular(minha ? 4 : 16),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            widthFactor: 1,
            child: Text(
              m.texto,
              style: TextStyle(fontSize: 15, color: minha ? Colors.white : corTexto, height: 1.4),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            hora(m.data),
            style: TextStyle(fontSize: 11, color: minha ? Colors.white60 : corCinzaClaro),
          ),
        ],
      ),
    );

    return Padding(
      padding: EdgeInsets.only(top: mostrarAutor ? 12 : 4),
      child: Row(
        mainAxisAlignment: minha ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (!minha) ...[
            // avatar só na primeira mensagem do grupo
            mostrarAutor
                ? AvatarInicial(m.autorNome, tamanho: 32, escuro: false)
                : const SizedBox(width: 32),
            const SizedBox(width: 8),
          ],
          Column(
            crossAxisAlignment: minha ? CrossAxisAlignment.end : CrossAxisAlignment.start,
            children: [
              if (mostrarAutor && !minha)
                Padding(
                  padding: const EdgeInsets.only(left: 4, bottom: 4),
                  child: Text(
                    m.autorNome,
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                  ),
                ),
              balao,
            ],
          ),
        ],
      ),
    );
  }
}

class _CampoEnvio extends StatelessWidget {
  final TextEditingController controller;
  final String dica;
  final bool enviando;
  final VoidCallback onEnviar;

  const _CampoEnvio({
    required this.controller,
    required this.dica,
    required this.enviando,
    required this.onEnviar,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: corBorda)),
      ),
      padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
      child: SafeArea(
        top: false,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: TextField(
                controller: controller,
                minLines: 1,
                maxLines: 4,
                textCapitalization: TextCapitalization.sentences,
                textInputAction: TextInputAction.send,
                onSubmitted: (_) => onEnviar(),
                decoration: InputDecoration(
                  hintText: dica,
                  hintStyle: const TextStyle(color: corCinzaClaro),
                  filled: true,
                  fillColor: corFundoCard,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                    borderSide: const BorderSide(color: corBorda),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                    borderSide: const BorderSide(color: corBorda),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                    borderSide: const BorderSide(color: corTexto),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            IconButton.filled(
              tooltip: 'Enviar',
              onPressed: enviando ? null : onEnviar,
              style: IconButton.styleFrom(
                backgroundColor: Colors.black,
                disabledBackgroundColor: corCinzaClaro,
                minimumSize: const Size(48, 48),
              ),
              icon: enviando
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                    )
                  : const Icon(Icons.send, color: Colors.white, size: 20),
            ),
          ],
        ),
      ),
    );
  }
}
