import 'package:flutter/widgets.dart';

import '../../data/mock/mock_config.dart';
import '../../data/mock/mock_registrar.dart';
import 'registrar_contract.dart';

/// Implementação do [RegistrarContract]. Salva no "banco" em memória de
/// [MockRegistrar].
class RegistrarController extends ChangeNotifier implements RegistrarContract {
  @override
  final List<String> categorias = MockRegistrar.categorias;
  @override
  final List<String> publicos = MockRegistrar.publicos;
  @override
  final List<OpcaoRevisao> opcoesRevisao = MockRegistrar.opcoesRevisao;
  @override
  final List<String> dicas = MockRegistrar.dicas;

  @override
  final TextEditingController tituloController = TextEditingController();
  @override
  final TextEditingController conhecimentoController = TextEditingController();

  String? _categoria;
  String? _publico;
  OpcaoRevisao? _revisao = MockRegistrar.revisaoPadrao;
  bool _salvando = false;
  bool _descartado = false;
  DateTime? _rascunhoSalvoEm;

  /// Id do rascunho atual, para salvar de novo no mesmo registro.
  String? _rascunhoId;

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
      _rascunhoId = registro.id;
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

    // TODO: enviar para a API.
    await Future<void>.delayed(MockConfig.latencia);
    if (_descartado) return null;

    final agora = DateTime.now();
    final registro = RegistroConhecimento(
      id: _rascunhoId ?? 'registro-${agora.microsecondsSinceEpoch}',
      titulo: tituloController.text.trim(),
      categoria: _categoria,
      conteudo: conhecimentoController.text.trim(),
      publico: _publico,
      revisao: _revisao,
      status: status,
      salvoEm: agora,
    );
    MockRegistrar.salvar(registro);

    _salvando = false;
    notifyListeners();
    return registro;
  }

  void _limpar() {
    tituloController.clear();
    conhecimentoController.clear();
    _categoria = null;
    _publico = null;
    _revisao = MockRegistrar.revisaoPadrao;
    _rascunhoId = null;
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
