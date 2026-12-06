import 'package:flutter/material.dart';

import '../dados/evento.dart';
import '../tema/cores.dart';
import '../utils/formatos.dart';
import 'elementos.dart';

/// Faixa com os próximos 7 dias ("Calendário da Semana").
/// Dias com evento ganham um pontinho; o dia selecionado fica preto.
class SemanaCalendario extends StatelessWidget {
  final DateTime inicio;
  final DateTime selecionado;
  final List<Evento> eventos;
  final ValueChanged<DateTime>? onSelecionar;

  const SemanaCalendario({
    super.key,
    required this.inicio,
    required this.selecionado,
    required this.eventos,
    this.onSelecionar,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: decoracaoCard(),
      child: Row(
        children: [
          for (var i = 0; i < 7; i++)
            Expanded(child: _dia(DateTime(inicio.year, inicio.month, inicio.day + i))),
        ],
      ),
    );
  }

  Widget _dia(DateTime dia) {
    final ativo = mesmoDia(dia, selecionado);
    final temEvento = eventos.any((e) => mesmoDia(e.data, dia));
    final corTextoDia = ativo ? Colors.white : corTexto;

    return GestureDetector(
      onTap: onSelecionar == null ? null : () => onSelecionar!(dia),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 2),
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: ativo ? Colors.black : (temEvento ? Colors.white : Colors.transparent),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Text(
              iniciaisDias[dia.weekday % 7],
              style: TextStyle(fontSize: 11, color: ativo ? Colors.white70 : corCinza),
            ),
            const SizedBox(height: 4),
            Text(
              '${dia.day}',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: corTextoDia),
            ),
            const SizedBox(height: 4),
            Container(
              width: 4,
              height: 4,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: temEvento ? corTextoDia : Colors.transparent,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Card de evento ("Treino Sub-15 / Sub-15 Masculino / 14:00 • Campo 1  [Amanhã]").
class CardEvento extends StatelessWidget {
  final Evento evento;
  final VoidCallback? onTap;
  const CardEvento(this.evento, {super.key, this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(raioPadrao),
        child: Ink(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: decoracaoCard(),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      evento.titulo,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: corTexto,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(evento.turma, style: const TextStyle(fontSize: 14, color: corCinza)),
                    const SizedBox(height: 8),
                    Text(
                      '${hora(evento.data)} • ${evento.local}',
                      style: const TextStyle(fontSize: 14, color: corCinza),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Etiqueta(diaRelativo(evento.data)),
            ],
          ),
        ),
      ),
    );
  }
}

/// Lista de eventos com estado vazio — usada na Home e no Calendário.
class ListaEventos extends StatelessWidget {
  final List<Evento> eventos;
  final String vazio;
  final Widget? acaoVazio;
  final ValueChanged<Evento>? onTap;

  const ListaEventos({
    super.key,
    required this.eventos,
    this.vazio = 'Nenhum evento agendado',
    this.acaoVazio,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    if (eventos.isEmpty) {
      return EstadoVazio(icone: Icons.event_busy_outlined, texto: vazio, acao: acaoVazio);
    }
    return Column(
      children: [
        for (var i = 0; i < eventos.length; i++) ...[
          if (i > 0) const SizedBox(height: 12),
          CardEvento(eventos[i], onTap: onTap == null ? null : () => onTap!(eventos[i])),
        ],
      ],
    );
  }
}

/// Calendário do mês com setas de navegação (aba Calendário).
class CalendarioMes extends StatelessWidget {
  final DateTime mes;
  final DateTime selecionado;
  final List<Evento> eventos;
  final ValueChanged<DateTime> onSelecionar;
  final ValueChanged<DateTime> onTrocarMes;

  const CalendarioMes({
    super.key,
    required this.mes,
    required this.selecionado,
    required this.eventos,
    required this.onSelecionar,
    required this.onTrocarMes,
  });

  @override
  Widget build(BuildContext context) {
    final primeiro = DateTime(mes.year, mes.month, 1);
    final diasNoMes = DateTime(mes.year, mes.month + 1, 0).day;
    final vazios = primeiro.weekday % 7; // domingo = 0
    final celulas = ((vazios + diasNoMes) / 7).ceil() * 7;

    return Column(
      children: [
        Row(
          children: [
            IconButton(
              tooltip: 'Mês anterior',
              icon: const Icon(Icons.arrow_back, color: corTexto),
              onPressed: () => onTrocarMes(DateTime(mes.year, mes.month - 1)),
            ),
            Expanded(
              child: Text(mesAno(mes), textAlign: TextAlign.center, style: estiloTitulo(22)),
            ),
            IconButton(
              tooltip: 'Próximo mês',
              icon: const Icon(Icons.arrow_forward, color: corTexto),
              onPressed: () => onTrocarMes(DateTime(mes.year, mes.month + 1)),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(raioPadrao),
            border: Border.all(color: corBorda),
          ),
          child: Column(
            children: [
              Container(
                color: corFundoCard,
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Row(
                  children: [
                    for (final d in nomesDiasCurtos)
                      Expanded(
                        child: Text(
                          d,
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 12, color: corCinza),
                        ),
                      ),
                  ],
                ),
              ),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                padding: EdgeInsets.zero,
                itemCount: celulas,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 7),
                itemBuilder: (_, i) {
                  final n = i - vazios + 1;
                  if (n < 1 || n > diasNoMes) return const SizedBox();
                  return _celula(DateTime(mes.year, mes.month, n));
                },
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _celula(DateTime dia) {
    final ativo = mesmoDia(dia, selecionado);
    final temEvento = eventos.any((e) => mesmoDia(e.data, dia));
    final cor = ativo ? Colors.white : corTexto;

    return InkWell(
      onTap: () => onSelecionar(dia),
      child: Container(
        decoration: BoxDecoration(
          color: ativo ? Colors.black : Colors.white,
          border: Border.all(color: corBorda, width: 0.5),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              '${dia.day}',
              style: TextStyle(
                fontSize: 15,
                fontWeight: ativo ? FontWeight.w700 : FontWeight.w400,
                color: cor,
              ),
            ),
            const SizedBox(height: 2),
            Container(
              width: 4,
              height: 4,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: temEvento ? cor : Colors.transparent,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
