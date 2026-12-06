import 'package:flutter/material.dart';

import '../dados/atleta.dart';
import '../dados/opcoes.dart';
import '../dados/turma.dart';
import '../tema/cores.dart';
import '../widgets/card_resumo_turma.dart';
import '../widgets/elementos.dart';
import '../widgets/tela_aba.dart';

/// "Minha Turma" do aluno: posição em campo, números, treinador, horário e colegas.
/// O clube usa a mesma tela em "Ver turma" (sem [eu], ranking e frequência).
class MinhaTurmaPage extends StatefulWidget {
  final Turma? turma;
  final Atleta? eu;
  final List<Atleta> membros;
  final int? posicaoRanking;
  final int? frequencia;

  const MinhaTurmaPage({
    super.key,
    required this.turma,
    required this.eu,
    required this.membros,
    this.posicaoRanking,
    this.frequencia,
  });

  @override
  State<MinhaTurmaPage> createState() => _MinhaTurmaPageState();
}

class _MinhaTurmaPageState extends State<MinhaTurmaPage> {
  bool mostrarCampo = false;

  @override
  Widget build(BuildContext context) {
    final turma = widget.turma;
    if (turma == null) {
      return const TelaAba(
        titulo: 'Minha Turma',
        children: [
          EstadoVazio(
            icone: Icons.group_off_outlined,
            texto: 'Você ainda não está em nenhuma turma.\nFale com o seu clube.',
          ),
        ],
      );
    }

    final eu = widget.eu;
    final membros = [...widget.membros]..sort((a, b) => a.nome.compareTo(b.nome));

    return TelaAba(
      cabecalho: Padding(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
        child: Row(
          children: [
            IconeModalidade(turma.modalidade, tamanho: 64),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(turma.nome, style: estiloTitulo(24)),
                  Text(turma.modalidade, style: const TextStyle(color: corCinza)),
                  const SizedBox(height: 4),
                  IconeTexto(Icons.group_outlined, '${turma.atletas} atletas'),
                ],
              ),
            ),
          ],
        ),
      ),
      children: [
        if (eu?.posicao != null) ...[
          Container(
            padding: const EdgeInsets.all(16),
            decoration: decoracaoCard(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    _Camisa(eu!.numero),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Sua Posição', style: estiloTitulo(16)),
                          Text(
                            '${eu.posicao} - ${nomePosicao(eu.posicao!)}',
                            style: const TextStyle(color: corCinza),
                          ),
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
                    MiniNumero(valor: '${eu.gols}', rotulo: 'Gols', centralizado: false),
                    MiniNumero(
                      valor: '${eu.assistencias}',
                      rotulo: 'Assistências',
                      centralizado: false,
                    ),
                    MiniNumero(valor: '${eu.jogos}', rotulo: 'Jogos', centralizado: false),
                  ],
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: () => setState(() => mostrarCampo = !mostrarCampo),
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.black,
                    minimumSize: const Size(0, 48),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  iconAlignment: IconAlignment.end,
                  icon: Icon(mostrarCampo ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down),
                  label: Text(mostrarCampo ? 'Ocultar Posição em Campo' : 'Ver Posição em Campo'),
                ),
                AnimatedSize(
                  duration: const Duration(milliseconds: 200),
                  child: mostrarCampo
                      ? Padding(
                          padding: const EdgeInsets.only(top: 16),
                          child: _CampoFutebol(posicao: eu.posicao!),
                        )
                      : const SizedBox(width: double.infinity),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
        ],
        if (widget.posicaoRanking != null && widget.frequencia != null) ...[
          Grade(
            children: [
              CardNumero(
                icone: Icons.emoji_events_outlined,
                valor: widget.posicaoRanking! > 0 ? '${widget.posicaoRanking}º' : '—',
                rotulo: 'Posição Ranking',
              ),
              CardNumero(
                icone: Icons.trending_up,
                valor: '${widget.frequencia}%',
                rotulo: 'Frequência',
              ),
            ],
          ),
          const SizedBox(height: 16),
        ],
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.black,
            borderRadius: BorderRadius.circular(raioPadrao),
          ),
          child: Row(
            children: [
              Container(
                width: 56,
                height: 56,
                alignment: Alignment.center,
                decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                child: Text(
                  AvatarInicial.iniciais(turma.professor, max: 2),
                  style: estiloTitulo(20),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Treinador', style: TextStyle(fontSize: 13, color: Colors.white70)),
                    Text(
                      'Prof. ${turma.professor}',
                      style: estiloTitulo(18).copyWith(color: Colors.white),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        LinhaInfo(
          icone: Icons.calendar_today_outlined,
          titulo: 'Horário de Treino',
          texto:
              '${turma.dias.isEmpty ? '${turma.diasPorSemana}x por semana' : turma.dias}, '
              '${turma.horario}',
        ),
        const SizedBox(height: 12),
        LinhaInfo(icone: Icons.place_outlined, titulo: 'Local', texto: turma.local),
        const SizedBox(height: 32),
        TituloSecao('Membros da Turma', acao: '${membros.length} atletas'),
        for (final m in membros) ...[
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: m.nome == eu?.nome ? corFundoCard : Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: m.nome == eu?.nome ? corTexto : corBorda),
            ),
            child: Row(
              children: [
                _Camisa(m.numero, clara: true),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        m.nome == eu?.nome ? '${m.nome} (você)' : m.nome,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      if (m.posicao != null)
                        Text(m.posicao!, style: const TextStyle(fontSize: 12, color: corCinza)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
        ],
      ],
    );
  }
}

/// Sigla -> nome da posição.
String nomePosicao(String sigla) => posicoes[sigla] ?? sigla;

/// Bolinha com o número da camisa.
class _Camisa extends StatelessWidget {
  final int? numero;
  final bool clara;
  const _Camisa(this.numero, {this.clara = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: clara ? 40 : 48,
      height: clara ? 40 : 48,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: clara ? const Color(0xFFF3F4F6) : Colors.black,
        shape: BoxShape.circle,
      ),
      child: Text(
        numero?.toString() ?? '-',
        style: TextStyle(
          fontWeight: FontWeight.w700,
          fontSize: clara ? 14 : 18,
          color: clara ? corTexto : Colors.white,
        ),
      ),
    );
  }
}

/// Campo de futebol simplificado com a posição do aluno marcada.
class _CampoFutebol extends StatelessWidget {
  final String posicao;
  const _CampoFutebol({required this.posicao});

  // posição relativa (x, y) no campo, com o gol do time embaixo
  static const _coordenadas = {
    'GOL': Offset(0.5, 0.92),
    'ZAG': Offset(0.5, 0.75),
    'LD': Offset(0.85, 0.7),
    'LE': Offset(0.15, 0.7),
    'VOL': Offset(0.5, 0.6),
    'MD': Offset(0.8, 0.45),
    'ME': Offset(0.2, 0.45),
    'MC': Offset(0.5, 0.4),
    'ATA': Offset(0.5, 0.15),
  };

  @override
  Widget build(BuildContext context) {
    final ponto = _coordenadas[posicao] ?? const Offset(0.5, 0.5);
    return AspectRatio(
      aspectRatio: 0.75,
      child: LayoutBuilder(
        builder: (context, c) => Stack(
          children: [
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  color: const Color(0xFF2E7D32),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: CustomPaint(painter: _LinhasCampo()),
              ),
            ),
            Positioned(
              left: ponto.dx * c.maxWidth - 18,
              top: ponto.dy * c.maxHeight - 18,
              child: Container(
                width: 36,
                height: 36,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.black, width: 2),
                ),
                child: Text(
                  posicao,
                  style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LinhasCampo extends CustomPainter {
  @override
  void paint(Canvas canvas, Size s) {
    final p = Paint()
      ..color = Colors.white70
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas.drawRect(Rect.fromLTWH(8, 8, s.width - 16, s.height - 16), p);
    canvas.drawLine(Offset(8, s.height / 2), Offset(s.width - 8, s.height / 2), p);
    canvas.drawCircle(Offset(s.width / 2, s.height / 2), s.width * 0.15, p);
    final area = Size(s.width * 0.5, s.height * 0.14);
    canvas.drawRect(Rect.fromLTWH((s.width - area.width) / 2, 8, area.width, area.height), p);
    canvas.drawRect(
      Rect.fromLTWH(
        (s.width - area.width) / 2,
        s.height - 8 - area.height,
        area.width,
        area.height,
      ),
      p,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
