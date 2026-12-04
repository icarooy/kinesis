import 'package:flutter/material.dart';

import '../dados/publicacao.dart';
import '../tema/cores.dart';
import '../utils/datas.dart';
import 'elementos.dart';

/// Post do feed de Atividades. [onMenu] só aparece pra quem pode editar (clube).
class CardPublicacao extends StatelessWidget {
  final Publicacao publicacao;
  final VoidCallback onCurtir;
  final VoidCallback onComentar;
  final VoidCallback? onMenu;

  const CardPublicacao({
    super.key,
    required this.publicacao,
    required this.onCurtir,
    required this.onComentar,
    this.onMenu,
  });

  @override
  Widget build(BuildContext context) {
    final p = publicacao;
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(raioPadrao),
        border: Border.all(color: corBorda),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 4, 12),
            child: Row(
              children: [
                AvatarInicial(p.autor, tamanho: 40, escuro: false),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        p.autor,
                        style: const TextStyle(fontWeight: FontWeight.w600, color: corTexto),
                      ),
                      Text(
                        tempoRelativo(p.data),
                        style: const TextStyle(fontSize: 12, color: corCinza),
                      ),
                    ],
                  ),
                ),
                if (onMenu != null)
                  IconButton(
                    tooltip: 'Opções',
                    icon: const Icon(Icons.more_vert, color: corTexto),
                    onPressed: onMenu,
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: Text(p.texto, style: const TextStyle(fontSize: 15, height: 1.5)),
          ),
          if (p.imagemUrl != null)
            AspectRatio(
              aspectRatio: 1,
              child: Image.network(
                p.imagemUrl!,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => Container(
                  color: corFundoCard,
                  child: const Icon(Icons.image_not_supported_outlined, color: corCinzaClaro),
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
            child: Row(
              children: [
                _acao(
                  p.curtida ? Icons.favorite : Icons.favorite_border,
                  p.curtidas,
                  p.curtida ? corVermelho : corTexto,
                  p.curtida ? 'Descurtir' : 'Curtir',
                  onCurtir,
                ),
                _acao(Icons.chat_bubble_outline, p.comentarios, corTexto, 'Comentar', onComentar),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _acao(IconData icone, int total, Color cor, String dica, VoidCallback onTap) {
    return TextButton.icon(
      onPressed: onTap,
      style: TextButton.styleFrom(foregroundColor: cor),
      icon: Icon(icone, size: 22, semanticLabel: dica),
      label: Text('$total', style: const TextStyle(color: corTexto)),
    );
  }
}
