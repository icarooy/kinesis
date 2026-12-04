import 'atleta.dart';

enum StatusCobranca { pendente, pago }

// [Slide Entidades] Cobrança: de um atleta ou de todos (atletaId = 'todos').
// O status sai do getter abaixo: pendente enquanto pagoEm for null.
/// Cobrança do clube (mensalidade, taxa de jogo...).
class Cobranca {
  /// Id do documento no Firestore ('' nos dados de exemplo).
  final String id;
  final String titulo;
  final String descricao;
  final double valor;
  final DateTime vencimento;
  final DateTime? pagoEm;
  final String? formaPagamento;

  /// uid do atleta cobrado, ou [paraTodos] quando vale para o clube inteiro.
  final String atletaId;
  static const paraTodos = 'todos';

  const Cobranca({
    this.id = '',
    required this.titulo,
    required this.descricao,
    required this.valor,
    required this.vencimento,
    this.pagoEm,
    this.formaPagamento,
    this.atletaId = paraTodos,
  });

  Cobranca pagar(String forma, {DateTime? em}) => Cobranca(
    id: id,
    titulo: titulo,
    descricao: descricao,
    valor: valor,
    vencimento: vencimento,
    pagoEm: em ?? DateTime.now(),
    formaPagamento: forma,
    atletaId: atletaId,
  );

  Cobranca reabrir() => Cobranca(
    id: id,
    titulo: titulo,
    descricao: descricao,
    valor: valor,
    vencimento: vencimento,
    atletaId: atletaId,
  );

  StatusCobranca get status => pagoEm == null ? StatusCobranca.pendente : StatusCobranca.pago;

  /// Cópia com o id do documento recém-criado.
  Cobranca comId(String novoId) => Cobranca(
    id: novoId,
    titulo: titulo,
    descricao: descricao,
    valor: valor,
    vencimento: vencimento,
    pagoEm: pagoEm,
    formaPagamento: formaPagamento,
    atletaId: atletaId,
  );
}

double somaCobrancas(Iterable<Cobranca> lista) => lista.fold(0, (s, c) => s + c.valor);

// TODO: trocar pelos dados do backend
List<Cobranca> cobrancasExemplo() {
  final hoje = DateTime.now();
  DateTime dia(int mais) => DateTime(hoje.year, hoje.month, hoje.day + mais);
  return [
    Cobranca(
      titulo: 'Mensalidade Dezembro',
      descricao: 'Mensalidade do mês de dezembro',
      valor: 150,
      vencimento: dia(5),
    ),
    Cobranca(
      titulo: 'Taxa de Jogo',
      descricao: 'Taxa referente ao jogo amistoso',
      valor: 50,
      vencimento: dia(2),
    ),
    Cobranca(
      titulo: 'Mensalidade Novembro',
      descricao: 'Mensalidade do mês de novembro',
      valor: 150,
      vencimento: dia(-10),
      pagoEm: dia(-12),
      formaPagamento: 'Pix',
    ),
  ];
}

/// Status do atleta calculado pelas cobranças individuais dele:
/// alguma vencida e não paga = atrasado; alguma em aberto = pendente; senão em dia.
/// null quando ele não tem cobrança individual (vale o status salvo na ficha).
StatusPagamento? statusPorCobrancas(String atletaId, List<Cobranca> cobrancas, {DateTime? hoje}) {
  final dele = cobrancas.where((c) => c.atletaId == atletaId).toList();
  if (dele.isEmpty) return null;
  final agora = hoje ?? DateTime.now();
  final inicioDoDia = DateTime(agora.year, agora.month, agora.day);
  final abertas = dele.where((c) => c.status == StatusCobranca.pendente);
  if (abertas.any((c) => c.vencimento.isBefore(inicioDoDia))) return StatusPagamento.atrasado;
  if (abertas.isNotEmpty) return StatusPagamento.pendente;
  return StatusPagamento.emDia;
}
