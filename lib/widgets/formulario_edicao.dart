import 'package:flutter/material.dart';

import '../tema/cores.dart';
import 'cabecalho_voltar.dart';
import 'elementos.dart';

/// Esqueleto das telas "Editar Perfil" (clube e aluno): voltar + título,
/// avatar com câmera, seções de campos e os botões Cancelar / Salvar.
/// "Salvar" só habilita quando algum campo mudou ([alterado]).
class FormularioEdicao extends StatelessWidget {
  final GlobalKey<FormState> formKey;
  final String titulo;
  final String nome;
  final String dicaFoto;
  final bool avatarQuadrado;
  final bool alterado;
  final bool salvando;
  final VoidCallback onSalvar;
  final VoidCallback onTrocarFoto;
  final List<Widget> children;

  const FormularioEdicao({
    super.key,
    required this.formKey,
    required this.titulo,
    required this.nome,
    required this.dicaFoto,
    required this.alterado,
    required this.salvando,
    required this.onSalvar,
    required this.onTrocarFoto,
    required this.children,
    this.avatarQuadrado = false,
  });

  @override
  Widget build(BuildContext context) {
    return PopScope(
      // evita perder alterações sem querer no botão voltar do Android
      canPop: !alterado,
      onPopInvokedWithResult: (saiu, _) async {
        if (saiu) return;
        final descartar = await _confirmarDescarte(context);
        if (descartar && context.mounted) Navigator.pop(context);
      },
      child: Scaffold(
        body: SafeArea(
          child: Form(
            key: formKey,
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CabecalhoVoltar(titulo: titulo),
                        const SizedBox(height: 24),
                        Center(
                          child: Stack(
                            children: [
                              AvatarInicial(nome, tamanho: 96, quadrado: avatarQuadrado),
                              Positioned(
                                right: 0,
                                bottom: 0,
                                child: IconButton.filled(
                                  tooltip: 'Alterar foto',
                                  onPressed: onTrocarFoto,
                                  style: IconButton.styleFrom(
                                    backgroundColor: Colors.black,
                                    side: const BorderSide(color: Colors.white, width: 2),
                                  ),
                                  icon: const Icon(Icons.photo_camera_outlined, size: 18),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        Center(
                          child: Text(
                            dicaFoto,
                            style: const TextStyle(fontSize: 14, color: corCinza),
                          ),
                        ),
                        ...children,
                      ],
                    ),
                  ),
                ),
                // botões fixos embaixo, sempre visíveis
                Container(
                  padding: const EdgeInsets.fromLTRB(24, 12, 24, 16),
                  decoration: const BoxDecoration(
                    border: Border(top: BorderSide(color: corBorda)),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => Navigator.maybePop(context),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: corTexto,
                            minimumSize: const Size(0, 56),
                            side: const BorderSide(color: corBorda),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(raioPadrao),
                            ),
                          ),
                          child: const Text('Cancelar'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: alterado && !salvando ? onSalvar : null,
                          style: FilledButton.styleFrom(
                            backgroundColor: Colors.black,
                            disabledBackgroundColor: corBorda,
                            minimumSize: const Size(0, 56),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(raioPadrao),
                            ),
                          ),
                          icon: salvando
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Icon(Icons.save_outlined, size: 18),
                          label: const Text('Salvar'),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<bool> _confirmarDescarte(BuildContext context) async {
    final r = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        title: const Text('Descartar alterações?'),
        content: const Text('As mudanças que você fez não foram salvas.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            style: TextButton.styleFrom(foregroundColor: corCinza),
            child: const Text('Continuar editando'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: corVermelho),
            child: const Text('Descartar'),
          ),
        ],
      ),
    );
    return r ?? false;
  }
}

/// Título de seção dentro do formulário ("Informações Básicas").
class SecaoFormulario extends StatelessWidget {
  final String titulo;
  const SecaoFormulario(this.titulo, {super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 32, bottom: 16),
      child: Text(titulo, style: estiloTitulo(18)),
    );
  }
}

// [Slide Reuso] Outro mixin reutilizável: cria os controllers, detecta
// alteração (habilita o Salvar) e faz o dispose de todos.
/// Cria os controllers com os valores atuais, avisa quando algum muda
/// (pra habilitar o "Salvar") e faz o dispose de todos.
mixin ControleEdicao<T extends StatefulWidget> on State<T> {
  final _iniciais = <TextEditingController, String>{};

  TextEditingController campo(String valorInicial) {
    final c = TextEditingController(text: valorInicial)..addListener(_aoMudar);
    _iniciais[c] = valorInicial;
    return c;
  }

  bool get alterado => _iniciais.entries.any((e) => e.key.text != e.value);

  /// Chamar depois de salvar: o valor atual vira o novo "original".
  void marcarSalvo() {
    for (final c in _iniciais.keys) {
      _iniciais[c] = c.text;
    }
    setState(() {});
  }

  bool _estavaAlterado = false;
  void _aoMudar() {
    // só reconstrói quando o estado do botão muda, não a cada tecla
    if (alterado != _estavaAlterado) setState(() => _estavaAlterado = alterado);
  }

  @override
  void dispose() {
    for (final c in _iniciais.keys) {
      c.dispose();
    }
    super.dispose();
  }
}
