import 'package:flutter/material.dart';

import '../../app/app_routes.dart';
import '../../app/app_theme.dart';
import '../../shared/utils/formatadores.dart';
import '../../shared/widgets/app_shell.dart';
import '../../shared/widgets/cabecalho_pagina.dart';
import '../../shared/widgets/cartao.dart';
import 'registrar_contract.dart';
import 'registrar_controller.dart';

/// Tela Compartilhar conhecimento — rota [AppRoutes.registrar].
///
/// Aceita como argumento da rota um título sugerido (`String`).
class RegistrarPage extends StatefulWidget {
  const RegistrarPage({super.key, this.controller});

  /// Permite injetar outra implementação do contrato (ex.: nos testes).
  final RegistrarContract? controller;

  @override
  State<RegistrarPage> createState() => _RegistrarPageState();
}

class _RegistrarPageState extends State<RegistrarPage> {
  late final RegistrarContract _controller =
      widget.controller ?? RegistrarController();
  final _formKey = GlobalKey<FormState>();

  /// Muda depois de publicar, para recriar os campos já vazios.
  int _versaoFormulario = 0;
  bool _iniciado = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_iniciado) return;
    _iniciado = true;
    final argumento = ModalRoute.of(context)?.settings.arguments;
    _controller.iniciar(tituloSugerido: argumento is String ? argumento : null);
  }

  @override
  void dispose() {
    if (widget.controller == null) _controller.dispose();
    super.dispose();
  }

  Future<void> _salvarRascunho() async {
    final erro = _controller.validarTitulo(_controller.tituloController.text);
    if (erro != null) {
      AppShell.aviso(context, '$erro para salvar o rascunho');
      return;
    }
    final registro = await _controller.salvarRascunho();
    if (registro != null && mounted) {
      AppShell.aviso(context, 'Rascunho salvo');
    }
  }

  Future<void> _publicar() async {
    if (!_formKey.currentState!.validate()) return;
    final registro = await _controller.publicar();
    if (registro == null || !mounted) return;
    setState(() => _versaoFormulario++);
    AppShell.aviso(
      context,
      '"${registro.titulo}" publicado para ${registro.publico}',
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppShell(
      rotaAtual: AppRoutes.registrar,
      titulo: 'Compartilhar conhecimento',
      child: ListenableBuilder(
        listenable: _controller,
        builder: (context, _) => SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const CabecalhoPagina(
                rotulo: 'Transforme experiência em conhecimento',
                titulo: 'O que só você sabe pode ajudar o time.',
                subtitulo:
                    'Registre processos, aprendizados e decisões em poucos minutos.',
              ),
              const SizedBox(height: 20),
              LayoutBuilder(
                builder: (context, constraints) {
                  final formulario = _formulario();
                  final dicas = _CardDicas(dicas: _controller.dicas);
                  if (constraints.maxWidth < 820) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [formulario, const SizedBox(height: 14), dicas],
                    );
                  }
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: formulario),
                      const SizedBox(width: 14),
                      SizedBox(width: 260, child: dicas),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _formulario() {
    final c = _controller;
    const estiloCampo = TextStyle(fontSize: 13, color: AppColors.preto);
    const estiloDica = TextStyle(
      fontSize: 13,
      color: AppColors.textoSecundario,
    );
    const decoracao = InputDecoration(fillColor: AppColors.fundo);

    Widget campo(String rotulo, Widget entrada) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          rotulo,
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 8),
        entrada,
      ],
    );

    return Cartao(
      child: Form(
        key: _formKey,
        child: KeyedSubtree(
          key: ValueKey(_versaoFormulario),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              campo(
                'Título',
                TextFormField(
                  controller: c.tituloController,
                  validator: c.validarTitulo,
                  textInputAction: TextInputAction.next,
                  style: estiloCampo,
                  decoration: decoracao.copyWith(
                    hintText: 'Como preparar uma publicação de versão',
                  ),
                ),
              ),
              const SizedBox(height: 16),
              campo(
                'Categoria',
                DropdownButtonFormField<String>(
                  initialValue: c.categoria,
                  isExpanded: true,
                  style: estiloCampo,
                  decoration: decoracao,
                  hint: const Text(
                    'Processos e boas práticas',
                    style: estiloDica,
                  ),
                  items: [
                    for (final cat in c.categorias)
                      DropdownMenuItem(value: cat, child: Text(cat)),
                  ],
                  onChanged: c.selecionarCategoria,
                  validator: c.validarCategoria,
                ),
              ),
              const SizedBox(height: 16),
              campo(
                'Conhecimento',
                TextFormField(
                  controller: c.conhecimentoController,
                  validator: c.validarConhecimento,
                  keyboardType: TextInputType.multiline,
                  minLines: 7,
                  maxLines: 14,
                  style: estiloCampo.copyWith(height: 1.5),
                  decoration: decoracao.copyWith(
                    hintMaxLines: 7,
                    hintText:
                        'Descreva o contexto, os passos e os cuidados importantes.\n\n'
                        '1. Antes de começar...\n'
                        '2. Durante a execução...\n'
                        '3. Como validar o resultado...',
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: campo(
                      'Quem pode consultar?',
                      DropdownButtonFormField<String>(
                        initialValue: c.publico,
                        isExpanded: true,
                        style: estiloCampo,
                        decoration: decoracao,
                        hint: const Text(
                          'Equipe de Engenharia',
                          style: estiloDica,
                        ),
                        items: [
                          for (final p in c.publicos)
                            DropdownMenuItem(value: p, child: Text(p)),
                        ],
                        onChanged: c.selecionarPublico,
                        validator: c.validarPublico,
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: campo(
                      'Revisão',
                      DropdownButtonFormField<OpcaoRevisao>(
                        initialValue: c.revisao,
                        isExpanded: true,
                        style: estiloCampo,
                        decoration: decoracao,
                        hint: const Text('A cada 90 dias', style: estiloDica),
                        items: [
                          for (final r in c.opcoesRevisao)
                            DropdownMenuItem(value: r, child: Text(r.rotulo)),
                        ],
                        onChanged: c.selecionarRevisao,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  OutlinedButton(
                    onPressed: c.salvando ? null : _salvarRascunho,
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 44),
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                    ),
                    child: const Text('Salvar rascunho'),
                  ),
                  FilledButton(
                    onPressed: c.salvando ? null : _publicar,
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(0, 44),
                      padding: const EdgeInsets.symmetric(horizontal: 18),
                    ),
                    child: const Text('Publicar conhecimento'),
                  ),
                  if (c.salvando)
                    const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.preto,
                      ),
                    )
                  else if (c.rascunhoSalvoEm != null)
                    Text(
                      'Rascunho salvo às ${formatarHora(c.rascunhoSalvoEm!)}',
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.textoSuave,
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CardDicas extends StatelessWidget {
  const _CardDicas({required this.dicas});

  final List<String> dicas;

  @override
  Widget build(BuildContext context) {
    return Cartao(
      escuro: true,
      padding: const EdgeInsets.all(26),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Conhecimento\nque fica.',
            style: TextStyle(color: Colors.white, fontSize: 24, height: 1.3),
          ),
          const SizedBox(height: 16),
          const Text(
            'Um bom registro transforma experiência em autonomia para toda a equipe.',
            style: TextStyle(
              color: Color(0xFFBDBDBD),
              fontSize: 12,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 18),
          for (var i = 0; i < dicas.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                children: [
                  Text(
                    (i + 1).toString().padLeft(2, '0'),
                    style: const TextStyle(
                      color: Color(0xFFBDBDBD),
                      fontSize: 11,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      dicas[i],
                      style: const TextStyle(color: Colors.white, fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
