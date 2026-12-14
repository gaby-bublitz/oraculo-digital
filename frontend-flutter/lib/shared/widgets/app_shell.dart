import 'package:flutter/material.dart';

import '../../app/app_routes.dart';
import '../../app/app_theme.dart';
import '../../data/api/oraculo_api.dart';
import '../navigation/app_menu.dart';
import 'app_sidebar.dart';

/// Estrutura das telas internas: menu lateral + barra do topo + conteúdo.
///
/// Em telas estreitas (< 900 px) o menu vira um drawer.
class AppShell extends StatelessWidget {
  const AppShell({
    super.key,
    required this.rotaAtual,
    required this.titulo,
    required this.child,
  });

  /// Rota da tela atual, usada para destacar o item do menu.
  final String rotaAtual;

  /// Título da barra do topo.
  final String titulo;

  final Widget child;

  static void aviso(BuildContext context, String texto) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(texto)));
  }

  void _abrir(BuildContext context, NavItem item, {required bool doDrawer}) {
    if (doDrawer) Navigator.pop(context); // fecha o drawer
    final rota = item.rota;
    if (rota == null) {
      aviso(context, '${item.titulo}: em breve');
    } else if (rota != rotaAtual) {
      Navigator.pushReplacementNamed(context, rota);
    }
  }

  void _sair(BuildContext context) {
    OraculoApi.instance.logout();
    Navigator.pushNamedAndRemoveUntil(context, AppRoutes.login, (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    final selecionado = AppMenu.itens.indexWhere((i) => i.rota == rotaAtual);

    return LayoutBuilder(
      builder: (context, constraints) {
        final largo = constraints.maxWidth >= 900;

        Widget menu({required bool doDrawer}) => AppSidebar(
          itens: AppMenu.itens,
          selecionado: selecionado,
          workspace: Workspace(
            nome: OraculoApi.instance.email ?? 'Oráculo Digital',
            ambiente: 'AWS · ambiente de demonstração',
          ),
          onSelecionar: (i) =>
              _abrir(context, AppMenu.itens[i], doDrawer: doDrawer),
          onSair: () => _sair(context),
        );

        return Scaffold(
          backgroundColor: AppColors.fundo,
          drawer: largo
              ? null
              : Drawer(
                  width: AppSidebar.largura,
                  backgroundColor: AppColors.preto,
                  shape: const RoundedRectangleBorder(),
                  child: menu(doDrawer: true),
                ),
          body: Row(
            children: [
              if (largo) menu(doDrawer: false),
              Expanded(
                child: Column(
                  children: [
                    _BarraTopo(titulo: titulo, mostrarMenu: !largo),
                    Expanded(child: child),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _BarraTopo extends StatelessWidget {
  const _BarraTopo({required this.titulo, required this.mostrarMenu});

  final String titulo;
  final bool mostrarMenu;

  @override
  Widget build(BuildContext context) {
    final estiloBotao = OutlinedButton.styleFrom(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
    );

    return Container(
      height: 64,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: AppColors.borda)),
      ),
      child: Row(
        children: [
          if (mostrarMenu)
            IconButton(
              tooltip: 'Menu',
              icon: const Icon(Icons.menu, size: 20),
              onPressed: () => Scaffold.of(context).openDrawer(),
            ),
          Expanded(
            child: Text(
              titulo,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
            ),
          ),
          OutlinedButton(
            onPressed: () => AppShell.aviso(context, 'Busca: em breve'),
            style: estiloBotao,
            child: const Text(
              'Buscar em tudo...   ⌘ K',
              style: TextStyle(fontSize: 12),
            ),
          ),
          const SizedBox(width: 14),
          OutlinedButton(
            onPressed: () => AppShell.aviso(context, 'Ajuda: em breve'),
            style: estiloBotao,
            child: const Text('Ajuda', style: TextStyle(fontSize: 12)),
          ),
        ],
      ),
    );
  }
}
