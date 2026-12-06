import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'firebase_options.dart';
import 'servicos/repositorio.dart';
import 'servicos/repositorio_firestore.dart';
import 'servicos/repositorio_memoria.dart';
import 'telas/app_shell.dart';
import 'telas/cadastro_admin_page.dart';
import 'telas/cadastro_atleta_page.dart';
import 'telas/cadastro_clube_page.dart';
import 'telas/conectar_clube_page.dart';
import 'telas/criar_conta_page.dart';
import 'telas/entrada_page.dart';
import 'telas/login_page.dart';
import 'telas/tour_page.dart';

/// Barras do sistema combinando com o app (todo branco).
const barrasClaras = SystemUiOverlayStyle(
  statusBarColor: Colors.white,
  statusBarIconBrightness: Brightness.dark, // Android
  statusBarBrightness: Brightness.light, // iOS
  systemNavigationBarColor: Colors.white,
  systemNavigationBarIconBrightness: Brightness.dark,
  systemNavigationBarDividerColor: Colors.transparent,
);

/// `flutter run --dart-define=DEMO=true` abre o app com os dados de exemplo,
/// sem Firebase (para apresentações e para mexer nas telas sem internet).
const modoDemo = bool.fromEnvironment('DEMO');

// Prepara o Firebase e as preferências antes da primeira tela.
Future<void> main() async {
  // segura a splash nativa até a abertura animada estar pronta (sem tela piscando)
  FlutterNativeSplash.preserve(widgetsBinding: WidgetsFlutterBinding.ensureInitialized());
  // barras de status e de navegação brancas, com ícones escuros (sem véu escuro por cima)
  SystemChrome.setSystemUIOverlayStyle(barrasClaras);
  // Guarda se o tour já foi visto.
  final prefs = await SharedPreferences.getInstance();
  if (modoDemo) {
    runApp(MyApp(repositorio: RepositorioMemoria(), tourVisto: true));
    return;
  }
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(
    MyApp(repositorio: RepositorioFirestore(), tourVisto: prefs.getBool(chaveTourVisto) ?? false),
  );
}

class MyApp extends StatelessWidget {
  final Repositorio repositorio;

  /// Se o usuário já viu o tour, abre direto na entrada (login ou área dele).
  final bool tourVisto;

  const MyApp({super.key, required this.repositorio, this.tourVisto = true});

  @override
  Widget build(BuildContext context) {
    // Repositório disponível para todas as telas.
    return ProvedorRepositorio(
      repositorio: repositorio,
      child: MaterialApp(
        title: 'Kinesis',
        debugShowCheckedModeBanner: false,
        // calendário, relógio e textos padrão do Flutter em português
        locale: const Locale('pt', 'BR'),
        supportedLocales: const [Locale('pt', 'BR')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        theme: ThemeData(
          useMaterial3: true,
          scaffoldBackgroundColor: Colors.white,
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.black, surface: Colors.white),
          fontFamily: GoogleFonts.inter().fontFamily,
          // AppBars brancas mantêm as barras claras (as pretas ajustam sozinhas)
          appBarTheme: const AppBarTheme(systemOverlayStyle: barrasClaras),
        ),
        // sempre começa pela abertura animada; ela decide tour, login ou área do usuário
        // barras claras como padrão de todas as telas (a abertura no modo escuro
        // e as telas de topo preto declaram as suas por cima desta)
        builder: (context, tela) =>
            AnnotatedRegion<SystemUiOverlayStyle>(value: barrasClaras, child: tela!),
        // Rotas do app ('/' é a abertura).
        initialRoute: '/',
        routes: {
          '/': (_) => EntradaPage(tourVisto: tourVisto),
          '/tour': (_) => const TourPage(),
          '/login': (_) => const LoginPage(),
          '/criar-conta': (_) => const CriarContaPage(),
          '/cadastro': (_) => const CadastroClubePage(),
          '/cadastro-admin': (_) => const CadastroAdminPage(),
          '/cadastro-atleta': (_) => const CadastroAtletaPage(),
          // argumento: TipoUsuario (admin entra como clube, atleta como aluno)
          // Recebe o papel do usuário como argumento.
          '/conectar-clube': (context) => ConectarClubePage(
            tipo: ModalRoute.of(context)?.settings.arguments as TipoUsuario? ?? TipoUsuario.atleta,
          ),
          '/clube': (_) => const AppShell(tipo: TipoUsuario.clube),
          '/aluno': (_) => const AppShell(tipo: TipoUsuario.atleta),
        },
      ),
    );
  }
}
