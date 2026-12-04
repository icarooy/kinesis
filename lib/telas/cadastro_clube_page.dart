import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../tema/cores.dart';
import '../dados/perfil.dart';
import '../servicos/repositorio.dart';
import '../utils/validadores.dart';
import '../widgets/botao_primario.dart';
import '../widgets/seletor_segmentado.dart';
import '../widgets/tela_formulario.dart';
import '../widgets/caixa_termo.dart';
import '../widgets/campo_texto.dart';

enum TipoDocumento { cpf, rg }

const _ufs = [
  'AC',
  'AL',
  'AP',
  'AM',
  'BA',
  'CE',
  'DF',
  'ES',
  'GO',
  'MA',
  'MT',
  'MS',
  'MG',
  'PA',
  'PB',
  'PR',
  'PE',
  'PI',
  'RJ',
  'RN',
  'RS',
  'RO',
  'RR',
  'SC',
  'SP',
  'SE',
  'TO',
];

/// Cadastro do clube. Além do que está no figma (nome, e-mail, senha, termo),
/// pede CNPJ, endereço e os dados do responsável legal (CPF/RG + idade)
/// pra dificultar a criação de contas falsas.
class CadastroClubePage extends StatefulWidget {
  const CadastroClubePage({super.key});

  @override
  State<CadastroClubePage> createState() => _CadastroClubePageState();
}

class _CadastroClubePageState extends State<CadastroClubePage> {
  final _form = GlobalKey<FormState>();

  // clube
  final _nomeClube = TextEditingController();
  final _cnpj = TextEditingController();
  final _telefone = TextEditingController();
  final _cep = TextEditingController();
  final _cidade = TextEditingController();
  final _uf = TextEditingController();

  // responsável
  final _nomeResponsavel = TextEditingController();
  final _nascimento = TextEditingController();
  final _documento = TextEditingController();
  TipoDocumento tipoDocumento = TipoDocumento.cpf;

  // acesso
  final _email = TextEditingController();
  final _senha = TextEditingController();
  final _confirmaSenha = TextEditingController();

  bool aceitouTermo = false;
  bool enviando = false;

