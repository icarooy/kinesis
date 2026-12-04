import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../dados/opcoes.dart';
import '../../dados/turma.dart';
import '../../servicos/repositorio.dart';
import '../../tema/cores.dart';
import '../../utils/validadores.dart';
import '../../widgets/botao_primario.dart';
import '../../widgets/campo_selecao.dart';
import '../../widgets/campo_texto.dart';
import '../../widgets/campos_extras.dart';
import '../../widgets/formulario_edicao.dart';
import '../../widgets/tela_formulario.dart';
import 'salvar_formulario.dart';

/// Nova turma / editar turma. Volta com a [Turma] salva (com id).
class TurmaFormPage extends StatefulWidget {
  final String clubeId;
  final Turma? turma;

  /// Turmas já cadastradas (pra gerar o próximo código TUR-00N).
  final List<Turma> existentes;

  const TurmaFormPage({super.key, required this.clubeId, this.turma, this.existentes = const []});

  @override
  State<TurmaFormPage> createState() => _TurmaFormPageState();
}

// [Slide Reuso] Usa o mixin SalvarFormulario: só precisa implementar gravar().
class _TurmaFormPageState extends State<TurmaFormPage> with SalvarFormulario<TurmaFormPage, Turma> {
  Turma? get t => widget.turma;
  bool get editando => t != null;

  // late final: o controller é criado no primeiro uso; ?. evita erro quando
  // a turma é nova (t == null).
  late final _nome = TextEditingController(text: t?.nome);
  late final _professor = TextEditingController(text: t?.professor);
  late final _local = TextEditingController(text: t?.local);
  late final _vitorias = TextEditingController(text: t == null ? '' : '${t!.vitorias}');

  late String? modalidade = t?.modalidade;
  late String? categoria = t?.categoria;
  late Set<int> dias = textoParaDias(t?.dias ?? '');
  late TimeOfDay? horario = _lerHora(t?.horario);

  static TimeOfDay? _lerHora(String? texto) {
    final partes = (texto ?? '').split(':');
    if (partes.length != 2) return null;
    final h = int.tryParse(partes[0]), m = int.tryParse(partes[1]);
    return h == null || m == null ? null : TimeOfDay(hour: h, minute: m);
  }

  /// TUR-001, TUR-002... (o maior número existente + 1)
  String get _proximoCodigo {
    final numeros = widget.existentes.map(
      (e) => int.tryParse(e.codigo.replaceAll(RegExp(r'\D'), '')) ?? 0,
    );
    final proximo = (numeros.isEmpty ? 0 : numeros.reduce((a, b) => a > b ? a : b)) + 1;
    return 'TUR-${proximo.toString().padLeft(3, '0')}';
  }

  // [Ciclo de vida] dispose libera os controllers do formulário.
  @override
  void dispose() {
    for (final c in [_nome, _professor, _local, _vitorias]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Future<Turma> gravar(Repositorio repo) {
    final h = horario!;
    return repo.salvarTurma(
      widget.clubeId,
      Turma(
        id: t?.id ?? '',
        codigo: t?.codigo ?? _proximoCodigo,
        nome: _nome.text,
        modalidade: modalidade!,
        categoria: categoria!,
        professor: _professor.text,
        local: _local.text,
        horario: '${h.hour.toString().padLeft(2, '0')}:${h.minute.toString().padLeft(2, '0')}',
        dias: diasParaTexto(dias),
        diasPorSemana: dias.length,
        atletas: t?.atletas ?? 0,
        vitorias: int.tryParse(_vitorias.text) ?? 0,
        presenca: t?.presenca ?? 0,
      ),
    );
  }

  static const _espaco = SizedBox(height: 16);

  @override
  Widget build(BuildContext context) {
    return TelaFormulario(
      formKey: formKey,
      titulo: editando ? 'Editar Turma' : 'Nova Turma',
      subtitulo: editando ? t!.codigo : 'Código: $_proximoCodigo',
      children: [
        CampoTexto(
          label: 'Nome da Turma',
          dica: 'Ex.: Sub-15 Masculino',
          icone: Icons.groups_outlined,
          controller: _nome,
          capitalizacao: TextCapitalization.words,
          validator: (v) => Validadores.obrigatorio(v, 'Nome da turma'),
        ),
        _espaco,
        CampoSelecao<String>(
          label: 'Modalidade',
          dica: 'Selecione a modalidade...',
          valor: modalidade,
          opcoes: opcoesCom(modalidades, modalidade),
          onChanged: (v) => setState(() => modalidade = v),
          validator: (v) => v == null ? 'Modalidade é obrigatória' : null,
        ),
        _espaco,
        CampoSelecao<String>(
          label: 'Categoria',
          dica: 'Selecione a categoria...',
          valor: categoria,
          opcoes: opcoesCom(categorias, categoria),
          onChanged: (v) => setState(() => categoria = v),
          validator: (v) => v == null ? 'Categoria é obrigatória' : null,
        ),
        _espaco,
        CampoTexto(
          label: 'Professor / Treinador',
          dica: 'Nome do responsável',
          icone: Icons.sports_outlined,
          controller: _professor,
          capitalizacao: TextCapitalization.words,
          validator: (v) => Validadores.obrigatorio(v, 'Professor'),
        ),
        const SecaoFormulario('Treinos'),
        CampoTexto(
          label: 'Local',
          dica: 'Ex.: Campo Principal',
          icone: Icons.place_outlined,
          controller: _local,
          capitalizacao: TextCapitalization.words,
          validator: (v) => Validadores.obrigatorio(v, 'Local'),
        ),
        _espaco,
        CampoHora(label: 'Horário', valor: horario, onChanged: (h) => setState(() => horario = h)),
        _espaco,
        const Text('Dias de treino', style: TextStyle(fontSize: 14, color: corCinza)),
        const SizedBox(height: 8),
        FormField<Set<int>>(
          // valida a seleção de dias junto com o resto do formulário
          validator: (_) => dias.isEmpty ? 'Escolha pelo menos um dia' : null,
          builder: (campo) => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SeletorDias(
                selecionados: dias,
                onChanged: (d) {
                  setState(() => dias = d);
                  campo.didChange(d);
                },
              ),
              if (campo.hasError)
                Padding(
                  padding: const EdgeInsets.only(top: 6, left: 12),
                  child: Text(
                    campo.errorText!,
                    style: const TextStyle(fontSize: 12, color: corVermelho),
                  ),
                ),
            ],
          ),
        ),
        const SecaoFormulario('Desempenho (opcional)'),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: CampoTexto(
                label: 'Vitórias',
                dica: '0',
                controller: _vitorias,
                teclado: TextInputType.number,
                formatadores: [FilteringTextInputFormatter.digitsOnly],
              ),
            ),
            const SizedBox(width: 12),
            // presença vem das chamadas; aqui só um lembrete do valor atual
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(top: 30),
                child: Text(
                  'Presença: ${t?.presenca ?? 0}%\ncalculada pelas chamadas',
                  style: const TextStyle(fontSize: 13, color: corCinza),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 32),
        BotaoPrimario(
          texto: editando ? 'Salvar Alterações' : 'Criar Turma',
          icone: editando ? Icons.save_outlined : Icons.add,
          carregando: salvando,
          onPressed: salvar,
        ),
      ],
    );
  }
}
