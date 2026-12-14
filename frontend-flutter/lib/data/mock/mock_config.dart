/// Configuração dos dados mockados (enquanto não há API).
abstract final class MockConfig {
  /// Atraso simulado de uma chamada comum.
  static const Duration latencia = Duration(milliseconds: 400);

  /// Atraso simulado do Oráculo para responder uma pergunta.
  static const Duration latenciaResposta = Duration(milliseconds: 1200);
}
