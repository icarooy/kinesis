import 'atleta.dart';

// [Slide Entidades / Fluxo, passo 5] Chamada 1:1 Evento: a lista de presença.
/// Chamada (lista de presença) de um evento/treino. O id é o do evento.
class Chamada {
  final String eventoId;
  final String? turmaId;
  final DateTime data;

  /// Fichas (id do atleta) que estavam na lista e as que vieram.
  final Set<String> chamados;
  final Set<String> presentes;

  const Chamada({
    required this.eventoId,
    this.turmaId,
    required this.data,
    required this.chamados,
    required this.presentes,
  });

  double get taxa => chamados.isEmpty ? 0 : presentes.length / chamados.length;
}

// [Slide Fluxo, passo 6] A frequência é calculada a partir das chamadas
// (presenças / vezes em que foi chamado). Retorna null se nunca foi chamado.
/// Frequência (%) de um atleta nas chamadas em que ele foi chamado; null se nunca foi.
int? frequenciaDe(String atletaId, List<Chamada> chamadas) {
  final dele = chamadas.where((c) => c.chamados.contains(atletaId)).toList();
  if (dele.isEmpty) return null;
  final veio = dele.where((c) => c.presentes.contains(atletaId)).length;
  return (veio * 100 / dele.length).round();
}

/// Presença média (%) das chamadas de uma turma; null se ainda não houve chamada.
int? presencaDaTurma(String turmaId, List<Chamada> chamadas) {
  final daTurma = chamadas.where((c) => c.turmaId == turmaId && c.chamados.isNotEmpty).toList();
  if (daTurma.isEmpty) return null;
  final media = daTurma.fold<double>(0, (s, c) => s + c.taxa) / daTurma.length;
  return (media * 100).round();
}

/// Quem deve aparecer na chamada de um evento: a turma dele, ou todos que têm turma.
List<Atleta> chamaveis(String? turmaId, List<Atleta> atletas) =>
    atletas.where((a) => turmaId == null ? a.turmaId != null : a.turmaId == turmaId).toList()
      ..sort((a, b) => a.nome.compareTo(b.nome));
