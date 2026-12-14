import 'package:flutter/widgets.dart';

/// Números do card "Visão geral".
class ResumoConhecimento {
  const ResumoConhecimento({
    required this.trechosIndexados,
    required this.fontesDisponiveis,
    required this.perguntasRespondidasMes,
    this.fontesRetornadas,
    this.fontesIndexadas,
  });

  final int trechosIndexados;

  /// Fração de 0 a 1.
  final double fontesDisponiveis;
  final int perguntasRespondidasMes;
  final int? fontesRetornadas;
  final int? fontesIndexadas;

  /// 12400 -> "12,4 mil".
  String get trechosIndexadosFormatado {
    if (trechosIndexados < 1000) return '$trechosIndexados';
    final mil = (trechosIndexados / 1000)
        .toStringAsFixed(1)
        .replaceAll('.', ',');
    return '$mil mil';
  }

  /// 0.98 -> "98%".
  String get fontesDisponiveisFormatado =>
      '${(fontesDisponiveis * 100).round()}%';
}

/// Contrato da tela Início / Visão geral (rota `/inicio`).
///
/// Menu lateral e workspace ficam no layout compartilhado (`AppShell`).
abstract interface class InicioContract implements Listenable {
  // ---------- Estado ----------
  /// `null` enquanto carrega.
  ResumoConhecimento? get resumo;
  bool get carregandoResumo;
  String? get erro;

  /// Perguntas sugeridas abaixo do campo.
  List<String> get sugestoes;
  TextEditingController get perguntaController;

  // ---------- Ações ----------
  Future<void> carregarResumo();

  /// Preenche o campo com uma pergunta sugerida.
  void usarSugestao(String sugestao);

  /// Lê e limpa o campo. Retorna a pergunta, ou `null` se estava vazio.
  /// A tela leva a pergunta para a rota `/perguntar`.
  Future<String?> enviarPergunta();

  void dispose();
}
