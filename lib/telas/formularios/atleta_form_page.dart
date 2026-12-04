import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../dados/atleta.dart';
import '../../dados/opcoes.dart';
import '../../dados/turma.dart';
import '../../servicos/repositorio.dart';
import '../../tema/cores.dart';
import '../../utils/validadores.dart';
import '../../widgets/botao_primario.dart';
import '../../widgets/campo_selecao.dart';
import '../../widgets/campo_texto.dart';
import '../../widgets/cards.dart';
import '../../widgets/campos_extras.dart';
import '../../widgets/formulario_edicao.dart';
import '../../widgets/tela_formulario.dart';
import 'salvar_formulario.dart';

/// Novo atleta / editar atleta (visão do clube): dados, turma, posição,
/// status de pagamento e números da temporada.
class AtletaFormPage extends StatefulWidget {
  final String clubeId;
  final Atleta? atleta;
  final List<Turma> turmas;

  const AtletaFormPage({super.key, required this.clubeId, this.atleta, required this.turmas});

  @override
  State<AtletaFormPage> createState() => _AtletaFormPageState();
}

class _AtletaFormPageState extends State<AtletaFormPage>
    with SalvarFormulario<AtletaFormPage, Atleta> {
  static const semTurma = ''; // o dropdown não mostra item com valor null
  static const semPosicao = '';

  Atleta? get a => widget.atleta;
  bool get editando => a != null;

  late final _nome = TextEditingController(text: a?.nome);
  late final _email = TextEditingController(text: a?.email);
  late final _telefone = TextEditingController(text: a?.telefone);
  late final _numero = TextEditingController(text: a?.numero?.toString());
  late final _pontos = TextEditingController(text: _num(a?.pontos));
  late final _gols = TextEditingController(text: _num(a?.gols));
  late final _assistencias = TextEditingController(text: _num(a?.assistencias));
  late final _jogos = TextEditingController(text: _num(a?.jogos));

  late DateTime? nascimento = a?.nascimento;
  late String? modalidade = (a?.modalidade.isEmpty ?? true) ? null : a!.modalidade;
  late String turmaId = a?.turmaId ?? semTurma;
  late String posicao = a?.posicao ?? semPosicao;

  static String _num(int? v) => v == null || v == 0 ? '' : '$v';
  static int _ler(TextEditingController c) => int.tryParse(c.text) ?? 0;

  @override
  void dispose() {
    for (final c in [_nome, _email, _telefone, _numero, _pontos, _gols, _assistencias, _jogos]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Future<Atleta> gravar(Repositorio repo) {
    final turma = widget.turmas.where((t) => t.id == turmaId).firstOrNull;
    return repo.salvarAtleta(
      widget.clubeId,
      Atleta(
        id: a?.id ?? '',
        nome: _nome.text.trim(),
        email: _email.text.trim(),
        telefone: _telefone.text,
        nascimento: nascimento,
        idade: nascimento == null ? 0 : Validadores.idade(nascimento!),
        // sem modalidade escolhida, herda a da turma
        modalidade: modalidade ?? turma?.modalidade ?? '',
        turmaId: turma?.id,
        turma: turma?.nome,
        numero: int.tryParse(_numero.text),
        posicao: posicao == semPosicao ? null : posicao,
        // calculados no carregamento; aqui só preserva o que já estava salvo
        pagamento: a?.pagamento ?? StatusPagamento.emDia,
        pontos: _ler(_pontos),
        gols: _ler(_gols),
        assistencias: _ler(_assistencias),
        jogos: _ler(_jogos),
        frequencia: a?.frequencia ?? 0,
        contaUid: a?.contaUid,
      ),
    );
  }

  static const _espaco = SizedBox(height: 16);

  Widget _numeroCampo(String label, TextEditingController c, {int max = 4}) => CampoTexto(
    label: label,
    dica: '0',
    controller: c,
    teclado: TextInputType.number,
    formatadores: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(max)],
  );

  @override
  Widget build(BuildContext context) {
    return TelaFormulario(
      formKey: formKey,
      titulo: editando ? 'Editar Atleta' : 'Novo Atleta',
      children: [
        Text('Dados do Atleta', style: estiloTitulo(18)),
        const SizedBox(height: 16),
        CampoTexto(
          label: 'Nome Completo',
          dica: 'João da Silva',
          icone: Icons.person_outline,
          controller: _nome,
          capitalizacao: TextCapitalization.words,
          validator: Validadores.nomeCompleto,
        ),
        _espaco,
        CampoTexto(
          label: 'E-mail',
          dica: 'atleta@email.com',
          icone: Icons.mail_outline,
          controller: _email,
          teclado: TextInputType.emailAddress,
          habilitado: a?.contaUid == null, // depois de vinculado, o e-mail é o login dele
          validator: (v) => (v ?? '').isEmpty ? null : Validadores.email(v),
        ),
        const SizedBox(height: 6),
        Text(
          a?.contaUid != null
              ? 'Vinculado à conta do atleta no app.'
              : 'Quando o atleta criar a conta com este e-mail, ele assume esta ficha.',
          style: const TextStyle(fontSize: 12, color: corCinza),
        ),
        _espaco,
        CampoTexto(
          label: 'Telefone',
          dica: '(00) 00000-0000',
          icone: Icons.phone_outlined,
          controller: _telefone,
          teclado: TextInputType.phone,
          formatadores: [MascaraFormatter.telefone],
          validator: (v) => (v ?? '').isEmpty ? null : Validadores.telefone(v),
        ),
        _espaco,
        CampoData(
          label: 'Data de Nascimento',
          valor: nascimento,
          ultima: DateTime.now(),
          obrigatorio: false,
          onChanged: (d) => setState(() => nascimento = d),
        ),
        const SecaoFormulario('Turma e Posição'),
        CampoSelecao<String>(
          label: 'Turma',
          valor: turmaId,
          opcoes: {semTurma: 'Sem turma', for (final t in widget.turmas) t.id: t.nome},
          onChanged: (v) => setState(() => turmaId = v),
        ),
        _espaco,
        CampoSelecao<String>(
          label: 'Modalidade',
          dica: 'Igual à da turma',
          valor: modalidade,
          opcoes: opcoesCom(modalidades, modalidade),
          onChanged: (v) => setState(() => modalidade = v),
        ),
        _espaco,
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(flex: 2, child: _numeroCampo('Camisa', _numero, max: 3)),
            const SizedBox(width: 12),
            Expanded(
              flex: 3,
              child: CampoSelecao<String>(
                label: 'Posição',
                valor: posicao,
                opcoes: {semPosicao: 'Nenhuma', for (final p in posicoes.keys) p: p},
                onChanged: (v) => setState(() => posicao = v),
              ),
            ),
          ],
        ),
        const SecaoFormulario('Temporada'),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: _numeroCampo('Pontos', _pontos)),
            const SizedBox(width: 12),
            Expanded(child: _numeroCampo('Gols', _gols)),
            const SizedBox(width: 12),
          ],
        ),
        _espaco,
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: _numeroCampo('Assistências', _assistencias)),
            const SizedBox(width: 12),
            Expanded(child: _numeroCampo('Jogos', _jogos)),
          ],
        ),
        const SizedBox(height: 16),
        // status e frequência não são digitados: vêm das cobranças e das chamadas
        const CaixaInfo(
          destaque: 'Calculado pelo app:',
          texto:
              'o status de pagamento vem das cobranças do atleta e a frequência, '
              'das chamadas feitas no Calendário.',
        ),
        const SizedBox(height: 32),
        BotaoPrimario(
          texto: editando ? 'Salvar Alterações' : 'Cadastrar Atleta',
          icone: editando ? Icons.save_outlined : Icons.add,
          carregando: salvando,
          onPressed: salvar,
        ),
      ],
    );
  }
}
