import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../dados/atleta.dart';
import '../dados/chamada.dart';
import '../dados/cobranca.dart';
import '../dados/conversa.dart';
import '../dados/dados_app.dart';
import '../dados/evento.dart';
import '../dados/mensagem.dart';
import '../dados/notificacao.dart';
import '../dados/perfil.dart';
import '../dados/publicacao.dart';
import '../dados/turma.dart';
import '../utils/formatos.dart';
import '../utils/validadores.dart';
import 'erros_firebase.dart';
import 'repositorio.dart';

// [Slide Firebase] Implementação real do Repositorio usando Firebase Auth e Cloud Firestore.
// A estrutura das coleções está descrita no comentário acima.
/// Estrutura do banco:
///
/// ```
/// usuarios/{uid}            perfil + clubeId
/// codigos/{codigo}          { clubeId }   (PIN de 6 dígitos -> clube)
/// clubes/{clubeId}          dados do clube, dono (uid)
///   admins/{uid}            pedido de admin { aprovado }
///   turmas/{id}
///   atletas/{uid}
///   eventos/{id}
///   cobrancas/{id}          atletaId = uid ou 'todos'
///   publicacoes/{id}
///     curtidas/{uid}
///   conversas/{id}
///     mensagens/{id}
///   notificacoes/{id}       para = 'clube' | 'atletas' | uid; lidaPor = [uids]
/// ```
class RepositorioFirestore implements Repositorio {
  RepositorioFirestore({FirebaseAuth? auth, FirebaseFirestore? db})
    : _auth = auth ?? FirebaseAuth.instance,
      _db = db ?? FirebaseFirestore.instance;

  final FirebaseAuth _auth;
  final FirebaseFirestore _db;

  // ---------- referências ----------
  CollectionReference<Map<String, dynamic>> get _usuarios => _db.collection('usuarios');
  CollectionReference<Map<String, dynamic>> get _codigos => _db.collection('codigos');
  DocumentReference<Map<String, dynamic>> _clube(String id) => _db.collection('clubes').doc(id);
  CollectionReference<Map<String, dynamic>> _sub(String clubeId, String nome) =>
      _clube(clubeId).collection(nome);

  // [Slide Validação] try/catch em volta de toda chamada ao Firebase:
  // qualquer erro vira um ErroApp com mensagem em português (traduzirErro).
  /// Executa e converte qualquer erro do Firebase numa mensagem em português.
  Future<T> _tentar<T>(Future<T> Function() acao) async {
    try {
      return await acao();
    } catch (e) {
      throw traduzirErro(e);
    }
  }

  // ---------- sessão ----------
  @override
  String? get uid => _auth.currentUser?.uid;

  /// Nome do usuário logado (autor de comentários e mensagens).
  String? _meuNome;

  @override
  Future<Perfil?> perfil() => _tentar(() async {
    final id = uid;
    if (id == null) return null;
    final doc = await _usuarios.doc(id).get();
    final p = doc.exists ? _perfilDe(doc) : null;
    _meuNome = p?.nome;
    return p;
  });

  // [Slide Firebase] Firebase Auth: login com e-mail e senha.
  @override
  Future<void> entrar(String email, String senha) =>
      _tentar(() => _auth.signInWithEmailAndPassword(email: email.trim(), password: senha));

  @override
  Future<void> recuperarSenha(String email) =>
      _tentar(() => _auth.sendPasswordResetEmail(email: email.trim()));

  @override
  Future<void> sair() => _auth.signOut();

  @override
  Future<void> criarConta({
    required String email,
    required String senha,
    required String nome,
    required Papel papel,
    String? cargo,
    DateTime? nascimento,
  }) => _tentar(() async {
    // [Slide Firebase] Cria a conta no Auth e depois o documento usuarios/{uid} no Firestore.
    final cred = await _auth.createUserWithEmailAndPassword(email: email.trim(), password: senha);
    await cred.user!.updateDisplayName(nome.trim());
    await _usuarios.doc(cred.user!.uid).set({
      'nome': nome.trim(),
      'email': email.trim().toLowerCase(),
      'papel': papel.name,
      'clubeId': null,
      'cargo': cargo,
      'nascimento': _ts(nascimento),
      'criadoEm': FieldValue.serverTimestamp(),
    });
  });

