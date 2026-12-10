import 'package:flutter/material.dart';

import '../features/configuracoes/configuracoes_page.dart';
import '../features/equipe/equipe_page.dart';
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

  static final Map<String, WidgetBuilder> routes = {
    login: (_) => const LoginPage(),
    inicio: (_) => const InicioPage(),
    perguntar: (_) => const PerguntarPage(),
    fontes: (_) => const FontesPage(),
    registrar: (_) => const RegistrarPage(),
    equipe: (_) => const EquipePage(),
    configuracoes: (_) => const ConfiguracoesPage(),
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
