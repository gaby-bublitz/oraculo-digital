import 'package:flutter/foundation.dart';

import '../../data/mock/mock_config.dart';
import '../../data/mock/mock_fontes.dart';
import '../../shared/models/tipo_fonte.dart';
import '../../shared/utils/formatadores.dart';
import 'fontes_contract.dart';

/// Implementação do [FontesContract] com dados mockados.
class FontesController extends ChangeNotifier implements FontesContract {
  List<FonteConhecimento> _todas = const [];
  ResumoFontes? _resumo;
  bool _carregando = false;
  bool _descartado = false;
  TipoFonte? _filtroTipo;
  String _busca = '';

  @override
  bool get carregando => _carregando;
  @override
  ResumoFontes? get resumo => _resumo;
  @override
  int get totalFontes => _resumo?.fontesConectadas ?? 0;
  @override
  TipoFonte? get filtroTipo => _filtroTipo;
  @override
  String get busca => _busca;

  @override
  List<FonteConhecimento> get fontes {
    final termo = normalizarTexto(_busca.trim());
    return _todas.where((f) {
      if (_filtroTipo != null && f.tipo != _filtroTipo) return false;
      return termo.isEmpty || normalizarTexto(f.nome).contains(termo);
    }).toList();
  }

  @override
  Future<void> carregar() async {
    _carregando = true;
    notifyListeners();

    // TODO: trocar o mock pela API.
    await Future<void>.delayed(MockConfig.latencia);
    if (_descartado) return;

    _todas = MockFontes.fontesPermitidas();
    _resumo = MockFontes.resumo();
    _carregando = false;
    notifyListeners();
  }

  @override
  void filtrarPorTipo(TipoFonte? tipo) {
    _filtroTipo = tipo;
    notifyListeners();
  }

  @override
  void buscar(String termo) {
    _busca = termo;
    notifyListeners();
  }

  @override
  void dispose() {
    _descartado = true;
    super.dispose();
  }
}
