import 'package:flutter/material.dart';

import '../dados/perfil.dart';
import '../servicos/repositorio.dart';
import '../utils/avisos.dart';
import '../utils/validadores.dart';
import '../widgets/botao_primario.dart';
import '../widgets/caixa_termo.dart';
import '../widgets/campo_texto.dart';
import '../widgets/cards.dart';
import '../widgets/tela_formulario.dart';
import 'app_shell.dart';

/// Cadastro de Atleta. Atletas podem ser menores de idade,
/// então a data de nascimento não exige 18 anos.
class CadastroAtletaPage extends StatefulWidget {
  const CadastroAtletaPage({super.key});

  @override
  State<CadastroAtletaPage> createState() => _CadastroAtletaPageState();
}

class _CadastroAtletaPageState extends State<CadastroAtletaPage> {
  final _form = GlobalKey<FormState>();
  final _nome = TextEditingController();
  final _email = TextEditingController();
  final _senha = TextEditingController();
  final _nascimento = TextEditingController();

  bool aceitouTermo = false;
  bool enviando = false;
  bool menorDeIdade = false;

  @override
  void dispose() {
    for (final c in [_nome, _email, _senha, _nascimento]) {
      c.dispose();
    }
    super.dispose();
  }

  void _verificaIdade(String texto) {
    final data = texto.length == 10 ? Validadores.lerData(texto) : null;
    final menor = data != null && Validadores.idade(data) < 18;
    if (menor != menorDeIdade) setState(() => menorDeIdade = menor);
  }

  Future<void> _criarConta() async {
    FocusScope.of(context).unfocus();
    if (!_form.currentState!.validate()) return;

    setState(() => enviando = true);
    try {
      await Repositorio.de(context).criarConta(
        email: _email.text,
        senha: _senha.text,
        nome: _nome.text,
        papel: Papel.atleta,
        nascimento: Validadores.lerData(_nascimento.text),
      );
      if (!mounted) return;
      Navigator.pushNamedAndRemoveUntil(
        context,
        '/conectar-clube',
        (_) => false,
        arguments: TipoUsuario.atleta,
      );
    } on ErroApp catch (e) {
      if (mounted) mostrarAviso(context, e.mensagem);
    } finally {
      if (mounted) setState(() => enviando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return TelaFormulario(
      formKey: _form,
      titulo: 'Cadastro de Atleta',
      children: [
        CampoTexto(
          label: 'Nome Completo',
          dica: 'João da Silva',
          icone: Icons.person_outline,
          controller: _nome,
          capitalizacao: TextCapitalization.words,
          autofill: const [AutofillHints.name],
          validator: Validadores.nomeCompleto,
        ),
        _espaco,
        CampoTexto(
          label: 'E-mail',
          dica: 'seu@email.com',
          icone: Icons.mail_outline,
          controller: _email,
          teclado: TextInputType.emailAddress,
          autofill: const [AutofillHints.email],
          validator: Validadores.email,
        ),
        _espaco,
        CampoTexto(
          label: 'Senha',
          dica: '••••••••',
          icone: Icons.lock_outline,
          controller: _senha,
          senha: true,
          autofill: const [AutofillHints.newPassword],
          validator: Validadores.senhaForte,
        ),
        _espaco,
        CampoTexto(
          label: 'Data de Nascimento',
          dica: 'DD/MM/AAAA',
          icone: Icons.calendar_today_outlined,
          controller: _nascimento,
          teclado: TextInputType.number,
          formatadores: [MascaraFormatter.data],
          acao: TextInputAction.done,
          validator: Validadores.dataNascimento,
          onChanged: _verificaIdade,
        ),
        if (menorDeIdade) ...[
          const SizedBox(height: 12),
          const CaixaInfo(
            destaque: 'Menor de idade:',
            texto:
                'pais e responsáveis poderão acessar a área específica '
                'usando este mesmo e-mail.',
          ),
        ],
        const SizedBox(height: 24),
        CaixaTermo(
          nomeTermo: 'Termo de Responsabilidade',
          complemento: 'para participação nas atividades esportivas',
          // TODO: texto oficial do termo
          textoTermo:
              'Ao criar a conta, você (ou seu responsável legal, se for menor '
              'de idade) declara estar apto à prática das atividades esportivas '
              'e concorda com as regras do clube.',
          aceito: aceitouTermo,
          onChanged: (v) => setState(() => aceitouTermo = v),
        ),
        const SizedBox(height: 16),
        BotaoPrimario(
          texto: 'Criar Conta',
          carregando: enviando,
          onPressed: aceitouTermo ? _criarConta : null,
        ),
      ],
    );
  }

  static const _espaco = SizedBox(height: 16);
}
