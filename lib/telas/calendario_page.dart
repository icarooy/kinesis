import 'package:flutter/material.dart';

import '../dados/atleta.dart';
import '../dados/chamada.dart';
import '../dados/evento.dart';
import '../dados/turma.dart';
import '../servicos/repositorio.dart';
import '../tema/cores.dart';
import '../utils/avisos.dart';
import '../utils/formatos.dart';
import '../widgets/calendario.dart';
import '../widgets/dialogos.dart';
import '../widgets/tela_aba.dart';
import 'app_shell.dart';
import 'chamada_page.dart';
import 'formularios/evento_form_page.dart';

/// Calendário do mês + eventos do dia escolhido.
/// O clube pode adicionar eventos; o aluno só visualiza.
class CalendarioPage extends StatefulWidget {
  final String clubeId;
  final List<Evento> eventos;
  final List<Turma> turmas;
  final List<Atleta> atletas;
  final List<Chamada> chamadas;
  final bool podeAdicionar;

  const CalendarioPage({
    super.key,
    this.clubeId = '',
    required this.eventos,
    this.turmas = const [],
    this.atletas = const [],
    this.chamadas = const [],
    this.podeAdicionar = false,
  });

  @override
  State<CalendarioPage> createState() => _CalendarioPageState();
}

class _CalendarioPageState extends State<CalendarioPage> {
  DateTime selecionado = DateTime.now();
  late final List<Evento> eventos = [...widget.eventos];
  late final Map<String, Chamada> chamadas = {for (final c in widget.chamadas) c.eventoId: c};
  late DateTime mes = DateTime(selecionado.year, selecionado.month);

  Future<void> _abrirFormulario([Evento? evento]) async {
    final salvo = await Navigator.push<Evento>(
      context,
      MaterialPageRoute(
        builder: (_) => EventoFormPage(
          clubeId: widget.clubeId,
          evento: evento,
          turmas: widget.turmas,
          dia: selecionado,
        ),
      ),
    );
    if (salvo == null || !mounted) return;
    setState(() {
      final i = eventos.indexWhere((e) => e.id == salvo.id);
      i >= 0 ? eventos[i] = salvo : eventos.add(salvo);
      // mostra o dia do evento salvo
      selecionado = salvo.data;
      mes = DateTime(salvo.data.year, salvo.data.month);
    });
    mostrarAviso(context, evento == null ? 'Evento adicionado!' : 'Evento atualizado!');
  }

  void _adicionar() => _abrirFormulario();

  Future<void> _chamada(Evento evento) async {
    final salva = await Navigator.push<Chamada>(
      context,
      MaterialPageRoute(
        builder: (_) => ChamadaPage(
          clubeId: widget.clubeId,
          evento: evento,
          atletas: chamaveis(evento.turmaId, widget.atletas),
          anterior: chamadas[evento.id],
        ),
      ),
    );
    if (salva == null || !mounted) return;
    setState(() => chamadas[salva.eventoId] = salva);
    // frequência e presença das turmas mudaram: recalcula a Home e o resto
    await AppShell.recarregar(context);
  }

  Future<void> _acoes(Evento evento) async {
    final feita = chamadas.containsKey(evento.id);
    final escolha = await escolherOpcao<String>(context, titulo: evento.titulo, [
      Opcao(
        'chamada',
        Icons.fact_check_outlined,
        feita
            ? 'Editar chamada (${chamadas[evento.id]!.presentes.length} presentes)'
            : 'Fazer chamada',
      ),
      const Opcao('editar', Icons.edit_outlined, 'Editar evento'),
      const Opcao('excluir', Icons.delete_outline, 'Excluir evento', perigosa: true),
    ]);
    if (!mounted) return;
    if (escolha == 'chamada') return _chamada(evento);
    if (escolha == 'editar') return _abrirFormulario(evento);
    if (escolha != 'excluir') return;
    final ok = await confirmar(
      context,
      titulo: 'Excluir evento?',
      texto: '"${evento.titulo}" será removido do calendário.',
    );
    if (!ok || !mounted) return;
    try {
      await Repositorio.de(context).excluirEvento(widget.clubeId, evento.id);
      if (mounted) setState(() => eventos.remove(evento));
    } on ErroApp catch (e) {
      if (mounted) mostrarAviso(context, e.mensagem);
    }
  }

  Widget _botaoAdicionar({bool compacto = false}) {
    final estilo = compacto
        ? OutlinedButton.styleFrom(
            foregroundColor: corTexto,
            side: const BorderSide(color: corBorda),
            backgroundColor: Colors.white,
          )
        : FilledButton.styleFrom(backgroundColor: Colors.black, foregroundColor: Colors.white);
    final rotulo = Text(compacto ? 'Adicionar Evento' : 'Adicionar evento');
    return compacto
        ? OutlinedButton.icon(
            onPressed: _adicionar,
            style: estilo,
            icon: const Icon(Icons.add, size: 18),
            label: rotulo,
          )
        : FilledButton.icon(
            onPressed: _adicionar,
            style: estilo,
            icon: const Icon(Icons.add, size: 18),
            label: rotulo,
          );
  }

  @override
  Widget build(BuildContext context) {
    final doDia = eventos.where((e) => mesmoDia(e.data, selecionado)).toList()
      ..sort((a, b) => a.data.compareTo(b.data));

    return TelaAba(
      titulo: 'Calendário',
      subtitulo: widget.podeAdicionar ? null : 'Veja os eventos do seu clube',
      acao: widget.podeAdicionar ? _botaoAdicionar() : null,
      children: [
        CalendarioMes(
          mes: mes,
          selecionado: selecionado,
          eventos: eventos,
          onSelecionar: (d) => setState(() => selecionado = d),
          onTrocarMes: (m) => setState(() => mes = m),
        ),
        const SizedBox(height: 24),
        Text(
          'Eventos - ${selecionado.day} de ${nomesMeses[selecionado.month - 1]}',
          style: estiloTitulo(18),
        ),
        const SizedBox(height: 12),
        ListaEventos(
          eventos: doDia,
          vazio: 'Nenhum evento neste dia',
          acaoVazio: widget.podeAdicionar ? _botaoAdicionar(compacto: true) : null,
          onTap: widget.podeAdicionar ? _acoes : null,
        ),
      ],
    );
  }
}
