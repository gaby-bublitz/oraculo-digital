import 'package:flutter/widgets.dart';

import '../../data/api/oraculo_api.dart';
import '../../shared/models/tipo_fonte.dart';
import 'perguntar_contract.dart';

/// Implementação do [PerguntarContract] com respostas reais.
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
      // Histórico somente da conversa nesta tela.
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

    try {
      final dados = await OraculoApi.instance.perguntar(texto);
      if (_descartado) return;

      final resposta = _converterResposta(dados);
      _atualizar(troca.id, (t) => t.comResposta(resposta));
    } catch (erro) {
      if (_descartado) return;

      _atualizar(
        troca.id,
        (t) => t.comResposta(
          RespostaNaoEncontrada(
            titulo: 'Não foi possível consultar o Oráculo',
            explicacao: erro.toString(),
            sugestoes: const [SugestaoResposta.reformular],
            observacao: 'Falha na consulta. Nenhuma resposta foi simulada.',
          ),
        ),
      );
    } finally {
      if (!_descartado) {
        _enviando = false;
        notifyListeners();
      }
    }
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
    // Não existe integração de solicitação de revisão neste MVP.
    // Não marcar uma operação que não foi executada no servidor.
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

  RespostaOraculo _converterResposta(Map<String, dynamic> dados) {
    final fontes = <FonteCitada>[];

    for (final item in (dados['sources'] as List? ?? const [])) {
      final fonte = Map<String, dynamic>.from(item as Map);

      final tipo = switch (fonte['type']) {
        'document' => TipoFonte.documento,
        'whatsapp' => TipoFonte.conversa,
        'email' => TipoFonte.email,
        'experience' => TipoFonte.experiencia,
        _ => throw const FormatException('Tipo de fonte desconhecido'),
      };

      fontes.add(
        FonteCitada(
          tipo: tipo,
          titulo: fonte['title'].toString(),
          data: DateTime.parse(fonte['date'].toString()),
          localizador: fonte['locator']?.toString(),
        ),
      );
    }

    final texto = dados['answer']?.toString() ?? '';

    switch (dados['status']) {
      case 'answered':
        if (fontes.isEmpty || texto.isEmpty) {
          throw const FormatException('Resposta sem evidências');
        }

        final dataMaisRecente = fontes
            .map((f) => f.data)
            .reduce((a, b) => a.isAfter(b) ? a : b);

        return RespostaComFontes(
          introducao: texto,
          fontes: fontes,
          atualizadoEm: dataMaisRecente,
        );

      case 'conflict':
        return RespostaDivergente(
          titulo: 'Informações divergentes',
          explicacao: [
            texto,
            ...((dados['divergences'] as List? ?? const []).map(
              (d) => d is Map
                  ? (d['description']?.toString() ?? '')
                  : d is String
                  ? d
                  : '',
            )),
          ].where((s) => s.isNotEmpty).join('\n'),
          fontes: fontes,
          recomendacao: 'Confirme as informações nas fontes apresentadas.',
          responsavelRevisao: 'Não definido pela API',
        );

      case 'insufficient_evidence':
        return RespostaNaoEncontrada(
          titulo: 'Evidências insuficientes',
          explicacao: texto.isEmpty
              ? 'Não há evidências suficientes para responder.'
              : texto,
          sugestoes: const [
            SugestaoResposta.reformular,
            SugestaoResposta.consultarFontes,
          ],
          observacao: 'O Oráculo não encontrou informações suficientes.',
        );

      default:
        throw const FormatException('Status inesperado na resposta da API');
    }
  }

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
