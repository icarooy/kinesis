import 'package:flutter_test/flutter_test.dart';
import 'package:kinesis/utils/datas.dart';
import 'package:kinesis/utils/validadores.dart';

String mascara(MascaraFormatter f, String texto) =>
    f.formatEditUpdate(TextEditingValue.empty, TextEditingValue(text: texto)).text;

void main() {
  test('CPF', () {
    expect(Validadores.cpfValido('529.982.247-25'), isTrue);
    expect(Validadores.cpfValido('529.982.247-24'), isFalse);
    expect(Validadores.cpfValido('111.111.111-11'), isFalse);
  });

  test('CNPJ', () {
    expect(Validadores.cnpjValido('11.222.333/0001-81'), isTrue);
    expect(Validadores.cnpjValido('11.222.333/0001-80'), isFalse);
  });

  test('RG', () {
    expect(Validadores.rg('12.345.678-X'), isNull);
    expect(Validadores.rg('12.345'), isNotNull);
  });

  test('senha forte', () {
    expect(Validadores.senhaForte('Abcdef1!'), isNull);
    expect(Validadores.senhaForte('abcdefgh'), isNotNull);
  });

  test('maior de idade', () {
    expect(Validadores.dataNascimentoMaiorIdade('01/01/1990'), isNull);
    expect(Validadores.dataNascimentoMaiorIdade('31/02/1990'), 'Data inválida');
    final ano = DateTime.now().year - 10;
    expect(Validadores.dataNascimentoMaiorIdade('01/01/$ano'), isNotNull);
  });

  test('data de nascimento sem idade mínima (atleta)', () {
    final ano = DateTime.now().year - 10;
    expect(Validadores.dataNascimento('01/01/$ano'), isNull);
    expect(Validadores.dataNascimento('01/01/3000'), 'Data inválida');
    expect(Validadores.dataNascimento('01/01'), 'Use dd/mm/aaaa');
  });

  test('máscaras', () {
    expect(mascara(MascaraFormatter.cpf, '52998224725'), '529.982.247-25');
    expect(mascara(MascaraFormatter.rg, '12345678x'), '12.345.678-X');
    expect(mascara(MascaraFormatter.rg, '1x2'), '12');
    expect(mascara(MascaraFormatter.cnpj, '11222333000181'), '11.222.333/0001-81');
  });

  test('tempo relativo', () {
    final agora = DateTime(2026, 1, 1, 12);
    String t(Duration d) => tempoRelativo(agora.subtract(d), agora: agora);
    expect(t(const Duration(seconds: 10)), 'agora mesmo');
    expect(t(const Duration(minutes: 38)), 'há 38 minutos');
    expect(t(const Duration(hours: 2)), 'há cerca de 2 horas');
    expect(t(const Duration(hours: 1)), 'há cerca de 1 hora');
    expect(t(const Duration(days: 3)), 'há 3 dias');
  });
}