  @override
  Future<void> criarClube(NovoClube c) => _tentar(() async {
    final dono = uid!;
    final codigo = await _codigoLivre();
    final clube = _db.collection('clubes').doc();
    final usuario = await _usuarios.doc(dono).get();

    // [Slide Firebase / Validação] batch(): gravação em lote, atômica.
    // tudo junto: se uma parte falhar, nada é gravado
    final lote = _db.batch()
      ..set(clube, {
        'nome': c.nome.trim(),
        'nomeCurto': _nomeCurto(c.nome),
        'codigo': codigo,
        'dono': dono,
        'email': usuario.data()?['email'],
        'cnpj': Validadores.apenasDigitos(c.cnpj),
        'telefone': c.telefone,
        'cep': c.cep,
        'cidade': c.cidade.trim(),
        'uf': c.uf.toUpperCase(),
        'responsavel': {
          'nome': c.responsavel.trim(),
          'nascimento': _ts(c.nascimentoResponsavel),
          'documento': Validadores.apenasDigitos(c.documentoResponsavel),
        },
        'criadoEm': FieldValue.serverTimestamp(),
      })
      ..set(_codigos.doc(codigo), {'clubeId': clube.id})
      // todo clube nasce com o chat geral
      ..set(clube.collection('conversas').doc('geral'), {
        'titulo': 'Chat Geral',
        'geral': true,
        'turmaId': null,
        'ultimaMensagem': 'Bem-vindos ao ${c.nome.trim()}!',
        'data': FieldValue.serverTimestamp(),
      })
      ..update(_usuarios.doc(dono), {'clubeId': clube.id, 'codigoClube': codigo});
    await lote.commit();
  });

  @override
  Future<void> conectarAoClube(String codigo) => _tentar(() async {
    final id = uid!;
    final doc = await _codigos.doc(codigo).get();
    final clubeId = doc.data()?['clubeId'] as String?;
    if (clubeId == null) throw const ErroApp('Código não encontrado. Confira com o seu clube.');

    final eu = await perfil();
    if (eu == null) throw const ErroApp('Perfil não encontrado. Entre novamente.');

    final vinculo = <String, Object?>{'clubeId': clubeId, 'codigoClube': codigo};
    final lote = _db.batch();

    if (eu.papel == Papel.atleta) {
      // o clube pode ter cadastrado o atleta antes: procura uma ficha livre com o mesmo e-mail
      final emailConta = _auth.currentUser?.email ?? eu.email;
      // os dois filtros na consulta são exigidos pelas regras (só fichas livres do meu e-mail)
      final existentes = await _sub(
        clubeId,
        'atletas',
      ).where('email', isEqualTo: emailConta).where('uid', isNull: true).limit(1).get();
      final livre = existentes.docs.firstOrNull;

      if (livre != null) {
        // assume a ficha: mantém turma, número, pontos e cobranças lançadas pelo clube
        lote.update(livre.reference, {'uid': id});
        vinculo['atletaId'] = livre.id;
      } else {
        // ficha nova; turma e números quem define é o clube
        lote.set(_sub(clubeId, 'atletas').doc(id), {
          'uid': id,
          'nome': eu.nome,
          'email': eu.email,
          'telefone': eu.telefone ?? '',
          'nascimento': _ts(eu.nascimento),
          'modalidade': '',
          'turmaId': null,
          'pagamento': StatusPagamento.emDia.name,
          'pontos': 0,
          'frequencia': 0,
        });
        vinculo['atletaId'] = id;
      }
      _notificar(
        lote,
        clubeId,
        para: 'clube',
        icone: 'pessoa',
        titulo: 'Novo atleta no clube',
        texto: livre != null
            ? '${eu.nome} entrou no app e assumiu a ficha cadastrada.'
            : '${eu.nome} entrou com o código e aguarda alocação em uma turma.',
      );
    } else {
      // admin entra pendente: só vira gestor quando o dono do clube aprovar
      lote.set(_sub(clubeId, 'admins').doc(id), {
        'nome': eu.nome,
        'email': eu.email,
        'cargo': eu.cargo,
        'aprovado': false,
      });
      _notificar(
        lote,
        clubeId,
        para: 'clube',
        icone: 'pessoa',
        titulo: 'Pedido de acesso de admin',
        texto:
            '${eu.nome}${eu.cargo == null ? '' : ' (${eu.cargo})'} pediu acesso. '
            'Aprove em Perfil.',
      );
    }
    lote.update(_usuarios.doc(id), vinculo);
    await lote.commit();
  });

  /// Acrescenta uma notificação ao lote. [para] = 'clube', 'atletas' ou o uid de alguém.
  void _notificar(
    WriteBatch lote,
    String clubeId, {
    required String para,
    required String icone,
    required String titulo,
    required String texto,
  }) {
    lote.set(_sub(clubeId, 'notificacoes').doc(), {
      'para': para,
      'autorId': uid,
      'icone': icone,
      'titulo': titulo,
      'texto': texto,
      'data': FieldValue.serverTimestamp(),
      'lidaPor': <String>[],
    });
  }

