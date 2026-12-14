import '../../features/perguntar/perguntar_contract.dart';
import '../../shared/models/tipo_fonte.dart';
import '../../shared/utils/formatadores.dart';

/// Dados mockados da tela Perguntar: histórico inicial e respostas
/// escolhidas por palavra-chave.
abstract final class MockPerguntar {
  // ---------- Respostas com fontes ----------

  static final RespostaComFontes _publicarVersao = RespostaComFontes(
    introducao:
        'Para publicar uma nova versão, siga o fluxo de release da equipe:',
    passos: const [
      'Abra uma pull request para a branch principal e solicite a revisão.',
      'Aguarde a aprovação e a conclusão dos testes automatizados.',
      'Crie a tag da versão e acompanhe a execução do pipeline.',
      'Valide a produção e registre a entrega no changelog.',
    ],
    fontes: [
      FonteCitada(
        tipo: TipoFonte.documento,
        titulo: 'Guia de publicação',
        data: DateTime(2026, 8, 5),
      ),
      FonteCitada(
        tipo: TipoFonte.conversa,
        titulo: '#engenharia · Release',
        data: DateTime(2026, 8, 4),
      ),
    ],
    atualizadoEm: DateTime(2026, 8, 5),
  );

  static final RespostaComFontes _ferias = RespostaComFontes(
    introducao: 'Para solicitar férias, siga a política de pessoas:',
    passos: const [
      'Combine o período com sua liderança com pelo menos 30 dias de antecedência.',
      'Registre a solicitação no portal de RH.',
      'Aguarde a aprovação da liderança e do RH.',
      'Avise a equipe no canal do time e atualize sua agenda.',
    ],
    fontes: [
      FonteCitada(
        tipo: TipoFonte.documento,
        titulo: 'Manual do colaborador',
        data: DateTime(2026, 7, 20),
      ),
      FonteCitada(
        tipo: TipoFonte.documento,
        titulo: 'Políticas da empresa',
        data: DateTime(2026, 6, 12),
      ),
    ],
    atualizadoEm: DateTime(2026, 7, 20),
  );

  static final RespostaComFontes _acesso = RespostaComFontes(
    introducao: 'Para pedir acesso a um sistema interno:',
    passos: const [
      'Abra um chamado no portal de TI informando o sistema e o motivo.',
      'Peça a aprovação da sua liderança no próprio chamado.',
      'Aguarde a liberação, normalmente em até 1 dia útil.',
    ],
    fontes: [
      FonteCitada(
        tipo: TipoFonte.email,
        titulo: 'Comunicados internos · Novo portal de TI',
        data: DateTime(2026, 8, 1),
      ),
      FonteCitada(
        tipo: TipoFonte.documento,
        titulo: 'Manual do colaborador',
        data: DateTime(2026, 7, 20),
      ),
    ],
    atualizadoEm: DateTime(2026, 8, 1),
  );

  // ---------- Fontes divergentes ----------

  static final RespostaDivergente _trabalhoRemoto = RespostaDivergente(
    titulo: 'Encontrei duas orientações diferentes.',
    explicacao:
        'As fontes apresentam regras diferentes para trabalho remoto. '
        'Não é possível confirmar qual está em vigor sem uma revisão.',
    fontes: [
      FonteCitada(
        tipo: TipoFonte.documento,
        titulo: 'Política de trabalho híbrido',
        data: DateTime(2026, 6, 12),
        trecho: 'Até 2 dias remotos por semana.',
      ),
      FonteCitada(
        tipo: TipoFonte.email,
        titulo: 'Comunicado de Pessoas',
        data: DateTime(2026, 8, 1),
        trecho: 'Até 3 dias remotos por semana.',
      ),
    ],
    recomendacao: 'Confirme a política atual com a equipe de Pessoas.',
    responsavelRevisao: 'equipe de Pessoas',
  );

  // ---------- Não encontrada (padrão) ----------

  static const RespostaNaoEncontrada _naoEncontrada = RespostaNaoEncontrada(
    titulo: 'Ainda não encontrei essa informação.',
    explicacao:
        'Não há informação suficiente nas fontes disponíveis para o seu '
        'perfil. Para evitar uma resposta incorreta, não vou fazer suposições.',
    sugestoes: SugestaoResposta.values,
    observacao:
        'Nenhuma fonte adicional ou restrita foi exposta nesta consulta.',
  );

  /// Palavras-chave (minúsculas, sem acento) -> resposta.
  static final List<(List<String>, RespostaOraculo)> _respostas = [
    (['publicar', 'versao', 'release', 'deploy'], _publicarVersao),
    (['ferias', 'folga', 'recesso'], _ferias),
    (['acesso', 'permissao', 'sistema'], _acesso),
    (['remot', 'home office', 'hibrid', 'teletrabalho'], _trabalhoRemoto),
  ];

  /// Conversa que já aparece ao abrir a tela sem pergunta.
  static final List<TrocaConversa> historico = [
    TrocaConversa(
      id: 'historico-1',
      pergunta: 'Qual é o processo para publicar uma nova versão?',
      resposta: _publicarVersao,
    ),
  ];

  /// Escolhe a resposta pela primeira palavra-chave encontrada. Sem nenhuma,
  /// responde que não encontrou (o Oráculo não inventa).
  static RespostaOraculo responder(String pergunta) {
    final texto = normalizarTexto(pergunta);
    for (final (palavras, resposta) in _respostas) {
      if (palavras.any(texto.contains)) return resposta;
    }
    return _naoEncontrada;
  }
}
