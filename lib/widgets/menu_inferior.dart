import 'package:flutter/material.dart';

import '../tema/cores.dart';

/// Todas as abas possíveis do app. Cada perfil escolhe as suas (e a ordem)
/// em [abasClube]/[abasAtleta]; as telas navegam pelo enum, não por índice.
enum Aba {
  inicio(Icons.home_outlined, 'Início'),
  atividades(Icons.show_chart, 'Atividades'),
  // "Minha Turma" não cabe com 6 abas em 360-390px (o figma do aluno tem 497px)
  minhaTurma(Icons.group_outlined, 'Turma'),
  calendario(Icons.calendar_today_outlined, 'Calendário'),
  chat(Icons.chat_bubble_outline, 'Chat'),
  ranking(Icons.emoji_events_outlined, 'Ranking'),
  perfil(Icons.person_outline, 'Perfil');

  final IconData icone;
  final String rotulo;
  const Aba(this.icone, this.rotulo);
}

/// Abas do clube/admin.
const abasClube = [Aba.inicio, Aba.atividades, Aba.calendario, Aba.chat, Aba.ranking, Aba.perfil];

/// Abas do atleta/aluno.
const abasAtleta = [
  Aba.inicio,
  Aba.atividades,
  Aba.minhaTurma,
  Aba.calendario,
  Aba.chat,
  Aba.perfil,
];

/// Barra de navegação inferior das telas internas do app.
class MenuInferior extends StatelessWidget {
  final List<Aba> abas;
  final Aba atual;
  final ValueChanged<Aba> onTap;

  const MenuInferior({super.key, required this.abas, required this.atual, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: corBorda)),
      ),
      child: BottomNavigationBar(
        currentIndex: abas.indexOf(atual),
        onTap: (i) => onTap(abas[i]),
        type: BottomNavigationBarType.fixed, // com mais de 3 itens precisa disso
        backgroundColor: Colors.white,
        elevation: 0,
        selectedItemColor: corTexto,
        unselectedItemColor: corCinzaClaro,
        selectedFontSize: 11,
        unselectedFontSize: 11,
        selectedLabelStyle: const TextStyle(fontWeight: FontWeight.w600),
        unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.w500),
        items: [
          for (final a in abas) BottomNavigationBarItem(icon: Icon(a.icone), label: a.rotulo),
        ],
      ),
    );
  }
}
