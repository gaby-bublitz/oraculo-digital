import 'package:flutter/foundation.dart';

import '../../data/mock/mock_config.dart';
import '../../data/mock/mock_equipe.dart';
import '../../shared/utils/validadores.dart';
import 'equipe_contract.dart';

/// Implementação do [EquipeContract] com dados mockados.
class EquipeController extends ChangeNotifier implements EquipeContract {
  @override
  final List<String> grupos = MockEquipe.grupos;

  List<Membro> _membros = const [];
  ResumoEquipe? _resumo;
  bool _carregando = false;
  bool _descartado = false;

  @override
  bool get carregando => _carregando;
  @override
  ResumoEquipe? get resumo => _resumo;
  @override
  List<Membro> get membros => List.unmodifiable(_membros);

  @override
  String? validarEmailConvite(String? valor) {
    final email = valor?.trim().toLowerCase() ?? '';
    if (email.isEmpty) return 'Digite o e-mail';
    if (!emailValido(email)) return 'Digite um e-mail válido';
    if (_membros.any((m) => m.email.toLowerCase() == email)) {
      return 'Essa pessoa já faz parte do espaço';
    }
    return null;
  }

  @override
  Future<void> carregar() async {
    _carregando = true;
    notifyListeners();

    // TODO: trocar o mock pela API.
    await Future<void>.delayed(MockConfig.latencia);
    if (_descartado) return;

    _membros = [...MockEquipe.membros];
    _resumo = MockEquipe.resumo;
    _carregando = false;
    notifyListeners();
  }

  @override
  Future<bool> convidar({
    required String email,
    required String grupo,
    required PapelMembro papel,
  }) async {
    if (validarEmailConvite(email) != null) return false;
    final normalizado = email.trim().toLowerCase();

    // TODO: enviar o convite pela API.
    await Future<void>.delayed(MockConfig.latencia);
    if (_descartado) return false;

    _membros = [
      ..._membros,
      Membro(
        id: 'convite-${DateTime.now().microsecondsSinceEpoch}',
        nome: normalizado,
        email: normalizado,
        grupo: grupo,
        papel: papel,
        situacao: SituacaoMembro.conviteEnviado,
      ),
    ];
    final r = _resumo;
    if (r != null) {
      _resumo = r.copyWith(
        pessoasNoEspaco: r.pessoasNoEspaco + 1,
        convitesPendentes: r.convitesPendentes + 1,
      );
    }
    notifyListeners();
    return true;
  }

  @override
  void dispose() {
    _descartado = true;
    super.dispose();
  }
}
