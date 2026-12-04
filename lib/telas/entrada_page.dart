import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';

import '../dados/perfil.dart';
import '../servicos/repositorio.dart';
import 'app_shell.dart';

// [Slide Escopo / Fluxo] A área do usuário vem do papel salvo no perfil
// (clube/admin -> /clube, atleta -> /aluno).
/// Rota certa para o usuário logado:
/// sem perfil -> login; sem clube -> código do clube; senão a área dele.
String rotaDoUsuario(Perfil? perfil) {
  if (perfil == null) return '/login';
  if (perfil.clubeId == null) {
    // o dono que não terminou o cadastro volta pro cadastro do clube
    return perfil.papel == Papel.clube ? '/cadastro' : '/conectar-clube';
  }
  return perfil.papel.gestor ? '/clube' : '/aluno';
}

/// Argumento da rota /conectar-clube para o papel do usuário.
TipoUsuario tipoDoPapel(Papel papel) => papel.gestor ? TipoUsuario.clube : TipoUsuario.atleta;

/// Leva o usuário logado para a área dele, limpando a pilha de telas.
Future<void> irParaAreaDoUsuario(BuildContext context) async {
  final repo = Repositorio.de(context);
  final perfil = await repo.perfil();
  if (!context.mounted) return;
  // [Slide Navegação] pushNamedAndRemoveUntil com arguments:
  // abre a área certa e remove o login da pilha.
  Navigator.pushNamedAndRemoveUntil(
    context,
    rotaDoUsuario(perfil),
    (_) => false,
    arguments: perfil == null ? null : tipoDoPapel(perfil.papel),
  );
}

/// Abertura animada (estilo Reddit): a logo continua de onde a splash nativa parou,
/// dá um "pop" elástico com uma balançada, cresce e some revelando a próxima tela.
/// Enquanto anima, já descobre para onde ir (tour, login ou área do usuário).
class EntradaPage extends StatefulWidget {
  /// false no primeiro acesso: depois da animação vai para o tour.
  final bool tourVisto;

  const EntradaPage({super.key, this.tourVisto = true});

  @override
  State<EntradaPage> createState() => _EntradaPageState();
}

/// Altura da logo na splash nativa (o desenho tem ~138dp dentro da imagem de 288dp),
/// para a troca nativa → Flutter não dar "pulo".
const _alturaLogo = 138.0;

/// Logo preta sobre fundo branco, igual à splash nativa (também no modo escuro).
const _imagemLogo = 'assets/logo/logo_kinesis.png';

class _EntradaPageState extends State<EntradaPage> with TickerProviderStateMixin {
  // Entrada: UMA mola física (sem trechos emendados, que davam um tranco na junção).
  // Começa em 1.0 com velocidade para baixo: encolhe (preparo), passa do ponto
  // (o "pop") e assenta — tudo num movimento contínuo.
  late final _mola = AnimationController.unbounded(vsync: this, value: 1.0);

  static final _simulacaoMola = SpringSimulation(
    // rigidez 220 + amortecimento 0.26: encolhe até ~89%, salta até ~105% e assenta em ~1 s
    SpringDescription.withDampingRatio(mass: 1, stiffness: 220, ratio: 0.26),
    1.0, // posição inicial (tamanho da splash nativa)
    1.0, // posição final
    -2.4, // empurrão inicial para dentro (vira o "preparo" antes do salto)
    tolerance: const Tolerance(distance: 0.003, velocity: 0.06),
  );

  // Saída: cresce e some.
  late final _saida = AnimationController(vsync: this, duration: const Duration(milliseconds: 420));
  late final Animation<double> _escalaSaida = Tween(
    begin: 1.0,
    end: 4.5,
  ).animate(CurvedAnimation(parent: _saida, curve: Curves.easeInCubic));
  late final Animation<double> _opacidade = Tween(begin: 1.0, end: 0.0).animate(
    CurvedAnimation(
      parent: _saida,
      curve: const Interval(0.15, 1, curve: Curves.easeIn),
    ),
  );

  // [Ciclo de vida] initState roda uma vez; o addPostFrameCallback espera
  // o primeiro frame para poder navegar.
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _abrir());
  }

  @override
  void dispose() {
    _mola.dispose();
    _saida.dispose();
    super.dispose();
  }

  // [Registros] Retorna dois valores de uma vez (rota, argumento) com um registro.
  /// (rota, argumento) para onde o usuário deve ir.
  Future<(String, Object?)> _destino() async {
    if (!widget.tourVisto) return ('/tour', null);
    try {
      final perfil = await Repositorio.de(context).perfil();
      return (rotaDoUsuario(perfil), perfil == null ? null : tipoDoPapel(perfil.papel));
    } catch (_) {
      return ('/login', null); // sem internet ou perfil inválido
    }
  }

  Future<void> _abrir() async {
    // "reduzir movimento" do sistema: pula a animação
    final semAnimacao = MediaQuery.of(context).disableAnimations;
    final destino = _destino();
    // logo já decodificada antes de tirar a splash nativa: a troca fica invisível
    await precacheImage(const AssetImage(_imagemLogo), context);
    FlutterNativeSplash.remove();
    if (!mounted) return;
    if (!semAnimacao) await _mola.animateWith(_simulacaoMola);
    final (rota, argumento) = await destino; // normalmente já terminou durante a animação
    if (!mounted) return;
    if (!semAnimacao) await _saida.forward();
    if (!mounted) return;
    Navigator.pushNamedAndRemoveUntil(context, rota, (_) => false, arguments: argumento);
  }

  @override
  Widget build(BuildContext context) {
    // a imagem é rasterizada uma vez (RepaintBoundary); a cada quadro só mudam a
    // transformação e a opacidade, que são baratas para a GPU
    final logo = RepaintBoundary(
      child: Image.asset(
        _imagemLogo,
        height: _alturaLogo,
        semanticLabel: 'Kinesis',
        filterQuality: FilterQuality.medium,
        // não "pisca" ao trocar da splash nativa
        gaplessPlayback: true,
      ),
    );

    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: FadeTransition(
          opacity: _opacidade,
          child: AnimatedBuilder(
            animation: Listenable.merge([_mola, _saida]),
            child: logo,
            builder: (context, logo) => Transform(
              alignment: Alignment.center,
              transform: Matrix4.identity()
                // balançada acompanha a velocidade da mola: inclina no impulso e
                // volta sozinha quando ela assenta (sem "quinas" no movimento)
                ..rotateZ(-_mola.velocity * 0.035)
                ..scaleByDouble(
                  _mola.value * _escalaSaida.value,
                  _mola.value * _escalaSaida.value,
                  1,
                  1,
                ),
              child: logo,
            ),
          ),
        ),
      ),
    );
  }
}
