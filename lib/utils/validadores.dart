import 'package:flutter/services.dart';

/// Validações dos formulários. Retornam null quando está ok
/// (padrão do `validator` do TextFormField) ou a mensagem de erro.
class Validadores {
  Validadores._();

  static String apenasDigitos(String s) => s.replaceAll(RegExp(r'\D'), '');

  static String? obrigatorio(String? v, [String campo = 'Campo']) {
    if (v == null || v.trim().isEmpty) return '$campo é obrigatório';
    return null;
  }

  static String? nomeCompleto(String? v) {
    final erro = obrigatorio(v, 'Nome');
    if (erro != null) return erro;
    final partes = v!.trim().split(RegExp(r'\s+'));
    if (partes.length < 2) return 'Informe nome e sobrenome';
    if (!RegExp(r"^[A-Za-zÀ-ÿ' ]+$").hasMatch(v.trim())) {
      return 'Use apenas letras';
    }
    return null;
  }

  static String? email(String? v) {
    final erro = obrigatorio(v, 'E-mail');
    if (erro != null) return erro;
    final ok = RegExp(r'^[\w.+-]+@[\w-]+(\.[\w-]+)+$').hasMatch(v!.trim());
    return ok ? null : 'E-mail inválido';
  }

  // [Slide Validação] Senha forte exigida na criação de conta.
  /// Mínimo 8 caracteres, com maiúscula, minúscula, número e símbolo.
  static String? senhaForte(String? v) {
    if (v == null || v.isEmpty) return 'Senha é obrigatória';
    final faltando = <String>[];
    if (v.length < 8) faltando.add('8 caracteres');
    if (!RegExp(r'[A-Z]').hasMatch(v)) faltando.add('1 maiúscula');
    if (!RegExp(r'[a-z]').hasMatch(v)) faltando.add('1 minúscula');
    if (!RegExp(r'\d').hasMatch(v)) faltando.add('1 número');
    if (!RegExp(r'[^A-Za-z0-9]').hasMatch(v)) faltando.add('1 símbolo');
    return faltando.isEmpty ? null : 'A senha precisa de: ${faltando.join(', ')}';
  }

  /// CPF com verificação dos dois dígitos verificadores.
  static bool cpfValido(String valor) {
    final cpf = apenasDigitos(valor);
    if (cpf.length != 11) return false;
    if (RegExp(r'^(\d)\1{10}$').hasMatch(cpf)) return false; // 000.000.000-00 etc

    final d = cpf.split('').map(int.parse).toList();
    for (var pos = 9; pos <= 10; pos++) {
      var soma = 0;
      for (var i = 0; i < pos; i++) {
        soma += d[i] * (pos + 1 - i);
      }
      var dv = (soma * 10) % 11;
      if (dv == 10) dv = 0;
      if (dv != d[pos]) return false;
    }
    return true;
  }

  // [Slide Validação] CPF conferido pelo dígito verificador, não só pelo formato.
  static String? cpf(String? v) {
    final erro = obrigatorio(v, 'CPF');
    if (erro != null) return erro;
    return cpfValido(v!) ? null : 'CPF inválido';
  }

  /// RG não tem regra nacional única; aceitamos 7 a 9 dígitos
  /// (o último pode ser X, comum em SP).
  static String? rg(String? v) {
    final erro = obrigatorio(v, 'RG');
    if (erro != null) return erro;
    final limpo = v!.replaceAll(RegExp(r'[^0-9xX]'), '').toUpperCase();
    if (!RegExp(r'^\d{6,8}[\dX]$').hasMatch(limpo)) return 'RG inválido';
    if (RegExp(r'^(\d)\1+$').hasMatch(limpo)) return 'RG inválido';
    return null;
  }

  /// CNPJ com verificação dos dígitos verificadores.
  static bool cnpjValido(String valor) {
    final cnpj = apenasDigitos(valor);
    if (cnpj.length != 14) return false;
    if (RegExp(r'^(\d)\1{13}$').hasMatch(cnpj)) return false;

    final d = cnpj.split('').map(int.parse).toList();
    const pesos1 = [5, 4, 3, 2, 9, 8, 7, 6, 5, 4, 3, 2];
    const pesos2 = [6, 5, 4, 3, 2, 9, 8, 7, 6, 5, 4, 3, 2];

    int calcula(List<int> pesos) {
      var soma = 0;
      for (var i = 0; i < pesos.length; i++) {
        soma += d[i] * pesos[i];
      }
      final resto = soma % 11;
      return resto < 2 ? 0 : 11 - resto;
    }

    return calcula(pesos1) == d[12] && calcula(pesos2) == d[13];
  }

