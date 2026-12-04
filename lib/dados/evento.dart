// [Slide Entidades] Evento do calendário: de uma turma ou de todas (turmaId null).
/// Evento do calendário (treino, jogo, reunião...).
class Evento {
  /// Id do documento no Firestore ('' nos dados de exemplo).
  final String id;
  final String titulo;

  /// Nome da turma (pra exibir) e id (null = todas as turmas).
  final String turma;
  final String? turmaId;
  final DateTime data;
  final String local;

  const Evento({
    this.id = '',
    required this.titulo,
    required this.turma,
    this.turmaId,
    required this.data,
    required this.local,
  });

  /// Cópia com o id do documento recém-criado.
  Evento comId(String novoId) =>
      Evento(id: novoId, titulo: titulo, turma: turma, turmaId: turmaId, data: data, local: local);
}

/// Eventos de hoje em diante, do mais próximo pro mais distante.
List<Evento> proximosEventos(List<Evento> eventos, {DateTime? agora}) {
  final hoje = agora ?? DateTime.now();
  final inicioDoDia = DateTime(hoje.year, hoje.month, hoje.day);
  return eventos.where((e) => !e.data.isBefore(inicioDoDia)).toList()
    ..sort((a, b) => a.data.compareTo(b.data));
}

// TODO: trocar pelos dados do backend
List<Evento> eventosExemplo() {
  final hoje = DateTime.now();
  DateTime dia(int mais, int h) => DateTime(hoje.year, hoje.month, hoje.day + mais, h);
  return [
    Evento(titulo: 'Treino Sub-15', turma: 'Sub-15 Masculino', data: dia(1, 14), local: 'Campo 1'),
    Evento(
      titulo: 'Jogo Amistoso',
      turma: 'Sub-15 Masculino',
      data: dia(3, 16),
      local: 'Estádio Municipal',
    ),
    Evento(
      titulo: 'Reunião de Pais',
      turma: 'Todas as turmas',
      data: dia(7, 19),
      local: 'Sala de Reuniões',
    ),
  ];
}
