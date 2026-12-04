import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../dados/atleta.dart';
import '../dados/cobranca.dart';
import '../dados/opcoes.dart';
import '../servicos/repositorio.dart';
import '../tema/cores.dart';
import '../utils/avisos.dart';
import '../utils/formatos.dart';
import '../widgets/botao_primario.dart';
import '../widgets/card_cobranca.dart';
import '../widgets/cards.dart';
import '../widgets/dialogos.dart';
import '../widgets/elementos.dart';
import '../widgets/seletor_segmentado.dart';
import '../widgets/tela_aba.dart';
import 'formularios/cobranca_form_page.dart';

enum FiltroCobranca { todas, pendentes, pagas }

/// Pagamentos. O clube vê recebido/pendente/total e cria cobranças;
/// o aluno vê o que deve e o que já pagou.
class PagamentosPage extends StatefulWidget {
  final String clubeId;
  final List<Cobranca> cobrancas;
  final bool visaoClube;

  /// Para o clube escolher de quem cobrar.
  final List<Atleta> atletas;

  /// Para o aluno: onde pagar.
  final String chavePix;
  final String nomeClube;

  const PagamentosPage({
    super.key,
    this.clubeId = '',
    required this.cobrancas,
    this.visaoClube = false,
    this.atletas = const [],
    this.chavePix = '',
    this.nomeClube = '',
  });

  @override
  State<PagamentosPage> createState() => _PagamentosPageState();
}

class _PagamentosPageState extends State<PagamentosPage> {
  FiltroCobranca filtro = FiltroCobranca.todas;
  late final List<Cobranca> cobrancas = [...widget.cobrancas];

  List<Cobranca> get _filtradas => cobrancas.where((c) {
    return switch (filtro) {
      FiltroCobranca.todas => true,
      FiltroCobranca.pendentes => c.status == StatusCobranca.pendente,
      FiltroCobranca.pagas => c.status == StatusCobranca.pago,
    };
  }).toList();

  void _trocar(Cobranca antiga, Cobranca? nova) => setState(() {
    final i = cobrancas.indexOf(antiga);
    nova == null ? cobrancas.removeAt(i) : cobrancas[i] = nova;
  });

  Future<void> _novaCobranca() async {
    final novas = await Navigator.push<List<Cobranca>>(
      context,
      MaterialPageRoute(
        builder: (_) => CobrancaFormPage(clubeId: widget.clubeId, atletas: widget.atletas),
      ),
    );
    if (novas == null || novas.isEmpty || !mounted) return;
    setState(() => cobrancas.insertAll(0, novas));
    mostrarAviso(
      context,
      novas.length == 1 ? 'Cobrança criada!' : '${novas.length} cobranças criadas, uma por atleta.',
    );
  }

  /// Nome do atleta cobrado (só o clube vê).
  String? _para(Cobranca c) {
    if (!widget.visaoClube) return null;
    if (c.atletaId == Cobranca.paraTodos) return 'Todos os atletas';
    return widget.atletas.where((a) => a.id == c.atletaId).firstOrNull?.nome ?? 'Atleta removido';
  }

  /// Clube: marcar como paga (escolhendo a forma) / reabrir / excluir.
  Future<void> _acoesDoClube(Cobranca c) async {
    final pago = c.status == StatusCobranca.pago;
    final escolha = await escolherOpcao<String>(context, titulo: c.titulo, [
      if (!pago) const Opcao('pagar', Icons.check_circle_outline, 'Marcar como paga'),
      if (pago) const Opcao('reabrir', Icons.undo, 'Marcar como pendente'),
      const Opcao('excluir', Icons.delete_outline, 'Excluir cobrança', perigosa: true),
    ]);
    if (escolha == null || !mounted) return;
    final repo = Repositorio.de(context);
    try {
      switch (escolha) {
        case 'pagar':
          final forma = await escolherOpcao<String>(context, titulo: 'Forma de pagamento', [
            for (final f in formasPagamento) Opcao(f, Icons.payments_outlined, f),
          ]);
          if (forma == null) return;
          _trocar(c, await repo.salvarCobranca(widget.clubeId, c.pagar(forma)));
        case 'reabrir':
          _trocar(c, await repo.salvarCobranca(widget.clubeId, c.reabrir()));
        case 'excluir':
          if (!mounted) return;
          final ok = await confirmar(
            context,
            titulo: 'Excluir cobrança?',
            texto: '"${c.titulo}" (${moeda(c.valor)}) será removida.',
          );
          if (!ok) return;
          await repo.excluirCobranca(widget.clubeId, c.id);
          _trocar(c, null);
      }
    } on ErroApp catch (e) {
      if (mounted) mostrarAviso(context, e.mensagem);
    }
  }

