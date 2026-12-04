import 'package:flutter/material.dart';

import '../dados/dados_app.dart';
import '../servicos/repositorio.dart';
import '../tema/cores.dart';
import '../widgets/botao_primario.dart';
import '../widgets/menu_inferior.dart';
import '../widgets/tela_aba.dart';
import 'atividades_page.dart';
import 'calendario_page.dart';
import 'conversas_page.dart';
import 'inicio_page.dart';
import 'minha_turma_page.dart';
import 'perfil_aluno_page.dart';
import 'perfil_page.dart';
import 'ranking_page.dart';

enum TipoUsuario { clube, atleta }

// [Slide Navegação e estado] Tela principal depois do login (StatefulWidget).
// Carrega os dados do clube e mostra a barra inferior com as abas.
/// "Casco" do app depois do login: carrega os dados do clube e mostra
/// a barra de baixo + a tela da aba atual.
class AppShell extends StatefulWidget {
  final TipoUsuario tipo;
  final Aba abaInicial;

  const AppShell({super.key, required this.tipo, this.abaInicial = Aba.inicio});

  /// Recarrega os dados do banco (puxar pra atualizar, depois de salvar algo).
  static Future<void> recarregar(BuildContext context) =>
      context.findAncestorStateOfType<_AppShellState>()?._recarregar() ?? Future.value();

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  Future<DadosApp>? _carga;

  // [Ciclo de vida] didChangeDependencies: aqui o context já acessa o
  // InheritedWidget, então é onde a carga dos dados começa (uma vez só, por causa do ??=).
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _carga ??= Repositorio.de(context).carregar();
  }

  // [Slide Navegação e estado] setState troca o Future e o FutureBuilder
  // redesenha a tela (usado ao puxar para atualizar e depois de salvar).
  Future<void> _recarregar() async {
    final nova = Repositorio.de(context).carregar();
    setState(() => _carga = nova);
    try {
      await nova;
    } catch (_) {
      // o erro aparece na própria tela (FutureBuilder)
    }
  }

  Future<void> _sair() async {
    await Repositorio.de(context).sair();
    // [Slide Navegação] Logout: pushNamedAndRemoveUntil limpa a pilha,
    // o botão voltar não retorna para a área logada.
    if (mounted) Navigator.pushNamedAndRemoveUntil(context, '/login', (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    // [Slide Validação] FutureBuilder: carregando, erro (tela com 'Tentar de novo')
    // ou os dados prontos.
    return FutureBuilder<DadosApp>(
      future: _carga,
      builder: (context, snap) {
        if (snap.hasError) {
          return _TelaErro(mensagem: '${snap.error}', onTentar: _recarregar, onSair: _sair);
        }
        if (!snap.hasData) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator(color: Colors.black)),
          );
        }
        return _ConteudoShell(
          // key nova a cada carga: as abas são recriadas com os dados novos
          key: ObjectKey(snap.data),
          tipo: widget.tipo,
          abaInicial: widget.abaInicial,
          dados: snap.data!,
        );
      },
    );
  }
}

class _ConteudoShell extends StatefulWidget {
  final TipoUsuario tipo;
  final Aba abaInicial;
  final DadosApp dados;

  const _ConteudoShell({
    super.key,
    required this.tipo,
    required this.abaInicial,
    required this.dados,
  });

  @override
  State<_ConteudoShell> createState() => _ConteudoShellState();
}

class _ConteudoShellState extends State<_ConteudoShell> {
  late Aba atual = widget.abaInicial;
  DadosApp get dados => widget.dados;

  bool get _clube => widget.tipo == TipoUsuario.clube;
  List<Aba> get _abas => _clube ? abasClube : abasAtleta;

  // criadas uma vez só: reconstruir as telas a cada troca de aba
  // recriaria o estado delas (curtidas, filtros, mês do calendário...)
  late final List<Widget> _telas = [for (final a in _abas) _tela(a)];

  void _irPara(Aba aba) {
    if (_abas.contains(aba)) setState(() => atual = aba);
  }

  Widget _tela(Aba aba) {
    return switch (aba) {
      Aba.inicio =>
        _clube
            ? InicioClubePage(dados: dados, irPara: _irPara)
            : InicioAlunoPage(dados: dados, irPara: _irPara),
      Aba.atividades => AtividadesPage(
        clubeId: dados.clubeId,
        publicacoes: dados.publicacoes,
        nomeClube: dados.nomeCurtoClube,
        podePublicar: _clube,
      ),
      Aba.minhaTurma => MinhaTurmaPage(
        turma: dados.turmaAluno,
        eu: dados.atletaAtual,
        membros: dados.colegasDeTurma,
        posicaoRanking: dados.posicaoNoRanking(dados.atletaAtual?.nome ?? dados.nomeAluno),
        frequencia: dados.frequenciaAluno,
      ),
      Aba.calendario => CalendarioPage(
        clubeId: dados.clubeId,
        eventos: dados.eventos,
        turmas: dados.turmas,
        atletas: dados.atletas,
        chamadas: dados.chamadas,
        podeAdicionar: _clube,
      ),
      Aba.chat => ConversasPage(
        clubeId: dados.clubeId,
        conversas: _clube ? dados.conversas : dados.conversasAluno,
      ),
      Aba.ranking => RankingPage(atletas: dados.atletas),
      Aba.perfil => _clube ? PerfilPage(dados: dados) : PerfilAlunoPage(dados: dados),
    };
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: EscopoAba(
        // [Slide Navegação e estado] IndexedStack mantém cada aba viva: trocar de aba
        // não perde o estado (filtros, mês do calendário...).
        child: IndexedStack(index: _abas.indexOf(atual), children: _telas),
      ),
      bottomNavigationBar: MenuInferior(abas: _abas, atual: atual, onTap: _irPara),
    );
  }
}

// [Slide Validação] Tela de erro de carga, com 'Tentar de novo' e 'Sair'.
/// Falha ao carregar (sem internet, sem permissão, admin não aprovado...).
class _TelaErro extends StatelessWidget {
  final String mensagem;
  final VoidCallback onTentar;
  final VoidCallback onSair;

  const _TelaErro({required this.mensagem, required this.onTentar, required this.onSair});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.cloud_off_outlined, size: 56, color: corCinzaClaro),
              const SizedBox(height: 16),
              Text(
                mensagem,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 16, color: corCinza, height: 1.5),
              ),
              const SizedBox(height: 32),
              BotaoPrimario(texto: 'Tentar de novo', onPressed: onTentar),
              const SizedBox(height: 12),
              BotaoSecundario(texto: 'Sair', onPressed: onSair),
            ],
          ),
        ),
      ),
    );
  }
}
