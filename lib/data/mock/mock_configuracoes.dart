import '../../features/configuracoes/configuracoes_contract.dart';
import 'mock_registrar.dart';

/// Dados mockados da tela Configurações.
abstract final class MockConfiguracoes {
  static const List<String> idiomas = [
    'Português (Brasil)',
    'English (US)',
    'Español',
  ];

  static const List<String> formatosResposta = [
    'Passo a passo',
    'Resumo curto',
    'Detalhado',
  ];

  /// Mesmos prazos usados ao registrar um conhecimento.
  static const List<OpcaoRevisao> opcoesRevisao = MockRegistrar.opcoesRevisao;

  static const List<int> opcoesMaxFontes = [2, 3, 5];

  static const List<String> opcoesExpiracaoSessao = [
    '8 horas',
    '24 horas',
    '7 dias',
  ];

  static const ConfiguracoesEspaco padrao = ConfiguracoesEspaco(
    nome: 'Equipe Produto',
    idioma: 'Português (Brasil)',
    descricao:
        'Conhecimento compartilhado entre Produto, Engenharia e Operações.',
    sinalizarDivergencias: true,
    revisao: MockRegistrar.revisaoPadrao,
    formatoResposta: 'Passo a passo',
    maxFontes: 3,
    sugerirPerguntas: true,
    resumoSemanal: true,
    alertaDivergencias: true,
    lembretesRevisao: true,
    avisoConvitesAceitos: false,
    loginGoogle: true,
    expiracaoSessao: '24 horas',
  );

  /// "Banco" em memória: o que foi salvo dura enquanto o app estiver aberto.
  static ConfiguracoesEspaco salvas = padrao;
}
