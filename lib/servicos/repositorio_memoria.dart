import 'dart:async';

import '../dados/atleta.dart';
import '../dados/chamada.dart';
import '../dados/cobranca.dart';
import '../dados/dados_app.dart';
import '../dados/evento.dart';
import '../dados/mensagem.dart';
import '../dados/publicacao.dart';
import '../dados/turma.dart';
import '../dados/perfil.dart';
import 'repositorio.dart';

// [Slide Reuso] Segunda implementação da mesma interface, sem Firebase:
// usada no modo demo (--dart-define=DEMO=true) e nos testes.
/// Repositório sem internet, com os dados de exemplo das telas.
/// Usado nos testes e para ver as telas sem login.
class RepositorioMemoria implements Repositorio {
  RepositorioMemoria({this.papel = Papel.clube, this.logado = true});

  final Papel papel;
  bool logado;

  @override
  String? get uid => logado ? 'teste' : null;

  @override
  Future<Perfil?> perfil() async => logado
      ? Perfil(
          uid: 'teste',
          nome: 'João Silva',
          email: 'joao.silva@email.com',
          papel: papel,
          clubeId: 'clube-exemplo',
        )
      : null;

  @override
  Future<DadosApp> carregar() async => DadosApp.exemplo();

  @override
  Future<void> entrar(String email, String senha) async => logado = true;

  @override
  Future<void> sair() async => logado = false;

  @override
  Future<void> recuperarSenha(String email) async {}

  @override
  Future<void> criarConta({
    required String email,
    required String senha,
    required String nome,
    required Papel papel,
    String? cargo,
    DateTime? nascimento,
  }) async => logado = true;

  @override
  Future<void> criarClube(NovoClube clube) async {}

  @override
  Future<void> conectarAoClube(String codigo) async {
    if (codigo != '483921') throw const ErroApp('Código não encontrado. Confira com o seu clube.');
  }

  @override
  Future<void> excluirTurma(String clubeId, String turmaId) async {}
  @override
  Future<void> excluirAtleta(String clubeId, String atletaId) async {}
  @override
  Future<void> excluirPublicacao(String clubeId, String publicacaoId) async {}
  @override
  Future<void> curtir(String clubeId, String publicacaoId, {required bool curtir}) async {}
  @override
  Future<void> marcarNotificacoesLidas(String clubeId, List<String> ids) async {}
  @override
  Future<void> salvarClube(String clubeId, Map<String, Object?> campos) async {}
  @override
  Future<void> salvarPerfil(Map<String, Object?> campos) async {}
  int _contador = 0;
  String _novoId(String id) => id.isEmpty ? 'mem-${++_contador}' : id;

  @override
  Future<Turma> salvarTurma(String clubeId, Turma turma) async => turma.comId(_novoId(turma.id));
  @override
  Future<Atleta> salvarAtleta(String clubeId, Atleta atleta) async =>
      atleta.comId(_novoId(atleta.id));
  @override
  Future<Evento> salvarEvento(String clubeId, Evento evento) async =>
      evento.comId(_novoId(evento.id));
  @override
  Future<void> excluirEvento(String clubeId, String eventoId) async {}
  @override
  Future<Cobranca> salvarCobranca(String clubeId, Cobranca cobranca) async =>
      cobranca.comId(_novoId(cobranca.id));
  @override
  Future<List<Cobranca>> criarCobrancas(
    String clubeId,
    Cobranca modelo,
    List<Atleta> atletas,
  ) async => [
    for (final a in atletas)
      Cobranca(
        id: _novoId(''),
        titulo: modelo.titulo,
        descricao: modelo.descricao,
        valor: modelo.valor,
        vencimento: modelo.vencimento,
        atletaId: a.id,
      ),
  ];
  @override
  Future<void> salvarChamada(String clubeId, Chamada chamada) async {}
  @override
  Future<void> excluirCobranca(String clubeId, String cobrancaId) async {}
  @override
  Future<Publicacao> salvarPublicacao(String clubeId, Publicacao publicacao) async =>
      publicacao.comId(_novoId(publicacao.id));

  // conversas/comentários em memória, com stream que reemite a cada envio
  final _listas = <String, List<Mensagem>>{};
  // StreamController.broadcast: Stream que aceita vários ouvintes ao mesmo tempo.
  final _canais = <String, StreamController<List<Mensagem>>>{};

  Stream<List<Mensagem>> _ouvir(String chave) {
    final canal = _canais.putIfAbsent(chave, StreamController<List<Mensagem>>.broadcast);
    return Stream.multi((s) {
      s.add(List.of(_listas[chave] ?? const []));
      final sub = canal.stream.listen(s.add);
      s.onCancel = sub.cancel;
    });
  }

  void _adicionar(String chave, String texto) {
    final lista = _listas.putIfAbsent(chave, () => []);
    lista.add(
      Mensagem(
        id: _novoId(''),
        autorId: 'teste',
        autorNome: 'João Silva',
        texto: texto,
        data: DateTime.now(),
      ),
    );
    _canais[chave]?.add(List.of(lista));
  }

  @override
  Stream<List<Mensagem>> comentarios(String clubeId, String publicacaoId) =>
      _ouvir('c/$publicacaoId');
  @override
  Future<void> comentar(String clubeId, String publicacaoId, String texto) async =>
      _adicionar('c/$publicacaoId', texto);
  @override
  Stream<List<Mensagem>> mensagens(String clubeId, String conversaId) => _ouvir('m/$conversaId');
  @override
  Future<void> enviarMensagem(String clubeId, String conversaId, String texto) async =>
      _adicionar('m/$conversaId', texto);

  @override
  Future<void> aprovarAdmin(String clubeId, String uidAdmin) async {}
  @override
  Future<void> popularExemplo(String clubeId) async {}
}
