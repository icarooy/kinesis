import 'package:flutter/material.dart';

import '../../dados/atleta.dart';
import '../../dados/cobranca.dart';
import '../../servicos/repositorio.dart';
import '../../tema/cores.dart';
import '../../utils/validadores.dart';
import '../../widgets/botao_primario.dart';
import '../../widgets/campo_selecao.dart';
import '../../widgets/campo_texto.dart';
import '../../widgets/campos_extras.dart';
import '../../widgets/tela_formulario.dart';
import 'salvar_formulario.dart';

/// Nova cobrança (mensalidade, taxa de jogo...) para um atleta ou para todos.
class CobrancaFormPage extends StatefulWidget {
  final String clubeId;
  final List<Atleta> atletas;

  const CobrancaFormPage({super.key, required this.clubeId, required this.atletas});

  @override
  State<CobrancaFormPage> createState() => _CobrancaFormPageState();
}

class _CobrancaFormPageState extends State<CobrancaFormPage>
    with SalvarFormulario<CobrancaFormPage, List<Cobranca>> {
  final _titulo = TextEditingController();
  final _descricao = TextEditingController();
  final _valor = TextEditingController();
  DateTime? vencimento;
  String para = Cobranca.paraTodos;

  @override
  void dispose() {
    for (final c in [_titulo, _descricao, _valor]) {
      c.dispose();
    }
    super.dispose();
  }

  /// Só atletas com ficha no banco podem ser cobrados.
  List<Atleta> get _cobraveis =>
      widget.atletas.where((a) => a.id.isNotEmpty).toList()
        ..sort((a, b) => a.nome.compareTo(b.nome));

  /// "Todos" vira uma cobrança para cada atleta (cada um com o próprio status de pago).
  @override
  Future<List<Cobranca>> gravar(Repositorio repo) => repo.criarCobrancas(
    widget.clubeId,
    Cobranca(
      titulo: _titulo.text,
      descricao: _descricao.text,
      valor: MoedaFormatter.ler(_valor.text)!,
      vencimento: vencimento!,
    ),
    para == Cobranca.paraTodos ? _cobraveis : _cobraveis.where((a) => a.id == para).toList(),
  );

  static const _espaco = SizedBox(height: 16);

  @override
  Widget build(BuildContext context) {
    final atletas = _cobraveis;

    return TelaFormulario(
      formKey: formKey,
      titulo: 'Nova Cobrança',
      subtitulo: 'O atleta vê a cobrança em Pagamentos',
      children: [
        CampoTexto(
          label: 'Título',
          dica: 'Ex.: Mensalidade Janeiro',
          icone: Icons.receipt_long_outlined,
          controller: _titulo,
          capitalizacao: TextCapitalization.sentences,
          validator: (v) => Validadores.obrigatorio(v, 'Título'),
        ),
        _espaco,
        CampoTexto(
          label: 'Descrição',
          dica: 'Ex.: Mensalidade do mês de janeiro',
          icone: Icons.notes,
          controller: _descricao,
          capitalizacao: TextCapitalization.sentences,
        ),
        _espaco,
        CampoTexto(
          label: 'Valor (R\$)',
          dica: '0,00',
          icone: Icons.attach_money,
          controller: _valor,
          teclado: TextInputType.number,
          formatadores: [MoedaFormatter()],
          validator: (v) =>
              (MoedaFormatter.ler(v ?? '') ?? 0) <= 0 ? 'Informe um valor maior que zero' : null,
        ),
        _espaco,
        CampoData(
          label: 'Vencimento',
          valor: vencimento,
          primeira: DateTime.now().subtract(const Duration(days: 365)),
          onChanged: (d) => setState(() => vencimento = d),
        ),
        _espaco,
        CampoSelecao<String>(
          label: 'Cobrar de',
          valor: para,
          opcoes: {
            Cobranca.paraTodos: 'Todos os atletas (${atletas.length})',
            for (final a in atletas) a.id: a.nome,
          },
          onChanged: (v) => setState(() => para = v),
          validator: (_) => atletas.isEmpty ? 'Cadastre atletas antes de criar cobranças' : null,
        ),
        const SizedBox(height: 8),
        const Text(
          'Cada atleta recebe a própria cobrança e é avisado no app.',
          style: TextStyle(fontSize: 13, color: corCinza),
        ),
        const SizedBox(height: 32),
        BotaoPrimario(
          texto: 'Criar Cobrança',
          icone: Icons.add,
          carregando: salvando,
          onPressed: salvar,
        ),
      ],
    );
  }
}
