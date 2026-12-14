import '../../features/inicio/inicio_contract.dart';
import 'mock_fontes.dart';

/// Dados mockados da tela Início.
abstract final class MockInicio {
  static const ResumoConhecimento resumo = ResumoConhecimento(
    trechosIndexados: MockFontes.trechosDisponiveis,
    fontesDisponiveis: 0.98,
    perguntasRespondidasMes: 342,
  );

  static const List<String> sugestoes = [
    'Como publicar uma nova versão?',
    'Como solicitar férias?',
    'Quantos dias posso trabalhar remotamente?',
  ];
}
