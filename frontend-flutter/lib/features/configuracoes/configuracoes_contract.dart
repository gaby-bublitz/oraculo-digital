import 'package:flutter/widgets.dart';

import '../../shared/models/opcao_revisao.dart';

export '../../shared/models/opcao_revisao.dart';

enum AbaConfiguracao {
  geral('Geral'),
  respostas('Respostas'),
  notificacoes('Notificações'),
  seguranca('Segurança');

  const AbaConfiguracao(this.rotulo);

  final String rotulo;
}

/// Preferências do espaço de trabalho, agrupadas pelas abas da tela.
///
/// "Exibir fontes e datas", "Nunca inventar respostas", "Respeitar
/// permissões" e "Registro de auditoria" são sempre ativos e por isso não
/// aparecem aqui.
class ConfiguracoesEspaco {
  const ConfiguracoesEspaco({
    // Geral
    required this.nome,
    required this.idioma,
    required this.descricao,
    required this.sinalizarDivergencias,
    required this.revisao,
    // Respostas
    required this.formatoResposta,
    required this.maxFontes,
    required this.sugerirPerguntas,
    // Notificações
    required this.resumoSemanal,
    required this.alertaDivergencias,
    required this.lembretesRevisao,
    required this.avisoConvitesAceitos,
    // Segurança
    required this.loginGoogle,
    required this.expiracaoSessao,
  });

  final String nome;
  final String idioma;
  final String descricao;
  final bool sinalizarDivergencias;
  final OpcaoRevisao revisao;

  final String formatoResposta;
  final int maxFontes;
  final bool sugerirPerguntas;

  final bool resumoSemanal;
  final bool alertaDivergencias;
  final bool lembretesRevisao;
  final bool avisoConvitesAceitos;

  final bool loginGoogle;
  final String expiracaoSessao;

  ConfiguracoesEspaco copyWith({
    String? nome,
    String? idioma,
    String? descricao,
    bool? sinalizarDivergencias,
    OpcaoRevisao? revisao,
    String? formatoResposta,
    int? maxFontes,
    bool? sugerirPerguntas,
    bool? resumoSemanal,
    bool? alertaDivergencias,
    bool? lembretesRevisao,
    bool? avisoConvitesAceitos,
    bool? loginGoogle,
    String? expiracaoSessao,
  }) => ConfiguracoesEspaco(
    nome: nome ?? this.nome,
    idioma: idioma ?? this.idioma,
    descricao: descricao ?? this.descricao,
    sinalizarDivergencias: sinalizarDivergencias ?? this.sinalizarDivergencias,
    revisao: revisao ?? this.revisao,
    formatoResposta: formatoResposta ?? this.formatoResposta,
    maxFontes: maxFontes ?? this.maxFontes,
    sugerirPerguntas: sugerirPerguntas ?? this.sugerirPerguntas,
    resumoSemanal: resumoSemanal ?? this.resumoSemanal,
    alertaDivergencias: alertaDivergencias ?? this.alertaDivergencias,
    lembretesRevisao: lembretesRevisao ?? this.lembretesRevisao,
    avisoConvitesAceitos: avisoConvitesAceitos ?? this.avisoConvitesAceitos,
    loginGoogle: loginGoogle ?? this.loginGoogle,
    expiracaoSessao: expiracaoSessao ?? this.expiracaoSessao,
  );

  @override
  bool operator ==(Object other) =>
      other is ConfiguracoesEspaco &&
      other.nome == nome &&
      other.idioma == idioma &&
      other.descricao == descricao &&
      other.sinalizarDivergencias == sinalizarDivergencias &&
      other.revisao == revisao &&
      other.formatoResposta == formatoResposta &&
      other.maxFontes == maxFontes &&
      other.sugerirPerguntas == sugerirPerguntas &&
      other.resumoSemanal == resumoSemanal &&
      other.alertaDivergencias == alertaDivergencias &&
      other.lembretesRevisao == lembretesRevisao &&
      other.avisoConvitesAceitos == avisoConvitesAceitos &&
      other.loginGoogle == loginGoogle &&
      other.expiracaoSessao == expiracaoSessao;

  @override
  int get hashCode => Object.hash(
    nome,
    idioma,
    descricao,
    sinalizarDivergencias,
    revisao,
    formatoResposta,
    maxFontes,
    sugerirPerguntas,
    resumoSemanal,
    alertaDivergencias,
    lembretesRevisao,
    avisoConvitesAceitos,
    loginGoogle,
    expiracaoSessao,
  );
}

/// Contrato da tela Configurações / Preferências (rota `/configuracoes`).
abstract interface class ConfiguracoesContract implements Listenable {
  // ---------- Opções ----------
  List<String> get idiomas;
  List<OpcaoRevisao> get opcoesRevisao;
  List<String> get formatosResposta;
  List<int> get opcoesMaxFontes;
  List<String> get opcoesExpiracaoSessao;

  // ---------- Estado ----------
  bool get carregando;
  bool get salvando;
  AbaConfiguracao get aba;

  /// Valores em edição. `null` até carregar.
  ConfiguracoesEspaco? get configuracoes;

  /// Há mudanças ainda não salvas.
  bool get temAlteracoes;

  /// Campos de texto da aba Geral (ficam em sincronia com [configuracoes]).
  TextEditingController get nomeController;
  TextEditingController get descricaoController;

  // ---------- Validação ----------
  String? validarNome(String? valor);

  // ---------- Ações ----------
  Future<void> carregar();
  void selecionarAba(AbaConfiguracao aba);

  /// Altera uma ou mais preferências:
  /// `alterar((c) => c.copyWith(loginGoogle: false))`.
  void alterar(ConfiguracoesEspaco Function(ConfiguracoesEspaco atual) mudanca);

  /// Salva para todo o espaço. `false` se inválido ou sem mudanças.
  Future<bool> salvar();

  /// Volta para os últimos valores salvos.
  void descartarAlteracoes();

  void dispose();
}
