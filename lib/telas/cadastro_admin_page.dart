import 'package:flutter/material.dart';

import '../dados/perfil.dart';
import '../servicos/repositorio.dart';
import '../utils/avisos.dart';
import '../utils/validadores.dart';
import '../widgets/botao_primario.dart';
import '../widgets/tela_formulario.dart';
import '../widgets/caixa_termo.dart';
import '../widgets/campo_selecao.dart';
import '../widgets/campo_texto.dart';
import 'app_shell.dart';

/// Cargos do figma ("Selecione o cargo...").
const cargos = [
  'Coordenador',
  'Treinador',
  'Técnico',
  'Assistente',
  'Fisioterapeuta',
  'Nutricionista',
];

/// Cadastro do Admin do Clube (técnico, treinador ou funcionário).
class CadastroAdminPage extends StatefulWidget {
  const CadastroAdminPage({super.key});

  @override
  State<CadastroAdminPage> createState() => _CadastroAdminPageState();
}

class _CadastroAdminPageState extends State<CadastroAdminPage> {
  final _form = GlobalKey<FormState>();
  final _nome = TextEditingController();
  final _email = TextEditingController();
  final _senha = TextEditingController();
  String? cargo;

  bool aceitouTermo = false;
  bool enviando = false;

  @override
  void dispose() {
    for (final c in [_nome, _email, _senha]) {
      c.dispose();
    }
    super.dispose();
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
        papel: Papel.admin,
        cargo: cargo,
      );
      if (!mounted) return;
      // conta criada: próximo passo é o código do clube (sem voltar pro formulário)
      Navigator.pushNamedAndRemoveUntil(
        context,
        '/conectar-clube',
        (_) => false,
        arguments: TipoUsuario.clube,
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
      titulo: 'Admin do Clube',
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
          acao: TextInputAction.done,
          autofill: const [AutofillHints.newPassword],
          validator: Validadores.senhaForte,
        ),
        _espaco,
        CampoSelecao<String>(
          label: 'Cargo',
          dica: 'Selecione o cargo...',
          valor: cargo,
          opcoes: {for (final c in cargos) c: c},
          onChanged: (v) => setState(() => cargo = v),
          validator: (v) => v == null ? 'Cargo é obrigatório' : null,
        ),
        const SizedBox(height: 24),
        CaixaTermo(
          nomeTermo: 'Termo de Responsabilidade Profissional',
          // TODO: texto oficial do termo
          textoTermo:
              'Ao criar a conta, você declara que atua profissionalmente '
              'no clube e se responsabiliza pelas informações e atividades '
              'registradas no sistema.',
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
