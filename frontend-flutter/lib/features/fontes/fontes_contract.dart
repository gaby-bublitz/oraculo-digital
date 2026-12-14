import 'package:flutter/widgets.dart';

import '../../shared/models/tipo_fonte.dart';
import '../../shared/utils/formatadores.dart';

/// Uma fonte conectada (documento, canal de conversa, caixa de e-mail).
class FonteConhecimento {
  const FonteConhecimento({
    required this.id,
    required this.nome,
    required this.tipo,
    required this.ultimaSincronizacao,
    required this.acesso,
    this.status = '',
  });

  final String id;
  final String nome;
  final TipoFonte tipo;
  final DateTime ultimaSincronizacao;

  /// Quem pode ver a fonte ("Toda a equipe", "Engenharia").
  final String acesso;
  final String status;

  /// "Há 3 min".
  String sincronizacaoFormatada({DateTime? agora}) =>
      formatarTempoRelativo(ultimaSincronizacao, agora: agora);
}

/// Números do topo da tela.
class ResumoFontes {
  const ResumoFontes({
    required this.fontesConectadas,
    required this.trechosDisponiveis,
    required this.ultimaSincronizacao,
  });

  final int fontesConectadas;
  final int trechosDisponiveis;
  final DateTime ultimaSincronizacao;

  /// 12400 -> "12.400".
  String get trechosFormatado => formatarMilhar(trechosDisponiveis);

  String ultimaSincronizacaoFormatada({DateTime? agora}) =>
      formatarTempoRelativo(ultimaSincronizacao, agora: agora);
}

/// Contrato da tela Biblioteca de fontes (rota `/fontes`).
abstract interface class FontesContract implements Listenable {
  // ---------- Estado ----------
  bool get carregando;
  String? get erro;

  /// `null` até carregar.
  ResumoFontes? get resumo;

  /// Fontes que o perfil pode ver, já com filtro e busca aplicados.
  List<FonteConhecimento> get fontes;

  /// Total de fontes conectadas no workspace (inclusive as que o perfil não vê).
  int get totalFontes;

  /// `null` = todos os tipos.
  TipoFonte? get filtroTipo;
  String get busca;

  // ---------- Ações ----------
  Future<void> carregar();
  void filtrarPorTipo(TipoFonte? tipo);
  void buscar(String termo);

  void dispose();
}
