import 'package:flutter/widgets.dart';

import '../../shared/models/tipo_fonte.dart';
import '../../shared/utils/formatadores.dart';

/// Fonte citada numa resposta do Oráculo.
class FonteCitada {
  const FonteCitada({
    required this.tipo,
    required this.titulo,
    required this.data,
    this.trecho,
    this.localizador,
  });

  final TipoFonte tipo;
  final String titulo;
  final DateTime data;

  /// O que a fonte diz, quando a resposta compara fontes
  /// ("Até 2 dias remotos por semana.").
  final String? trecho;
  final String? localizador;

  /// "Atualizado em 05 ago. 2026", "Mensagem de ...", "Enviado em ...".
  String get detalhe => switch (tipo) {
    TipoFonte.documento => 'Fonte de ${formatarData(data)}',
    TipoFonte.conversa => 'Mensagem de ${formatarData(data)}',
    TipoFonte.experiencia => 'Registrado em ${formatarData(data)}',
    TipoFonte.email => 'Enviado em ${formatarData(data)}',
  };
}

/// O que o Oráculo respondeu. Cada variante tem um card próprio na tela.
sealed class RespostaOraculo {
  const RespostaOraculo();
}

/// Resposta encontrada, com passos e fontes.
final class RespostaComFontes extends RespostaOraculo {
  const RespostaComFontes({
    required this.introducao,
    this.passos = const [],
    required this.fontes,
    required this.atualizadoEm,
  });

  final String introducao;

  /// Passos numerados (pode ser vazio).
  final List<String> passos;
  final List<FonteCitada> fontes;

  /// Data da informação mais recente usada na resposta.
  final DateTime atualizadoEm;

  String get nota =>
      'Fontes acessíveis ao seu perfil · Data da fonte mais recente: ${formatarData(atualizadoEm)}';
}

/// As fontes se contradizem: mostra o que cada uma diz e sugere revisão,
/// sem escolher uma versão.
final class RespostaDivergente extends RespostaOraculo {
  const RespostaDivergente({
    required this.titulo,
    required this.explicacao,
    required this.fontes,
    required this.recomendacao,
    required this.responsavelRevisao,
  });

  final String titulo;
  final String explicacao;

  /// Fontes em conflito, cada uma com seu [FonteCitada.trecho].
  final List<FonteCitada> fontes;

  /// "Confirme a política atual com a equipe de Pessoas."
  final String recomendacao;

  /// Quem recebe o pedido de revisão ("equipe de Pessoas").
  final String responsavelRevisao;
}

/// Caminhos oferecidos quando a resposta não é encontrada.
enum SugestaoResposta {
  reformular('Reformule sua pergunta'),
  consultarFontes('Consulte as fontes'),
  pedirAjuda('Peça ajuda à equipe');

  const SugestaoResposta(this.rotulo);

  final String rotulo;
}

/// Nada encontrado nas fontes do perfil: o Oráculo não inventa e sugere
/// caminhos.
final class RespostaNaoEncontrada extends RespostaOraculo {
  const RespostaNaoEncontrada({
    required this.titulo,
    required this.explicacao,
    required this.sugestoes,
    required this.observacao,
  });

  final String titulo;
  final String explicacao;
  final List<SugestaoResposta> sugestoes;

  /// "Nenhuma fonte adicional ou restrita foi exposta nesta consulta."
  final String observacao;
}

enum Avaliacao { util, naoUtil }

/// Uma pergunta e sua resposta. [resposta] é `null` enquanto o Oráculo pensa.
class TrocaConversa {
  const TrocaConversa({
    required this.id,
    required this.pergunta,
    this.resposta,
    this.avaliacao,
    this.revisaoSolicitada = false,
  });

  final String id;
  final String pergunta;
  final RespostaOraculo? resposta;

  /// Avaliação de uma [RespostaComFontes] ("Esta resposta foi útil?").
  final Avaliacao? avaliacao;

  /// Revisão pedida para uma [RespostaDivergente].
  final bool revisaoSolicitada;

  bool get aguardandoResposta => resposta == null;

  TrocaConversa comResposta(RespostaOraculo resposta) => _copiar(
    resposta: resposta,
    avaliacao: avaliacao,
    revisaoSolicitada: revisaoSolicitada,
  );

  TrocaConversa comAvaliacao(Avaliacao? avaliacao) => _copiar(
    resposta: resposta,
    avaliacao: avaliacao,
    revisaoSolicitada: revisaoSolicitada,
  );

  TrocaConversa comRevisaoSolicitada() => _copiar(
    resposta: resposta,
    avaliacao: avaliacao,
    revisaoSolicitada: true,
  );

  TrocaConversa _copiar({
    required RespostaOraculo? resposta,
    required Avaliacao? avaliacao,
    required bool revisaoSolicitada,
  }) => TrocaConversa(
    id: id,
    pergunta: pergunta,
    resposta: resposta,
    avaliacao: avaliacao,
    revisaoSolicitada: revisaoSolicitada,
  );
}

/// Contrato da tela Perguntar ao Oráculo (rota `/perguntar`).
abstract interface class PerguntarContract implements Listenable {
  // ---------- Estado ----------
  /// Trocas da conversa, da mais antiga para a mais recente.
  List<TrocaConversa> get conversa;

  /// Há uma pergunta aguardando resposta.
  bool get enviando;

  /// Campo "Continue a conversa".
  TextEditingController get mensagemController;

  // ---------- Ações ----------
  /// Abre a conversa. Com [perguntaInicial] (argumento da rota) já faz a
  /// pergunta; sem ela, carrega o histórico.
  Future<void> iniciar({String? perguntaInicial});

  /// Faz uma pergunta e aguarda a resposta.
  Future<void> perguntar(String pergunta);

  /// Envia o texto de [mensagemController]. Retorna `false` se estava vazio.
  Future<bool> enviarMensagem();

  /// Marca se uma [RespostaComFontes] foi útil. Tocar de novo desfaz.
  void avaliar(String trocaId, Avaliacao avaliacao);

  /// Pede revisão das fontes de uma [RespostaDivergente].
  Future<void> solicitarRevisao(String trocaId);

  /// Copia a pergunta da troca para o campo, para ser reescrita.
  void reformular(String trocaId);

  /// Limpa o campo para uma nova pergunta.
  void novaPergunta();

  void dispose();
}