  // ---------- leitura ----------
  // [Slide Firebase / Navegação e estado] Lê do Firestore tudo que as abas precisam
  // (get, where, orderBy) e monta um DadosApp. Chamado pelo AppShell.
  @override
  Future<DadosApp> carregar() => _tentar(() async {
    final eu = await perfil();
    if (eu == null) throw const ErroApp('Sessão expirada. Entre novamente.');
    final clubeId = eu.clubeId;
    if (clubeId == null) throw const ErroApp('Você ainda não está vinculado a um clube.');

    if (eu.papel == Papel.admin) {
      final pedido = await _sub(clubeId, 'admins').doc(eu.uid).get();
      if (pedido.data()?['aprovado'] != true) {
        throw const ErroApp('Seu acesso de admin está aguardando aprovação do clube.');
      }
    }

    final clube = (await _clube(clubeId).get()).data() ?? {};
    final gestor = eu.papel.gestor;

    final turmasSnap = await _sub(clubeId, 'turmas').orderBy('nome').get();
    final turmasPorId = {for (final d in turmasSnap.docs) d.id: d.data()};
    String? nomeTurma(String? id) => id == null ? null : turmasPorId[id]?['nome'] as String?;

    // atletas: o clube vê todos; o aluno vê a própria ficha e os colegas de turma
    final atletasDocs = <QueryDocumentSnapshot<Map<String, dynamic>>>[];
    Map<String, dynamic>? minhaFicha;
    if (gestor) {
      atletasDocs.addAll((await _sub(clubeId, 'atletas').get()).docs);
    } else {
      final ficha = await _sub(clubeId, 'atletas').doc(eu.fichaId).get();
      minhaFicha = ficha.data();
      final minhaTurma = minhaFicha?['turmaId'] as String?;
      if (minhaTurma != null) {
        atletasDocs.addAll(
          (await _sub(clubeId, 'atletas').where('turmaId', isEqualTo: minhaTurma).get()).docs,
        );
      }
    }
    final atletasLidos = [for (final d in atletasDocs) _atletaDe(d, nomeTurma)];
    if (!gestor && minhaFicha != null && atletasLidos.every((a) => a.id != eu.fichaId)) {
      atletasLidos.add(_atletaDeMapa(eu.fichaId, minhaFicha, nomeTurma));
    }

    final eventos = (await _sub(
      clubeId,
      'eventos',
    ).orderBy('data').get()).docs.map((d) => _eventoDe(d, nomeTurma)).toList();

    final cobrancasQuery = gestor
        ? _sub(clubeId, 'cobrancas')
        : _sub(clubeId, 'cobrancas').where('atletaId', whereIn: [eu.fichaId, Cobranca.paraTodos]);
    final cobrancas = (await cobrancasQuery.get()).docs.map(_cobrancaDe).toList()
      ..sort((a, b) => b.vencimento.compareTo(a.vencimento));

    final chamadas = (await _sub(clubeId, 'presencas').get()).docs.map(_chamadaDe).toList();

    // números calculados: frequência pelas chamadas, status pelas cobranças (o clube vê todas)
    final atletas = [
      for (final a in atletasLidos)
        a.com(
          frequencia: frequenciaDe(a.id, chamadas),
          pagamento: gestor ? statusPorCobrancas(a.id, cobrancas) : null,
        ),
    ];
    final turmas = [
      for (final d in turmasSnap.docs)
        _turmaDe(
          d,
          atletasNaTurma: atletasDocs.where((a) => a.data()['turmaId'] == d.id).length,
        ).com(presenca: presencaDaTurma(d.id, chamadas)),
    ];

    final pubsSnap = await _sub(
      clubeId,
      'publicacoes',
    ).orderBy('data', descending: true).limit(30).get();
    // quais posts eu curti (um get por post; poucos posts por vez)
    // Future.wait: dispara as leituras em paralelo e espera todas terminarem.
    final curtidas = await Future.wait(
      pubsSnap.docs.map((d) => d.reference.collection('curtidas').doc(eu.uid).get()),
    );
    final publicacoes = [
      for (var i = 0; i < pubsSnap.docs.length; i++)
        _publicacaoDe(pubsSnap.docs[i], curtida: curtidas[i].exists),
    ];

    final conversas = (await _sub(
      clubeId,
      'conversas',
    ).orderBy('data', descending: true).get()).docs.map(_conversaDe).toList();

    final notifQuery = gestor
        ? _sub(clubeId, 'notificacoes').where('para', isEqualTo: 'clube')
        : _sub(clubeId, 'notificacoes').where('para', whereIn: [eu.uid, 'atletas']);
    final notificacoes =
        (await notifQuery.get()).docs.map((d) => _notificacaoDe(d, eu.uid)).toList()
          ..sort((a, b) => b.data.compareTo(a.data));

    final adminsPendentes = eu.papel == Papel.clube
        ? (await _sub(clubeId, 'admins').where('aprovado', isEqualTo: false).get()).docs
              .map(
                (d) => Perfil(
                  uid: d.id,
                  nome: d.data()['nome'] as String? ?? '',
                  email: d.data()['email'] as String? ?? '',
                  cargo: d.data()['cargo'] as String?,
                  papel: Papel.admin,
                ),
              )
              .toList()
        : <Perfil>[];

    final turmaDoAluno = nomeTurma(minhaFicha?['turmaId'] as String?) ?? '';
    final nomeClube = clube['nome'] as String? ?? 'Meu Clube';

    return DadosApp(
      clubeId: clubeId,
      perfil: eu,
      nomeClube: nomeClube,
      nomeCurtoClube: clube['nomeCurto'] as String? ?? _nomeCurto(nomeClube),
      codigoClube: clube['codigo'] as String? ?? '',
      emailClube: clube['email'] as String? ?? '',
      chavePix: clube['chavePix'] as String? ?? '',
      infoClube: {
        for (final k in ['telefone', 'descricao', 'rua', 'cidade', 'uf', 'cep', 'chavePix'])
          k: clube[k] as String? ?? '',
      },
      cargoUsuario: eu.cargo ?? (eu.papel == Papel.clube ? 'Proprietário do Clube' : ''),
      nomeAluno: eu.nome,
      turmaDoAluno: turmaDoAluno,
      frequenciaAluno:
          frequenciaDe(eu.fichaId, chamadas) ?? (minhaFicha?['frequencia'] as num?)?.toInt() ?? 0,
      turmas: turmas,
      atletas: atletas,
      eventos: eventos,
      publicacoes: publicacoes,
      cobrancas: cobrancas,
      conversas: conversas,
      notificacoesClube: gestor ? notificacoes : const [],
      notificacoesAluno: gestor ? const [] : notificacoes,
      adminsPendentes: adminsPendentes,
      chamadas: chamadas,
    );
  });

