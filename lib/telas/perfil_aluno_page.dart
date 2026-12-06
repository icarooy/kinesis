import 'package:flutter/material.dart';

import '../dados/dados_app.dart';
import '../tema/cores.dart';
import '../utils/validadores.dart';
import '../widgets/cards.dart';
import '../widgets/elementos.dart';
import '../widgets/perfil_base.dart';
import 'app_shell.dart';
import 'editar_perfil_page.dart';

/// Perfil do atleta/aluno.
class PerfilAlunoPage extends StatelessWidget {
  final DadosApp dados;
  const PerfilAlunoPage({super.key, required this.dados});

  static String _dataTexto(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

  @override
  Widget build(BuildContext context) {
    const estiloValor = TextStyle(fontSize: 16, color: corTexto);
    final perfil = dados.perfil;
    final nome = perfil?.nome ?? dados.nomeAluno;
    final email = perfil?.email ?? dados.atletaAtual?.email ?? '';
    final nascimento = perfil?.nascimento;
    final responsavel = perfil?.responsavel;
    final telefoneResponsavel = perfil?.telefoneResponsavel;
    final turma = dados.turmaAluno;

    return PerfilBase(
      nome: nome,
      subtitulo: turma == null ? 'Sem turma' : '${turma.nome} • ${turma.modalidade}',
      avatarRedondo: true,
      onConfiguracoes: () async {
        final salvou = await Navigator.push<bool>(
          context,
          MaterialPageRoute(
            builder: (_) => EditarPerfilAlunoPage(
              nome: nome,
              email: email,
              nascimento: nascimento == null ? '' : _dataTexto(nascimento),
              telefone: perfil?.telefone,
              responsavel: responsavel,
              telefoneResponsavel: telefoneResponsavel,
            ),
          ),
        );
        if (salvou == true && context.mounted) await AppShell.recarregar(context);
      },
      informacoes: [
        CardPerfil(
          icone: Icons.mail_outline,
          child: Text(email, style: estiloValor),
        ),
        if (nascimento != null)
          CardPerfil(
            icone: Icons.calendar_today_outlined,
            child: ValorRotulado(
              rotulo: 'Data de Nascimento',
              valor: '${_dataTexto(nascimento)} (${Validadores.idade(nascimento)} anos)',
              estiloValor: estiloValor,
            ),
          ),
        // só aparece quando o aluno tem responsável cadastrado
        if (responsavel != null && responsavel.isNotEmpty)
          CardPerfil(
            icone: Icons.group_outlined,
            alinharTopo: true,
            child: ValorRotulado(
              rotulo: 'Responsável',
              valor: responsavel,
              estiloValor: estiloValor,
              extra: telefoneResponsavel == null || telefoneResponsavel.isEmpty
                  ? null
                  : IconeTexto(Icons.phone_outlined, telefoneResponsavel, tamanho: 15),
            ),
          ),
      ],
    );
  }
}
