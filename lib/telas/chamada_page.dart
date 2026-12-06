import 'package:flutter/material.dart';

import '../dados/atleta.dart';
import '../dados/chamada.dart';
import '../dados/evento.dart';
import '../servicos/repositorio.dart';
import '../tema/cores.dart';
import '../utils/avisos.dart';
import '../utils/formatos.dart';
import '../widgets/botao_primario.dart';
import '../widgets/elementos.dart';
import '../widgets/tela_aba.dart';

/// Lista de presença de um evento. A frequência dos atletas e a presença
/// das turmas são calculadas a partir das chamadas salvas.
class ChamadaPage extends StatefulWidget {
  final String clubeId;
  final Evento evento;

  /// Atletas que devem estar na lista (a turma do evento, ou todos com turma).
  final List<Atleta> atletas;
  final Chamada? anterior;

  const ChamadaPage({
    super.key,
    required this.clubeId,
    required this.evento,
    required this.atletas,
    this.anterior,
  });

  @override
  State<ChamadaPage> createState() => _ChamadaPageState();
}

class _ChamadaPageState extends State<ChamadaPage> {
  // reabrindo uma chamada: mantém quem já estava marcado
  late final Set<String> presentes = {...?widget.anterior?.presentes};
  bool salvando = false;

  bool get _todos => presentes.length == widget.atletas.length;

  Future<void> _salvar() async {
    setState(() => salvando = true);
    final chamada = Chamada(
      eventoId: widget.evento.id,
      turmaId: widget.evento.turmaId,
      data: widget.evento.data,
      chamados: {for (final a in widget.atletas) a.id},
      presentes: presentes,
    );
    try {
      await Repositorio.de(context).salvarChamada(widget.clubeId, chamada);
      if (!mounted) return;
      mostrarAviso(context, 'Chamada salva: ${presentes.length} de ${widget.atletas.length}.');
      Navigator.pop(context, chamada);
    } on ErroApp catch (e) {
      if (mounted) mostrarAviso(context, e.mensagem);
    } finally {
      if (mounted) setState(() => salvando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final e = widget.evento;
    final total = widget.atletas.length;

    return TelaAba(
      titulo: 'Chamada',
      subtitulo: '${e.titulo} • ${dataCurta(e.data)} às ${hora(e.data)}',
      children: [
        if (total == 0)
          const EstadoVazio(
            icone: Icons.group_off_outlined,
            texto:
                'Nenhum atleta nesta turma.\nColoque atletas na turma em Gerenciamento de Atletas.',
          )
        else ...[
          Grade(
            children: [
              CardNumero(
                valor: '${presentes.length}',
                rotulo: 'Presentes',
                tom: Tom.sucesso,
                compacto: true,
              ),
              CardNumero(
                valor: '${total - presentes.length}',
                rotulo: 'Faltas',
                tom: total == presentes.length ? null : Tom.erro,
                compacto: true,
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(child: Text(e.turma, style: estiloTitulo(18))),
              TextButton(
                onPressed: () => setState(
                  () => _todos
                      ? presentes.clear()
                      : presentes.addAll(widget.atletas.map((a) => a.id)),
                ),
                style: TextButton.styleFrom(foregroundColor: corTexto),
                child: Text(_todos ? 'Desmarcar todos' : 'Marcar todos'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          for (final a in widget.atletas) ...[
            _LinhaPresenca(
              atleta: a,
              presente: presentes.contains(a.id),
              onChanged: (v) => setState(() => v ? presentes.add(a.id) : presentes.remove(a.id)),
            ),
            const SizedBox(height: 8),
          ],
          const SizedBox(height: 24),
          BotaoPrimario(
            texto: 'Salvar Chamada',
            icone: Icons.check,
            carregando: salvando,
            onPressed: _salvar,
          ),
        ],
      ],
    );
  }
}

class _LinhaPresenca extends StatelessWidget {
  final Atleta atleta;
  final bool presente;
  final ValueChanged<bool> onChanged;

  const _LinhaPresenca({required this.atleta, required this.presente, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final tom = presente ? Tom.sucesso : Tom.neutro;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => onChanged(!presente),
        borderRadius: BorderRadius.circular(12),
        child: Ink(
          padding: const EdgeInsets.fromLTRB(12, 8, 4, 8),
          decoration: BoxDecoration(
            color: presente ? tom.fundo : Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: presente ? tom.borda : corBorda),
          ),
          child: Row(
            children: [
              AvatarInicial(atleta.nome, tamanho: 40, escuro: presente),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(atleta.nome, style: const TextStyle(fontWeight: FontWeight.w600)),
                    Text(
                      presente ? 'Presente' : 'Falta',
                      style: TextStyle(fontSize: 12, color: presente ? tom.texto : corCinza),
                    ),
                  ],
                ),
              ),
              Checkbox(
                value: presente,
                activeColor: Colors.black,
                onChanged: (v) => onChanged(v ?? false),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
