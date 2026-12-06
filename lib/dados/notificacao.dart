import 'package:flutter/material.dart';

/// Notificação do sino da tela inicial.
class Notificacao {
  /// Id do documento no Firestore ('' nos dados de exemplo).
  final String id;
  final IconData icone;
  final String titulo;
  final String texto;
  final DateTime data;
  final bool lida;

  const Notificacao({
    this.id = '',
    required this.icone,
    required this.titulo,
    required this.texto,
    required this.data,
    this.lida = false,
  });

  Notificacao marcarLida() =>
      Notificacao(id: id, icone: icone, titulo: titulo, texto: texto, data: data, lida: true);
}

// TODO: trocar pelos dados do backend
List<Notificacao> notificacoesClubeExemplo() {
  final agora = DateTime.now();
  DateTime ha(int horas) => agora.subtract(Duration(hours: horas));
  return [
    Notificacao(
      icone: Icons.person_add_alt_outlined,
      titulo: 'Novo Atleta Cadastrado',
      texto: 'Rafael Alves foi cadastrado e aguarda alocação em uma turma.',
      data: ha(2),
    ),
    Notificacao(
      icone: Icons.cake_outlined,
      titulo: 'Aniversariante do Dia',
      texto: 'Hoje é aniversário de Maria Costa (15 anos)! 🎂',
      data: ha(3),
      lida: true,
    ),
    Notificacao(
      icone: Icons.attach_money,
      titulo: 'Pagamento Atrasado',
      texto: 'Ana Oliveira está com pagamento em atraso há 5 dias.',
      data: ha(5),
    ),
    Notificacao(
      icone: Icons.calendar_today_outlined,
      titulo: 'Baixa Confirmação de Presença',
      texto: 'Treino de Vôlei amanhã tem apenas 40% de confirmações.',
      data: ha(6),
    ),
    Notificacao(
      icone: Icons.medical_services_outlined,
      titulo: 'Atestado Médico Vencido',
      texto: '3 atletas estão com atestado médico vencido ou próximo do vencimento.',
      data: ha(24),
    ),
    Notificacao(
      icone: Icons.payments_outlined,
      titulo: 'Pagamento Confirmado',
      texto: 'Beatriz Lima realizou o pagamento da mensalidade.',
      data: ha(48),
      lida: true,
    ),
  ];
}

List<Notificacao> notificacoesAlunoExemplo() {
  final agora = DateTime.now();
  DateTime ha(int horas) => agora.subtract(Duration(hours: horas));
  return [
    Notificacao(
      icone: Icons.schedule,
      titulo: 'Lembrete: Treino em 1 hora',
      texto: 'Seu treino de Futebol começa às 14:00 no Campo Principal.',
      data: ha(1),
    ),
    Notificacao(
      icone: Icons.event_outlined,
      titulo: 'Novo Treino Agendado',
      texto: 'Treino extra de preparação física foi agendado para sábado.',
      data: ha(4),
    ),
    Notificacao(
      icone: Icons.attach_money,
      titulo: 'Mensalidade Próxima do Vencimento',
      texto: 'Sua mensalidade vence em 3 dias. Evite atrasos!',
      data: ha(5),
    ),
    Notificacao(
      icone: Icons.campaign_outlined,
      titulo: 'Anúncio do Clube',
      texto: 'Campeonato interno de Futebol será realizado no próximo mês.',
      data: ha(6),
    ),
    Notificacao(
      icone: Icons.medical_services_outlined,
      titulo: 'Atestado Médico Vencendo',
      texto: 'Seu atestado médico vence em 15 dias. Renove o quanto antes.',
      data: ha(12),
    ),
    Notificacao(
      icone: Icons.emoji_events_outlined,
      titulo: 'Subiu no Ranking!',
      texto: 'Parabéns! Você subiu para a 3ª posição no ranking.',
      data: ha(48),
      lida: true,
    ),
  ];
}
