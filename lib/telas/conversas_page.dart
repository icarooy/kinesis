import 'package:flutter/material.dart';

import '../dados/conversa.dart';
import '../servicos/repositorio.dart';
import '../tema/cores.dart';
import '../widgets/item_conversa.dart';
import 'app_shell.dart';
import 'mensagens_page.dart';

/// Lista de conversas. Mesma tela pro clube e pro aluno, só muda a lista:
/// o clube vê todas as turmas, o aluno vê o chat geral + a turma dele.
class ConversasPage extends StatelessWidget {
  final String clubeId;
  final List<Conversa> conversas;

  const ConversasPage({super.key, this.clubeId = '', required this.conversas});

  Future<void> _abrir(BuildContext context, Conversa c) async {
    final repo = Repositorio.de(context);
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => MensagensPage(
          titulo: c.titulo,
          subtitulo: c.geral ? 'Todos os membros do clube' : 'Chat da turma',
          mensagens: repo.mensagens(clubeId, c.id),
          enviar: (texto) => repo.enviarMensagem(clubeId, c.id, texto),
        ),
      ),
    );
    // atualiza "última mensagem" e horário na lista
    if (context.mounted) await AppShell.recarregar(context);
  }

  String get _resumoNaoLidas {
    final total = conversas.fold<int>(0, (soma, c) => soma + c.naoLidas);
    if (total == 0) return 'Nenhuma mensagem não lida';
    return total == 1 ? '1 mensagem não lida' : '$total mensagens não lidas';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(16, 24, 16, 16),
              decoration: const BoxDecoration(
                border: Border(bottom: BorderSide(color: corBorda)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Conversas', style: estiloTitulo(24)),
                  const SizedBox(height: 8),
                  Text(_resumoNaoLidas, style: const TextStyle(fontSize: 15, color: corCinza)),
                ],
              ),
            ),
            Expanded(
              child: ListView.builder(
                itemCount: conversas.length,
                itemBuilder: (context, i) => ItemConversa(
                  conversa: conversas[i],
                  onTap: () => _abrir(context, conversas[i]),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
