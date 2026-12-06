import 'package:flutter/material.dart';

import '../dados/atleta.dart';
import '../tema/cores.dart';
import '../widgets/campo_selecao.dart';
import '../widgets/elementos.dart';
import '../widgets/seletor_segmentado.dart';
import '../widgets/tela_aba.dart';

enum VisaoRanking { geral, estatisticas }

/// Ranking de atletas por pontos, com filtro de modalidade e turma.
class RankingPage extends StatefulWidget {
  final List<Atleta> atletas;
  const RankingPage({super.key, required this.atletas});

  @override
  State<RankingPage> createState() => _RankingPageState();
}

class _RankingPageState extends State<RankingPage> {
  static const todas = '';
  String modalidade = todas;
  String turma = todas;
  VisaoRanking visao = VisaoRanking.geral;

  // ouro, prata, bronze
  static const _medalhas = [Color(0xFFF0B100), Color(0xFF99A1AF), Color(0xFFFF6900)];

  @override
  Widget build(BuildContext context) {
    final modalidades = widget.atletas.map((a) => a.modalidade).toSet().toList()..sort();
    final turmas = widget.atletas.map((a) => a.turma).whereType<String>().toSet().toList()..sort();
    final lista =
        widget.atletas
            .where(
              (a) =>
                  (modalidade == todas || a.modalidade == modalidade) &&
                  (turma == todas || a.turma == turma),
            )
            .toList()
          ..sort((a, b) => b.pontos.compareTo(a.pontos));

    return TelaAba(
      cabecalho: const CabecalhoEscuro(
        icone: Icons.emoji_events_outlined,
        titulo: 'Ranking',
        subtitulo: 'Acompanhe o desempenho dos atletas',
      ),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      children: [
        CampoSelecao<String>(
          label: 'Modalidade',
          valor: modalidade,
          opcoes: {todas: 'Todas', for (final m in modalidades) m: m},
          onChanged: (v) => setState(() => modalidade = v),
        ),
        const SizedBox(height: 12),
        CampoSelecao<String>(
          label: 'Turma',
          valor: turma,
          opcoes: {todas: 'Todas', for (final t in turmas) t: t},
          onChanged: (v) => setState(() => turma = v),
        ),
        const SizedBox(height: 20),
        SeletorSegmentado<VisaoRanking>(
          opcoes: const {VisaoRanking.geral: 'Geral', VisaoRanking.estatisticas: 'Estatísticas'},
          valor: visao,
          onChanged: (v) => setState(() => visao = v),
        ),
        const SizedBox(height: 16),
        if (lista.isEmpty)
          const EstadoVazio(icone: Icons.emoji_events_outlined, texto: 'Nenhum atleta neste filtro')
        else if (visao == VisaoRanking.geral)
          for (var i = 0; i < lista.length; i++) ...[
            _linha(i + 1, lista[i]),
            const SizedBox(height: 10),
          ]
        else
          _estatisticas(lista),
      ],
    );
  }

  Widget _linha(int posicao, Atleta a) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(raioPadrao),
        border: Border.all(color: corBorda),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 32,
            child: posicao <= 3
                ? Icon(
                    Icons.workspace_premium,
                    color: _medalhas[posicao - 1],
                    semanticLabel: '$posicaoº',
                  )
                : Text(
                    '#$posicao',
                    style: const TextStyle(fontWeight: FontWeight.w600, color: corCinzaClaro),
                  ),
          ),
          const SizedBox(width: 12),
          AvatarInicial(a.nome, tamanho: 44, escuro: false),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  a.nome,
                  style: const TextStyle(fontWeight: FontWeight.w600, color: corTexto),
                ),
                Text(a.modalidade, style: const TextStyle(fontSize: 13, color: corCinza)),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text('${a.pontos}', style: estiloTitulo(22)),
              const Text('pontos', style: TextStyle(fontSize: 12, color: corCinza)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _estatisticas(List<Atleta> lista) {
    final total = lista.fold<int>(0, (s, a) => s + a.pontos);
    return Grade(
      children: [
        CardNumero(icone: Icons.group_outlined, valor: '${lista.length}', rotulo: 'Atletas'),
        CardNumero(icone: Icons.functions, valor: '$total', rotulo: 'Pontos no total'),
        CardNumero(
          icone: Icons.trending_up,
          valor: (total / lista.length).toStringAsFixed(1).replaceAll('.', ','),
          rotulo: 'Média por atleta',
        ),
        CardNumero(
          escuro: true,
          icone: Icons.emoji_events_outlined,
          valor: lista.first.nome.split(' ').first,
          rotulo: 'Líder',
        ),
      ],
    );
  }
}