  /// Aluno: valor, vencimento e a chave Pix do clube para copiar.
  Future<void> _comoPagar(Cobranca c) {
    final pix = widget.chavePix;
    return showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(c.titulo, style: estiloTitulo(20)),
              const SizedBox(height: 4),
              Text(c.descricao, style: const TextStyle(color: corCinza)),
              const SizedBox(height: 20),
              Text(moeda(c.valor), style: estiloTitulo(32)),
              const SizedBox(height: 4),
              IconeTexto(Icons.calendar_today_outlined, 'Vencimento: ${dataLonga(c.vencimento)}'),
              const SizedBox(height: 24),
              if (c.status == StatusCobranca.pago)
                const CaixaInfo(destaque: 'Pago:', texto: 'esta cobrança já foi quitada.')
              else if (pix.isEmpty)
                CaixaInfo(
                  destaque: 'Como pagar:',
                  texto:
                      'procure a secretaria do ${widget.nomeClube}. '
                      'O clube marca a cobrança como paga ao receber.',
                )
              else ...[
                const Text('Chave Pix do clube', style: TextStyle(fontSize: 14, color: corCinza)),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.fromLTRB(16, 4, 4, 4),
                  decoration: decoracaoCard(),
                  child: Row(
                    children: [
                      Expanded(child: SelectableText(pix, style: const TextStyle(fontSize: 16))),
                      IconButton(
                        tooltip: 'Copiar chave',
                        icon: const Icon(Icons.copy, color: corTexto),
                        onPressed: () {
                          Clipboard.setData(ClipboardData(text: pix));
                          mostrarAviso(context, 'Chave Pix copiada!');
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Depois de pagar, o clube confirma e a cobrança aparece como "Pago".',
                  style: TextStyle(fontSize: 13, color: corCinza),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pagas = cobrancas.where((c) => c.status == StatusCobranca.pago).toList();
    final pendentes = cobrancas.where((c) => c.status == StatusCobranca.pendente).toList();
    final lista = _filtradas;

    String qtd(int n, String um, String varios) => n == 1 ? '1 $um' : '$n $varios';

    return TelaAba(
      cabecalho: CabecalhoEscuro(
        icone: Icons.attach_money,
        titulo: 'Pagamentos',
        subtitulo: widget.visaoClube
            ? 'Gerencie cobranças e acompanhe pagamentos'
            : 'Acompanhe suas mensalidades e cobranças',
      ),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      children: [
        Grade(
          children: [
            if (widget.visaoClube) ...[
              CardNumero(valor: moeda(somaCobrancas(pagas)), rotulo: 'Recebido', tom: Tom.sucesso),
              CardNumero(
                valor: moeda(somaCobrancas(pendentes)),
                rotulo: 'Pendente',
                tom: Tom.aviso,
              ),
            ] else ...[
              CardNumero(
                valor: moeda(somaCobrancas(pendentes)),
                rotulo: 'Pendente • ${qtd(pendentes.length, 'cobrança', 'cobranças')}',
                tom: Tom.aviso,
              ),
              CardNumero(
                valor: moeda(somaCobrancas(pagas)),
                rotulo: 'Pago • ${qtd(pagas.length, 'pagamento', 'pagamentos')}',
                tom: Tom.sucesso,
              ),
            ],
          ],
        ),
        if (widget.visaoClube) ...[
          const SizedBox(height: 12),
          CardNumero(
            icone: Icons.trending_up,
            valor: moeda(somaCobrancas(cobrancas)),
            rotulo: 'Total Cobrado',
          ),
          const SizedBox(height: 16),
          BotaoPrimario(texto: 'Nova Cobrança', icone: Icons.add, onPressed: _novaCobranca),
        ],
        const SizedBox(height: 16),
        SeletorSegmentado<FiltroCobranca>(
          opcoes: const {
            FiltroCobranca.todas: 'Todas',
            FiltroCobranca.pendentes: 'Pendentes',
            FiltroCobranca.pagas: 'Pagas',
          },
          valor: filtro,
          onChanged: (f) => setState(() => filtro = f),
        ),
        const SizedBox(height: 16),
        if (lista.isEmpty)
          const EstadoVazio(icone: Icons.receipt_long_outlined, texto: 'Nenhuma cobrança aqui'),
        for (final c in lista) ...[
          CardCobranca(
            cobranca: c,
            para: _para(c),
            onTap: () => widget.visaoClube ? _acoesDoClube(c) : _comoPagar(c),
          ),
          const SizedBox(height: 12),
        ],
      ],
    );
  }
}
