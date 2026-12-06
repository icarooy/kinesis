import 'package:flutter_test/flutter_test.dart';
import 'package:kinesis/dados/atleta.dart';
import 'package:kinesis/dados/chamada.dart';
import 'package:kinesis/dados/cobranca.dart';
import 'package:kinesis/dados/perfil.dart';

void main() {
  final hoje = DateTime(2026, 12, 3);

  group('status de pagamento pelas cobranças', () {
    Cobranca c(String atleta, int diasParaVencer, {bool pago = false}) => Cobranca(
      titulo: 'Mensalidade',
      descricao: '',
      valor: 100,
      vencimento: hoje.add(Duration(days: diasParaVencer)),
      pagoEm: pago ? hoje : null,
      atletaId: atleta,
    );

    test('sem cobrança individual: mantém o status salvo (null)', () {
      expect(statusPorCobrancas('a', [c('b', 5)], hoje: hoje), isNull);
    });
    test('tudo pago: em dia', () {
      expect(statusPorCobrancas('a', [c('a', -10, pago: true)], hoje: hoje), StatusPagamento.emDia);
    });
    test('em aberto e ainda no prazo: pendente', () {
      expect(statusPorCobrancas('a', [c('a', 5)], hoje: hoje), StatusPagamento.pendente);
    });
    test('vencida e não paga: atrasado (mesmo com outra em dia)', () {
      expect(
        statusPorCobrancas('a', [c('a', 5), c('a', -1)], hoje: hoje),
        StatusPagamento.atrasado,
      );
    });
    test('vence hoje ainda não é atraso', () {
      expect(statusPorCobrancas('a', [c('a', 0)], hoje: hoje), StatusPagamento.pendente);
    });
  });

  group('frequência pelas chamadas', () {
    Chamada ch(String turma, Set<String> chamados, Set<String> presentes) => Chamada(
      eventoId: '${chamados.length}${presentes.length}$turma',
      turmaId: turma,
      data: hoje,
      chamados: chamados,
      presentes: presentes,
    );

    final chamadas = [
      ch('t1', {'a', 'b'}, {'a', 'b'}),
      ch('t1', {'a', 'b'}, {'a'}),
      ch('t1', {'a', 'b', 'c'}, {'c'}),
    ];

    test('conta só as chamadas em que o atleta estava na lista', () {
      expect(frequenciaDe('a', chamadas), 67); // 2 de 3
      expect(frequenciaDe('c', chamadas), 100); // 1 de 1
      expect(frequenciaDe('z', chamadas), isNull); // nunca foi chamado
    });

    test('presença da turma é a média das chamadas', () {
      // (2/2 + 1/2 + 1/3) / 3 = 61%
      expect(presencaDaTurma('t1', chamadas), 61);
      expect(presencaDaTurma('t2', chamadas), isNull);
    });

    test('chamáveis: a turma do evento, ou todos com turma', () {
      const atletas = [
        Atleta(
          id: '1',
          nome: 'B',
          idade: 10,
          modalidade: '',
          email: '',
          telefone: '',
          turmaId: 't1',
        ),
        Atleta(
          id: '2',
          nome: 'A',
          idade: 10,
          modalidade: '',
          email: '',
          telefone: '',
          turmaId: 't2',
        ),
        Atleta(id: '3', nome: 'C', idade: 10, modalidade: '', email: '', telefone: ''),
      ];
      expect(chamaveis('t1', atletas).map((a) => a.id), ['1']);
      expect(chamaveis(null, atletas).map((a) => a.nome), ['A', 'B']); // sem turma fica de fora
    });
  });

  test('perfil antigo sem atletaId usa a ficha de id = uid', () {
    const antigo = Perfil(uid: 'u1', nome: 'X', email: 'x@x.com', papel: Papel.atleta);
    const novo = Perfil(
      uid: 'u1',
      nome: 'X',
      email: 'x@x.com',
      papel: Papel.atleta,
      atletaId: 'f9',
    );
    expect(antigo.fichaId, 'u1');
    expect(novo.fichaId, 'f9');
  });
}
