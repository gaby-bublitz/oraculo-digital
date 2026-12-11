import 'package:flutter/material.dart';

import '../data/api/oraculo_api.dart';
import '../features/fontes/fontes_page.dart';
import '../features/inicio/inicio_page.dart';
import '../features/login/login_page.dart';
import '../features/perguntar/perguntar_page.dart';
import '../features/registrar/registrar_page.dart';

/// Rotas nomeadas do app. Use sempre as constantes daqui:
/// `Navigator.pushNamed(context, AppRoutes.inicio)`.
abstract final class AppRoutes {
  static const String login = '/login';
  static const String inicio = '/inicio';

  /// Argumento opcional: a pergunta (`String`) a ser feita ao abrir a tela.
  /// `Navigator.pushNamed(context, AppRoutes.perguntar, arguments: 'Como...?')`
  static const String perguntar = '/perguntar';
  static const String fontes = '/fontes';

  /// Argumento opcional: título sugerido (`String`), ex.: a dúvida que o
  /// Oráculo não soube responder.
  static const String registrar = '/registrar';
  static const String equipe = '/equipe';
  static const String configuracoes = '/configuracoes';

  static const String initial = login;

  static Widget _protegida(WidgetBuilder builder) =>
      _ProtectedPage(builder: builder);

  static final Map<String, WidgetBuilder> routes = {
    login: (_) => const LoginPage(),
    inicio: (_) => _protegida((_) => const InicioPage()),
    perguntar: (_) => _protegida((_) => const PerguntarPage()),
    fontes: (_) => _protegida((_) => const FontesPage()),
    registrar: (_) => _protegida((_) => const RegistrarPage()),
  };

  /// No Flutter Web a URL do navegador vira a rota inicial (ex.: `/#/inicio`).
  /// Monta uma única rota (sem empilhar `/` antes) e cai no login se a URL
  /// for desconhecida.
  static List<Route<dynamic>> onGenerateInitialRoutes(String name) {
    final rota = routes.containsKey(name) ? name : initial;
    return [
      MaterialPageRoute(
        builder: routes[rota]!,
        settings: RouteSettings(name: rota),
      ),
    ];
  }

  static Route<dynamic> onUnknownRoute(RouteSettings settings) {
    return MaterialPageRoute(
      builder: routes[login]!,
      settings: const RouteSettings(name: login),
    );
  }
}

class _ProtectedPage extends StatelessWidget {
  const _ProtectedPage({required this.builder});
  final WidgetBuilder builder;
  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: OraculoApi.instance,
    builder: (context, _) =>
        OraculoApi.instance.autenticado ? builder(context) : const LoginPage(),
  );
}
