import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../dados/dados_app.dart';
import '../dados/perfil.dart';
import '../servicos/repositorio.dart';
import '../tema/cores.dart';
import '../utils/avisos.dart';
import '../widgets/cards.dart';
import '../widgets/perfil_base.dart';
import 'app_shell.dart';
import 'editar_perfil_page.dart';

/// Perfil do clube.
class PerfilPage extends StatelessWidget {
  final DadosApp dados;
  const PerfilPage({super.key, required this.dados});

  Future<void> _editar(BuildContext context) async {
    final salvou = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => EditarPerfilClubePage(
          clubeId: dados.clubeId,
          nome: dados.nomeClube,
          email: dados.emailClube,
          info: dados.infoClube,
        ),
      ),
    );
    if (salvou == true && context.mounted) await AppShell.recarregar(context);
  }

  Future<void> _aprovar(BuildContext context, Perfil admin) async {
    try {
      await Repositorio.de(context).aprovarAdmin(dados.clubeId, admin.uid);
      if (!context.mounted) return;
      mostrarAviso(context, '${admin.nome} agora é admin do clube.');
      await AppShell.recarregar(context);
    } on ErroApp catch (e) {
      if (context.mounted) mostrarAviso(context, e.mensagem);
    }
  }

  Future<void> _popularExemplo(BuildContext context) async {
    try {
      await Repositorio.de(context).popularExemplo(dados.clubeId);
      if (!context.mounted) return;
      mostrarAviso(context, 'Dados de exemplo criados no Firestore.');
      await AppShell.recarregar(context);
    } on ErroApp catch (e) {
      if (context.mounted) mostrarAviso(context, e.mensagem);
    }
  }

  @override
  Widget build(BuildContext context) {
    final perfil = dados.perfil;
    final dono = perfil == null || perfil.papel == Papel.clube;

    return PerfilBase(
      nome: dados.nomeClube,
      subtitulo: dados.cargoUsuario,
      // dono e admins aprovados podem editar (as regras do banco também permitem)
      onConfiguracoes: () => _editar(context),
      informacoes: [
        CardPerfil(icone: Icons.mail_outline, child: Text(dados.emailClube)),
        CardPerfil(
          icone: Icons.shield_outlined,
          child: ValorRotulado(
            rotulo: 'Código do Clube',
            valor: dados.codigoClube,
            estiloValor: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              letterSpacing: 4,
            ),
          ),
        ),
      ],
      extras: [
        if (dados.adminsPendentes.isNotEmpty) ...[
          Text('Aguardando aprovação', style: estiloTitulo(20)),
          const SizedBox(height: 16),
          for (final a in dados.adminsPendentes) ...[
            CardPerfil(
              icone: Icons.person_add_alt_outlined,
              child: Row(
                children: [
                  Expanded(
                    child: ValorRotulado(rotulo: a.cargo ?? 'Admin', valor: a.nome),
                  ),
                  FilledButton(
                    onPressed: () => _aprovar(context, a),
                    style: FilledButton.styleFrom(backgroundColor: Colors.black),
                    child: const Text('Aprovar'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],
          const SizedBox(height: 28),
        ],
        // só em modo desenvolvimento e com o clube vazio
        if (kDebugMode && dono && dados.clubeId.isNotEmpty && dados.turmas.isEmpty) ...[
          Text('Desenvolvimento', style: estiloTitulo(20)),
          const SizedBox(height: 16),
          BotaoPerfil(
            icone: Icons.dataset_outlined,
            texto: 'Popular com dados de exemplo',
            onTap: () => _popularExemplo(context),
          ),
          const SizedBox(height: 40),
        ],
      ],
    );
  }
}
