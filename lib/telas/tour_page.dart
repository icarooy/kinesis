import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../tema/cores.dart';
import '../widgets/botao_primario.dart';

/// Chave salva no aparelho quando o usuário termina/pula o tour.
const chaveTourVisto = 'tour_visto';

class _Passo {
  final IconData icone;
  final String titulo;
  final String texto;
  const _Passo(this.icone, this.titulo, this.texto);
}

const _passos = [
  _Passo(
    Icons.emoji_events_outlined,
    'Gerencie seu Clube',
    'Organize atividades, eventos e comunique-se com todos os membros '
        'de forma simples e eficiente.',
  ),
  _Passo(
    Icons.group_outlined,
    'Conecte Atletas',
    'Mantenha atletas, treinadores e responsáveis sempre conectados '
        'e informados.',
  ),
  _Passo(
    Icons.trending_up,
    'Acompanhe o Progresso de Forma Organizada',
    'Estatísticas e evolução de cada atleta em tempo real.',
  ),
];

/// Tour inicial (3 passos). Aparece só no primeiro acesso.
class TourPage extends StatefulWidget {
  const TourPage({super.key});

  @override
  State<TourPage> createState() => _TourPageState();
}

class _TourPageState extends State<TourPage> {
  final _paginas = PageController();
  int atual = 0;

  bool get _ultimo => atual == _passos.length - 1;

  // [Ciclo de vida] dispose libera o PageController quando a tela sai da árvore.
  @override
  void dispose() {
    _paginas.dispose();
    super.dispose();
  }

  // [Slide Fluxo, passo 1] Salva no SharedPreferences que o tour foi visto
  // e troca de tela com pushReplacementNamed (o tour sai da pilha).
  Future<void> _concluir() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(chaveTourVisto, true);
    if (!mounted) return;
    Navigator.pushReplacementNamed(context, '/login');
  }

  void _proximo() {
    if (_ultimo) {
      _concluir();
      return;
    }
    _paginas.nextPage(duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
          child: Column(
            children: [
              Expanded(
                child: PageView.builder(
                  controller: _paginas,
                  itemCount: _passos.length,
                  onPageChanged: (i) => setState(() => atual = i),
                  itemBuilder: (_, i) => _pagina(_passos[i]),
                ),
              ),
              _indicador(),
              const SizedBox(height: 24),
              // no último passo o figma troca a linha por um botão "Começar" largo
              if (_ultimo) ...[
                BotaoPrimario(texto: 'Começar', onPressed: _concluir),
                TextButton(
                  onPressed: _concluir,
                  style: TextButton.styleFrom(foregroundColor: corCinza),
                  child: const Text('Pular'),
                ),
              ] else
                Row(
                  children: [
                    Expanded(
                      child: TextButton(
                        onPressed: _concluir,
                        style: TextButton.styleFrom(foregroundColor: corCinza),
                        child: const Text('Pular', style: TextStyle(fontSize: 16)),
                      ),
                    ),
                    Expanded(
                      flex: 2,
                      child: BotaoPrimario(texto: 'Próximo', onPressed: _proximo),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _pagina(_Passo p) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 128,
          height: 128,
          decoration: BoxDecoration(
            color: const Color(0xFFF3F4F6),
            borderRadius: BorderRadius.circular(32),
          ),
          child: Icon(p.icone, size: 64, color: corTexto),
        ),
        const SizedBox(height: 48),
        Text(p.titulo, textAlign: TextAlign.center, style: estiloTitulo(24)),
        const SizedBox(height: 24),
        Text(
          p.texto,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 16, color: corCinza, height: 1.5),
        ),
      ],
    );
  }

  Widget _indicador() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < _passos.length; i++)
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            margin: const EdgeInsets.symmetric(horizontal: 3),
            width: i == atual ? 32 : 8,
            height: 8,
            decoration: BoxDecoration(
              color: i == atual ? Colors.black : corBorda,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
      ],
    );
  }
}
