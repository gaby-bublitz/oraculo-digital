import 'package:flutter/widgets.dart';

import '../../data/mock/mock_config.dart';
import '../../data/mock/mock_inicio.dart';
import 'inicio_contract.dart';

/// Implementação do [InicioContract] com dados mockados.
class InicioController extends ChangeNotifier implements InicioContract {
  @override
  final List<String> sugestoes = MockInicio.sugestoes;

  @override
  final TextEditingController perguntaController = TextEditingController();

  ResumoConhecimento? _resumo;
  bool _carregandoResumo = false;
  bool _descartado = false;

  @override
  ResumoConhecimento? get resumo => _resumo;
  @override
  bool get carregandoResumo => _carregandoResumo;

  @override
  Future<void> carregarResumo() async {
    _carregandoResumo = true;
    notifyListeners();

    // TODO: trocar o mock pela API.
    await Future<void>.delayed(MockConfig.latencia);
    if (_descartado) return;

    _resumo = MockInicio.resumo;
    _carregandoResumo = false;
    notifyListeners();
  }

  @override
  void usarSugestao(String sugestao) {
    perguntaController.text = sugestao;
    perguntaController.selection = TextSelection.collapsed(
      offset: sugestao.length,
    );
  }

  @override
  Future<String?> enviarPergunta() async {
    final pergunta = perguntaController.text.trim();
    if (pergunta.isEmpty) return null;
    perguntaController.clear();
    return pergunta;
  }

  @override
  void dispose() {
    _descartado = true;
    perguntaController.dispose();
    super.dispose();
  }
}
