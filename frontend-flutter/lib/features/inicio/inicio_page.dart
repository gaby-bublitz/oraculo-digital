import 'package:flutter/material.dart';

import '../../app/app_routes.dart';
import '../../app/app_theme.dart';
import '../../shared/widgets/app_shell.dart';
import 'inicio_contract.dart';
import 'inicio_controller.dart';

/// Tela Início / Visão geral — rota [AppRoutes.inicio].
class InicioPage extends StatefulWidget {
  const InicioPage({super.key, this.controller});

  /// Permite injetar outra implementação do contrato (ex.: nos testes).
  final InicioContract? controller;

  @override
  State<InicioPage> createState() => _InicioPageState();
}

class _InicioPageState extends State<InicioPage> {
  late final InicioContract _controller =
      widget.controller ?? InicioController();
  final _perguntaFocus = FocusNode();

  @override
  void initState() {
    super.initState();
    _controller.carregarResumo();
  }

  @override
  void dispose() {
    _perguntaFocus.dispose();
    if (widget.controller == null) _controller.dispose();
    super.dispose();
  }

  /// Abre a tela Perguntar, levando a pergunta como argumento da rota.
  void _abrirPerguntar([String? pergunta]) {
    Navigator.pushReplacementNamed(
      context,
      AppRoutes.perguntar,
      arguments: pergunta,
    );
  }

