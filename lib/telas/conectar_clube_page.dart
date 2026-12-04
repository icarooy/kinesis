import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../servicos/repositorio.dart';
import '../tema/cores.dart';
import '../widgets/botao_primario.dart';
import 'app_shell.dart';
import 'escanear_page.dart';

/// "Conectar ao Clube": admin ou atleta digita o código de 6 dígitos
/// que o clube compartilha (aparece na Home e no Perfil do clube).
class ConectarClubePage extends StatefulWidget {
  final TipoUsuario tipo;

  const ConectarClubePage({super.key, required this.tipo});

  @override
  State<ConectarClubePage> createState() => _ConectarClubePageState();
}

class _ConectarClubePageState extends State<ConectarClubePage> {
  static const tamanhoCodigo = 6;
  final _codigo = TextEditingController();
  bool conectando = false;
  String? erro;

  @override
  void dispose() {
    _codigo.dispose();
    super.dispose();
  }

  bool get _completo => _codigo.text.length == tamanhoCodigo;

  /// Lê o QR do clube, preenche o código e já conecta.
  Future<void> _escanear() async {
    // [Slide Escopo / Navegação] Abre a câmera (EscanearPage) e espera o
    // resultado: o pop devolve o código lido no QR.
    final lido = await Navigator.push<String>(
      context,
      MaterialPageRoute(builder: (_) => const EscanearPage()),
    );
    if (lido == null || !mounted) return;
    setState(() => _codigo.text = lido);
    await _conectar();
  }

  Future<void> _conectar() async {
    FocusScope.of(context).unfocus();
    setState(() {
      conectando = true;
      erro = null;
    });
    try {
      // [Slide Fluxo, passo 4 · Firebase] Vincula o usuário ao clube pelo código de 6 dígitos.
      await Repositorio.de(context).conectarAoClube(_codigo.text);
    } on ErroApp catch (e) {
      if (mounted) {
        setState(() {
          conectando = false;
          erro = e.mensagem;
        });
      }
      return;
    }
    if (!mounted) return;
    setState(() => conectando = false);

    Navigator.pushNamedAndRemoveUntil(
      context,
      widget.tipo == TipoUsuario.clube ? '/clube' : '/aluno',
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        automaticallyImplyLeading: false,
        actions: [
          // conta já criada: a saída é trocar de conta, não voltar pro formulário
          TextButton(
            onPressed: () async {
              await Repositorio.de(context).sair();
              if (context.mounted) {
                Navigator.pushNamedAndRemoveUntil(context, '/login', (_) => false);
              }
            },
            style: TextButton.styleFrom(foregroundColor: corCinza),
            child: const Text('Sair'),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
          child: Column(
            children: [
              Container(
                width: 128,
                height: 128,
                decoration: const BoxDecoration(color: Color(0xFFF3F4F6), shape: BoxShape.circle),
                child: const Icon(Icons.key_outlined, size: 56, color: corTexto),
              ),
              const SizedBox(height: 32),
              Text('Conectar ao Clube', textAlign: TextAlign.center, style: estiloTitulo(28)),
              const SizedBox(height: 12),
              const Text(
                'Insira o código de 6 dígitos fornecido pelo seu clube',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 15, color: corCinza, height: 1.5),
              ),
              const SizedBox(height: 40),
              TextField(
                controller: _codigo,
                autofocus: true,
                keyboardType: TextInputType.number,
                textAlign: TextAlign.center,
                textInputAction: TextInputAction.done,
                autofillHints: const [AutofillHints.oneTimeCode],
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(tamanhoCodigo),
                ],
                onChanged: (_) => setState(() => erro = null),
                onSubmitted: (_) => _completo ? _conectar() : null,
                style: estiloTitulo(32).copyWith(letterSpacing: 16, color: corTexto),
                decoration: InputDecoration(
                  hintText: '000000',
                  hintStyle: estiloTitulo(32).copyWith(letterSpacing: 16, color: corBorda),
                  errorText: erro,
                  filled: true,
                  fillColor: corFundoCard,
                  counterText: '',
                  contentPadding: const EdgeInsets.symmetric(vertical: 22),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(raioPadrao),
                    borderSide: const BorderSide(color: corBorda),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(raioPadrao),
                    borderSide: const BorderSide(color: corTexto),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              BotaoPrimario(
                texto: 'Conectar',
                carregando: conectando,
                onPressed: _completo ? _conectar : null,
              ),
              const SizedBox(height: 32),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Tom.aviso.fundo,
                  borderRadius: BorderRadius.circular(raioPadrao),
                  border: Border.all(color: Tom.aviso.borda),
                ),
                child: Text.rich(
                  TextSpan(
                    style: TextStyle(fontSize: 14, color: Tom.aviso.texto, height: 1.5),
                    children: const [
                      TextSpan(
                        text: 'Onde encontrar o código?\n',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      TextSpan(
                        text:
                            'Peça ao administrador do clube para compartilhar o código de acesso.',
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              TextButton.icon(
                onPressed: _escanear,
                style: TextButton.styleFrom(foregroundColor: corCinza),
                icon: const Icon(Icons.qr_code_scanner),
                label: const Text('Escanear QR Code', style: TextStyle(fontSize: 16)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