  // ---------- escrita ----------
  @override
  Future<void> excluirTurma(String clubeId, String turmaId) =>
      _tentar(() => _sub(clubeId, 'turmas').doc(turmaId).delete());

  @override
  Future<void> excluirAtleta(String clubeId, String atletaId) =>
      _tentar(() => _sub(clubeId, 'atletas').doc(atletaId).delete());

  @override
  Future<void> excluirPublicacao(String clubeId, String publicacaoId) =>
      _tentar(() => _sub(clubeId, 'publicacoes').doc(publicacaoId).delete());

  @override
  Future<void> curtir(String clubeId, String publicacaoId, {required bool curtir}) =>
      _tentar(() async {
        final post = _sub(clubeId, 'publicacoes').doc(publicacaoId);
        final minha = post.collection('curtidas').doc(uid);
        final lote = _db.batch();
        if (curtir) {
          lote.set(minha, {'em': FieldValue.serverTimestamp()});
        } else {
          lote.delete(minha);
        }
        lote.update(post, {'curtidas': FieldValue.increment(curtir ? 1 : -1)});
        await lote.commit();
      });

  @override
  Future<void> marcarNotificacoesLidas(String clubeId, List<String> ids) => _tentar(() async {
    if (ids.isEmpty) return;
    final lote = _db.batch();
    for (final id in ids) {
      lote.update(_sub(clubeId, 'notificacoes').doc(id), {
        'lidaPor': FieldValue.arrayUnion([uid]),
      });
    }
    await lote.commit();
  });

  @override
  Future<void> salvarClube(String clubeId, Map<String, Object?> campos) =>
      _tentar(() => _clube(clubeId).update(campos));

  @override
  Future<void> salvarPerfil(Map<String, Object?> campos) => _tentar(() async {
    final id = uid!;
    // as telas mandam DateTime; o banco guarda Timestamp
    campos = {
      for (final e in campos.entries)
        e.key: e.value is DateTime ? _ts(e.value as DateTime) : e.value,
    };
    await _usuarios.doc(id).update(campos);
    // mantém a ficha do atleta no clube com o mesmo nome/contato
    final eu = await perfil();
    if (eu?.papel == Papel.atleta && eu?.clubeId != null) {
      final ficha = {
        for (final k in ['nome', 'email', 'telefone', 'nascimento'])
          if (campos.containsKey(k)) k: campos[k],
      };
      if (ficha.isNotEmpty) await _sub(eu!.clubeId!, 'atletas').doc(eu.fichaId).update(ficha);
    }
  });

  @override
  Future<void> aprovarAdmin(String clubeId, String uidAdmin) =>
      _tentar(() => _sub(clubeId, 'admins').doc(uidAdmin).update({'aprovado': true}));

  // ---------- criar / editar ----------
  /// Cria (id vazio) ou atualiza um documento e devolve o id.
  /// [aoCriar] acrescenta outras gravações (ex.: notificação) no mesmo lote da criação.
  Future<String> _gravar(
    String clubeId,
    String colecao,
    String id,
    Map<String, Object?> campos, {
    void Function(WriteBatch lote)? aoCriar,
  }) async {
    final col = _sub(clubeId, colecao);
    if (id.isEmpty) {
      final ref = col.doc();
      final lote = _db.batch()..set(ref, {...campos, 'criadoEm': FieldValue.serverTimestamp()});
      aoCriar?.call(lote);
      await lote.commit();
      return ref.id;
    }
    await col.doc(id).set(campos, SetOptions(merge: true));
    return id;
  }

