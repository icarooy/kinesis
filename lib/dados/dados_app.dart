import 'atleta.dart';
import 'chamada.dart';
import 'cobranca.dart';
import 'conversa.dart';
import 'evento.dart';
import 'notificacao.dart';
import 'perfil.dart';
import 'publicacao.dart';
import 'turma.dart';

// [Slide Navegação e estado] Tudo que as abas mostram, carregado de uma vez pelo
// Repositorio e passado às telas pelo AppShell.
/// Tudo que as abas precisam, num lugar só. Hoje vem dos dados de exemplo;
/// quando tiver backend, só este objeto muda e as telas continuam iguais.
class DadosApp {
  /// Documento do clube no Firestore ('' nos dados de exemplo).
  final String clubeId;

  /// Usuário logado (null nos dados de exemplo).
  final Perfil? perfil;

  final String nomeClube;
  final String nomeCurtoClube;
  final String codigoClube;
  final String emailClube;
  final String cargoUsuario;

  /// Chave Pix do clube (mostrada ao aluno nas cobranças).
  final String chavePix;

  /// Campos editáveis do clube (telefone, descrição, endereço...), para preencher a edição.
  final Map<String, String> infoClube;

  /// Aluno logado (quando o usuário é atleta).
  final String nomeAluno;
  final String turmaDoAluno;
  final int frequenciaAluno;

  final List<Turma> turmas;
  final List<Atleta> atletas;
  final List<Evento> eventos;
  final List<Publicacao> publicacoes;
  final List<Cobranca> cobrancas;
  final List<Conversa> conversas;
  final List<Notificacao> notificacoesClube;
  final List<Notificacao> notificacoesAluno;

  /// Listas de presença dos eventos (frequência calculada a partir delas).
  final List<Chamada> chamadas;

  /// Técnicos/funcionários que digitaram o código e esperam o dono aprovar.
  final List<Perfil> adminsPendentes;

  const DadosApp({
    this.clubeId = '',
    this.perfil,
    required this.nomeClube,
    required this.nomeCurtoClube,
    required this.codigoClube,
    required this.emailClube,
    required this.cargoUsuario,
    this.chavePix = '',
    this.infoClube = const {},
    required this.nomeAluno,
    required this.turmaDoAluno,
    required this.frequenciaAluno,
    required this.turmas,
    required this.atletas,
    required this.eventos,
    required this.publicacoes,
    required this.cobrancas,
    required this.conversas,
    required this.notificacoesClube,
    required this.notificacoesAluno,
    this.adminsPendentes = const [],
    this.chamadas = const [],
  });

  // TODO: substituir por chamadas ao backend
  factory DadosApp.exemplo() => DadosApp(
    nomeClube: 'Esportiva Futebol Clube',
    nomeCurtoClube: 'Esportiva FC',
    codigoClube: '483921',
    emailClube: 'admin@esportivafc.com',
    cargoUsuario: 'Coordenador',
    nomeAluno: 'João Silva',
    turmaDoAluno: 'Sub-15 Masculino',
    frequenciaAluno: 88,
    turmas: turmasExemplo,
    atletas: atletasExemplo,
    eventos: eventosExemplo(),
    publicacoes: publicacoesExemplo(),
    cobrancas: cobrancasExemplo(),
    conversas: conversasExemplo(),
    notificacoesClube: notificacoesClubeExemplo(),
    notificacoesAluno: notificacoesAlunoExemplo(),
  );

  /// Ficha do aluno logado dentro do clube.
  Atleta? get atletaAtual {
    final ficha = perfil?.fichaId;
    return atletas.where((a) => ficha != null ? a.id == ficha : a.nome == nomeAluno).firstOrNull;
  }

  Turma? get turmaAluno => turmas.where((t) => t.nome == turmaDoAluno).firstOrNull;

  List<Atleta> get colegasDeTurma => atletas.where((a) => a.turma == turmaDoAluno).toList();

  /// O aluno vê o chat geral + o da turma dele.
  List<Conversa> get conversasAluno =>
      conversas.where((c) => c.geral || c.titulo == turmaDoAluno).toList();

  List<Atleta> get ranking => [...atletas]..sort((a, b) => b.pontos.compareTo(a.pontos));

  int posicaoNoRanking(String nome) => ranking.indexWhere((a) => a.nome == nome) + 1;

  List<Cobranca> get cobrancasPendentes =>
      cobrancas.where((c) => c.status == StatusCobranca.pendente).toList();
}
