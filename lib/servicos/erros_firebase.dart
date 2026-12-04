import 'package:firebase_auth/firebase_auth.dart';

import 'repositorio.dart';

// [Slide Validação / Firebase] Converte os códigos de erro do Firebase
// (ex.: invalid-credential, network-request-failed) em mensagens para o usuário.
// Usa switch como expressão (Dart 3).
/// Converte erros do Firebase em mensagens em português para o usuário.
ErroApp traduzirErro(Object erro) {
  if (erro is ErroApp) return erro;
  if (erro is FirebaseAuthException) {
    return ErroApp(switch (erro.code) {
      'invalid-email' => 'E-mail inválido.',
      'user-disabled' => 'Esta conta foi desativada.',
      'user-not-found' || 'wrong-password' || 'invalid-credential' => 'E-mail ou senha incorretos.',
      'email-already-in-use' => 'Já existe uma conta com este e-mail.',
      'weak-password' => 'Senha muito fraca.',
      'too-many-requests' => 'Muitas tentativas. Aguarde um pouco e tente de novo.',
      'network-request-failed' => 'Sem conexão com a internet.',
      'operation-not-allowed' => 'Login por e-mail/senha não está ativado no Firebase.',
      _ => 'Não foi possível entrar (${erro.code}).',
    });
  }
  if (erro is FirebaseException) {
    return ErroApp(switch (erro.code) {
      'permission-denied' => 'Você não tem permissão para fazer isso.',
      'unavailable' => 'Sem conexão com o servidor. Tente de novo.',
      'not-found' => 'Registro não encontrado.',
      _ => 'Erro ao acessar os dados (${erro.code}).',
    });
  }
  return const ErroApp('Algo deu errado. Tente de novo.');
}
