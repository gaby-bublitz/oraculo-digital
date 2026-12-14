import 'package:flutter/widgets.dart';

import '../../shared/models/opcao_revisao.dart';

export '../../shared/models/opcao_revisao.dart';

enum StatusRegistro { rascunho, publicado }

/// Um conhecimento registrado (rascunho ou publicado).
class RegistroConhecimento {
  const RegistroConhecimento({
    required this.id,
    required this.titulo,
    required this.categoria,
    required this.conteudo,
    required this.publico,
    required this.revisao,
    required this.status,
    required this.salvoEm,
    this.statusApi,
  });

  final String id;
  final String titulo;
  final String? categoria;
  final String conteudo;

  /// Quem pode consultar ("Equipe de Engenharia").
  final String? publico;
  final OpcaoRevisao? revisao;
  final StatusRegistro status;
  final DateTime salvoEm;
  final String? statusApi;
}

/// Contrato da tela Compartilhar conhecimento (rota `/registrar`).
abstract interface class RegistrarContract implements Listenable {
  // ---------- Opções dos campos ----------
  List<String> get categorias;
  List<String> get publicos;
  List<OpcaoRevisao> get opcoesRevisao;

  /// Dicas do card preto "Conhecimento que fica".
  List<String> get dicas;

  // ---------- Estado do formulário ----------
  TextEditingController get tituloController;
  TextEditingController get conhecimentoController;
  String? get categoria;
  String? get publico;
  OpcaoRevisao? get revisao;

  /// Salvando rascunho ou publicando.
  bool get salvando;

  /// Quando o rascunho atual foi salvo pela última vez (`null` = nunca).
  DateTime? get rascunhoSalvoEm;

  // ---------- Validação ----------
  String? validarTitulo(String? valor);
  String? validarCategoria(String? valor);
  String? validarConhecimento(String? valor);
  String? validarPublico(String? valor);

  // ---------- Ações ----------
  /// Prepara o formulário. [tituloSugerido] vem do argumento da rota
  /// (ex.: a dúvida que o Oráculo não soube responder).
  void iniciar({String? tituloSugerido});

  void selecionarCategoria(String? categoria);
  void selecionarPublico(String? publico);
  void selecionarRevisao(OpcaoRevisao? revisao);

  /// Salva o que foi preenchido (exige só o título). `null` se inválido.
  Future<RegistroConhecimento?> salvarRascunho();

  /// Publica o registro (exige todos os campos) e limpa o formulário.
  /// `null` se inválido.
  Future<RegistroConhecimento?> publicar();

  void dispose();
}
