/// Mensagem do chat ou comentário de uma publicação.
class Mensagem {
  final String id;
  final String autorId;
  final String autorNome;
  final String texto;
  final DateTime data;

  const Mensagem({
    this.id = '',
    required this.autorId,
    required this.autorNome,
    required this.texto,
    required this.data,
  });
}
