import 'package:flutter/material.dart';

import '../dados/cobranca.dart';
import '../dados/dados_app.dart';
import '../dados/evento.dart';
import '../dados/notificacao.dart';
import '../servicos/repositorio.dart';
import '../tema/cores.dart';
import '../utils/formatos.dart';
import '../widgets/calendario.dart';
import '../widgets/card_resumo_turma.dart';
import '../widgets/elementos.dart';
import '../widgets/menu_inferior.dart';
import '../widgets/notificacoes.dart';
import '../widgets/qr_codigo.dart';
import '../widgets/tela_aba.dart';
import 'app_shell.dart';
import 'atletas_page.dart';
import 'pagamentos_page.dart';
import 'turmas_page.dart';

/// Início do clube: números do clube, código, turmas, semana e próximos eventos.
class InicioClubePage extends StatelessWidget {
  final DadosApp dados;
  final ValueChanged<Aba> irPara;

  const InicioClubePage({super.key, required this.dados, required this.irPara});

  @override
  Widget build(BuildContext context) {
    final proximos = proximosEventos(dados.eventos);
    // telas de gestão alteram o banco: ao voltar, recarrega os números da Home
    Future<void> abrir(Widget tela) async {
      await Navigator.push(context, MaterialPageRoute(builder: (_) => tela));
      if (context.mounted) await AppShell.recarregar(context);
    }

    TurmasPage turmasPage() =>
        TurmasPage(clubeId: dados.clubeId, turmas: dados.turmas, atletas: dados.atletas);

    return _EstruturaInicio(
      clubeId: dados.clubeId,
      nome: dados.nomeCurtoClube,
      saudacao: 'Olá, ${dados.nomeCurtoClube}',
      subtitulo: dados.cargoUsuario,
      notificacoes: dados.notificacoesClube,
      children: [
        // os 4 números viram atalhos pras telas de gestão,
        // que não aparecem na barra de baixo
        Grade(
          children: [
            CardNumero(
              escuro: true,
              icone: Icons.group_outlined,
              valor: '${dados.atletas.length}',
              rotulo: 'Atletas',
              onTap: () => abrir(
                AtletasPage(clubeId: dados.clubeId, atletas: dados.atletas, turmas: dados.turmas),
              ),
            ),
            CardNumero(
              icone: Icons.calendar_today_outlined,
              valor: '${proximos.length}',
              rotulo: 'Próximos Eventos',
              onTap: () => irPara(Aba.calendario),
            ),
            CardNumero(
              icone: Icons.workspace_premium_outlined,
              valor: '${dados.turmas.length}',
              rotulo: 'Turmas',
              onTap: () => abrir(turmasPage()),
            ),
            CardNumero(
              icone: Icons.attach_money,
              valor: '${dados.cobrancasPendentes.length}',
              rotulo: 'Cobranças Pendentes',
              onTap: () => abrir(
                PagamentosPage(
                  clubeId: dados.clubeId,
                  cobrancas: dados.cobrancas,
                  atletas: dados.atletas,
                  visaoClube: true,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        _CodigoClube(dados.codigoClube, clube: dados.nomeCurtoClube),
        const SizedBox(height: 32),
        TituloSecao('Suas Turmas', acao: 'Ver todas', onAcao: () => abrir(turmasPage())),
        for (final t in dados.turmas) ...[CardResumoTurma(turma: t), const SizedBox(height: 12)],
        const SizedBox(height: 20),
        _SemanaEEventos(eventos: proximos, irPara: irPara),
      ],
    );
  }
}

/// Início do aluno: turma, frequência, pagamentos, semana e notícias.
class InicioAlunoPage extends StatelessWidget {
  final DadosApp dados;
  final ValueChanged<Aba> irPara;

  const InicioAlunoPage({super.key, required this.dados, required this.irPara});

  @override
  Widget build(BuildContext context) {
    final proximos = proximosEventos(dados.eventos);
    final pendentes = dados.cobrancasPendentes;
    final turma = dados.turmaAluno;

    void abrirPagamentos() => Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PagamentosPage(
          clubeId: dados.clubeId,
          cobrancas: dados.cobrancas,
          chavePix: dados.chavePix,
          nomeClube: dados.nomeCurtoClube,
        ),
      ),
    );

    return _EstruturaInicio(
      clubeId: dados.clubeId,
      nome: dados.nomeAluno,
      saudacao: 'Olá, ${dados.nomeAluno}',
      subtitulo: dados.turmaDoAluno,
      notificacoes: dados.notificacoesAluno,
      children: [
        // no figma os cards "Frequência" e "Pagamentos Pendentes" ficaram
        // escondidos atrás do aviso amarelo; aqui a grade evita sobreposição
        Grade(
          children: [
            CardNumero(
              escuro: true,
              icone: Icons.calendar_today_outlined,
              valor: '${proximos.length}',
              rotulo: 'Próximos Eventos',
              onTap: () => irPara(Aba.calendario),
            ),
            CardNumero(
              escuro: true,
              icone: Icons.group_outlined,
              valor: turma?.categoria ?? '—',
              rotulo: 'Minha Turma',
              onTap: () => irPara(Aba.minhaTurma),
            ),
            CardNumero(
              icone: Icons.trending_up,
              valor: '${dados.frequenciaAluno}%',
              rotulo: 'Frequência',
            ),
            CardNumero(
              icone: Icons.attach_money,
              valor: '${pendentes.length}',
              rotulo: 'Pagamentos Pendentes',
              tom: pendentes.isEmpty ? null : Tom.aviso,
              onTap: abrirPagamentos,
            ),
          ],
        ),
        if (pendentes.isNotEmpty) ...[
          const SizedBox(height: 16),
          _TotalPendente(valor: somaCobrancas(pendentes), onTap: abrirPagamentos),
        ],
        const SizedBox(height: 32),
        _SemanaEEventos(eventos: proximos, irPara: irPara),
        const SizedBox(height: 32),
        TituloSecao('Últimas Notícias', acao: 'Ver todas', onAcao: () => irPara(Aba.atividades)),
        for (final p in dados.publicacoes.take(2)) ...[
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: decoracaoCard(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(p.texto, style: const TextStyle(fontSize: 15, height: 1.5)),
                const SizedBox(height: 8),
                Text(
                  '${p.autor}  •  ${dataCurta(p.data)}',
                  style: const TextStyle(fontSize: 13, color: corCinza),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
        ],
      ],
    );
  }
}

/// Cabeçalho da Home (saudação + sino + avatar) e conteúdo rolável.
/// Guarda o estado das notificações (lidas ao abrir o painel).
class _EstruturaInicio extends StatefulWidget {
  final String clubeId;
  final String nome;
  final String saudacao;
  final String subtitulo;
  final List<Notificacao> notificacoes;
  final List<Widget> children;

  const _EstruturaInicio({
    required this.clubeId,
    required this.nome,
    required this.saudacao,
    required this.subtitulo,
    required this.notificacoes,
    required this.children,
  });

  @override
  State<_EstruturaInicio> createState() => _EstruturaInicioState();
}

class _EstruturaInicioState extends State<_EstruturaInicio> {
  late List<Notificacao> notificacoes = widget.notificacoes;

  Future<void> _abrirNotificacoes() async {
    await mostrarNotificacoes(context, notificacoes);
    if (!mounted) return;
    final novas = [
      for (final n in notificacoes)
        if (!n.lida) n.id,
    ];
    setState(() => notificacoes = [for (final n in notificacoes) n.marcarLida()]);
    try {
      await Repositorio.de(context).marcarNotificacoesLidas(widget.clubeId, novas);
    } on ErroApp {
      // não é crítico: na próxima carga elas aparecem como novas de novo
    }
  }

  @override
  Widget build(BuildContext context) {
    final naoLidas = notificacoes.where((n) => !n.lida).length;

    return TelaAba(
      cabecalho: Padding(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(widget.saudacao, style: estiloTitulo(24)),
                  const SizedBox(height: 2),
                  Text(widget.subtitulo, style: const TextStyle(fontSize: 14, color: corCinza)),
                ],
              ),
            ),
            BotaoNotificacoes(naoLidas: naoLidas, onPressed: _abrirNotificacoes),
            const SizedBox(width: 8),
            AvatarInicial(widget.nome),
          ],
        ),
      ),
      children: widget.children,
    );
  }
}

