import 'package:flutter/material.dart';

import '../../servicos/repositorio.dart';
import '../../utils/avisos.dart';

// [Slide Reuso] Mixin com `on State`: o código de salvar (validar, carregando,
// gravar, voltar com o resultado) é escrito uma vez e reaproveitado em todos os
// formulários com `with SalvarFormulario`.
/// Comportamento comum dos formulários de cadastro (turma, atleta, cobrança...):
/// valida, mostra o carregando, grava pelo repositório e volta com o resultado.
/// Cada tela só implementa [gravar].
mixin SalvarFormulario<W extends StatefulWidget, R> on State<W> {
  final formKey = GlobalKey<FormState>();
  bool salvando = false;

  Future<R> gravar(Repositorio repo);

  Future<void> salvar() async {
    FocusScope.of(context).unfocus();
    // [Slide Validação] Só grava se todos os validators do Form passarem.
    if (!formKey.currentState!.validate()) {
      mostrarAviso(context, 'Confira os campos destacados em vermelho.');
      return;
    }
    setState(() => salvando = true);
    try {
      final resultado = await gravar(Repositorio.de(context));
      // [Slide Navegação] Volta para a lista devolvendo o item salvo.
      if (mounted) Navigator.pop(context, resultado);
    } on ErroApp catch (e) {
      if (mounted) mostrarAviso(context, e.mensagem);
    } finally {
      if (mounted) setState(() => salvando = false);
    }
  }
}
