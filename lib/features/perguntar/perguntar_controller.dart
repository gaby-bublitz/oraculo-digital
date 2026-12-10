import 'package:flutter/widgets.dart';

import '../../data/mock/mock_config.dart';
import '../../data/mock/mock_perguntar.dart';
import 'perguntar_contract.dart';

/// Implementação do [PerguntarContract] com respostas mockadas.
class PerguntarController extends ChangeNotifier implements PerguntarContract {
  @override
  final TextEditingController mensagemController = TextEditingController();

  final List<TrocaConversa> _conversa = [];
  bool _enviando = false;
  bool _descartado = false;
  int _proximoId = 1;

  @override
  List<TrocaConversa> get conversa => List.unmodifiable(_conversa);
  @override
  bool get enviando => _enviando;

  @override
  Future<void> iniciar({String? perguntaInicial}) async {
    final pergunta = perguntaInicial?.trim() ?? '';
    _conversa.clear();
    if (pergunta.isEmpty) {
      // TODO: buscar o histórico na API.
      _conversa.addAll(MockPerguntar.historico);
      notifyListeners();
      return;
    }
    await perguntar(pergunta);
  }

  @override
  Future<void> perguntar(String pergunta) async {
    final texto = pergunta.trim();
    if (texto.isEmpty || _enviando) return;

    final troca = TrocaConversa(id: 'troca-${_proximoId++}', pergunta: texto);
    _conversa.add(troca);
    _enviando = true;
    notifyListeners();

    // TODO: chamar o Oráculo de verdade.
    await Future<void>.delayed(MockConfig.latenciaResposta);
    if (_descartado) return;

    _atualizar(troca.id, (t) => t.comResposta(MockPerguntar.responder(texto)));
    _enviando = false;
    notifyListeners();
  }

  @override
  Future<bool> enviarMensagem() async {
    final texto = mensagemController.text.trim();
    if (texto.isEmpty || _enviando) return false;
    mensagemController.clear();
    await perguntar(texto);
    return true;
  }

  @override
  void avaliar(String trocaId, Avaliacao avaliacao) {
    _atualizar(
      trocaId,
      (t) => t.comAvaliacao(t.avaliacao == avaliacao ? null : avaliacao),
    );
    notifyListeners();
  }

  @override
  Future<void> solicitarRevisao(String trocaId) async {
    final troca = _buscar(trocaId);
    if (troca == null || troca.revisaoSolicitada) return;
    // Marca na hora (otimista) para o botão não ser clicado duas vezes.
    _atualizar(trocaId, (t) => t.comRevisaoSolicitada());
    notifyListeners();

    // TODO: abrir o pedido de revisão na API.
    await Future<void>.delayed(MockConfig.latencia);
  }

  @override
  void reformular(String trocaId) {
    final troca = _buscar(trocaId);
    if (troca == null) return;
    mensagemController.text = troca.pergunta;
    mensagemController.selection = TextSelection.collapsed(
      offset: troca.pergunta.length,
    );
  }

  @override
  void novaPergunta() => mensagemController.clear();

  TrocaConversa? _buscar(String id) =>
      _conversa.where((t) => t.id == id).firstOrNull;

  void _atualizar(String id, TrocaConversa Function(TrocaConversa) mudar) {
    final i = _conversa.indexWhere((t) => t.id == id);
    if (i >= 0) _conversa[i] = mudar(_conversa[i]);
  }

  @override
  void dispose() {
    _descartado = true;
    mensagemController.dispose();
    super.dispose();
  }
}
