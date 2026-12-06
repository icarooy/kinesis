/// Formatação de dinheiro e datas em pt-BR (sem depender do pacote intl).
library;

const nomesMeses = [
  'janeiro',
  'fevereiro',
  'março',
  'abril',
  'maio',
  'junho',
  'julho',
  'agosto',
  'setembro',
  'outubro',
  'novembro',
  'dezembro',
];

/// Iniciais dos dias começando no domingo (DateTime.weekday % 7).
const iniciaisDias = ['D', 'S', 'T', 'Q', 'Q', 'S', 'S'];
const nomesDiasCurtos = ['Dom', 'Seg', 'Ter', 'Qua', 'Qui', 'Sex', 'Sáb'];

/// 150 -> "R$ 150,00"; 1500.5 -> "R$ 1.500,50"
String moeda(double valor) {
  final centavos = (valor * 100).round();
  final inteiro = (centavos ~/ 100).abs().toString();
  final resto = (centavos.abs() % 100).toString().padLeft(2, '0');
  final milhar = inteiro.replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => '.');
  return '${centavos < 0 ? '-' : ''}R\$ $milhar,$resto';
}

/// "17 de jan"
String dataCurta(DateTime d) => '${d.day} de ${nomesMeses[d.month - 1].substring(0, 3)}';

/// "19 de janeiro"
String dataLonga(DateTime d) => '${d.day.toString().padLeft(2, '0')} de ${nomesMeses[d.month - 1]}';

/// "Janeiro 2026"
String mesAno(DateTime d) {
  final mes = nomesMeses[d.month - 1];
  return '${mes[0].toUpperCase()}${mes.substring(1)} ${d.year}';
}

/// "14:00"
String hora(DateTime d) =>
    '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';

bool mesmoDia(DateTime a, DateTime b) => a.year == b.year && a.month == b.month && a.day == b.day;

/// "Hoje", "Amanhã" ou "17 de jan".
String diaRelativo(DateTime d, {DateTime? agora}) {
  final hoje = agora ?? DateTime.now();
  if (mesmoDia(d, hoje)) return 'Hoje';
  if (mesmoDia(d, hoje.add(const Duration(days: 1)))) return 'Amanhã';
  return dataCurta(d);
}