  @override
  void dispose() {
    for (final c in [
      _nomeClube,
      _cnpj,
      _telefone,
      _cep,
      _cidade,
      _uf,
      _nomeResponsavel,
      _nascimento,
      _documento,
      _email,
      _senha,
      _confirmaSenha,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _criarConta() async {
    FocusScope.of(context).unfocus();
    if (!_form.currentState!.validate()) {
      _aviso('Confira os campos destacados em vermelho.');
      return;
    }

    setState(() => enviando = true);
    final repo = Repositorio.de(context);
    try {
      // se já existe sessão (dono que não terminou o cadastro), só cria o clube
      if (repo.uid == null) {
        await repo.criarConta(
          email: _email.text,
          senha: _senha.text,
          nome: _nomeResponsavel.text,
          papel: Papel.clube,
          nascimento: Validadores.lerData(_nascimento.text),
        );
      }
      await repo.criarClube(
        NovoClube(
          nome: _nomeClube.text,
          cnpj: _cnpj.text,
          telefone: _telefone.text,
          cep: _cep.text,
          cidade: _cidade.text,
          uf: _uf.text,
          responsavel: _nomeResponsavel.text,
          nascimentoResponsavel: Validadores.lerData(_nascimento.text)!,
          documentoResponsavel: _documento.text,
        ),
      );
      // TODO: Cloud Function para conferir o CNPJ na Receita e bloquear duplicados
      if (!mounted) return;
      Navigator.pushNamedAndRemoveUntil(context, '/clube', (_) => false);
    } on ErroApp catch (e) {
      if (mounted) _aviso(e.mensagem);
    } finally {
      if (mounted) setState(() => enviando = false);
    }
  }

  void _aviso(String msg) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    return TelaFormulario(
      formKey: _form,
      titulo: 'Cadastro do Clube',
      subtitulo: 'Todos os dados passam por verificação',
      children: [
        _secao('Dados do Clube', primeira: true),
        CampoTexto(
          label: 'Nome do Clube',
          dica: 'Nome do Clube',
          icone: Icons.apartment_outlined,
          controller: _nomeClube,
          capitalizacao: TextCapitalization.words,
          validator: (v) {
            final erro = Validadores.obrigatorio(v, 'Nome do clube');
            if (erro != null) return erro;
            return v!.trim().length < 3 ? 'Nome muito curto' : null;
          },
        ),
        _espaco,
        CampoTexto(
          label: 'CNPJ',
          dica: '00.000.000/0000-00',
          icone: Icons.badge_outlined,
          controller: _cnpj,
          teclado: TextInputType.number,
          formatadores: [MascaraFormatter.cnpj],
          validator: Validadores.cnpj,
        ),
        _espaco,
        CampoTexto(
          label: 'Telefone do Clube',
          dica: '(00) 00000-0000',
          icone: Icons.phone_outlined,
          controller: _telefone,
          teclado: TextInputType.phone,
          formatadores: [MascaraFormatter.telefone],
          autofill: const [AutofillHints.telephoneNumber],
          validator: Validadores.telefone,
        ),
        _espaco,
        CampoTexto(
          label: 'CEP',
          dica: '00000-000',
          icone: Icons.location_on_outlined,
          controller: _cep,
          teclado: TextInputType.number,
          formatadores: [MascaraFormatter.cep],
          autofill: const [AutofillHints.postalCode],
          validator: Validadores.cep,
        ),
        _espaco,
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 3,
              child: CampoTexto(
                label: 'Cidade',
                dica: 'Cidade',
                controller: _cidade,
                capitalizacao: TextCapitalization.words,
                validator: (v) => Validadores.obrigatorio(v, 'Cidade'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: CampoTexto(
                label: 'UF',
                dica: 'SP',
                controller: _uf,
                capitalizacao: TextCapitalization.characters,
                formatadores: [
                  FilteringTextInputFormatter.allow(RegExp('[a-zA-Z]')),
                  LengthLimitingTextInputFormatter(2),
                ],
                validator: (v) => _ufs.contains(v?.toUpperCase()) ? null : 'UF inválida',
              ),
            ),
          ],
        ),

        _secao('Responsável Legal'),
        CampoTexto(
          label: 'Nome completo',
          dica: 'Como está no documento',
          icone: Icons.person_outline,
          controller: _nomeResponsavel,
          capitalizacao: TextCapitalization.words,
          autofill: const [AutofillHints.name],
          validator: Validadores.nomeCompleto,
        ),
        _espaco,
        CampoTexto(
          label: 'Data de nascimento',
          dica: 'dd/mm/aaaa',
          icone: Icons.calendar_today_outlined,
          controller: _nascimento,
          teclado: TextInputType.number,
          formatadores: [MascaraFormatter.data],
          validator: Validadores.dataNascimentoMaiorIdade,
        ),
        _espaco,
        const Text('Documento', style: TextStyle(fontSize: 14, color: corCinza)),
        const SizedBox(height: 8),
        SeletorSegmentado<TipoDocumento>(
          opcoes: const {TipoDocumento.cpf: 'CPF', TipoDocumento.rg: 'RG'},
          valor: tipoDocumento,
          onChanged: (t) => setState(() {
            tipoDocumento = t;
            _documento.clear(); // máscara muda, então limpa
          }),
        ),
        const SizedBox(height: 12),
        CampoTexto(
          // key muda junto com o tipo pra recriar o campo com a máscara certa
          key: ValueKey(tipoDocumento),
          dica: tipoDocumento == TipoDocumento.cpf ? '000.000.000-00' : '00.000.000-0',
          icone: Icons.fingerprint,
          controller: _documento,
          teclado: tipoDocumento == TipoDocumento.cpf ? TextInputType.number : TextInputType.text,
          formatadores: [
            tipoDocumento == TipoDocumento.cpf ? MascaraFormatter.cpf : MascaraFormatter.rg,
          ],
          validator: tipoDocumento == TipoDocumento.cpf ? Validadores.cpf : Validadores.rg,
        ),

        _secao('Acesso'),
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
          label: 'Confirmar senha',
          dica: '••••••••',
          icone: Icons.lock_outline,
          controller: _confirmaSenha,
          senha: true,
          acao: TextInputAction.done,
          validator: (v) => v == _senha.text ? null : 'As senhas não conferem',
        ),
        const SizedBox(height: 24),

        CaixaTermo(
          nomeTermo: 'Termo de Prestação de Serviços',
          // TODO: texto oficial do termo
          textoTermo:
              'Ao criar a conta, o responsável declara que os dados informados são '
              'verdadeiros e que possui poderes para representar o clube. '
              'Informações falsas resultam no bloqueio da conta.',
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

  Widget _secao(String titulo, {bool primeira = false}) {
    return Padding(
      padding: EdgeInsets.only(top: primeira ? 0 : 32, bottom: 16),
      child: Text(titulo, style: estiloTitulo(18)),
    );
  }
}