/// "Calendário da Semana" + "Próximos Eventos" (iguais no clube e no aluno).
class _SemanaEEventos extends StatelessWidget {
  final List<Evento> eventos;
  final ValueChanged<Aba> irPara;

  const _SemanaEEventos({required this.eventos, required this.irPara});

  @override
  Widget build(BuildContext context) {
    final hoje = DateTime.now();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TituloSecao(
          'Calendário da Semana',
          acao: 'Ver calendário',
          onAcao: () => irPara(Aba.calendario),
        ),
        SemanaCalendario(inicio: hoje, selecionado: hoje, eventos: eventos),
        const SizedBox(height: 32),
        const TituloSecao('Próximos Eventos'),
        ListaEventos(eventos: eventos.take(3).toList()),
      ],
    );
  }
}

/// Cartão preto com o código do clube (pra compartilhar com novos membros).
class _CodigoClube extends StatelessWidget {
  final String codigo;
  final String clube;
  const _CodigoClube(this.codigo, {required this.clube});

  @override
  Widget build(BuildContext context) {
    // toque abre o QR Code pra o novo membro escanear
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => mostrarQrCodigo(context, codigo: codigo, clube: clube),
        borderRadius: BorderRadius.circular(raioPadrao),
        child: Ink(
          padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
          decoration: BoxDecoration(
            color: Colors.black,
            borderRadius: BorderRadius.circular(raioPadrao),
          ),
          child: Column(
            children: [
              const Text('Código do Clube', style: TextStyle(color: Colors.white70)),
              const SizedBox(height: 8),
              Text(
                codigo,
                style: estiloTitulo(36).copyWith(color: Colors.white, letterSpacing: 10),
              ),
              const SizedBox(height: 8),
              const Text(
                'Compartilhe este código com novos membros',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, color: Colors.white70),
              ),
              const SizedBox(height: 12),
              const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.qr_code_2, color: Colors.white, size: 18),
                  SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      'Toque para mostrar o QR Code',
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Aviso amarelo "Total Pendente — R$ 200,00".
class _TotalPendente extends StatelessWidget {
  final double valor;
  final VoidCallback onTap;

  const _TotalPendente({required this.valor, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final tom = Tom.aviso;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(raioPadrao),
        child: Ink(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: tom.fundo,
            borderRadius: BorderRadius.circular(raioPadrao),
            border: Border.all(color: tom.borda),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.attach_money, color: tom.texto, size: 20),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text('Total Pendente', style: TextStyle(fontWeight: FontWeight.w600)),
                  ),
                  Icon(Icons.error_outline, color: tom.texto, size: 20),
                ],
              ),
              const SizedBox(height: 8),
              Text(moeda(valor), style: estiloTitulo(28)),
              const SizedBox(height: 8),
              Text('Toque para ver detalhes e pagar', style: TextStyle(color: tom.texto)),
            ],
          ),
        ),
      ),
    );
  }
}
