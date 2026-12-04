import 'package:flutter/material.dart';

import '../dados/turma.dart';
import '../tema/cores.dart';
import 'elementos.dart';

/// Ícone de cada modalidade (usado nos cards de turma).
IconData iconeModalidade(String modalidade) {
  final m = modalidade.toLowerCase();
  if (m.contains('vôlei') || m.contains('volei')) return Icons.sports_volleyball;
  if (m.contains('basquete')) return Icons.sports_basketball;
  if (m.contains('natação') || m.contains('natacao')) return Icons.pool;
  if (m.contains('futebol') || m.contains('futsal')) return Icons.sports_soccer;
  return Icons.sports;
}

/// Ícone da modalidade num quadrado preto.
class IconeModalidade extends StatelessWidget {
  final String modalidade;
  final double tamanho;
  const IconeModalidade(this.modalidade, {super.key, this.tamanho = 56});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: tamanho,
      height: tamanho,
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(tamanho * 0.25),
      ),
      child: Icon(iconeModalidade(modalidade), color: Colors.white, size: tamanho * 0.5),
    );
  }
}

/// Card de turma da Home do clube: atletas, vitórias, presença, local e horário.
class CardResumoTurma extends StatelessWidget {
  final Turma turma;
  final VoidCallback? onTap;

  const CardResumoTurma({super.key, required this.turma, this.onTap});

  @override
  Widget build(BuildContext context) {
    final t = turma;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(raioPadrao),
        child: Ink(
          padding: const EdgeInsets.all(20),
          decoration: decoracaoCard(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  IconeModalidade(t.modalidade),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(t.nome, style: estiloTitulo(18)),
                        Text(t.modalidade, style: const TextStyle(fontSize: 14, color: corCinza)),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Grade(
                colunas: 3,
                espaco: 8,
                children: [
                  MiniNumero(valor: '${t.atletas}', rotulo: 'Atletas'),
                  MiniNumero(valor: '${t.vitorias}', rotulo: 'Vitórias'),
                  MiniNumero(valor: '${t.presenca}%', rotulo: 'Presença'),
                ],
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 12,
                runSpacing: 6,
                children: [
                  IconeTexto(Icons.place_outlined, t.local, tamanho: 13),
                  IconeTexto(
                    Icons.schedule,
                    t.dias.isEmpty ? t.horario : '${t.dias} ${t.horario}',
                    tamanho: 13,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