  Future<void> _enviarPergunta() async {
    final pergunta = await _controller.enviarPergunta();
    if (!mounted) return;
    if (pergunta == null) {
      _perguntaFocus.requestFocus();
      AppShell.aviso(context, 'Digite uma pergunta');
    } else {
      _abrirPerguntar(pergunta);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppShell(
      rotaAtual: AppRoutes.inicio,
      titulo: 'Visão geral',
      child: ListenableBuilder(
        listenable: _controller,
        builder: (context, _) => LayoutBuilder(
          builder: (context, constraints) =>
              _conteudo(constraints.maxWidth >= 640),
        ),
      ),
    );
  }

  Widget _conteudo(bool colunas) {
    final pergunta = _CardPergunta(
      controller: _controller,
      focusNode: _perguntaFocus,
      onEnviar: _enviarPergunta,
    );
    final resumo = _CardResumo(
      resumo: _controller.resumo,
      erro: _controller.erro,
    );

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Hero(mostrarEsfera: colunas, onPerguntar: _abrirPerguntar),
          const SizedBox(height: 14),
          if (colunas)
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 26, child: pergunta),
                  const SizedBox(width: 14),
                  Expanded(flex: 10, child: resumo),
                ],
              ),
            )
          else ...[
            pergunta,
            const SizedBox(height: 14),
            resumo,
          ],
        ],
      ),
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero({required this.mostrarEsfera, required this.onPerguntar});

  final bool mostrarEsfera;
  final VoidCallback onPerguntar;

  @override
  Widget build(BuildContext context) {
    final botao = FilledButton(
      onPressed: onPerguntar,
      style: FilledButton.styleFrom(
        backgroundColor: Colors.white,
        foregroundColor: AppColors.preto,
        minimumSize: const Size(0, 36),
        padding: const EdgeInsets.symmetric(horizontal: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
        textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
      ),
      child: const Text('Fazer uma pergunta  →'),
    );

    return Container(
      padding: const EdgeInsets.fromLTRB(32, 28, 56, 32),
      decoration: BoxDecoration(
        color: AppColors.pretoCard,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'CONHECIMENTO, SEM RUÍDO',
                  style: TextStyle(
                    color: Color(0xFFBDBDBD),
                    fontSize: 11,
                    letterSpacing: 0.4,
                  ),
                ),
                const SizedBox(height: 14),
                const Text(
                  'Pergunte.\nO Oráculo\nencontra.',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 52,
                    height: 1.3,
                  ),
                ),
                const SizedBox(height: 18),
                const Text(
                  'Respostas confiáveis, com fontes, datas e permissões respeitadas. '
                  'Todo o conhecimento da empresa em uma única conversa.',
                  style: TextStyle(
                    color: Color(0xFFBDBDBD),
                    fontSize: 13,
                    height: 1.5,
                  ),
                ),
                if (!mostrarEsfera) ...[const SizedBox(height: 18), botao],
              ],
            ),
          ),
          if (mostrarEsfera) ...[
            const SizedBox(width: 40),
            Column(
              children: [
                Container(
                  width: 200,
                  height: 200,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        Color(0xFFFFFFFF),
                        Color(0xFF8C8C8C),
                        Color(0xFF1A1A1A),
                        AppColors.pretoCard,
                      ],
                      stops: [0.0, 0.3, 0.75, 1.0],
                    ),
                  ),
                ),
                const SizedBox(height: 26),
                botao,
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _CardPergunta extends StatelessWidget {
  const _CardPergunta({
    required this.controller,
    required this.focusNode,
    required this.onEnviar,
  });

  final InicioContract controller;
  final FocusNode focusNode;
  final VoidCallback onEnviar;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'COMECE POR AQUI',
            style: TextStyle(
              color: AppColors.textoSuave,
              fontSize: 10,
              letterSpacing: 0.3,
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            'O que você precisa saber?',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 14),
          const Text(
            'Sua pergunta',
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: controller.perguntaController,
            focusNode: focusNode,
            onSubmitted: (_) => onEnviar(),
            textInputAction: TextInputAction.send,
            style: const TextStyle(fontSize: 14),
            decoration: InputDecoration(
              hintText: 'Pergunte sobre processos, projetos ou decisões...',
              hintStyle: const TextStyle(
                fontSize: 13,
                color: AppColors.textoSecundario,
              ),
              fillColor: AppColors.fundo,
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(6),
                borderSide: const BorderSide(color: AppColors.borda),
              ),
              suffixIcon: IconButton(
                tooltip: 'Enviar',
                iconSize: 16,
                icon: const Icon(Icons.arrow_forward),
                onPressed: onEnviar,
              ),
            ),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final s in controller.sugestoes)
                OutlinedButton(
                  onPressed: () {
                    controller.usarSugestao(s);
                    focusNode.requestFocus();
                  },
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                  child: Text('$s  →', style: const TextStyle(fontSize: 12)),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CardResumo extends StatelessWidget {
  const _CardResumo({required this.resumo, this.erro});
  final String? erro;

  final ResumoConhecimento? resumo;

  @override
  Widget build(BuildContext context) {
    final r = resumo;
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: AppColors.pretoCard,
        borderRadius: BorderRadius.circular(8),
      ),
      child: erro != null
          ? Text(
              'Não foi possível carregar as fontes. $erro',
              style: const TextStyle(color: Colors.white),
            )
          : r == null
          ? const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                ),
              ),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'VISÃO GERAL',
                  style: TextStyle(
                    color: Color(0xFF9A9A9A),
                    fontSize: 10,
                    letterSpacing: 0.3,
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  '${r.fontesRetornadas ?? 0}',
                  style: const TextStyle(color: Colors.white, fontSize: 28),
                ),
                const SizedBox(height: 14),
                const Text(
                  'Fontes ativas retornadas',
                  style: TextStyle(color: Color(0xFFBDBDBD), fontSize: 11),
                ),
                const SizedBox(height: 12),
                Text(
                  '${r.fontesIndexadas ?? 0} fontes indexadas',
                  style: const TextStyle(color: Colors.white, fontSize: 16),
                ),
                const SizedBox(height: 14),
                Text(
                  'Dados reais da biblioteca',
                  style: const TextStyle(
                    color: Color(0xFFBDBDBD),
                    fontSize: 11,
                  ),
                ),
              ],
            ),
    );
  }
}
