import 'package:flutter/material.dart';

import '../../app/app_theme.dart';
import '../navigation/app_menu.dart';

/// Menu lateral preto, reutilizável pelas telas internas.
class AppSidebar extends StatelessWidget {
  const AppSidebar({
    super.key,
    required this.itens,
    required this.selecionado,
    required this.workspace,
    required this.onSelecionar,
    required this.onSair,
  });

  final List<NavItem> itens;
  final int selecionado;
  final Workspace workspace;
  final ValueChanged<int> onSelecionar;
  final VoidCallback onSair;

  static const double largura = 232;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: largura,
      color: AppColors.preto,
      padding: const EdgeInsets.fromLTRB(14, 20, 14, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                  '{ }',
                  style: AppTheme.serif(
                    fontSize: 34,
                    color: Colors.white,
                    height: 1,
                  ),
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    'DEPLOYERS',
                    overflow: TextOverflow.ellipsis,
                    style: AppTheme.serif(fontSize: 15, color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 6),
            child: Text(
              'ORÁCULO DIGITAL',
              style: TextStyle(
                color: AppColors.textoSecundario,
                fontSize: 9,
                letterSpacing: 0.8,
              ),
            ),
          ),
          const SizedBox(height: 10),
          for (var i = 0; i < itens.length; i++)
            _ItemMenu(
              item: itens[i],
              ativo: i == selecionado,
              onTap: () => onSelecionar(i),
            ),
          const Spacer(),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 6),
            child: Text(
              'WORKSPACE',
              style: TextStyle(
                color: AppColors.textoSecundario,
                fontSize: 9,
                letterSpacing: 0.8,
              ),
            ),
          ),
          const SizedBox(height: 6),
          Padding(
            padding: const EdgeInsets.only(left: 6),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        workspace.nome,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        workspace.ambiente,
                        style: const TextStyle(
                          color: AppColors.textoSecundario,
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Sair',
                  onPressed: onSair,
                  iconSize: 16,
                  color: AppColors.textoSecundario,
                  icon: const Icon(Icons.logout),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ItemMenu extends StatelessWidget {
  const _ItemMenu({
    required this.item,
    required this.ativo,
    required this.onTap,
  });

  final NavItem item;
  final bool ativo;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cor = ativo ? AppColors.preto : const Color(0xFFD6D6D6);
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Material(
        color: ativo ? Colors.white : Colors.transparent,
        borderRadius: BorderRadius.circular(6),
        child: InkWell(
          borderRadius: BorderRadius.circular(6),
          hoverColor: Colors.white.withValues(alpha: 0.08),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
            child: Row(
              children: [
                Text(
                  item.numero,
                  style: TextStyle(
                    fontSize: 9,
                    color: cor.withValues(alpha: 0.6),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    item.titulo,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      color: cor,
                      fontWeight: ativo ? FontWeight.w600 : FontWeight.w400,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
