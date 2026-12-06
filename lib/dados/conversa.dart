/// Uma conversa da lista (chat geral do clube ou chat de turma).
class Conversa {
  /// Id do documento no Firestore ('' nos dados de exemplo).
  final String id;
  final String titulo;
  final String ultimaMensagem;
  final DateTime data;
  final int naoLidas;
  final bool geral;

  const Conversa({
    this.id = '',
    required this.titulo,
    required this.ultimaMensagem,
    required this.data,
    this.naoLidas = 0,
    this.geral = false,
  });
}

// TODO: trocar pelos dados do backend
List<Conversa> conversasExemplo() {
  final agora = DateTime.now();
  return [
    Conversa(
      titulo: 'Chat Geral',
      ultimaMensagem: 'Alguém sabe o horário do jogo?',
      data: agora.subtract(const Duration(minutes: 34)),
      naoLidas: 2,
      geral: true,
    ),
    Conversa(
      titulo: 'Sub-15 Masculino',
      ultimaMensagem: 'Treino confirmado para amanhã!',
      data: agora.subtract(const Duration(hours: 2)),
    ),
    Conversa(
      titulo: 'Sub-17 Feminino',
      ultimaMensagem: 'Parabéns pela vitória meninas!',
      data: agora.subtract(const Duration(hours: 5)),
      naoLidas: 1,
    ),
    Conversa(
      titulo: 'Adulto Misto',
      ultimaMensagem: 'Confirmem presença no evento de sábado',
      data: agora.subtract(const Duration(hours: 8)),
    ),
  ];
}
