import 'package:flutter/material.dart';

import '../dados/notificacao.dart';
import '../tema/cores.dart';
import '../utils/datas.dart';

/// Sino com a bolinha vermelha de não lidas.
class BotaoNotificacoes extends StatelessWidget {
  final int naoLidas;
  final VoidCallback onPressed;

  const BotaoNotificacoes({super.key, required this.naoLidas, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: 'Notificações',
      onPressed: onPressed,
      style: IconButton.styleFrom(backgroundColor: const Color(0xFFF3F4F6)),
      icon: Badge(
        isLabelVisible: naoLidas > 0,
        backgroundColor: corVermelho,
        label: Text(naoLidas > 99 ? '99+' : '$naoLidas'),
        child: const Icon(Icons.notifications_none, color: corTexto),
      ),
    );
  }
}

/// Abre o painel de notificações (o "card" preto do figma) como folha de baixo.
Future<void> mostrarNotificacoes(BuildContext context, List<Notificacao> lista) {
  final novas = lista.where((n) => !n.lida).length;

  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    clipBehavior: Clip.antiAlias,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (context) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.75,
      maxChildSize: 0.95,
      builder: (context, scroll) => Column(
        children: [
          Container(
            color: Colors.black,
            padding: const EdgeInsets.fromLTRB(20, 16, 8, 16),
            child: Row(
              children: [
                const Icon(Icons.notifications_none, color: Colors.white),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Notificações', style: estiloTitulo(20).copyWith(color: Colors.white)),
                      Text(
                        novas == 1 ? '1 nova' : '$novas novas',
                        style: const TextStyle(fontSize: 13, color: Colors.white70),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Fechar',
                  icon: const Icon(Icons.close, color: Colors.white),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),
          Expanded(
            child: lista.isEmpty
                ? const Center(
                    child: Text('Nenhuma notificação', style: TextStyle(color: corCinza)),
                  )
                : ListView.separated(
                    controller: scroll,
                    itemCount: lista.length,
                    separatorBuilder: (_, _) => const Divider(height: 1, color: corBorda),
                    itemBuilder: (_, i) => _ItemNotificacao(lista[i]),
                  ),
          ),
          const Divider(height: 1, color: corBorda),
          SafeArea(
            top: false,
            child: SizedBox(
              width: double.infinity,
              child: TextButton(
                onPressed: () => Navigator.pop(context),
                style: TextButton.styleFrom(
                  foregroundColor: corTexto,
                  padding: const EdgeInsets.symmetric(vertical: 18),
                ),
                child: const Text('Fechar', style: TextStyle(fontWeight: FontWeight.w600)),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class _ItemNotificacao extends StatelessWidget {
  final Notificacao n;
  const _ItemNotificacao(this.n);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: n.lida ? const Color(0xFFF3F4F6) : Colors.black,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(n.icone, size: 20, color: n.lida ? corCinza : Colors.white),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  n.titulo,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: n.lida ? corCinza : corTexto,
                  ),
                ),
                const SizedBox(height: 4),
                Text(n.texto, style: const TextStyle(fontSize: 13, color: corCinza, height: 1.4)),
                const SizedBox(height: 6),
                Text(
                  tempoRelativo(n.data),
                  style: const TextStyle(fontSize: 12, color: corCinzaClaro),
                ),
              ],
            ),
          ),
          if (!n.lida)
            Container(
              width: 8,
              height: 8,
              margin: const EdgeInsets.only(left: 8, top: 6),
              decoration: const BoxDecoration(color: Colors.black, shape: BoxShape.circle),
            ),
        ],
      ),
    );
  }
}
