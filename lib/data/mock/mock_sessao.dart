import '../../shared/navigation/app_menu.dart';

/// Sessão do usuário logado (mock).
abstract final class MockSessao {
  /// Muda quando o nome do espaço é salvo em Configurações.
  static Workspace workspace = const Workspace(
    nome: 'Equipe Produto',
    ambiente: 'Ambiente de demonstração',
  );
}
