import 'package:flutter/material.dart';

import '../dados/cobranca.dart';
import '../tema/cores.dart';
import '../utils/formatos.dart';
import 'elementos.dart';

/// Card de cobrança (Pagamentos do clube e do aluno).
class CardCobranca extends StatelessWidget {
  final Cobranca cobranca;
  final VoidCallback? onTap;

  /// Nome de quem foi cobrado (visão do clube).
  final String? para;

  const CardCobranca({super.key, required this.cobranca, this.onTap, this.para});

  @override
  Widget build(BuildContext context) {
    final c = cobranca;
    final pago = c.status == StatusCobranca.pago;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(raioPadrao),
        child: Ink(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(raioPadrao),
            border: Border.all(color: corBorda),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: Text(c.titulo, style: estiloTitulo(18))),
                  const SizedBox(width: 8),
                  pago
                      ? const Etiqueta('Pago', tom: Tom.sucesso, icone: Icons.check_circle_outline)
                      : const Etiqueta('Pendente', tom: Tom.aviso, icone: Icons.schedule),
                ],
              ),
              const SizedBox(height: 4),
              if (para != null) ...[
                IconeTexto(Icons.person_outline, para!),
                const SizedBox(height: 4),
              ],
              Text(c.descricao, style: const TextStyle(fontSize: 14, color: corCinza)),
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        IconeTexto(
                          Icons.calendar_today_outlined,
                          'Vencimento: ${dataLonga(c.vencimento)}',
                          maxLinhas: 2,
                        ),
                        if (pago) ...[
                          const SizedBox(height: 6),
                          IconeTexto(
                            Icons.check_circle_outline,
                            'Pago em: ${dataLonga(c.pagoEm!)}',
                            maxLinhas: 2,
                          ),
                          if (c.formaPagamento != null) ...[
                            const SizedBox(height: 6),
                            IconeTexto(Icons.credit_card, c.formaPagamento!),
                          ],
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(moeda(c.valor), style: estiloTitulo(20)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