  @override
  Future<Turma> salvarTurma(String clubeId, Turma t) => _tentar(() async {
    final nova = t.id.isEmpty;
    final id = await _gravar(clubeId, 'turmas', t.id, {
      'codigo': t.codigo,
      'nome': t.nome.trim(),
      'modalidade': t.modalidade.trim(),
      'horario': t.horario,
      'local': t.local.trim(),
      'diasPorSemana': t.diasPorSemana,
      'dias': t.dias,
      'professor': t.professor.trim(),
      'categoria': t.categoria.trim(),
      'vitorias': t.vitorias,
      'presenca': t.presenca,
    });
    // cada turma tem o seu chat (mesmo id da turma, pra achar fácil)
    final chat = _sub(clubeId, 'conversas').doc(id);
    if (nova) {
      await chat.set({
        'titulo': t.nome.trim(),
        'geral': false,
        'turmaId': id,
        'ultimaMensagem': 'Chat da turma criado',
        'data': FieldValue.serverTimestamp(),
      });
    } else if ((await chat.get()).exists) {
      // renomeou a turma: o chat acompanha
      await chat.update({'titulo': t.nome.trim()});
    }
    return t.comId(id);
  });

  @override
  Future<Atleta> salvarAtleta(String clubeId, Atleta a) => _tentar(() async {
    final id = await _gravar(clubeId, 'atletas', a.id, {
      // ficha nova feita pelo clube começa sem conta; o atleta assume ao entrar com o mesmo e-mail
      if (a.id.isEmpty) 'uid': null,
      'nome': a.nome.trim(),
      'email': a.email.trim().toLowerCase(),
      'telefone': a.telefone,
      'nascimento': _ts(a.nascimento),
      'modalidade': a.modalidade.trim(),
      'turmaId': a.turmaId,
      'pagamento': a.pagamento.name,
      'pontos': a.pontos,
      'gols': a.gols,
      'assistencias': a.assistencias,
      'jogos': a.jogos,
      'frequencia': a.frequencia,
      'numero': a.numero,
      'posicao': a.posicao,
    });
    return a.comId(id);
  });

  @override
  Future<Evento> salvarEvento(String clubeId, Evento e) => _tentar(() async {
    final id = await _gravar(
      clubeId,
      'eventos',
      e.id,
      {
        'titulo': e.titulo.trim(),
        'turmaId': e.turmaId,
        'data': _ts(e.data),
        'local': e.local.trim(),
      },
      aoCriar: (lote) => _notificar(
        lote,
        clubeId,
        para: 'atletas',
        icone: 'evento',
        titulo: 'Novo evento: ${e.titulo.trim()}',
        texto: '${e.turma} • ${dataCurta(e.data)} às ${hora(e.data)} • ${e.local.trim()}',
      ),
    );
    return e.comId(id);
  });

  @override
  Future<void> excluirEvento(String clubeId, String eventoId) =>
      _tentar(() => _sub(clubeId, 'eventos').doc(eventoId).delete());

  @override
  Future<Cobranca> salvarCobranca(String clubeId, Cobranca c) => _tentar(() async {
    final id = await _gravar(clubeId, 'cobrancas', c.id, {
      'titulo': c.titulo.trim(),
      'descricao': c.descricao.trim(),
      'valor': c.valor,
      'vencimento': _ts(c.vencimento),
      'pagoEm': _ts(c.pagoEm),
      'formaPagamento': c.formaPagamento,
      'atletaId': c.atletaId,
    });
    return c.comId(id);
  });

  @override
  Future<List<Cobranca>> criarCobrancas(String clubeId, Cobranca modelo, List<Atleta> atletas) =>
      _tentar(() async {
        if (atletas.isEmpty) throw const ErroApp('Não há atletas para cobrar.');
        final criadas = <Cobranca>[];
        // lotes de até 400 gravações (o limite do Firestore é 500 por lote)
        for (var i = 0; i < atletas.length; i += 200) {
          final lote = _db.batch();
          for (final a in atletas.skip(i).take(200)) {
            final ref = _sub(clubeId, 'cobrancas').doc();
            lote.set(ref, {
              'titulo': modelo.titulo.trim(),
              'descricao': modelo.descricao.trim(),
              'valor': modelo.valor,
              'vencimento': _ts(modelo.vencimento),
              'pagoEm': null,
              'formaPagamento': null,
              'atletaId': a.id,
              'criadoEm': FieldValue.serverTimestamp(),
            });
            // avisa só quem já tem conta no app
            if (a.contaUid != null) {
              _notificar(
                lote,
                clubeId,
                para: a.contaUid!,
                icone: 'dinheiro',
                titulo: 'Nova cobrança: ${modelo.titulo.trim()}',
                texto: '${moeda(modelo.valor)} • vence em ${dataLonga(modelo.vencimento)}',
              );
            }
            criadas.add(
              Cobranca(
                id: ref.id,
                titulo: modelo.titulo.trim(),
                descricao: modelo.descricao.trim(),
                valor: modelo.valor,
                vencimento: modelo.vencimento,
                atletaId: a.id,
              ),
            );
          }
          await lote.commit();
        }
        return criadas;
      });

  @override
  Future<void> salvarChamada(String clubeId, Chamada c) => _tentar(
    () => _sub(clubeId, 'presencas').doc(c.eventoId).set({
      'turmaId': c.turmaId,
      'data': _ts(c.data),
      'chamados': c.chamados.toList(),
      'presentes': c.presentes.toList(),
      'feitaPor': uid,
      'atualizadaEm': FieldValue.serverTimestamp(),
    }),
  );

