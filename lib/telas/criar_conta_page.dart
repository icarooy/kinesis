import 'package:flutter/material.dart';

import '../widgets/cabecalho_voltar.dart';
import '../widgets/cards.dart';

/// "Criar Conta": escolha do tipo de conta (Clube, Admin do Clube ou Atleta).
class CriarContaPage extends StatelessWidget {
  const CriarContaPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
          child: Column(
            children: [
              const CabecalhoVoltar(titulo: 'Criar Conta', subtitulo: 'Escolha o tipo de conta'),
              const SizedBox(height: 48),
              CardOpcao(
                icone: Icons.shield_outlined,
                titulo: 'Clube',
                descricao: 'Cadastre aqui o clube no sistema',
                onTap: () => Navigator.pushNamed(context, '/cadastro'),
              ),
              const SizedBox(height: 16),
              CardOpcao(
                icone: Icons.menu_book_outlined,
                titulo: 'Admin do Clube',
                descricao: 'Técnico, treinador ou funcionário',
                onTap: () => Navigator.pushNamed(context, '/cadastro-admin'),
              ),
              const SizedBox(height: 16),
              CardOpcao(
                icone: Icons.emoji_events_outlined,
                titulo: 'Atleta',
                descricao: 'Participante das atividades',
                onTap: () => Navigator.pushNamed(context, '/cadastro-atleta'),
              ),
              const SizedBox(height: 48),
              const CaixaInfo(
                destaque: 'Responsáveis:',
                texto:
                    'O acesso pode ser o mesmo do e-mail cadastrado. '
                    'Assim, pais e responsáveis terão acesso à área específica.',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
