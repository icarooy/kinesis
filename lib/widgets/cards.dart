import 'package:flutter/material.dart';

import '../tema/cores.dart';

/// Card cinza com ícone à esquerda (usado no Perfil e reaproveitável em outras telas).
class CardPerfil extends StatelessWidget {
  final IconData icone;
  final Widget child;
  final bool alinharTopo;

  const CardPerfil({super.key, required this.icone, required this.child, this.alinharTopo = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: decoracaoCard(),
      child: Row(
        crossAxisAlignment: alinharTopo ? CrossAxisAlignment.start : CrossAxisAlignment.center,
        children: [
          Icon(icone, size: 22, color: corCinza),
          const SizedBox(width: 12),
          Expanded(child: child),
        ],
      ),
    );
  }
}

/// Conteúdo de card com rótulo pequeno em cima e valor embaixo
/// ("Data de Nascimento" / "15/03/2009"). [extra] aparece abaixo do valor.
class ValorRotulado extends StatelessWidget {
  final String rotulo;
  final String valor;
  final TextStyle? estiloValor;
  final Widget? extra;

  const ValorRotulado({
    super.key,
    required this.rotulo,
    required this.valor,
    this.estiloValor,
    this.extra,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(rotulo, style: const TextStyle(fontSize: 12, color: corCinza)),
        const SizedBox(height: 4),
        Text(valor, style: estiloValor ?? const TextStyle(fontSize: 14, color: corTexto)),
        if (extra != null) ...[const SizedBox(height: 8), extra!],
      ],
    );
  }
}

/// Mesmo visual do CardPerfil, mas clicável.
class BotaoPerfil extends StatelessWidget {
  final IconData icone;
  final String texto;
  final Color cor;
  final VoidCallback onTap;

  const BotaoPerfil({
    super.key,
    required this.icone,
    required this.texto,
    required this.onTap,
    this.cor = corTexto,
  });

  @override
  Widget build(BuildContext context) {
    // Material + Ink pro efeito do clique aparecer em cima do fundo
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(raioPadrao),
        child: Ink(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
          decoration: decoracaoCard(),
          child: Row(
            children: [
              Icon(icone, size: 22, color: cor),
              const SizedBox(width: 12),
              Flexible(
                child: Text(
                  texto,
                  style: TextStyle(fontSize: 16, color: cor),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Card clicável com ícone num quadrado preto, título e descrição
/// (tela "Criar Conta" e qualquer lista de opções parecida).
class CardOpcao extends StatelessWidget {
  final IconData icone;
  final String titulo;
  final String descricao;
  final VoidCallback onTap;

  const CardOpcao({
    super.key,
    required this.icone,
    required this.titulo,
    required this.descricao,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(raioPadrao),
        child: Ink(
          padding: const EdgeInsets.all(20),
          decoration: decoracaoCard(),
          child: Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: Colors.black,
                  borderRadius: BorderRadius.circular(raioPadrao),
                ),
                child: Icon(icone, color: Colors.white, size: 26),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(titulo, style: estiloTitulo(18)),
                    const SizedBox(height: 4),
                    Text(
                      descricao,
                      style: const TextStyle(fontSize: 14, color: corCinza, height: 1.4),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Caixa cinza de aviso, sem borda: "**Título:** texto".
class CaixaInfo extends StatelessWidget {
  final String? destaque;
  final String texto;

  const CaixaInfo({super.key, this.destaque, required this.texto});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: corFundoCard,
        borderRadius: BorderRadius.circular(raioPadrao),
      ),
      child: Text.rich(
        TextSpan(
          style: const TextStyle(fontSize: 14, color: corCinza, height: 1.5),
          children: [
            if (destaque != null)
              TextSpan(
                text: '$destaque ',
                style: const TextStyle(fontWeight: FontWeight.w600, color: corTexto),
              ),
            TextSpan(text: texto),
          ],
        ),
      ),
    );
  }
}