  @override
  Future<void> excluirCobranca(String clubeId, String cobrancaId) =>
      _tentar(() => _sub(clubeId, 'cobrancas').doc(cobrancaId).delete());

  @override
  Future<Publicacao> salvarPublicacao(String clubeId, Publicacao p) => _tentar(() async {
    // na edição só o texto muda; contadores e data ficam como estão
    final campos = p.id.isEmpty
        ? {
            'autor': p.autor,
            'texto': p.texto.trim(),
            'imagemUrl': p.imagemUrl,
            'data': FieldValue.serverTimestamp(),
            'curtidas': 0,
            'comentarios': 0,
          }
        : {'texto': p.texto.trim()};
    final resumo = p.texto.trim().length > 90
        ? '${p.texto.trim().substring(0, 90)}…'
        : p.texto.trim();
    final id = await _gravar(
      clubeId,
      'publicacoes',
      p.id,
      campos,
      aoCriar: (lote) => _notificar(
        lote,
        clubeId,
        para: 'atletas',
        icone: 'anuncio',
        titulo: 'Nova publicação do ${p.autor}',
        texto: resumo,
      ),
    );
    return p.comId(id);
  });

  // ---------- tempo real: comentários e chat ----------
  static Mensagem _mensagemDe(QueryDocumentSnapshot<Map<String, dynamic>> d) {
    final m = d.data();
    return Mensagem(
      id: d.id,
      autorId: m['autorId'] as String? ?? '',
      autorNome: m['autorNome'] as String? ?? '',
      texto: m['texto'] as String? ?? '',
      // serverTimestamp chega null no primeiro instante (gravação local)
      data: _data(m['data']),
    );
  }

  // [Slide Firebase] snapshots() devolve um Stream que emite a cada mudança:
  // é o que deixa o chat e os comentários em tempo real.
  Stream<List<Mensagem>> _ouvir(Query<Map<String, dynamic>> q) => q
      .orderBy('data')
      .limitToLast(200)
      .snapshots()
      .map((s) => s.docs.map(_mensagemDe).toList())
      .handleError((Object e) => throw traduzirErro(e));

  Future<Map<String, Object?>> _novaMensagem(String texto) async => {
    'autorId': uid,
    'autorNome': _meuNome ?? (await perfil())?.nome ?? '',
    'texto': texto.trim(),
    'data': FieldValue.serverTimestamp(),
  };

  @override
  Stream<List<Mensagem>> comentarios(String clubeId, String publicacaoId) =>
      _ouvir(_sub(clubeId, 'publicacoes').doc(publicacaoId).collection('comentarios'));

  @override
  Future<void> comentar(String clubeId, String publicacaoId, String texto) => _tentar(() async {
    final post = _sub(clubeId, 'publicacoes').doc(publicacaoId);
    final lote = _db.batch()
      ..set(post.collection('comentarios').doc(), await _novaMensagem(texto))
      ..update(post, {'comentarios': FieldValue.increment(1)});
    await lote.commit();
  });

  @override
  Stream<List<Mensagem>> mensagens(String clubeId, String conversaId) =>
      _ouvir(_sub(clubeId, 'conversas').doc(conversaId).collection('mensagens'));

  @override
  Future<void> enviarMensagem(String clubeId, String conversaId, String texto) => _tentar(() async {
    final conversa = _sub(clubeId, 'conversas').doc(conversaId);
    final lote = _db.batch()
      ..set(conversa.collection('mensagens').doc(), await _novaMensagem(texto))
      // a lista de conversas mostra a última mensagem
      ..update(conversa, {'ultimaMensagem': texto.trim(), 'data': FieldValue.serverTimestamp()});
    await lote.commit();
  });

