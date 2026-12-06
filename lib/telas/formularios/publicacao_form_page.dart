import 'package:flutter/material.dart';

import '../../dados/publicacao.dart';
import '../../servicos/repositorio.dart';
import '../../utils/validadores.dart';
import '../../widgets/botao_primario.dart';
import '../../widgets/campo_texto.dart';
import '../../widgets/tela_formulario.dart';
import 'salvar_formulario.dart';

/// Nova publicação / editar texto de uma publicação do feed de Atividades.
class PublicacaoFormPage extends StatefulWidget {
  final String clubeId;
  final String autor;
  final Publicacao? publicacao;

  const PublicacaoFormPage({
    super.key,
    required this.clubeId,
    required this.autor,
    this.publicacao,
  });

  @override
  State<PublicacaoFormPage> createState() => _PublicacaoFormPageState();
}

class _PublicacaoFormPageState extends State<PublicacaoFormPage>
    with SalvarFormulario<PublicacaoFormPage, Publicacao> {
  Publicacao? get p => widget.publicacao;
  late final _texto = TextEditingController(text: p?.texto);

  @override
  void dispose() {
    _texto.dispose();
    super.dispose();
  }

  @override
  Future<Publicacao> gravar(Repositorio repo) => repo.salvarPublicacao(
    widget.clubeId,
    Publicacao(
      id: p?.id ?? '',
      autor: p?.autor ?? widget.autor,
      texto: _texto.text,
      data: p?.data ?? DateTime.now(),
      imagemUrl: p?.imagemUrl,
      curtidas: p?.curtidas ?? 0,
      comentarios: p?.comentarios ?? 0,
      curtida: p?.curtida ?? false,
    ),
  );

  @override
  Widget build(BuildContext context) {
    return TelaFormulario(
      formKey: formKey,
      titulo: p == null ? 'Nova Publicação' : 'Editar Publicação',
      subtitulo: 'Todos os membros do ${widget.autor} veem em Atividades',
      children: [
        CampoTexto(
          label: 'Mensagem',
          dica: 'Escreva um aviso, resultado de jogo, lembrete...',
          icone: Icons.edit_note,
          controller: _texto,
          linhas: 6,
          acao: TextInputAction.newline,
          teclado: TextInputType.multiline,
          capitalizacao: TextCapitalization.sentences,
          validator: (v) => Validadores.obrigatorio(v, 'Mensagem'),
        ),
        const SizedBox(height: 32),
        BotaoPrimario(
          texto: p == null ? 'Publicar' : 'Salvar Alterações',
          icone: p == null ? Icons.send_outlined : Icons.save_outlined,
          carregando: salvando,
          onPressed: salvar,
        ),
      ],
    );
  }
}
