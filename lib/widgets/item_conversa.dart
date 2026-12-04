import 'package:flutter/material.dart';

import '../dados/conversa.dart';
import '../tema/cores.dart';
import '../utils/datas.dart';

/// Linha da lista de conversas: avatar (preto no chat geral, cinza nas turmas)
/// com bolinha de não lidas, título, tempo e última mensagem.
class ItemConversa extends StatelessWidget {
  final Conversa conversa;
  final VoidCallback onTap;

  const ItemConversa({super.key, required this.conversa, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: corBorda)),
        ),
        child: Row(
          children: [
            _avatar(),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          conversa.titulo,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: corTexto,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        tempoRelativo(conversa.data),
                        style: const TextStyle(fontSize: 12, color: corCinza),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    conversa.ultimaMensagem,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 15, color: corCinza),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _avatar() {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        CircleAvatar(
          radius: 24,
          backgroundColor: conversa.geral ? Colors.black : corBorda,
          child: Icon(
            conversa.geral ? Icons.chat_bubble_outline : Icons.group_outlined,
            color: conversa.geral ? Colors.white : corTexto,
            size: 22,
          ),
        ),
        if (conversa.naoLidas > 0)
          Positioned(
            top: -4,
            right: -4,
            child: Container(
              constraints: const BoxConstraints(minWidth: 20),
              height: 20,
              padding: const EdgeInsets.symmetric(horizontal: 5),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: corVermelho,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                conversa.naoLidas > 99 ? '99+' : '${conversa.naoLidas}',
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
