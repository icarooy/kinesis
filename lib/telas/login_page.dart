import 'package:flutter/material.dart';

import '../servicos/repositorio.dart';
import '../tema/cores.dart';
import '../utils/avisos.dart';
import '../utils/validadores.dart';
import '../widgets/botao_primario.dart';
import '../widgets/campo_texto.dart';
import '../widgets/logo_kinesis.dart';
import '../widgets/seletor_segmentado.dart';
import 'entrada_page.dart';

enum TipoLogin { atleta, clube }

// [Slide Fluxo, passo 1] Tela de login: Stateful porque guarda o tipo
// escolhido e o 'entrando' (carregando do botão).
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _senha = TextEditingController();

  TipoLogin tipo = TipoLogin.atleta;
  bool entrando = false;

  @override
  void dispose() {
    _email.dispose();
    _senha.dispose();
    super.dispose();
  }

  // [Slide Validação] Valida o Form, chama o repositório com await e trata
  // o erro com `on ErroApp catch` mostrando um SnackBar. O finally desliga o carregando.
  Future<void> _entrar() async {
    FocusScope.of(context).unfocus();
    if (!_form.currentState!.validate()) return;

    setState(() => entrando = true);
    try {
      await Repositorio.de(context).entrar(_email.text, _senha.text);
      if (!mounted) return;
      // a área (clube ou aluno) vem do perfil salvo no banco, não do seletor
      await irParaAreaDoUsuario(context);
    } on ErroApp catch (e) {
      if (mounted) mostrarAviso(context, e.mensagem);
    } finally {
      if (mounted) setState(() => entrando = false);
    }
  }

  Future<void> _recuperarSenha() async {
    final erro = Validadores.email(_email.text);
    if (erro != null) {
      mostrarAviso(context, 'Digite seu e-mail acima para receber o link.');
      return;
    }
    try {
      await Repositorio.de(context).recuperarSenha(_email.text);
      if (mounted) mostrarAviso(context, 'Enviamos um link para ${_email.text.trim()}.');
    } on ErroApp catch (e) {
      if (mounted) mostrarAviso(context, e.mensagem);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Form(
          key: _form,
          child: AutofillGroup(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 72, 24, 32),
              child: Column(
                children: [
                  const LogoKinesis(),
                  const SizedBox(height: 12),
                  const Text('Bem-vindo de volta', style: TextStyle(fontSize: 16, color: corCinza)),
                  const SizedBox(height: 44),
                  SeletorSegmentado<TipoLogin>(
                    opcoes: const {
                      TipoLogin.atleta: 'Sou Atleta/Aluno',
                      TipoLogin.clube: 'Sou Clube/Admin',
                    },
                    valor: tipo,
                    onChanged: (t) => setState(() => tipo = t),
                  ),
                  const SizedBox(height: 24),
                  CampoTexto(
                    dica: 'E-mail',
                    icone: Icons.mail_outline,
                    controller: _email,
                    teclado: TextInputType.emailAddress,
                    autofill: const [AutofillHints.email],
                    // [Slide Validação] Validador reutilizável de e-mail (utils/validadores.dart).
                    validator: Validadores.email,
                  ),
                  const SizedBox(height: 16),
                  CampoTexto(
                    dica: 'Senha',
                    icone: Icons.lock_outline,
                    controller: _senha,
                    senha: true,
                    acao: TextInputAction.done,
                    autofill: const [AutofillHints.password],
                    // no login não cobra senha forte, só que preencha
                    validator: (v) => Validadores.obrigatorio(v, 'Senha'),
                  ),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton(
                      onPressed: _recuperarSenha,
                      style: TextButton.styleFrom(foregroundColor: corCinza),
                      child: const Text('Esqueci minha senha', style: TextStyle(fontSize: 14)),
                    ),
                  ),
                  const SizedBox(height: 24),
                  BotaoPrimario(texto: 'Entrar', carregando: entrando, onPressed: _entrar),
                  const SizedBox(height: 24),
                  const DivisorOu(),
                  const SizedBox(height: 24),
                  BotaoSecundario(
                    texto: 'Criar nova conta',
                    onPressed: () => Navigator.pushNamed(context, '/criar-conta'),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Junte-se ao Kinesis gratuitamente',
                    style: TextStyle(fontSize: 12, color: corCinza),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
