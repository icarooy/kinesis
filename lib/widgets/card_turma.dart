import 'package:flutter/material.dart';

import '../dados/turma.dart';
import '../tema/cores.dart';

/// Card de turma da tela de gerenciamento.
class CardTurma extends StatelessWidget {
  final Turma turma;
  final VoidCallback onVer;
  final VoidCallback onEditar;
  final VoidCallback onExcluir;

  const CardTurma({
    super.key,
    required this.turma,
    required this.onVer,
    required this.onEditar,
    required this.onExcluir,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 8, 16),
      decoration: decoracaoCard(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // título + código + ações
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(turma.nome, style: estiloTitulo(20)),
                    _EtiquetaCodigo(turma.codigo),
                  ],
                ),
              ),
              _acao(Icons.visibility_outlined, 'Ver turma', corTexto, onVer),
              _acao(Icons.edit_outlined, 'Editar turma', corTexto, onEditar),
              _acao(Icons.delete_outline, 'Excluir turma', corVermelho, onExcluir),
            ],
          ),
          const SizedBox(height: 4),
          Text(turma.modalidade, style: const TextStyle(fontSize: 15, color: corCinza)),
          const SizedBox(height: 16),

          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Column(
              children: [
                Row(
                  children: [
                    _info(Icons.schedule, turma.horario),
                    _info(Icons.group_outlined, '${turma.atletas} atletas'),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    _info(Icons.location_on_outlined, turma.local),
                    _info(Icons.calendar_today_outlined, '${turma.diasPorSemana} dias/semana'),
                  ],
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: Divider(height: 1, color: corBorda),
                ),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '🧑‍🏫 ${turma.professor}',
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 15, color: corCinza),
                      ),
                    ),
                    Text(
                      '👶 ${turma.categoria}',
                      style: const TextStyle(fontSize: 15, color: corCinza),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _acao(IconData icone, String dica, Color cor, VoidCallback onTap) {
    return IconButton(
      onPressed: onTap,
      tooltip: dica,
      icon: Icon(icone, color: cor, size: 22),
      visualDensity: VisualDensity.compact,
    );
  }

  Widget _info(IconData icone, String texto) {
    return Expanded(
      child: Row(
        children: [
          Icon(icone, size: 18, color: corCinza),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              texto,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 15, color: corCinza),
            ),
          ),
        ],
      ),
    );
  }
}

class _EtiquetaCodigo extends StatelessWidget {
  final String codigo;
  const _EtiquetaCodigo(this.codigo);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: corBorda),
      ),
      child: Text(codigo, style: const TextStyle(fontSize: 12, color: corTexto)),
    );
  }
}
