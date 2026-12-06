import 'package:flutter/material.dart';

import '../dados/publicacao.dart';
import '../servicos/repositorio.dart';
import '../tema/cores.dart';
import '../utils/avisos.dart';
import '../widgets/card_publicacao.dart';
import '../widgets/dialogos.dart';
import '../widgets/elementos.dart';
import '../widgets/tela_aba.dart';
import 'app_shell.dart';
import 'formularios/publicacao_form_page.dart';
import 'mensagens_page.dart';

/// Feed de Atividades. Mesma tela pro clube (pode publicar/editar)
/// e pro aluno (só curte e comenta).
class AtividadesPage extends StatefulWidget {
  final String clubeId;
  final List<Publicacao> publicacoes;
  final bool podePublicar;
  final String nomeClube;

  const AtividadesPage({
    super.key,
    this.clubeId = '',
    required this.publicacoes,
    required this.nomeClube,
    this.podePublicar = false,
  });

  @override
  State<AtividadesPage> createState() => _AtividadesPageState();
}

class _AtividadesPageState extends State<AtividadesPage> {
  late List<Publicacao> publicacoes = [...widget.publicacoes];

  Future<void> _curtir(int i) async {
    final antes = publicacoes[i];
    final depois = antes.alternarCurtida();
    // atualiza na hora (otimista) e desfaz se o banco recusar
    setState(() => publicacoes[i] = depois);
    try {
      await Repositorio.de(context).curtir(widget.clubeId, antes.id, curtir: depois.curtida);
    } on ErroApp catch (e) {
      if (!mounted) return;
      setState(() => publicacoes[publicacoes.indexOf(depois)] = antes);
      mostrarAviso(context, e.mensagem);
    }
  }

  /// Nova (sem [post]) ou edição; o resultado entra no topo / no lugar certo.
  Future<void> _abrirFormulario([Publicacao? post]) async {
    final salva = await Navigator.push<Publicacao>(
      context,
      MaterialPageRoute(
        builder: (_) =>
            PublicacaoFormPage(clubeId: widget.clubeId, autor: widget.nomeClube, publicacao: post),
      ),
    );
    if (salva == null || !mounted) return;
    setState(() {
      final i = publicacoes.indexWhere((p) => p.id == salva.id);
      i >= 0 ? publicacoes[i] = salva : publicacoes.insert(0, salva);
    });
  }

  Future<void> _comentar(int i) async {
    final post = publicacoes[i];
    final repo = Repositorio.de(context);
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => MensagensPage(
          titulo: 'Comentários',
          subtitulo: post.autor,
          mensagens: repo.comentarios(widget.clubeId, post.id),
          enviar: (texto) async {
            await repo.comentar(widget.clubeId, post.id, texto);
            // atualiza o contador do card sem recarregar o feed
            if (!mounted) return;
            final atual = publicacoes.indexWhere((p) => p.id == post.id);
            if (atual >= 0) {
              final p = publicacoes[atual];
              setState(
                () => publicacoes[atual] = Publicacao(
                  id: p.id,
                  autor: p.autor,
                  texto: p.texto,
                  data: p.data,
                  imagemUrl: p.imagemUrl,
                  curtidas: p.curtidas,
                  comentarios: p.comentarios + 1,
                  curtida: p.curtida,
                ),
              );
            }
          },
          vazio: 'Nenhum comentário ainda. Seja o primeiro!',
          dica: 'Escreva um comentário...',
          topo: Container(
            padding: const EdgeInsets.all(16),
            decoration: decoracaoCard(),
            child: Text(post.texto, style: const TextStyle(fontSize: 15, height: 1.5)),
          ),
        ),
      ),
    );
  }

  Future<void> _menu(int i) async {
    final escolha = await escolherOpcao<String>(context, const [
      Opcao('editar', Icons.edit_outlined, 'Editar publicação'),
      Opcao('excluir', Icons.delete_outline, 'Excluir publicação', perigosa: true),
    ]);
    if (!mounted) return;
    final post = publicacoes[i];
    if (escolha == 'editar') return _abrirFormulario(post);
    if (escolha != 'excluir') return;
    final ok = await confirmar(
      context,
      titulo: 'Excluir publicação?',
      texto: 'Ela some do feed de todos os membros.',
    );
    if (!ok || !mounted) return;
    try {
      await Repositorio.de(context).excluirPublicacao(widget.clubeId, post.id);
      if (mounted) setState(() => publicacoes.remove(post));
    } on ErroApp catch (e) {
      if (mounted) mostrarAviso(context, e.mensagem);
    }
  }

  @override
  Widget build(BuildContext context) {
    return TelaAba(
      titulo: 'Atividades',
      subtitulo: widget.podePublicar ? null : 'Atualizações do ${widget.nomeClube}',
      acao: widget.podePublicar
          ? IconButton.filled(
              tooltip: 'Nova publicação',
              style: IconButton.styleFrom(backgroundColor: Colors.black),
              icon: const Icon(Icons.add, color: Colors.white),
              onPressed: _abrirFormulario,
            )
          : null,
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 32),
      onAtualizar: () => AppShell.recarregar(context),
      children: [
        if (publicacoes.isEmpty)
          const EstadoVazio(icone: Icons.dynamic_feed_outlined, texto: 'Nenhuma publicação ainda'),
        for (var i = 0; i < publicacoes.length; i++) ...[
          CardPublicacao(
            publicacao: publicacoes[i],
            onCurtir: () => _curtir(i),
            onComentar: () => _comentar(i),
            onMenu: widget.podePublicar ? () => _menu(i) : null,
          ),
          const SizedBox(height: 16),
        ],
      ],
    );
  }
}
