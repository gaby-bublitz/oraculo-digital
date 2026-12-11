import 'package:flutter/foundation.dart';

import '../../data/api/oraculo_api.dart';
import '../../shared/models/tipo_fonte.dart';
import '../../shared/utils/formatadores.dart';
import 'fontes_contract.dart';

/// Implementação do [FontesContract] com dados da API.
class FontesController extends ChangeNotifier implements FontesContract {
  List<FonteConhecimento> _todas = const [];
  ResumoFontes? _resumo;
  bool _carregando = false;
  @override
  String? erro;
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

    erro = null;
    try {
      final rows = OraculoApi.sourceRows(await OraculoApi.instance.fontes());
      if (_descartado) return;
      _todas = rows
          .where((f) => f['active'] == true)
          .map(
            (f) => FonteConhecimento(
              id: f['source_id'].toString(),
              nome: f['title'].toString(),
              tipo: switch (f['type']) {
                'document' => TipoFonte.documento,
                'whatsapp' => TipoFonte.conversa,
                'email' => TipoFonte.email,
                'experience' => TipoFonte.experiencia,
                _ => throw const FormatException('Tipo de fonte desconhecido'),
              },
              ultimaSincronizacao: DateTime.parse(f['date'].toString()),
              acesso: f['visibility'] == 'internal' ? 'Interno' : 'Restrito',
              status: f['status']?.toString() ?? 'não informado',
            ),
          )
          .toList();
      _resumo = ResumoFontes(
        fontesConectadas: _todas.length,
        trechosDisponiveis: 0,
        ultimaSincronizacao: DateTime.now(),
      );
    } catch (e) {
      if (_descartado) return;
      _todas = [];
      _resumo = null;
      erro = e.toString();
    } finally {
      if (!_descartado) {
        _carregando = false;
        notifyListeners();
      }
    }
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
