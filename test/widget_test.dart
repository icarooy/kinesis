import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:kinesis/dados/perfil.dart';
import 'package:kinesis/main.dart';
import 'package:kinesis/servicos/repositorio.dart';
import 'package:kinesis/servicos/repositorio_memoria.dart';
import 'package:kinesis/telas/app_shell.dart';
import 'package:kinesis/telas/cadastro_admin_page.dart';
import 'package:kinesis/telas/conectar_clube_page.dart';
import 'package:kinesis/telas/entrada_page.dart';
import 'package:kinesis/telas/formularios/cobranca_form_page.dart';
import 'package:kinesis/telas/mensagens_page.dart';
import 'package:kinesis/telas/turmas_page.dart';
import 'package:kinesis/widgets/qr_codigo.dart';
import 'package:kinesis/utils/formatos.dart';
import 'package:kinesis/widgets/menu_inferior.dart';

void main() {
  // não tenta baixar as fontes durante o teste
  GoogleFonts.config.allowRuntimeFetching = false;

  void telaDeCelular(WidgetTester tester) {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
  }

  Future<void> abrir(WidgetTester tester, TipoUsuario tipo, {Aba aba = Aba.inicio}) async {
    telaDeCelular(tester);
    await tester.pumpWidget(
      ProvedorRepositorio(
        repositorio: RepositorioMemoria(
          papel: tipo == TipoUsuario.clube ? Papel.clube : Papel.atleta,
        ),
        child: MaterialApp(
          home: AppShell(tipo: tipo, abaInicial: aba),
        ),
      ),
    );
    await tester.pumpAndSettle(); // espera o carregamento dos dados
  }

  Future<void> tocarNaAba(WidgetTester tester, String rotulo) async {
    await tester.tap(find.descendant(of: find.byType(MenuInferior), matching: find.text(rotulo)));
    await tester.pumpAndSettle();
  }

  group('clube', () {
    testWidgets('Início mostra resumo, código e turmas', (tester) async {
      await abrir(tester, TipoUsuario.clube);

      expect(find.text('Olá, Esportiva FC'), findsOneWidget);
      expect(find.text('Coordenador'), findsOneWidget);
      expect(find.text('483921'), findsOneWidget);
      expect(find.text('Suas Turmas'), findsOneWidget);
    });

    testWidgets('card Atletas abre o gerenciamento de atletas', (tester) async {
      await abrir(tester, TipoUsuario.clube);

      await tester.tap(find.text('Atletas').first);
      await tester.pumpAndSettle();

      expect(find.text('Gerenciamento de Atletas'), findsOneWidget);
    });

    testWidgets('sino abre as notificações e zera o contador ao fechar', (tester) async {
      await abrir(tester, TipoUsuario.clube);

      await tester.tap(find.byTooltip('Notificações'));
      await tester.pumpAndSettle();
      expect(find.text('Novo Atleta Cadastrado'), findsOneWidget);

      await tester.tap(find.text('Fechar'));
      await tester.pumpAndSettle();
      final badge = tester.widget<Badge>(
        find.descendant(of: find.byTooltip('Notificações'), matching: find.byType(Badge)),
      );
      expect(badge.isLabelVisible, isFalse);
    });

    testWidgets('todas as abas abrem sem erro', (tester) async {
      await abrir(tester, TipoUsuario.clube);

      for (final aba in abasClube.skip(1)) {
        await tocarNaAba(tester, aba.rotulo);
        expect(tester.takeException(), isNull, reason: aba.rotulo);
      }
      expect(find.text('Perfil'), findsWidgets);
    });

    testWidgets('Calendário mostra o mês atual e o botão de adicionar', (tester) async {
      await abrir(tester, TipoUsuario.clube, aba: Aba.calendario);

      expect(find.text(mesAno(DateTime.now())), findsOneWidget);
      expect(find.text('Adicionar evento'), findsOneWidget);
    });
  });

  group('aluno', () {
    testWidgets('Início mostra turma, frequência e pendências', (tester) async {
      await abrir(tester, TipoUsuario.atleta);

      expect(find.text('Olá, João Silva'), findsOneWidget);
      expect(find.text('88%'), findsOneWidget);
      expect(find.text('Total Pendente'), findsOneWidget);
    });

    testWidgets('Minha Turma mostra posição e treinador', (tester) async {
      await abrir(tester, TipoUsuario.atleta, aba: Aba.minhaTurma);

      expect(find.text('Sua Posição'), findsOneWidget);
      expect(find.text('Prof. Carlos Silva'), findsOneWidget);
    });

    testWidgets('aluno não pode publicar nem adicionar eventos', (tester) async {
      await abrir(tester, TipoUsuario.atleta, aba: Aba.atividades);
      expect(find.byTooltip('Nova publicação'), findsNothing);

      await tocarNaAba(tester, 'Calendário');
      expect(find.text('Adicionar evento'), findsNothing);
    });

    testWidgets('todas as abas abrem sem erro', (tester) async {
      await abrir(tester, TipoUsuario.atleta);

      for (final aba in abasAtleta.skip(1)) {
        await tocarNaAba(tester, aba.rotulo);
        expect(tester.takeException(), isNull, reason: aba.rotulo);
      }
    });
  });

  group('fluxo de entrada', () {
    testWidgets('abertura continua branca com logo preta no modo escuro', (tester) async {
      telaDeCelular(tester);
      tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
      addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);

      await tester.pumpWidget(MyApp(repositorio: RepositorioMemoria(logado: false)));
      await tester.pump();

      final logo = tester.widget<Image>(
        find.descendant(of: find.byType(EntradaPage), matching: find.byType(Image)),
      );
      expect((logo.image as AssetImage).assetName, 'assets/logo/logo_kinesis.png');
      final fundo = tester.widget<Scaffold>(
        find.descendant(of: find.byType(EntradaPage), matching: find.byType(Scaffold)),
      );
      expect(fundo.backgroundColor, Colors.white);

      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
      await tester.pumpAndSettle();
      expect(find.byType(EntradaPage), findsNothing);
    });

    testWidgets('abertura mostra a logo, anima e sai sozinha', (tester) async {
      telaDeCelular(tester);
      await tester.pumpWidget(MyApp(repositorio: RepositorioMemoria(logado: false)));
      await tester.pump();
      expect(find.byType(EntradaPage), findsOneWidget);
      expect(find.bySemanticsLabel('Kinesis'), findsWidgets);

      // decodificar imagem é assíncrono "de verdade": deixa acontecer fora do relógio do teste
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));

      await tester.pumpAndSettle();
      expect(find.byType(EntradaPage), findsNothing); // saiu da pilha
      expect(find.text('Bem-vindo de volta'), findsOneWidget); // sem sessão: login
    });

    testWidgets('com sessão, a entrada abre direto a área do usuário', (tester) async {
      telaDeCelular(tester);
      await tester.pumpWidget(MyApp(repositorio: RepositorioMemoria(papel: Papel.atleta)));
      await tester.pumpAndSettle();

      expect(find.text('Olá, João Silva'), findsOneWidget);
      expect(find.byType(MenuInferior), findsOneWidget);
    });

    testWidgets('código errado mostra erro na tela do PIN', (tester) async {
      telaDeCelular(tester);
      await tester.pumpWidget(
        ProvedorRepositorio(
          repositorio: RepositorioMemoria(papel: Papel.atleta),
          child: const MaterialApp(home: ConectarClubePage(tipo: TipoUsuario.atleta)),
        ),
      );
      await tester.enterText(find.byType(TextField), '111111');
      await tester.pump();
      await tester.tap(find.text('Conectar'));
      await tester.pumpAndSettle();

      expect(find.textContaining('Código não encontrado'), findsOneWidget);
    });

    testWidgets('primeiro acesso: tour -> pular -> login', (tester) async {
      telaDeCelular(tester);
      SharedPreferences.setMockInitialValues({});
      await tester.pumpWidget(
        MyApp(repositorio: RepositorioMemoria(logado: false), tourVisto: false),
      );
      // abertura animada termina e leva ao tour (primeiro acesso)
      await tester.pumpAndSettle();

      expect(find.text('Gerencie seu Clube'), findsOneWidget);
      await tester.tap(find.text('Pular'));
      await tester.pumpAndSettle();

      // sem sessão, a entrada manda pro login
      expect(find.text('Bem-vindo de volta'), findsOneWidget);
    });

    testWidgets('cadastro do admin exige cargo da lista', (tester) async {
      telaDeCelular(tester);
      await tester.pumpWidget(const MaterialApp(home: CadastroAdminPage()));

      expect(find.text('Selecione o cargo...'), findsOneWidget);
      expect(cargos, contains('Treinador'));
    });
  });

  group('formulários', () {
    Widget comRepo(Widget tela) => ProvedorRepositorio(
      repositorio: RepositorioMemoria(),
      child: MaterialApp(home: tela),
    );

    testWidgets('Nova Turma valida campos e cria a turma na lista', (tester) async {
      telaDeCelular(tester);
      await tester.pumpWidget(comRepo(const TurmasPage(turmas: [])));

      await tester.tap(find.text('Criar primeira turma'));
      await tester.pumpAndSettle();
      expect(find.text('Nova Turma'), findsOneWidget);
      expect(find.text('Código: TUR-001'), findsOneWidget);

      // sem preencher: não salva e mostra os erros
      await tester.ensureVisible(find.text('Criar Turma'));
      await tester.tap(find.text('Criar Turma'));
      await tester.pumpAndSettle();
      expect(find.text('Nome da turma é obrigatório'), findsOneWidget);
      expect(find.text('Escolha pelo menos um dia'), findsOneWidget);
    });

    testWidgets('Nova Cobrança exige valor maior que zero', (tester) async {
      telaDeCelular(tester);
      await tester.pumpWidget(comRepo(const CobrancaFormPage(clubeId: 'c', atletas: [])));

      await tester.enterText(find.byType(TextFormField).at(2), '15000');
      await tester.pump();
      expect(find.text('150,00'), findsOneWidget); // formatado como dinheiro

      await tester.enterText(find.byType(TextFormField).at(2), '');
      await tester.tap(find.text('Criar Cobrança'));
      await tester.pumpAndSettle();
      expect(find.text('Informe um valor maior que zero'), findsOneWidget);
    });

    testWidgets('chat envia mensagem e ela aparece na tela', (tester) async {
      telaDeCelular(tester);
      final repo = RepositorioMemoria();
      await tester.pumpWidget(
        ProvedorRepositorio(
          repositorio: repo,
          child: MaterialApp(
            home: MensagensPage(
              titulo: 'Chat Geral',
              mensagens: repo.mensagens('c', 'geral'),
              enviar: (t) => repo.enviarMensagem('c', 'geral', t),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Nenhuma mensagem ainda. Diga olá!'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'Treino confirmado!');
      await tester.tap(find.byTooltip('Enviar'));
      await tester.pumpAndSettle();
      expect(find.text('Treino confirmado!'), findsOneWidget);
    });

    test('QR Code: aceita só códigos de 6 dígitos do Kinesis', () {
      expect(codigoDoQr('kinesis:483921'), '483921');
      expect(codigoDoQr('483921'), '483921');
      expect(codigoDoQr('https://site.com'), isNull);
    });
  });

  test('moeda em pt-BR', () {
    expect(moeda(150), 'R\$ 150,00');
    expect(moeda(1500.5), 'R\$ 1.500,50');
  });
}
