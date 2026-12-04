import 'package:flutter/material.dart';

import '../servicos/repositorio.dart';
import '../tema/cores.dart';
import '../utils/avisos.dart';
import '../utils/validadores.dart';
import '../widgets/campo_texto.dart';
import '../widgets/formulario_edicao.dart';

/// Salvar comum às duas telas de edição. Cada tela só diz o que gravar.
mixin _SalvarPerfil<T extends StatefulWidget> on State<T>, ControleEdicao<T> {
  final formKey = GlobalKey<FormState>();
  bool salvando = false;

  Future<void> gravar(Repositorio repo);

  Future<void> salvar() async {
    FocusScope.of(context).unfocus();
    if (!formKey.currentState!.validate()) return;
    setState(() => salvando = true);
    try {
      await gravar(Repositorio.de(context));
      if (!mounted) return;
      marcarSalvo();
      mostrarAviso(context, 'Alterações salvas!');
      Navigator.pop(context, true); // true = quem abriu recarrega os dados
    } on ErroApp catch (e) {
      if (mounted) mostrarAviso(context, e.mensagem);
    } finally {
      if (mounted) setState(() => salvando = false);
    }
  }

  // TODO: escolher imagem (pacote image_picker) e enviar
  void trocarFoto() => avisoEmBreve(context, 'Troca de foto');
}

const _espaco = SizedBox(height: 16);

/// Editar Perfil do Clube.
class EditarPerfilClubePage extends StatefulWidget {
  final String clubeId;
  final String nome;
  final String email;

  /// Valores atuais (telefone, descricao, rua, cidade, uf, cep, chavePix).
  final Map<String, String> info;

  const EditarPerfilClubePage({
    super.key,
    required this.clubeId,
    required this.nome,
    required this.email,
    this.info = const {},
  });

  @override
  State<EditarPerfilClubePage> createState() => _EditarPerfilClubePageState();
}

class _EditarPerfilClubePageState extends State<EditarPerfilClubePage>
    with ControleEdicao, _SalvarPerfil {
  late final _nome = campo(widget.nome);
  late final _email = campo(widget.email);
  String _info(String k) => widget.info[k] ?? '';
  late final _telefone = campo(_info('telefone'));
  late final _descricao = campo(_info('descricao'));
  late final _rua = campo(_info('rua'));
  late final _cidade = campo(_info('cidade'));
  late final _uf = campo(_info('uf'));
  late final _cep = campo(_info('cep'));
  late final _pix = campo(_info('chavePix'));

  @override
  Future<void> gravar(Repositorio repo) => repo.salvarClube(widget.clubeId, {
    'nome': _nome.text.trim(),
    'email': _email.text.trim(),
    'telefone': _telefone.text,
    'descricao': _descricao.text.trim(),
    'rua': _rua.text.trim(),
    'cidade': _cidade.text.trim(),
    'uf': _uf.text.toUpperCase(),
    'cep': _cep.text,
    'chavePix': _pix.text.trim(),
  });

  @override
  Widget build(BuildContext context) {
    return FormularioEdicao(
      formKey: formKey,
      titulo: 'Editar Perfil do Clube',
      nome: _nome.text,
      avatarQuadrado: true,
      dicaFoto: 'Toque na câmera para alterar o logo',
      alterado: alterado,
      salvando: salvando,
      onSalvar: salvar,
      onTrocarFoto: trocarFoto,
      children: [
        const SecaoFormulario('Informações Básicas'),
        CampoTexto(
          label: 'Nome do Clube',
          dica: 'Digite o nome do clube',
          icone: Icons.apartment_outlined,
          controller: _nome,
          capitalizacao: TextCapitalization.words,
          validator: (v) => Validadores.obrigatorio(v, 'Nome do clube'),
        ),
        _espaco,
        CampoTexto(
          label: 'E-mail',
          dica: 'contato@clube.com',
          icone: Icons.mail_outline,
          controller: _email,
          teclado: TextInputType.emailAddress,
          validator: Validadores.email,
        ),
        _espaco,
        CampoTexto(
          label: 'Telefone',
          dica: '(11) 3456-7890',
          icone: Icons.phone_outlined,
          controller: _telefone,
          teclado: TextInputType.phone,
          formatadores: [MascaraFormatter.telefone],
          validator: (v) => (v ?? '').isEmpty ? null : Validadores.telefone(v),
        ),
        _espaco,
        CampoTexto(
          label: 'Descrição do Clube',
          dica: 'Descreva seu clube, modalidades, missão...',
          icone: Icons.description_outlined,
          controller: _descricao,
          linhas: 4,
          acao: TextInputAction.newline,
          teclado: TextInputType.multiline,
          capitalizacao: TextCapitalization.sentences,
        ),
        const SecaoFormulario('Pagamentos'),
        CampoTexto(
          label: 'Chave Pix (opcional)',
          dica: 'CNPJ, e-mail, telefone ou chave aleatória',
          icone: Icons.pix,
          controller: _pix,
        ),
        const SizedBox(height: 8),
        const Text(
          'Aparece para os alunos na tela de Pagamentos.',
          style: TextStyle(fontSize: 13, color: corCinza),
        ),
        const SecaoFormulario('Endereço (Opcional)'),
        CampoTexto(
          label: 'Rua e Número',
          dica: 'Rua do Fogo, 123',
          icone: Icons.place_outlined,
          controller: _rua,
          capitalizacao: TextCapitalization.words,
        ),
        _espaco,
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 3,
              child: CampoTexto(
                label: 'Cidade',
                dica: 'Caxias',
                controller: _cidade,
                capitalizacao: TextCapitalization.words,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 2,
              child: CampoTexto(
                label: 'Estado',
                dica: 'MA',
                controller: _uf,
                capitalizacao: TextCapitalization.characters,
              ),
            ),
          ],
        ),
        _espaco,
        CampoTexto(
          label: 'CEP',
          dica: '01234-567',
          controller: _cep,
          teclado: TextInputType.number,
          formatadores: [MascaraFormatter.cep],
          acao: TextInputAction.done,
          validator: (v) => (v ?? '').isEmpty ? null : Validadores.cep(v),
        ),
      ],
    );
  }
}

