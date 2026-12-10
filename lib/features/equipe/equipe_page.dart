import 'package:flutter/material.dart';

import '../../app/app_routes.dart';
import '../../app/app_theme.dart';
import '../../shared/widgets/app_shell.dart';
import '../../shared/widgets/cabecalho_pagina.dart';
import '../../shared/widgets/cartao.dart';
import '../../shared/widgets/indicadores.dart';
import '../../shared/widgets/tabela_simples.dart';
import 'equipe_contract.dart';
import 'equipe_controller.dart';

/// Tela Pessoas e acesso — rota [AppRoutes.equipe].
class EquipePage extends StatefulWidget {
  const EquipePage({super.key, this.controller});

  /// Permite injetar outra implementação do contrato (ex.: nos testes).
  final EquipeContract? controller;

  @override
  State<EquipePage> createState() => _EquipePageState();
}

class _EquipePageState extends State<EquipePage> {
  late final EquipeContract _controller =
      widget.controller ?? EquipeController();

  @override
  void initState() {
    super.initState();
    _controller.carregar();
  }

  @override
  void dispose() {
    if (widget.controller == null) _controller.dispose();
    super.dispose();
  }

  Future<void> _convidar() async {
    final email = await showDialog<String>(
      context: context,
      builder: (_) => _DialogoConvite(controller: _controller),
    );
    if (email != null && mounted) {
      AppShell.aviso(context, 'Convite enviado para $email');
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppShell(
      rotaAtual: AppRoutes.equipe,
      titulo: 'Pessoas e acesso',
      child: ListenableBuilder(
        listenable: _controller,
        builder: (context, _) {
          final resumo = _controller.resumo;
          return SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                CabecalhoPagina(
                  rotulo: 'Colabore com segurança',
                  titulo: 'As pessoas certas. O acesso certo.',
                  subtitulo:
                      'Gerencie os papéis e as permissões do seu espaço de trabalho.',
                  acao: FilledButton(
                    onPressed: resumo == null ? null : _convidar,
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(0, 40),
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                    ),
                    child: const Text('+ Convidar pessoa'),
                  ),
                ),
                const SizedBox(height: 20),
                if (resumo == null)
                  const Padding(
                    padding: EdgeInsets.all(48),
                    child: Center(
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.preto,
                      ),
                    ),
                  )
                else ...[
                  GradeIndicadores(
                    itens: [
                      Indicador(
                        valor: '${resumo.pessoasNoEspaco}',
                        rotulo: 'Pessoas no espaço',
                      ),
                      Indicador(
                        valor: '${resumo.gruposDeAcesso}',
                        rotulo: 'Grupos de acesso',
                      ),
                      Indicador(
                        valor: '${resumo.convitesPendentes}',
                        rotulo: 'Convites pendentes',
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Cartao(
                    child: TabelaSimples(
                      colunas: const [
                        'Perfil fictício',
                        'Grupo',
                        'Papel',
                        'Situação',
                      ],
                      textoVazio: 'Ninguém por aqui ainda.',
                      linhas: [
                        for (final m in _controller.membros)
                          [m.nome, m.grupo, m.papel.rotulo, m.situacao.rotulo],
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Cartao(
                    escuro: true,
                    padding: EdgeInsets.symmetric(horizontal: 24, vertical: 22),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'As permissões acompanham o conhecimento.',
                          style: TextStyle(color: Colors.white, fontSize: 18),
                        ),
                        SizedBox(height: 12),
                        Text(
                          'Cada pessoa recebe respostas apenas a partir das '
                          'fontes que pode acessar.',
                          style: TextStyle(
                            color: Color(0xFFBDBDBD),
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}

/// Diálogo de convite. Fecha retornando o e-mail convidado.
class _DialogoConvite extends StatefulWidget {
  const _DialogoConvite({required this.controller});

  final EquipeContract controller;

  @override
  State<_DialogoConvite> createState() => _DialogoConviteState();
}

class _DialogoConviteState extends State<_DialogoConvite> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  late String _grupo = widget.controller.grupos.first;
  PapelMembro _papel = PapelMembro.membro;
  bool _enviando = false;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _enviar() async {
    if (_enviando || !_formKey.currentState!.validate()) return;
    setState(() => _enviando = true);
    final email = _emailController.text.trim().toLowerCase();
    final ok = await widget.controller.convidar(
      email: email,
      grupo: _grupo,
      papel: _papel,
    );
    if (!mounted) return;
    if (ok) {
      Navigator.pop(context, email);
    } else {
      setState(() => _enviando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    const rotulo = TextStyle(fontSize: 12, fontWeight: FontWeight.w500);
    const estiloCampo = TextStyle(fontSize: 13, color: AppColors.preto);

    return AlertDialog(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      title: const Text(
        'Convidar pessoa',
        style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
      ),
      content: SizedBox(
        width: 380,
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('E-mail', style: rotulo),
              const SizedBox(height: 8),
              TextFormField(
                controller: _emailController,
                validator: widget.controller.validarEmailConvite,
                autofocus: true,
                keyboardType: TextInputType.emailAddress,
                onFieldSubmitted: (_) => _enviar(),
                style: estiloCampo,
                decoration: const InputDecoration(
                  hintText: 'pessoa@empresa.com',
                ),
              ),
              const SizedBox(height: 14),
              const Text('Grupo', style: rotulo),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                initialValue: _grupo,
                isExpanded: true,
                style: estiloCampo,
                items: [
                  for (final g in widget.controller.grupos)
                    DropdownMenuItem(value: g, child: Text(g)),
                ],
                onChanged: (g) => setState(() => _grupo = g ?? _grupo),
              ),
              const SizedBox(height: 14),
              const Text('Papel', style: rotulo),
              const SizedBox(height: 8),
              DropdownButtonFormField<PapelMembro>(
                initialValue: _papel,
                isExpanded: true,
                style: estiloCampo,
                items: [
                  for (final p in PapelMembro.values)
                    DropdownMenuItem(value: p, child: Text(p.rotulo)),
                ],
                onChanged: (p) => setState(() => _papel = p ?? _papel),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _enviando ? null : () => Navigator.pop(context),
          style: TextButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          ),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: _enviando ? null : _enviar,
          style: FilledButton.styleFrom(
            minimumSize: const Size(0, 40),
            padding: const EdgeInsets.symmetric(horizontal: 18),
          ),
          child: _enviando
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : const Text('Enviar convite'),
        ),
      ],
    );
  }
}
