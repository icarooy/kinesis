/// Publicação do feed de Atividades do clube.
class Publicacao {
  /// Id do documento no Firestore ('' nos dados de exemplo).
  final String id;
  final String autor;
  final String texto;
  final DateTime data;
  final String? imagemUrl;
  final int curtidas;
  final int comentarios;
  final bool curtida;

  const Publicacao({
    this.id = '',
    required this.autor,
    required this.texto,
    required this.data,
    this.imagemUrl,
    this.curtidas = 0,
    this.comentarios = 0,
    this.curtida = false,
  });

  Publicacao alternarCurtida() => Publicacao(
    id: id,
    autor: autor,
    texto: texto,
    data: data,
    imagemUrl: imagemUrl,
    curtidas: curtidas + (curtida ? -1 : 1),
    comentarios: comentarios,
    curtida: !curtida,
  );

  /// Cópia com o id do documento recém-criado.
  Publicacao comId(String novoId) => Publicacao(
    id: novoId,
    autor: autor,
    texto: texto,
    data: data,
    imagemUrl: imagemUrl,
    curtidas: curtidas,
    comentarios: comentarios,
    curtida: curtida,
  );
}

// TODO: trocar pelos dados do backend (as imagens do figma ainda não estão no projeto)
List<Publicacao> publicacoesExemplo() {
  final agora = DateTime.now();
  return [
    Publicacao(
      autor: 'Esportiva FC',
      texto: 'Grande vitória do Sub-15! Parabéns a todos os atletas pelo empenho! 🏆⚽',
      data: agora.subtract(const Duration(hours: 2)),
      curtidas: 2,
      comentarios: 1,
    ),
    Publicacao(
      autor: 'Esportiva FC',
      texto: 'Lembrete: Treino amanhã às 14h. Não esqueçam de trazer água e protetor solar! ☀️',
      data: agora.subtract(const Duration(hours: 5)),
    ),
    Publicacao(
      autor: 'Esportiva FC',
      texto: 'Novos uniformes chegaram! Passem pela secretaria para retirar o seu.',
      data: agora.subtract(const Duration(days: 1)),
      curtidas: 4,
      comentarios: 1,
    ),
  ];
}