  // ---------- dados de exemplo ----------
  @override
  Future<void> popularExemplo(String clubeId) => _tentar(() async {
    final exemplo = DadosApp.exemplo();
    final lote = _db.batch();

    final idTurma = <String, String>{};
    for (final t in exemplo.turmas) {
      final ref = _sub(clubeId, 'turmas').doc(t.codigo);
      idTurma[t.nome] = ref.id;
      lote.set(ref, {
        'codigo': t.codigo,
        'nome': t.nome,
        'modalidade': t.modalidade,
        'horario': t.horario,
        'local': t.local,
        'diasPorSemana': t.diasPorSemana,
        'dias': t.dias,
        'professor': t.professor,
        'categoria': t.categoria,
        'vitorias': t.vitorias,
        'presenca': t.presenca,
      });
    }
    for (final a in exemplo.atletas) {
      lote.set(_sub(clubeId, 'atletas').doc(), {
        'nome': a.nome,
        'email': a.email,
        'telefone': a.telefone,
        'nascimento': _ts(DateTime(DateTime.now().year - a.idade, 1, 1)),
        'modalidade': a.modalidade,
        'turmaId': idTurma[a.turma],
        'pagamento': a.pagamento.name,
        'pontos': a.pontos,
        'numero': a.numero,
        'posicao': a.posicao,
        'gols': a.posicao == null ? 0 : 5,
        'assistencias': a.posicao == null ? 0 : 3,
        'jogos': a.posicao == null ? 0 : 8,
        'frequencia': 85,
      });
    }
    for (final e in exemplo.eventos) {
      lote.set(_sub(clubeId, 'eventos').doc(), {
        'titulo': e.titulo,
        'turmaId': idTurma[e.turma],
        'data': _ts(e.data),
        'local': e.local,
      });
    }
    for (final c in exemplo.cobrancas) {
      lote.set(_sub(clubeId, 'cobrancas').doc(), {
        'titulo': c.titulo,
        'descricao': c.descricao,
        'valor': c.valor,
        'vencimento': _ts(c.vencimento),
        'pagoEm': _ts(c.pagoEm),
        'formaPagamento': c.formaPagamento,
        'atletaId': 'todos',
      });
    }
    for (final p in exemplo.publicacoes) {
      lote.set(_sub(clubeId, 'publicacoes').doc(), {
        'autor': p.autor,
        'texto': p.texto,
        'imagemUrl': p.imagemUrl,
        'data': _ts(p.data),
        'curtidas': 0,
        'comentarios': p.comentarios,
      });
    }
    for (final c in exemplo.conversas) {
      lote.set(_sub(clubeId, 'conversas').doc(), {
        'titulo': c.titulo,
        'geral': c.geral,
        'turmaId': idTurma[c.titulo],
        'ultimaMensagem': c.ultimaMensagem,
        'data': _ts(c.data),
      });
    }
    void notificacoes(List<Notificacao> lista, String para) {
      for (final n in lista) {
        lote.set(_sub(clubeId, 'notificacoes').doc(), {
          'para': para,
          'icone': _nomeIcone(n.icone),
          'titulo': n.titulo,
          'texto': n.texto,
          'data': _ts(n.data),
          'lidaPor': <String>[],
        });
      }
    }

    notificacoes(exemplo.notificacoesClube, 'clube');
    notificacoes(exemplo.notificacoesAluno, 'atletas');
    await lote.commit();
  });

  // ---------- conversões documento -> modelo ----------
  static Timestamp? _ts(DateTime? d) => d == null ? null : Timestamp.fromDate(d);
  static DateTime _data(Object? v) => v is Timestamp ? v.toDate() : DateTime.now();
  static DateTime? _dataOuNull(Object? v) => v is Timestamp ? v.toDate() : null;

  static Perfil _perfilDe(DocumentSnapshot<Map<String, dynamic>> d) {
    final m = d.data()!;
    return Perfil(
      uid: d.id,
      nome: m['nome'] as String? ?? '',
      email: m['email'] as String? ?? '',
      papel: Papel.deTexto(m['papel'] as String?),
      clubeId: m['clubeId'] as String?,
      atletaId: m['atletaId'] as String?,
      cargo: m['cargo'] as String?,
      nascimento: _dataOuNull(m['nascimento']),
      telefone: m['telefone'] as String?,
      responsavel: m['responsavel'] as String?,
      telefoneResponsavel: m['telefoneResponsavel'] as String?,
    );
  }

  static Turma _turmaDe(
    QueryDocumentSnapshot<Map<String, dynamic>> d, {
    required int atletasNaTurma,
  }) {
    final m = d.data();
    return Turma(
      id: d.id,
      codigo: m['codigo'] as String? ?? d.id,
      nome: m['nome'] as String? ?? '',
      modalidade: m['modalidade'] as String? ?? '',
      horario: m['horario'] as String? ?? '',
      atletas: atletasNaTurma,
      local: m['local'] as String? ?? '',
      diasPorSemana: (m['diasPorSemana'] as num?)?.toInt() ?? 0,
      professor: m['professor'] as String? ?? '',
      categoria: m['categoria'] as String? ?? '',
      dias: m['dias'] as String? ?? '',
      vitorias: (m['vitorias'] as num?)?.toInt() ?? 0,
      presenca: (m['presenca'] as num?)?.toInt() ?? 0,
    );
  }

  static Atleta _atletaDe(
    QueryDocumentSnapshot<Map<String, dynamic>> d,
    String? Function(String?) nomeTurma,
  ) => _atletaDeMapa(d.id, d.data(), nomeTurma);

  static Atleta _atletaDeMapa(
    String id,
    Map<String, dynamic> m,
    String? Function(String?) nomeTurma,
  ) {
    final nascimento = _dataOuNull(m['nascimento']);
    final turmaId = m['turmaId'] as String?;
    return Atleta(
      id: id,
      contaUid: m['uid'] as String?,
      nome: m['nome'] as String? ?? '',
      idade: nascimento == null ? 0 : Validadores.idade(nascimento),
      modalidade: m['modalidade'] as String? ?? '',
      turmaId: turmaId,
      turma: nomeTurma(turmaId),
      email: m['email'] as String? ?? '',
      telefone: m['telefone'] as String? ?? '',
      pagamento: StatusPagamento.values.firstWhere(
        (s) => s.name == m['pagamento'],
        orElse: () => StatusPagamento.emDia,
      ),
      pontos: (m['pontos'] as num?)?.toInt() ?? 0,
      gols: (m['gols'] as num?)?.toInt() ?? 0,
      assistencias: (m['assistencias'] as num?)?.toInt() ?? 0,
      jogos: (m['jogos'] as num?)?.toInt() ?? 0,
      frequencia: (m['frequencia'] as num?)?.toInt() ?? 0,
      nascimento: nascimento,
      numero: (m['numero'] as num?)?.toInt(),
      posicao: m['posicao'] as String?,
    );
  }