/// Editar Perfil do Aluno.
class EditarPerfilAlunoPage extends StatefulWidget {
  final String nome;
  final String email;
  final String nascimento;
  final String? telefone;
  final String? responsavel;
  final String? telefoneResponsavel;

  const EditarPerfilAlunoPage({
    super.key,
    required this.nome,
    required this.email,
    required this.nascimento,
    this.telefone,
    this.responsavel,
    this.telefoneResponsavel,
  });

  @override
  State<EditarPerfilAlunoPage> createState() => _EditarPerfilAlunoPageState();
}

class _EditarPerfilAlunoPageState extends State<EditarPerfilAlunoPage>
    with ControleEdicao, _SalvarPerfil {
  late final _nome = campo(widget.nome);
  late final _email = campo(widget.email);
  late final _nascimento = campo(widget.nascimento);
  late final _telefone = campo(widget.telefone ?? '');
  late final _responsavel = campo(widget.responsavel ?? '');
  late final _telefoneResponsavel = campo(widget.telefoneResponsavel ?? '');

  @override
  Future<void> gravar(Repositorio repo) {
    return repo.salvarPerfil({
      'nome': _nome.text.trim(),
      'nascimento': Validadores.lerData(_nascimento.text),
      'telefone': _telefone.text,
      'responsavel': _responsavel.text.trim(),
      'telefoneResponsavel': _telefoneResponsavel.text,
    });
  }

  @override
  Widget build(BuildContext context) {
    return FormularioEdicao(
      formKey: formKey,
      titulo: 'Editar Perfil',
      nome: _nome.text,
      dicaFoto: 'Toque na câmera para alterar a foto',
      alterado: alterado,
      salvando: salvando,
      onSalvar: salvar,
      onTrocarFoto: trocarFoto,
      children: [
        const SecaoFormulario('Informações Pessoais'),
        CampoTexto(
          label: 'Nome Completo',
          dica: 'Digite seu nome completo',
          icone: Icons.person_outline,
          controller: _nome,
          capitalizacao: TextCapitalization.words,
          validator: Validadores.nomeCompleto,
        ),
        _espaco,
        // e-mail é o login (Authentication): não muda por aqui
        CampoTexto(
          label: 'E-mail',
          dica: 'seu@email.com',
          icone: Icons.mail_outline,
          controller: _email,
          habilitado: false,
        ),
        _espaco,
        CampoTexto(
          label: 'Data de Nascimento',
          dica: 'DD/MM/AAAA',
          icone: Icons.calendar_today_outlined,
          controller: _nascimento,
          teclado: TextInputType.number,
          formatadores: [MascaraFormatter.data],
          validator: Validadores.dataNascimento,
        ),
        _espaco,
        CampoTexto(
          label: 'Telefone Pessoal (Opcional)',
          dica: '(11) 91234-5678',
          icone: Icons.phone_outlined,
          controller: _telefone,
          teclado: TextInputType.phone,
          formatadores: [MascaraFormatter.telefone],
          validator: (v) => (v ?? '').isEmpty ? null : Validadores.telefone(v),
        ),
        const SecaoFormulario('Informações do Responsável'),
        CampoTexto(
          label: 'Nome do Responsável',
          dica: 'Nome completo',
          icone: Icons.group_outlined,
          controller: _responsavel,
          capitalizacao: TextCapitalization.words,
          validator: (v) => (v ?? '').isEmpty ? null : Validadores.nomeCompleto(v),
        ),
        _espaco,
        CampoTexto(
          label: 'Telefone do Responsável',
          dica: '(11) 98765-4321',
          icone: Icons.phone_outlined,
          controller: _telefoneResponsavel,
          teclado: TextInputType.phone,
          formatadores: [MascaraFormatter.telefone],
          acao: TextInputAction.done,
          validator: (v) => (v ?? '').isEmpty ? null : Validadores.telefone(v),
        ),
      ],
    );
  }
}
