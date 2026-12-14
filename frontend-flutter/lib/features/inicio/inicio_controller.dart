import 'package:flutter/widgets.dart';

import '../../data/api/oraculo_api.dart';
import 'inicio_contract.dart';

/// Implementação do [InicioContract] com dados da API.
class InicioController extends ChangeNotifier implements InicioContract {
  @override
  final List<String> sugestoes = const [
    'Como solicitar acesso ao ambiente de testes?',
    'Qual o prazo de atendimento?',
    'Quem aprova o acesso?',
  ];

  @override
  final TextEditingController perguntaController = TextEditingController();

  ResumoConhecimento? _resumo;
  bool _carregandoResumo = false;
  bool _descartado = false;
  @override
  String? erro;

  @override
  ResumoConhecimento? get resumo => _resumo;
  @override
  bool get carregandoResumo => _carregandoResumo;

  @override
  Future<void> carregarResumo() async {
    _carregandoResumo = true;
    notifyListeners();

    erro = null;
    try {
      final rows = OraculoApi.sourceRows(await OraculoApi.instance.fontes());
      if (_descartado) return;
      final active = rows.where((f) => f['active'] == true).toList();
      _resumo = ResumoConhecimento(
        trechosIndexados: 0,
        fontesDisponiveis: 0,
        perguntasRespondidasMes: 0,
        fontesRetornadas: active.length,
        fontesIndexadas: active
            .where((f) => f['status'] == 'completed' && f['current'] == true)
            .length,
      );
    } catch (e) {
      if (!_descartado) erro = e.toString();
    } finally {
      if (!_descartado) {
        _carregandoResumo = false;
        notifyListeners();
      }
    }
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
