import 'package:flutter/widgets.dart';

import '../dados/atleta.dart';
import '../dados/chamada.dart';
import '../dados/cobranca.dart';
import '../dados/dados_app.dart';
import '../dados/evento.dart';
import '../dados/mensagem.dart';
import '../dados/publicacao.dart';
import '../dados/turma.dart';
import '../dados/perfil.dart';

/// Dados do formulário "Cadastro do Clube".
class NovoClube {
  final String nome;
  final String cnpj;
  final String telefone;
  final String cep;
  final String cidade;
  final String uf;
  final String responsavel;
  final DateTime nascimentoResponsavel;
  final String documentoResponsavel;

  const NovoClube({
    required this.nome,
    required this.cnpj,
    required this.telefone,
    required this.cep,
    required this.cidade,
    required this.uf,
    required this.responsavel,
    required this.nascimentoResponsavel,
    required this.documentoResponsavel,
  });
}

// [Slide Reuso] Classe abstrata = contrato. As telas só conhecem
// esta interface; RepositorioFirestore e RepositorioMemoria a implementam (implements).
// Assim a lógica de dados fica separada da interface (menos acoplamento).
/// Tudo que as telas leem/gravam passa por aqui. As telas não conhecem o Firebase:
/// em produção usam [RepositorioFirestore]; nos testes, [RepositorioMemoria].
abstract class Repositorio {
  // ---------- sessão ----------
  String? get uid;

  /// Perfil do usuário logado (`usuarios/{uid}`), ou null se não houver sessão.
  Future<Perfil?> perfil();

  // Operações de banco são assíncronas: retornam Future.
  Future<void> entrar(String email, String senha);
  Future<void> recuperarSenha(String email);
  Future<void> sair();

  /// Cria a conta no Authentication e o documento `usuarios/{uid}`.
  Future<void> criarConta({
    required String email,
    required String senha,
    required String nome,
    required Papel papel,
    String? cargo,
    DateTime? nascimento,
  });

  /// Cria o clube (com código de 6 dígitos) e vincula o usuário logado como dono.
  Future<void> criarClube(NovoClube clube);

  /// Vincula o usuário logado ao clube do [codigo]. Lança [ErroApp] se não existir.
  Future<void> conectarAoClube(String codigo);

  // ---------- leitura ----------
  /// Carrega tudo que as abas precisam para o usuário logado.
  Future<DadosApp> carregar();

  // ---------- escrita ----------
  Future<void> excluirTurma(String clubeId, String turmaId);
  Future<void> excluirAtleta(String clubeId, String atletaId);
  Future<void> excluirPublicacao(String clubeId, String publicacaoId);
  Future<void> curtir(String clubeId, String publicacaoId, {required bool curtir});
  Future<void> marcarNotificacoesLidas(String clubeId, List<String> ids);
  Future<void> salvarClube(String clubeId, Map<String, Object?> campos);
  Future<void> salvarPerfil(Map<String, Object?> campos);

  // Criar ou editar: id vazio cria um documento novo; o retorno já vem com o id.
  Future<Turma> salvarTurma(String clubeId, Turma turma);
  Future<Atleta> salvarAtleta(String clubeId, Atleta atleta);
  Future<Evento> salvarEvento(String clubeId, Evento evento);
  Future<void> excluirEvento(String clubeId, String eventoId);
  Future<Cobranca> salvarCobranca(String clubeId, Cobranca cobranca);

  /// Uma cobrança igual para cada atleta (cada um com o próprio status de pago).
  Future<List<Cobranca>> criarCobrancas(String clubeId, Cobranca modelo, List<Atleta> atletas);

  /// Grava a lista de presença de um evento.
  Future<void> salvarChamada(String clubeId, Chamada chamada);
  Future<void> excluirCobranca(String clubeId, String cobrancaId);
  Future<Publicacao> salvarPublicacao(String clubeId, Publicacao publicacao);

  // Tempo real: a tela se inscreve e recebe a lista atualizada a cada mudança.
  // [Slide Firebase] Stream: a tela recebe uma nova lista a cada mudança no banco.
  Stream<List<Mensagem>> comentarios(String clubeId, String publicacaoId);
  Future<void> comentar(String clubeId, String publicacaoId, String texto);
  Stream<List<Mensagem>> mensagens(String clubeId, String conversaId);
  Future<void> enviarMensagem(String clubeId, String conversaId, String texto);

  /// Dono do clube libera o acesso de um admin pendente.
  Future<void> aprovarAdmin(String clubeId, String uidAdmin);

  /// Preenche o clube com os dados de exemplo das telas (só para desenvolvimento).
  Future<void> popularExemplo(String clubeId);

  /// Repositório disponível para a árvore de widgets.
  static Repositorio de(BuildContext context) {
    final provedor = context.getInheritedWidgetOfExactType<ProvedorRepositorio>();
    assert(provedor != null, 'Coloque um ProvedorRepositorio acima do MaterialApp');
    return provedor!.repositorio;
  }
}

// [Slide Reuso] InheritedWidget: o mecanismo em que o Provider se baseia.
// Qualquer widget abaixo dele acessa o repositório com Repositorio.de(context).
/// Disponibiliza o [Repositorio] para todas as telas (injeção de dependência simples).
class ProvedorRepositorio extends InheritedWidget {
  final Repositorio repositorio;

  const ProvedorRepositorio({super.key, required this.repositorio, required super.child});

  @override
  bool updateShouldNotify(ProvedorRepositorio oldWidget) => repositorio != oldWidget.repositorio;
}

// [Slide Validação] Exceção própria do app, já com a mensagem em português
// para mostrar ao usuário (capturada com `on ErroApp catch`).
/// Erro com mensagem pronta pra mostrar ao usuário.
class ErroApp implements Exception {
  final String mensagem;
  const ErroApp(this.mensagem);

  @override
  String toString() => mensagem;
}