  static Evento _eventoDe(
    QueryDocumentSnapshot<Map<String, dynamic>> d,
    String? Function(String?) nomeTurma,
  ) {
    final m = d.data();
    return Evento(
      id: d.id,
      titulo: m['titulo'] as String? ?? '',
      turma: nomeTurma(m['turmaId'] as String?) ?? 'Todas as turmas',
      turmaId: m['turmaId'] as String?,
      data: _data(m['data']),
      local: m['local'] as String? ?? '',
    );
  }

  static Chamada _chamadaDe(QueryDocumentSnapshot<Map<String, dynamic>> d) {
    final m = d.data();
    Set<String> lista(String k) => {...?(m[k] as List?)?.cast<String>()};
    return Chamada(
      eventoId: d.id,
      turmaId: m['turmaId'] as String?,
      data: _data(m['data']),
      chamados: lista('chamados'),
      presentes: lista('presentes'),
    );
  }

  static Cobranca _cobrancaDe(QueryDocumentSnapshot<Map<String, dynamic>> d) {
    final m = d.data();
    return Cobranca(
      id: d.id,
      titulo: m['titulo'] as String? ?? '',
      descricao: m['descricao'] as String? ?? '',
      valor: (m['valor'] as num?)?.toDouble() ?? 0,
      vencimento: _data(m['vencimento']),
      pagoEm: _dataOuNull(m['pagoEm']),
      formaPagamento: m['formaPagamento'] as String?,
      atletaId: m['atletaId'] as String? ?? Cobranca.paraTodos,
    );
  }

  static Publicacao _publicacaoDe(
    QueryDocumentSnapshot<Map<String, dynamic>> d, {
    required bool curtida,
  }) {
    final m = d.data();
    return Publicacao(
      id: d.id,
      autor: m['autor'] as String? ?? '',
      texto: m['texto'] as String? ?? '',
      data: _data(m['data']),
      imagemUrl: m['imagemUrl'] as String?,
      curtidas: (m['curtidas'] as num?)?.toInt() ?? 0,
      comentarios: (m['comentarios'] as num?)?.toInt() ?? 0,
      curtida: curtida,
    );
  }

  static Conversa _conversaDe(QueryDocumentSnapshot<Map<String, dynamic>> d) {
    final m = d.data();
    return Conversa(
      id: d.id,
      titulo: m['titulo'] as String? ?? '',
      ultimaMensagem: m['ultimaMensagem'] as String? ?? '',
      data: _data(m['data']),
      geral: m['geral'] as bool? ?? false,
    );
  }

  static Notificacao _notificacaoDe(QueryDocumentSnapshot<Map<String, dynamic>> d, String uid) {
    final m = d.data();
    final lidaPor = (m['lidaPor'] as List?)?.cast<String>() ?? const [];
    return Notificacao(
      id: d.id,
      icone: _icones[m['icone']] ?? Icons.notifications_none,
      titulo: m['titulo'] as String? ?? '',
      texto: m['texto'] as String? ?? '',
      data: _data(m['data']),
      lida: lidaPor.contains(uid),
    );
  }

  // ícones salvos por nome (IconData não vai pro banco)
  static const _icones = {
    'pessoa': Icons.person_add_alt_outlined,
    'aniversario': Icons.cake_outlined,
    'dinheiro': Icons.attach_money,
    'calendario': Icons.calendar_today_outlined,
    'medico': Icons.medical_services_outlined,
    'pagamento': Icons.payments_outlined,
    'relogio': Icons.schedule,
    'evento': Icons.event_outlined,
    'anuncio': Icons.campaign_outlined,
    'trofeu': Icons.emoji_events_outlined,
  };

  static String _nomeIcone(IconData icone) =>
      _icones.entries.where((e) => e.value == icone).firstOrNull?.key ?? 'anuncio';

  /// "Esportiva Futebol Clube" -> "Esportiva FC"
  static String _nomeCurto(String nome) {
    final n = nome.trim();
    return n.replaceAll(RegExp(r'\s+Futebol Clube$', caseSensitive: false), ' FC');
  }

  /// Gera um código de 6 dígitos que ainda não está em uso.
  Future<String> _codigoLivre() async {
    final aleatorio = Random.secure();
    for (var tentativa = 0; tentativa < 10; tentativa++) {
      final codigo = (100000 + aleatorio.nextInt(900000)).toString();
      if (!(await _codigos.doc(codigo).get()).exists) return codigo;
    }
    throw const ErroApp('Não foi possível gerar o código do clube. Tente de novo.');
  }
}
