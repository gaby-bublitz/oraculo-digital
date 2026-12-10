import 'package:flutter/material.dart';

import '../../app/app_routes.dart';
import '../../app/app_theme.dart';
import '../../shared/models/tipo_fonte.dart';
import '../../shared/widgets/app_shell.dart';
import '../../shared/widgets/cabecalho_pagina.dart';
import '../../shared/widgets/cartao.dart';
import '../../shared/widgets/indicadores.dart';
import '../../shared/widgets/tabela_simples.dart';
import 'fontes_contract.dart';
import 'fontes_controller.dart';

/// Tela Biblioteca de fontes — rota [AppRoutes.fontes].
class FontesPage extends StatefulWidget {
  const FontesPage({super.key, this.controller});

  /// Permite injetar outra implementação do contrato (ex.: nos testes).
  final FontesContract? controller;

  @override
  State<FontesPage> createState() => _FontesPageState();
}

class _FontesPageState extends State<FontesPage> {
  late final FontesContract _controller =
      widget.controller ?? FontesController();
  final _buscaController = TextEditingController();
  bool _buscando = false;

  @override
  void initState() {
    super.initState();
    _controller.carregar();
  }

  @override
  void dispose() {
    _buscaController.dispose();
    if (widget.controller == null) _controller.dispose();
    super.dispose();
  }

  void _alternarBusca() {
    setState(() => _buscando = !_buscando);
    if (!_buscando) {
      _buscaController.clear();
      _controller.buscar('');
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppShell(
      rotaAtual: AppRoutes.fontes,
      titulo: 'Biblioteca de fontes',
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
                  rotulo: 'Sua base de conhecimento',
                  titulo: 'Fontes conectadas',
                  subtitulo:
                      'Documentos, conversas e e-mails. Tudo no mesmo lugar.',
                  acao: FilledButton(
                    onPressed: () =>
                        AppShell.aviso(context, 'Conectar fonte: em breve'),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(0, 40),
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                    ),
                    child: const Text('+ Conectar fonte'),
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
                        valor: '${resumo.fontesConectadas}',
                        rotulo: 'Fontes conectadas',
                      ),
                      Indicador(
                        valor: resumo.trechosFormatado,
                        rotulo: 'Trechos disponíveis',
                      ),
                      Indicador(
                        valor: resumo.ultimaSincronizacaoFormatada(),
                        rotulo: 'Última sincronização',
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  _TabelaFontes(
                    fontes: _controller.fontes,
                    totalFontes: _controller.totalFontes,
                    filtroTipo: _controller.filtroTipo,
                    onFiltrar: _controller.filtrarPorTipo,
                    buscando: _buscando,
                    buscaController: _buscaController,
                    onBuscar: _controller.buscar,
                    onAlternarBusca: _alternarBusca,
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

class _TabelaFontes extends StatelessWidget {
  const _TabelaFontes({
    required this.fontes,
    required this.totalFontes,
    required this.filtroTipo,
    required this.onFiltrar,
    required this.buscando,
    required this.buscaController,
    required this.onBuscar,
    required this.onAlternarBusca,
  });

  final List<FonteConhecimento> fontes;
  final int totalFontes;
  final TipoFonte? filtroTipo;
  final ValueChanged<TipoFonte?> onFiltrar;
  final bool buscando;
  final TextEditingController buscaController;
  final ValueChanged<String> onBuscar;
  final VoidCallback onAlternarBusca;

  @override
  Widget build(BuildContext context) {
    final estiloBotao = OutlinedButton.styleFrom(
      minimumSize: const Size(0, 40),
      padding: const EdgeInsets.symmetric(horizontal: 14),
    );

    return Cartao(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            runSpacing: 10,
            children: [
              const Text(
                'Todas as fontes',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  if (buscando)
                    SizedBox(
                      width: 220,
                      child: TextField(
                        controller: buscaController,
                        autofocus: true,
                        onChanged: onBuscar,
                        style: const TextStyle(fontSize: 12),
                        decoration: const InputDecoration(
                          hintText: 'Nome da fonte',
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 12,
                          ),
                        ),
                      ),
                    ),
                  MenuAnchor(
                    builder: (context, menu, _) => OutlinedButton(
                      onPressed: () => menu.isOpen ? menu.close() : menu.open(),
                      style: estiloBotao,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(filtroTipo?.rotulo ?? 'Todos os tipos'),
                          const SizedBox(width: 4),
                          const Icon(Icons.expand_more, size: 16),
                        ],
                      ),
                    ),
                    menuChildren: [
                      MenuItemButton(
                        onPressed: () => onFiltrar(null),
                        child: const Text('Todos os tipos'),
                      ),
                      for (final tipo in TipoFonte.values)
                        MenuItemButton(
                          onPressed: () => onFiltrar(tipo),
                          child: Text(tipo.rotulo),
                        ),
                    ],
                  ),
                  OutlinedButton(
                    onPressed: onAlternarBusca,
                    style: estiloBotao,
                    child: Text(buscando ? 'Fechar busca' : 'Buscar fonte'),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 18),
          TabelaSimples(
            colunas: const ['Nome da fonte', 'Tipo', 'Sincronização', 'Acesso'],
            textoVazio: 'Nenhuma fonte encontrada.',
            linhas: [
              for (final f in fontes)
                [f.nome, f.tipo.rotulo, f.sincronizacaoFormatada(), f.acesso],
            ],
          ),
          const SizedBox(height: 12),
          Text(
            '${fontes.length} de $totalFontes fontes · '
            'Somente fontes permitidas para seu perfil',
            style: const TextStyle(fontSize: 11, color: AppColors.textoSuave),
          ),
        ],
      ),
    );
  }
}
