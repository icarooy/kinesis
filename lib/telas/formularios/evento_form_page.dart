import 'package:flutter/material.dart';

import '../../dados/evento.dart';
import '../../dados/turma.dart';
import '../../servicos/repositorio.dart';
import '../../utils/validadores.dart';
import '../../widgets/botao_primario.dart';
import '../../widgets/campo_selecao.dart';
import '../../widgets/campo_texto.dart';
import '../../widgets/campos_extras.dart';
import '../../widgets/tela_formulario.dart';
import 'salvar_formulario.dart';

/// Novo evento / editar evento do calendário (treino, jogo, reunião...).
class EventoFormPage extends StatefulWidget {
  final String clubeId;
  final Evento? evento;
  final List<Turma> turmas;

  /// Dia já escolhido no calendário (para evento novo).
  final DateTime? dia;

  const EventoFormPage({
    super.key,
    required this.clubeId,
    this.evento,
    required this.turmas,
    this.dia,
  });

  @override
  State<EventoFormPage> createState() => _EventoFormPageState();
}

class _EventoFormPageState extends State<EventoFormPage>
    with SalvarFormulario<EventoFormPage, Evento> {
  static const todas = '';

  Evento? get e => widget.evento;
  late final _titulo = TextEditingController(text: e?.titulo);
  late final _local = TextEditingController(text: e?.local);
  late DateTime? data = e?.data ?? widget.dia;
  late TimeOfDay? hora = e == null ? null : TimeOfDay.fromDateTime(e!.data);
  late String turmaId = e?.turmaId ?? todas;

  @override
  void dispose() {
    _titulo.dispose();
    _local.dispose();
    super.dispose();
  }

  @override
  Future<Evento> gravar(Repositorio repo) {
    final turma = widget.turmas.where((t) => t.id == turmaId).firstOrNull;
    return repo.salvarEvento(
      widget.clubeId,
      Evento(
        id: e?.id ?? '',
        titulo: _titulo.text,
        turma: turma?.nome ?? 'Todas as turmas',
        turmaId: turma?.id,
        data: DateTime(data!.year, data!.month, data!.day, hora!.hour, hora!.minute),
        local: _local.text,
      ),
    );
  }

  static const _espaco = SizedBox(height: 16);

  @override
  Widget build(BuildContext context) {
    return TelaFormulario(
      formKey: formKey,
      titulo: e == null ? 'Novo Evento' : 'Editar Evento',
      children: [
        CampoTexto(
          label: 'Título',
          dica: 'Ex.: Treino Sub-15, Jogo Amistoso',
          icone: Icons.event_outlined,
          controller: _titulo,
          capitalizacao: TextCapitalization.sentences,
          validator: (v) => Validadores.obrigatorio(v, 'Título'),
        ),
        _espaco,
        CampoSelecao<String>(
          label: 'Turma',
          valor: turmaId,
          opcoes: {todas: 'Todas as turmas', for (final t in widget.turmas) t.id: t.nome},
          onChanged: (v) => setState(() => turmaId = v),
        ),
        _espaco,
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 3,
              child: CampoData(
                label: 'Data',
                valor: data,
                primeira: DateTime.now().subtract(const Duration(days: 30)),
                onChanged: (d) => setState(() => data = d),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 2,
              child: CampoHora(
                label: 'Hora',
                valor: hora,
                onChanged: (h) => setState(() => hora = h),
              ),
            ),
          ],
        ),
        _espaco,
        CampoTexto(
          label: 'Local',
          dica: 'Ex.: Campo 1, Estádio Municipal',
          icone: Icons.place_outlined,
          controller: _local,
          acao: TextInputAction.done,
          capitalizacao: TextCapitalization.words,
          validator: (v) => Validadores.obrigatorio(v, 'Local'),
        ),
        const SizedBox(height: 32),
        BotaoPrimario(
          texto: e == null ? 'Adicionar Evento' : 'Salvar Alterações',
          icone: e == null ? Icons.add : Icons.save_outlined,
          carregando: salvando,
          onPressed: salvar,
        ),
      ],
    );
  }
}
