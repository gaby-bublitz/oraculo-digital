/// De quanto em quanto tempo um conhecimento deve ser revisado
/// (usado em Registrar e Configurações).
class OpcaoRevisao {
  const OpcaoRevisao({required this.rotulo, this.dias});

  final String rotulo;

  /// `null` = sem revisão programada.
  final int? dias;

  @override
  bool operator ==(Object other) =>
      other is OpcaoRevisao && other.rotulo == rotulo && other.dias == dias;

  @override
  int get hashCode => Object.hash(rotulo, dias);
}
