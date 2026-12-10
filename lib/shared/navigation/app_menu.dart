import '../../app/app_routes.dart';

/// Item do menu lateral.
class NavItem {
  const NavItem({required this.numero, required this.titulo, this.rota});

  final String numero;
  final String titulo;

  /// Rota nomeada da tela. `null` = tela ainda não implementada.
  final String? rota;
}

/// Workspace ativo, mostrado no rodapé do menu.
class Workspace {
  const Workspace({required this.nome, required this.ambiente});

  final String nome;
  final String ambiente;
}

/// Itens do menu lateral das telas internas.
abstract final class AppMenu {
  static const List<NavItem> itens = [
    NavItem(numero: '01', titulo: 'Início', rota: AppRoutes.inicio),
    NavItem(numero: '02', titulo: 'Perguntar', rota: AppRoutes.perguntar),
    NavItem(numero: '03', titulo: 'Fontes', rota: AppRoutes.fontes),
    NavItem(numero: '04', titulo: 'Registrar', rota: AppRoutes.registrar),
    NavItem(numero: '05', titulo: 'Equipe', rota: AppRoutes.equipe),
    NavItem(
      numero: '06',
      titulo: 'Configurações',
      rota: AppRoutes.configuracoes,
    ),
  ];
}
