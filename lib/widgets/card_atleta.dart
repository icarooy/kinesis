import 'package:flutter/material.dart';

import '../dados/atleta.dart';
import '../tema/cores.dart';
import 'elementos.dart';

/// Rótulo e tom de cada status de pagamento (reaproveitado nos filtros e contadores).
extension StatusPagamentoVisual on StatusPagamento {
  String get rotulo => switch (this) {
    StatusPagamento.emDia => 'Em dia',
    StatusPagamento.pendente => 'Pendente',
    StatusPagamento.atrasado => 'Atrasado',
  };

  Tom get tom => switch (this) {
    StatusPagamento.emDia => Tom.sucesso,
    StatusPagamento.pendente => Tom.aviso,
    StatusPagamento.atrasado => Tom.erro,
  };
}

/// Card da tela "Gerenciamento de Atletas".
class CardAtleta extends StatelessWidget {
  final Atleta atleta;
  final VoidCallback onEditar;
  final VoidCallback onExcluir;

  const CardAtleta({
    super.key,
    required this.atleta,
    required this.onEditar,
    required this.onExcluir,
  });

  @override
  Widget build(BuildContext context) {
    final a = atleta;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 4, 16),
      decoration: decoracaoCard(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AvatarInicial(a.nome),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(a.nome, style: estiloTitulo(18)),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        Etiqueta('${a.idade} anos'),
                        Etiqueta(a.pagamento.rotulo, tom: a.pagamento.tom),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${a.modalidade} • ${a.turma ?? 'Sem turma'}',
                      style: const TextStyle(fontSize: 14, color: corCinza),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Editar atleta',
                visualDensity: VisualDensity.compact,
                icon: const Icon(Icons.edit_outlined, size: 20, color: corTexto),
                onPressed: onEditar,
              ),
              IconButton(
                tooltip: 'Excluir atleta',
                visualDensity: VisualDensity.compact,
                icon: const Icon(Icons.delete_outline, size: 20, color: corVermelho),
                onPressed: onExcluir,
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Wrap evita o texto sobreposto que aparece no figma em telas estreitas
          Wrap(
            spacing: 16,
            runSpacing: 6,
            children: [
              IconeTexto(Icons.mail_outline, a.email),
              IconeTexto(Icons.phone_outlined, a.telefone),
            ],
          ),
        ],
      ),
    );
  }
}
