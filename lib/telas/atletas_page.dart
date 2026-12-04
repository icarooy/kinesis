import 'package:flutter/material.dart';

import '../dados/atleta.dart';
import '../dados/turma.dart';
import '../servicos/repositorio.dart';
import '../tema/cores.dart';
import '../utils/avisos.dart';
import '../widgets/botao_primario.dart';
import '../widgets/campo_selecao.dart';
import '../widgets/campo_texto.dart';
import '../widgets/card_atleta.dart';
import '../widgets/dialogos.dart';
import '../widgets/elementos.dart';
import '../widgets/tela_aba.dart';
import 'formularios/atleta_form_page.dart';

/// Gerenciamento de Atletas (visão do clube): contadores por status,
/// busca, filtros (idade, modalidade, turma, pagamento) e lista.
class AtletasPage extends StatefulWidget {
  final String clubeId;
  final List<Atleta> atletas;
  final List<Turma> turmas;

  const AtletasPage({super.key, this.clubeId = '', required this.atletas, required this.turmas});

  @override
  State<AtletasPage> createState() => _AtletasPageState();
}

class _AtletasPageState extends State<AtletasPage> {
  // '' = "Todas"/"Todos" (o dropdown não mostra item com valor null)
  static const todos = '';

  late final List<Atleta> atletas = [...widget.atletas];
  String busca = '';
  RangeValues idade = const RangeValues(0, 18);
  String modalidade = todos;
  String turma = todos;
  StatusPagamento? pagamento;

  List<Atleta> get _filtrados {
    final termo = busca.trim().toLowerCase();
    return atletas.where((a) {
      return (termo.isEmpty ||
              a.nome.toLowerCase().contains(termo) ||
              a.email.toLowerCase().contains(termo)) &&
          a.idade >= idade.start &&
          a.idade <= idade.end &&
          (modalidade == todos || a.modalidade == modalidade) &&
          (turma == todos || a.turma == turma) &&
          (pagamento == null || a.pagamento == pagamento);
    }).toList();
  }

  static final _bordaFiltros = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(raioPadrao),
    side: const BorderSide(color: corBorda),
  );

  /// Novo (sem [atleta]) ou edição; atualiza a lista com o que voltou do formulário.
  Future<void> _abrirFormulario([Atleta? atleta]) async {
    final salvo = await Navigator.push<Atleta>(
      context,
      MaterialPageRoute(
        builder: (_) =>
            AtletaFormPage(clubeId: widget.clubeId, atleta: atleta, turmas: widget.turmas),
      ),
    );
    if (salvo == null || !mounted) return;
    setState(() {
      final i = atletas.indexWhere((a) => a.id == salvo.id);
      i >= 0 ? atletas[i] = salvo : atletas.add(salvo);
    });
    mostrarAviso(context, atleta == null ? 'Atleta cadastrado!' : 'Atleta atualizado!');
  }

  int _contar(StatusPagamento s) => atletas.where((a) => a.pagamento == s).length;

  Future<void> _excluir(Atleta atleta) async {
    final ok = await confirmar(
      context,
      titulo: 'Remover atleta?',
      texto: '${atleta.nome} será removido do clube.',
      acao: 'Remover',
    );
    if (!ok || !mounted) return;
    try {
      await Repositorio.de(context).excluirAtleta(widget.clubeId, atleta.id);
      if (mounted) setState(() => atletas.remove(atleta));
    } on ErroApp catch (e) {
      if (mounted) mostrarAviso(context, e.mensagem);
    }
  }

  @override
  Widget build(BuildContext context) {
    final lista = _filtrados;
    final modalidades = atletas.map((a) => a.modalidade).toSet().toList()..sort();
    final nomesTurmas = widget.turmas.map((t) => t.nome).toList();

    return TelaAba(
      titulo: 'Gerenciamento de Atletas',
      subtitulo: lista.length == 1 ? '1 atleta encontrado' : '${lista.length} atletas encontrados',
      acao: BotaoPrimario(
        texto: 'Novo',
        icone: Icons.add,
        larguraTotal: false,
        onPressed: _abrirFormulario,
      ),
      children: [
        Grade(
          colunas: 4,
          espaco: 8,
          children: [
            CardNumero(valor: '${atletas.length}', rotulo: 'Total', compacto: true),
            for (final s in StatusPagamento.values)
              CardNumero(valor: '${_contar(s)}', rotulo: s.rotulo, tom: s.tom, compacto: true),
          ],
        ),
        const SizedBox(height: 16),
        CampoTexto(
          dica: 'Buscar por nome ou email...',
          icone: Icons.search,
          acao: TextInputAction.search,
          onChanged: (v) => setState(() => busca = v),
        ),
        const SizedBox(height: 12),
        // filtros ficam recolhidos pra lista aparecer logo (no figma ocupam meia tela)
        ExpansionTile(
          // fundo e borda no próprio tile: um Container com cor por fora
          // esconderia o efeito de toque do ListTile interno
          backgroundColor: corFundoCard,
          collapsedBackgroundColor: corFundoCard,
          shape: _bordaFiltros,
          collapsedShape: _bordaFiltros,
          leading: const Icon(Icons.filter_alt_outlined, color: corTexto),
          title: const Text('Filtros', style: TextStyle(fontWeight: FontWeight.w600)),
          childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          expandedCrossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Idade: ${idade.start.round()} - ${idade.end.round()} anos',
              style: const TextStyle(fontSize: 14, color: corCinza),
            ),
            RangeSlider(
              values: idade,
              min: 0,
              max: 18,
              divisions: 18,
              activeColor: Colors.black,
              labels: RangeLabels('${idade.start.round()}', '${idade.end.round()}'),
              onChanged: (v) => setState(() => idade = v),
            ),
            CampoSelecao<String>(
              label: 'Modalidade',
              valor: modalidade,
              opcoes: {todos: 'Todas', for (final m in modalidades) m: m},
              onChanged: (v) => setState(() => modalidade = v),
            ),
            const SizedBox(height: 12),
            CampoSelecao<String>(
              label: 'Turma',
              valor: turma,
              opcoes: {todos: 'Todas', for (final t in nomesTurmas) t: t},
              onChanged: (v) => setState(() => turma = v),
            ),
            const SizedBox(height: 12),
            CampoSelecao<String>(
              label: 'Status Pagamento',
              valor: pagamento?.name ?? todos,
              opcoes: {todos: 'Todos', for (final s in StatusPagamento.values) s.name: s.rotulo},
              onChanged: (v) => setState(() {
                pagamento = StatusPagamento.values.where((s) => s.name == v).firstOrNull;
              }),
            ),
          ],
        ),
        const SizedBox(height: 16),
        if (lista.isEmpty)
          const EstadoVazio(icone: Icons.person_search_outlined, texto: 'Nenhum atleta encontrado'),
        for (final a in lista) ...[
          CardAtleta(atleta: a, onEditar: () => _abrirFormulario(a), onExcluir: () => _excluir(a)),
          const SizedBox(height: 12),
        ],
      ],
    );
  }
}
