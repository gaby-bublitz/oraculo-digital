import 'package:flutter/material.dart';

import '../../app/app_routes.dart';
import '../../shared/widgets/app_shell.dart';
import '../../shared/widgets/cabecalho_pagina.dart';
import 'perguntar_contract.dart';
import 'perguntar_controller.dart';
import 'widgets/cards_resposta.dart';

/// Tela Perguntar ao Oráculo — rota [AppRoutes.perguntar].
///
/// Aceita como argumento da rota a pergunta (`String`) a fazer ao abrir.
class PerguntarPage extends StatefulWidget {
  const PerguntarPage({super.key, this.controller});

  /// Permite injetar outra implementação do contrato (ex.: nos testes).
  final PerguntarContract? controller;

  @override
  State<PerguntarPage> createState() => _PerguntarPageState();
}

class _PerguntarPageState extends State<PerguntarPage> {
  late final PerguntarContract _controller =
      widget.controller ?? PerguntarController();
  final _scroll = ScrollController();
  final _mensagemFocus = FocusNode();
  bool _iniciado = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_iniciado) return;
    _iniciado = true;
    final argumento = ModalRoute.of(context)?.settings.arguments;
    _controller.iniciar(
      perguntaInicial: argumento is String ? argumento : null,
    );
  }

  @override
  void dispose() {
    _scroll.dispose();
    _mensagemFocus.dispose();
    if (widget.controller == null) _controller.dispose();
    super.dispose();
  }

  void _rolarParaFim() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scroll.hasClients) return;
      _scroll.animateTo(
        _scroll.position.maxScrollExtent,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    });
  }

  Future<void> _enviar() async {
    final envio = _controller.enviarMensagem();
    _rolarParaFim();
    await envio;
    if (mounted) _rolarParaFim();
  }

  // ---------- Ações dos cards de resposta ----------

  void _outraPergunta() {
    _controller.novaPergunta();
    _mensagemFocus.requestFocus();
  }

  Future<void> _solicitarRevisao(
    TrocaConversa troca,
    RespostaDivergente resposta,
  ) async {
    await _controller.solicitarRevisao(troca.id);
    if (!mounted) return;
    AppShell.aviso(
      context,
      'Revisão solicitada à ${resposta.responsavelRevisao}',
    );
  }

  void _usarSugestao(TrocaConversa troca, SugestaoResposta sugestao) {
    switch (sugestao) {
      case SugestaoResposta.reformular:
        _controller.reformular(troca.id);
        _mensagemFocus.requestFocus();
      case SugestaoResposta.consultarFontes:
        Navigator.pushReplacementNamed(context, AppRoutes.fontes);
      case SugestaoResposta.pedirAjuda:
        Navigator.pushReplacementNamed(context, AppRoutes.equipe);
    }
  }

  /// Leva a pergunta para a tela Registrar como título sugerido.
  void _registrarDuvida(TrocaConversa troca) {
    Navigator.pushReplacementNamed(
      context,
      AppRoutes.registrar,
      arguments: troca.pergunta,
    );
  }

  Widget _cardResposta(TrocaConversa troca) {
    return switch (troca.resposta) {
      null => const CardPensando(),
      final RespostaComFontes r => CardRespostaComFontes(
        resposta: r,
        avaliacao: troca.avaliacao,
        onAvaliar: (a) => _controller.avaliar(troca.id, a),
      ),
      final RespostaDivergente r => CardRespostaDivergente(
        resposta: r,
        revisaoSolicitada: troca.revisaoSolicitada,
        onSolicitarRevisao: () => _solicitarRevisao(troca, r),
        onOutraPergunta: _outraPergunta,
      ),
      final RespostaNaoEncontrada r => CardRespostaNaoEncontrada(
        resposta: r,
        onSugestao: (s) => _usarSugestao(troca, s),
        onRegistrarDuvida: () => _registrarDuvida(troca),
        onOutraPergunta: _outraPergunta,
      ),
    };
  }

  /// O cabeçalho acompanha o tipo da última resposta.
  CabecalhoPagina _cabecalho(List<TrocaConversa> conversa) {
    const transparencia =
        'O Oráculo mostra o que sabe — e deixa claro quando faltam informações.';
    final ultima = conversa.reversed
        .map((t) => t.resposta)
        .nonNulls
        .firstOrNull;
    final (titulo, subtitulo) = switch (ultima) {
      RespostaDivergente() => (
        'Nem toda fonte diz a mesma coisa.',
        transparencia,
      ),
      RespostaNaoEncontrada() => (
        'Transparência também é uma resposta.',
        transparencia,
      ),
      _ => (
        'Uma pergunta. Contexto completo.',
        'Consulte as informações da sua equipe com rastreabilidade.',
      ),
    };
    return CabecalhoPagina(
      rotulo: 'Conversa',
      titulo: titulo,
      subtitulo: subtitulo,
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppShell(
      rotaAtual: AppRoutes.perguntar,
      titulo: 'Perguntar ao Oráculo',
      child: ListenableBuilder(
        listenable: _controller,
        builder: (context, _) {
          final conversa = _controller.conversa;
          return Column(
            children: [
              Expanded(
                child: ListView(
                  controller: _scroll,
                  padding: const EdgeInsets.fromLTRB(24, 24, 24, 14),
                  children: [
                    _cabecalho(conversa),
                    const SizedBox(height: 20),
                    for (final troca in conversa) ...[
                      CardPergunta(pergunta: troca.pergunta),
                      const SizedBox(height: 14),
                      _cardResposta(troca),
                      const SizedBox(height: 14),
                    ],
                  ],
                ),
              ),
              _BarraMensagem(
                controller: _controller.mensagemController,
                focusNode: _mensagemFocus,
                enviando: _controller.enviando,
                onEnviar: _enviar,
              ),
            ],
          );
        },
      ),
    );
  }
}

class _BarraMensagem extends StatelessWidget {
  const _BarraMensagem({
    required this.controller,
    required this.focusNode,
    required this.enviando,
    required this.onEnviar,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final bool enviando;
  final VoidCallback onEnviar;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(24, 0, 24, 20),
      padding: const EdgeInsets.fromLTRB(20, 8, 8, 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: controller,
              focusNode: focusNode,
              onSubmitted: (_) => onEnviar(),
              textInputAction: TextInputAction.send,
              style: const TextStyle(fontSize: 13),
              decoration: const InputDecoration(
                hintText: 'Continue a conversa. O que mais você precisa saber?',
                filled: false,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
              ),
            ),
          ),
          const SizedBox(width: 8),
          FilledButton(
            onPressed: enviando ? null : onEnviar,
            style: FilledButton.styleFrom(
              minimumSize: const Size(0, 40),
              padding: const EdgeInsets.symmetric(horizontal: 18),
            ),
            child: const Text('Enviar  ↑'),
          ),
        ],
      ),
    );
  }
}
