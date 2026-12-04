import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../tema/cores.dart';
import '../utils/formatos.dart';
import 'campo_texto.dart';

/// Tema preto/branco dos seletores de data e hora (igual ao resto do app).
Widget _temaSeletor(BuildContext context, Widget? child) => Theme(
  data: Theme.of(context).copyWith(
    colorScheme: Theme.of(context).colorScheme
        .copyWith(primary: Colors.black, onPrimary: Colors.white),
  ),
  child: child!,
);

/// Campo de data no visual do CampoTexto: toca e abre o calendário.
class CampoData extends StatefulWidget {
  final String label;
  final DateTime? valor;
  final ValueChanged<DateTime> onChanged;
  final DateTime? primeira;
  final DateTime? ultima;
  final bool obrigatorio;

  const CampoData({
    super.key,
    required this.label,
    required this.valor,
    required this.onChanged,
    this.primeira,
    this.ultima,
    this.obrigatorio = true,
  });

  @override
  State<CampoData> createState() => _CampoDataState();
}

class _CampoDataState extends State<CampoData> {
  late final _texto = TextEditingController(text: _formatar(widget.valor));

  static String _formatar(DateTime? d) => d == null
      ? ''
      : '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

  // [Ciclo de vida] didUpdateWidget: o pai mudou o valor, então o texto
  // do campo é atualizado.
  @override
  void didUpdateWidget(CampoData antigo) {
    super.didUpdateWidget(antigo);
    if (antigo.valor != widget.valor) _texto.text = _formatar(widget.valor);
  }

  @override
  void dispose() {
    _texto.dispose();
    super.dispose();
  }

  Future<void> _escolher() async {
    final hoje = DateTime.now();
    final d = await showDatePicker(
      context: context,
      initialDate: widget.valor ?? hoje,
      firstDate: widget.primeira ?? DateTime(hoje.year - 100),
      lastDate: widget.ultima ?? DateTime(hoje.year + 5),
      builder: _temaSeletor,
    );
    if (d != null) widget.onChanged(d);
  }

  @override
  Widget build(BuildContext context) {
    return CampoTexto(
      label: widget.label,
      dica: 'Escolha a data',
      icone: Icons.calendar_today_outlined,
      iconeFinal: Icons.keyboard_arrow_down,
      controller: _texto,
      onTap: _escolher,
      validator: (_) =>
          widget.obrigatorio && widget.valor == null ? '${widget.label} é obrigatória' : null,
    );
  }
}

/// Campo de horário ("18:00").
class CampoHora extends StatefulWidget {
  final String label;
  final TimeOfDay? valor;
  final ValueChanged<TimeOfDay> onChanged;

  const CampoHora({super.key, required this.label, required this.valor, required this.onChanged});

  @override
  State<CampoHora> createState() => _CampoHoraState();
}

class _CampoHoraState extends State<CampoHora> {
  late final _texto = TextEditingController(text: _formatar(widget.valor));

  static String _formatar(TimeOfDay? h) => h == null
      ? ''
      : '${h.hour.toString().padLeft(2, '0')}:${h.minute.toString().padLeft(2, '0')}';

  @override
  void didUpdateWidget(CampoHora antigo) {
    super.didUpdateWidget(antigo);
    if (antigo.valor != widget.valor) _texto.text = _formatar(widget.valor);
  }

  @override
  void dispose() {
    _texto.dispose();
    super.dispose();
  }

  Future<void> _escolher() async {
    final h = await showTimePicker(
      context: context,
      initialTime: widget.valor ?? const TimeOfDay(hour: 18, minute: 0),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
        child: _temaSeletor(context, child),
      ),
    );
    if (h != null) widget.onChanged(h);
  }

  @override
  Widget build(BuildContext context) {
    return CampoTexto(
      label: widget.label,
      dica: '00:00',
      icone: Icons.schedule,
      iconeFinal: Icons.keyboard_arrow_down,
      controller: _texto,
      onTap: _escolher,
      validator: (_) => widget.valor == null ? '${widget.label} é obrigatório' : null,
    );
  }
}

/// "Seg Ter Qua..." em pílulas; selecionados ficam pretos (mesmo visual do seletor do login).
class SeletorDias extends StatelessWidget {
  /// Índices 0 = domingo ... 6 = sábado.
  final Set<int> selecionados;
  final ValueChanged<Set<int>> onChanged;

  const SeletorDias({super.key, required this.selecionados, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (var i = 0; i < 7; i++)
          FilterChip(
            label: Text(nomesDiasCurtos[i]),
            selected: selecionados.contains(i),
            showCheckmark: false,
            selectedColor: Colors.black,
            backgroundColor: corFundoCard,
            side: BorderSide(color: selecionados.contains(i) ? Colors.black : corBorda),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            labelStyle: TextStyle(
              color: selecionados.contains(i) ? Colors.white : corCinza,
              fontWeight: FontWeight.w500,
            ),
            onSelected: (marcado) {
              final novo = {...selecionados};
              marcado ? novo.add(i) : novo.remove(i);
              onChanged(novo);
            },
          ),
      ],
    );
  }
}

/// Dias selecionados -> "Ter/Qui" (o formato salvo na turma).
String diasParaTexto(Set<int> dias) =>
    (dias.toList()..sort()).map((i) => nomesDiasCurtos[i]).join('/');

/// "Ter/Qui" -> {2, 4}
Set<int> textoParaDias(String texto) => {
  for (final parte in texto.split('/'))
    if (nomesDiasCurtos.contains(parte.trim())) nomesDiasCurtos.indexOf(parte.trim()),
};

/// Digita centavos e mostra "1.500,00" (como app de banco).
class MoedaFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue antigo, TextEditingValue novo) {
    final digitos = novo.text.replaceAll(RegExp(r'\D'), '');
    if (digitos.length > 10) return antigo; // até R$ 99.999.999,99
    if (digitos.isEmpty) return const TextEditingValue();
    final texto = moeda(int.parse(digitos) / 100).replaceFirst('R\$ ', '');
    return TextEditingValue(
      text: texto,
      selection: TextSelection.collapsed(offset: texto.length),
    );
  }

  /// "1.500,50" -> 1500.5
  static double? ler(String texto) {
    final digitos = texto.replaceAll(RegExp(r'\D'), '');
    return digitos.isEmpty ? null : int.parse(digitos) / 100;
  }
}
