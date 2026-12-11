import 'package:flutter/widgets.dart';

import '../../data/api/oraculo_api.dart';
import 'registrar_contract.dart';

/// Registra experiências na API Java.
class RegistrarController extends ChangeNotifier implements RegistrarContract {
  @override
  final List<String> categorias = const ['Experiência'];
  @override
  final List<String> publicos = const ['Interno'];
  @override
  final List<OpcaoRevisao> opcoesRevisao = const [];
  @override
  final List<String> dicas = const [
    'Dê contexto ao assunto',
    'Escreva passos objetivos',
    'Inclua referências',
    'Não inclua dados confidenciais',
  ];

  @override
  final TextEditingController tituloController = TextEditingController();
  @override
  final TextEditingController conhecimentoController = TextEditingController();

  String? _categoria = 'Experiência';
  String? _publico = 'Interno';
  OpcaoRevisao? _revisao;
  bool _salvando = false;
  bool _descartado = false;
  DateTime? _rascunhoSalvoEm;

  @override
  String? get categoria => _categoria;
  @override
  String? get publico => _publico;
  @override
  OpcaoRevisao? get revisao => _revisao;
  @override
  bool get salvando => _salvando;
  @override
  DateTime? get rascunhoSalvoEm => _rascunhoSalvoEm;

  // ---------- Validação ----------

  @override
  String? validarTitulo(String? valor) {
    final titulo = valor?.trim() ?? '';
    if (titulo.isEmpty) return 'Dê um título ao registro';
    if (titulo.length > 255) return 'Use até 255 caracteres';
    if (titulo.length < 5) return 'Use um título mais descritivo';
    return null;
  }

  @override
  String? validarCategoria(String? valor) =>
      valor == null ? 'Escolha uma categoria' : null;

  @override
  String? validarConhecimento(String? valor) {
    final texto = valor?.trim() ?? '';
    if (texto.isEmpty) return 'Descreva o conhecimento';
    if (texto.length < 20) {
      return 'Conte um pouco mais (mínimo de 20 caracteres)';
    }
    return null;
  }

  @override
  String? validarPublico(String? valor) =>
      valor == null ? 'Defina quem pode consultar' : null;

  bool get _formularioValido =>
      validarTitulo(tituloController.text) == null &&
      validarCategoria(_categoria) == null &&
      validarConhecimento(conhecimentoController.text) == null &&
      validarPublico(_publico) == null;

  // ---------- Ações ----------

  @override
  void iniciar({String? tituloSugerido}) {
    final titulo = tituloSugerido?.trim() ?? '';
    if (titulo.isNotEmpty) tituloController.text = titulo;
  }

  @override
  void selecionarCategoria(String? categoria) {
    _categoria = categoria;
    notifyListeners();
  }

  @override
  void selecionarPublico(String? publico) {
    _publico = publico;
    notifyListeners();
  }

  @override
  void selecionarRevisao(OpcaoRevisao? revisao) {
    _revisao = revisao;
    notifyListeners();
  }

  @override
  Future<RegistroConhecimento?> salvarRascunho() async {
    if (_salvando || validarTitulo(tituloController.text) != null) return null;
    final registro = await _salvar(StatusRegistro.rascunho);
    if (registro != null) {
      _rascunhoSalvoEm = registro.salvoEm;
      notifyListeners();
    }
    return registro;
  }

  @override
  Future<RegistroConhecimento?> publicar() async {
    if (_salvando || !_formularioValido) return null;
    final registro = await _salvar(StatusRegistro.publicado);
    if (registro != null) _limpar();
    return registro;
  }

  Future<RegistroConhecimento?> _salvar(StatusRegistro status) async {
    _salvando = true;
    notifyListeners();

    final agora = DateTime.now();
    final titulo = tituloController.text.trim();
    final conteudo = conhecimentoController.text.trim();
    try {
      if (status == StatusRegistro.rascunho) {
        throw const ApiException(501, 'Rascunho não persistido neste MVP.');
      }
      final result = await OraculoApi.instance.registrarConhecimento({
        'title': titulo,
        'content': conteudo,
        'date': agora.toIso8601String().substring(0, 10),
        'visibility': 'internal',
      });
      if (_descartado) return null;
      if (result is! Map || result['source_id'] == null) {
        throw const FormatException(
          'Resposta de registro inesperada; confira a biblioteca.',
        );
      }
      return RegistroConhecimento(
        id: result['source_id'].toString(),
        titulo: titulo,
        categoria: _categoria,
        conteudo: conteudo,
        publico: _publico,
        revisao: _revisao,
        status: status,
        salvoEm: agora,
        statusApi: result['status']?.toString(),
      );
    } finally {
      if (!_descartado) {
        _salvando = false;
        notifyListeners();
      }
    }
  }

  void _limpar() {
    tituloController.clear();
    conhecimentoController.clear();
    _categoria = 'Experiência';
    _publico = 'Interno';
    _revisao = null;
    _rascunhoSalvoEm = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _descartado = true;
    tituloController.dispose();
    conhecimentoController.dispose();
    super.dispose();
  }
}
