import 'package:flutter/material.dart';

import '../servicos/repositorio.dart';
import '../tema/cores.dart';
import 'cards.dart';

/// Estrutura comum dos perfis (clube e aluno):
/// título "Perfil", cabeçalho, seção "Informações", seção "Configurações"
/// com os botões Configurações/Sair. A barra de baixo fica no AppShell.
class PerfilBase extends StatelessWidget {
  final String nome;
  final String subtitulo;
  final bool avatarRedondo;
  final List<Widget> informacoes;
  final VoidCallback onConfiguracoes;

  /// Seções extras antes de "Configurações" (ex.: admins aguardando aprovação).
  final List<Widget> extras;

  const PerfilBase({
    super.key,
    required this.nome,
    required this.subtitulo,
    required this.informacoes,
    required this.onConfiguracoes,
    this.extras = const [],
    this.avatarRedondo = false,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(left: 24, right: 24, top: 24, bottom: 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Perfil', style: estiloTitulo(24)),
              const SizedBox(height: 32),
              _cabecalho(),
              const SizedBox(height: 40),

              Text('Informações', style: estiloTitulo(20)),
              const SizedBox(height: 16),
              for (var i = 0; i < informacoes.length; i++) ...[
                if (i > 0) const SizedBox(height: 12),
                informacoes[i],
              ],
              const SizedBox(height: 40),

              ...extras,
              Text('Configurações', style: estiloTitulo(20)),
              const SizedBox(height: 16),
              BotaoPerfil(
                icone: Icons.settings_outlined,
                texto: 'Configurações',
                onTap: onConfiguracoes,
              ),
              const SizedBox(height: 12),
              BotaoPerfil(
                icone: Icons.logout,
                texto: 'Sair',
                cor: corVermelho,
                onTap: () async {
                  await Repositorio.de(context).sair();
                  if (context.mounted) {
                    Navigator.pushNamedAndRemoveUntil(context, '/login', (_) => false);
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _cabecalho() {
    return Center(
      child: Column(
        children: [
          // "foto", por enquanto só a inicial
          Container(
            width: 80,
            height: 68,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Colors.black,
              borderRadius: avatarRedondo ? BorderRadius.circular(34) : null,
            ),
            child: Text(
              nome.isEmpty ? '?' : nome[0].toUpperCase(),
              style: estiloTitulo(28).copyWith(color: Colors.white),
            ),
          ),
          const SizedBox(height: 24),
          Text(nome, textAlign: TextAlign.center, style: estiloTitulo(20)),
          const SizedBox(height: 16),
          Text(
            subtitulo,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 14, color: corCinza),
          ),
        ],
      ),
    );
  }
}
