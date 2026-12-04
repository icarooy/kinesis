import 'package:flutter/material.dart';

import '../dados/atleta.dart';
import '../dados/turma.dart';
import '../servicos/repositorio.dart';
import '../utils/avisos.dart';
import '../widgets/botao_primario.dart';
import '../widgets/campo_selecao.dart';
import '../widgets/campo_texto.dart';
import '../widgets/card_turma.dart';
import '../widgets/dialogos.dart';
import '../widgets/elementos.dart';
import '../widgets/tela_aba.dart';
import 'formularios/turma_form_page.dart';
import 'minha_turma_page.dart';

/// Gerenciamento de Turmas (visão do clube): busca, filtro, criar, ver, editar e excluir.
class TurmasPage extends StatefulWidget {
  final String clubeId;
  final List<Turma> turmas;
  final List<Atleta> atletas;

  const TurmasPage({
    super.key,
    this.clubeId = '',
    this.turmas = turmasExemplo,
    this.atletas = const [],
  });

  @override
  State<TurmasPage> createState() => _TurmasPageState();
}

class _TurmasPageState extends State<TurmasPage> {
  late final List<Turma> turmas = [...widget.turmas];
  String busca = '';
  static const todas = ''; // DropdownButton não mostra item com valor null
  String modalidade = todas;

  List<Turma> get _filtradas {
    final termo = busca.trim().toLowerCase();
    return turmas.where((t) {
      final bateBusca =
          termo.isEmpty ||
          t.nome.toLowerCase().contains(termo) ||
          t.codigo.toLowerCase().contains(termo);
      final bateModalidade = modalidade == todas || t.modalidade == modalidade;
      return bateBusca && bateModalidade;
    }).toList();
  }

  // [Slide Fluxo, passo 2 / Navegação e estado] push abre o formulário
  // e espera a Turma salva (pop com resultado); setState atualiza a lista na hora.
  /// Abre o formulário (nova ou edição) e atualiza a lista com o que voltou.
  Future<void> _abrirFormulario([Turma? turma]) async {
    final salva = await Navigator.push<Turma>(
      context,
      MaterialPageRoute(
        builder: (_) => TurmaFormPage(clubeId: widget.clubeId, turma: turma, existentes: turmas),
      ),
    );
    if (salva == null || !mounted) return;
    setState(() {
      final i = turmas.indexWhere((t) => t.id == salva.id);
      i >= 0 ? turmas[i] = salva : turmas.add(salva);
    });
    mostrarAviso(context, turma == null ? 'Turma criada!' : 'Turma atualizada!');
  }

  void _ver(Turma turma) {
    final membros = widget.atletas.where((a) => a.turmaId == turma.id).toList();
    Navigator.push(
      context,
      MaterialPageRoute(
        // a mesma tela do aluno, sem os dados pessoais dele
        builder: (_) => MinhaTurmaPage(turma: turma, eu: null, membros: membros),
      ),
    );
  }

  // [Slide Validação] Excluir sempre pede confirmação antes.
  Future<void> _excluir(Turma turma) async {
    final ok = await confirmar(
      context,
      titulo: 'Excluir turma?',
      texto:
          'A turma "${turma.nome}" (${turma.codigo}) será removida. '
          'Os atletas dela ficam sem turma.',
    );
    if (!ok || !mounted) return;
    try {
      await Repositorio.de(context).excluirTurma(widget.clubeId, turma.id);
      if (mounted) setState(() => turmas.remove(turma));
    } on ErroApp catch (e) {
      if (mounted) mostrarAviso(context, e.mensagem);
    }
  }

  @override
  Widget build(BuildContext context) {
    final modalidades = turmas.map((t) => t.modalidade).toSet().toList()..sort();
    // se a modalidade escolhida sumiu (turma excluída), volta pra "todas"
    if (modalidade != todas && !modalidades.contains(modalidade)) modalidade = todas;
    final lista = _filtradas;

    return TelaAba(
      titulo: 'Gerenciamento de Turmas',
      subtitulo: turmas.length == 1 ? '1 turma cadastrada' : '${turmas.length} turmas cadastradas',
      acao: BotaoPrimario(
        texto: 'Nova',
        icone: Icons.add,
        larguraTotal: false,
        onPressed: _abrirFormulario,
      ),
      children: [
        CampoTexto(
          dica: 'Buscar por nome ou código...',
          icone: Icons.search,
          acao: TextInputAction.search,
          onChanged: (v) => setState(() => busca = v),
        ),
        const SizedBox(height: 12),
        CampoSelecao<String>(
          valor: modalidade,
          opcoes: {todas: 'Todas as Modalidades', for (final m in modalidades) m: m},
          onChanged: (v) => setState(() => modalidade = v),
        ),
        const SizedBox(height: 24),
        if (turmas.isEmpty)
          EstadoVazio(
            icone: Icons.groups_outlined,
            texto: 'Nenhuma turma cadastrada ainda',
            acao: BotaoPrimario(
              texto: 'Criar primeira turma',
              icone: Icons.add,
              larguraTotal: false,
              onPressed: _abrirFormulario,
            ),
          )
        else if (lista.isEmpty)
          const EstadoVazio(icone: Icons.search_off, texto: 'Nenhuma turma encontrada'),
        for (final turma in lista) ...[
          CardTurma(
            turma: turma,
            onVer: () => _ver(turma),
            onEditar: () => _abrirFormulario(turma),
            onExcluir: () => _excluir(turma),
          ),
          const SizedBox(height: 12),
        ],
      ],
    );
  }
}