  static String? cnpj(String? v) {
    final erro = obrigatorio(v, 'CNPJ');
    if (erro != null) return erro;
    return cnpjValido(v!) ? null : 'CNPJ inválido';
  }

  static String? telefone(String? v) {
    final erro = obrigatorio(v, 'Telefone');
    if (erro != null) return erro;
    final n = apenasDigitos(v!);
    return (n.length == 10 || n.length == 11) ? null : 'Telefone inválido';
  }

  static String? cep(String? v) {
    final erro = obrigatorio(v, 'CEP');
    if (erro != null) return erro;
    return apenasDigitos(v!).length == 8 ? null : 'CEP inválido';
  }

  /// Data no formato dd/mm/aaaa, responsável precisa ser maior de idade.
  static String? dataNascimentoMaiorIdade(String? v) => dataNascimento(v, idadeMinima: 18);

  static int idade(DateTime nascimento) {
    final hoje = DateTime.now();
    var anos = hoje.year - nascimento.year;
    if (hoje.month < nascimento.month ||
        (hoje.month == nascimento.month && hoje.day < nascimento.day)) {
      anos--;
    }
    return anos;
  }

  /// Converte dd/mm/aaaa em DateTime (null se a data não existir).
  static DateTime? lerData(String v) {
    final partes = v.split('/');
    if (partes.length != 3 || partes[2].length != 4) return null;
    final dia = int.tryParse(partes[0]);
    final mes = int.tryParse(partes[1]);
    final ano = int.tryParse(partes[2]);
    if (dia == null || mes == null || ano == null) return null;
    final data = DateTime(ano, mes, dia);
    // DateTime "conserta" datas tipo 31/02, então confere se bateu
    if (data.day != dia || data.month != mes || data.year != ano) return null;
    return data;
  }

  /// Data no formato dd/mm/aaaa, opcionalmente com idade mínima.
  static String? dataNascimento(String? v, {int idadeMinima = 0}) {
    final erro = obrigatorio(v, 'Data de nascimento');
    if (erro != null) return erro;
    if (v!.length < 10) return 'Use dd/mm/aaaa';
    final data = lerData(v);
    if (data == null || data.isAfter(DateTime.now()) || data.year < 1900) {
      return 'Data inválida';
    }
    if (idade(data) < idadeMinima) {
      return idadeMinima == 18
          ? 'O responsável precisa ter 18 anos ou mais'
          : 'Idade mínima: $idadeMinima anos';
    }
    return null;
  }
}

/// Formatter simples de máscara: '#' = dígito, o resto é fixo.
/// Ex.: MascaraFormatter('###.###.###-##') para CPF.
/// [ultimoAlfa] permite 'X' na última posição (RG de SP).
class MascaraFormatter extends TextInputFormatter {
  final String mascara;
  final bool ultimoAlfa;

  MascaraFormatter(this.mascara, {this.ultimoAlfa = false});

  static final cpf = MascaraFormatter('###.###.###-##');
  static final rg = MascaraFormatter('##.###.###-#', ultimoAlfa: true);
  static final cnpj = MascaraFormatter('##.###.###/####-##');
  static final cep = MascaraFormatter('#####-###');
  static final data = MascaraFormatter('##/##/####');
  static final telefone = MascaraFormatter('(##) #####-####');

  @override
  TextEditingValue formatEditUpdate(TextEditingValue antigo, TextEditingValue novo) {
    final totalSlots = '#'.allMatches(mascara).length;
    var bruto = novo.text.toUpperCase().replaceAll(RegExp(r'[^0-9X]'), '');
    if (!ultimoAlfa) bruto = bruto.replaceAll('X', '');
    if (bruto.length > totalSlots) bruto = bruto.substring(0, totalSlots);
    // X só é aceito como último caractere
    if (ultimoAlfa) {
      final semX = bruto.replaceAll('X', '');
      bruto = bruto.endsWith('X') && semX.length == totalSlots - 1 ? '${semX}X' : semX;
    }

    final saida = StringBuffer();
    var i = 0;
    for (final c in mascara.split('')) {
      if (i >= bruto.length) break;
      if (c == '#') {
        saida.write(bruto[i++]);
      } else {
        saida.write(c);
      }
    }
    final texto = saida.toString();
    return TextEditingValue(
      text: texto,
      selection: TextSelection.collapsed(offset: texto.length),
    );
  }
}
