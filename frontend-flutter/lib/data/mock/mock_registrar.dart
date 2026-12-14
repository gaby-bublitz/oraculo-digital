import '../../features/registrar/registrar_contract.dart';

/// Dados mockados da tela Compartilhar conhecimento.
abstract final class MockRegistrar {
  static const List<String> categorias = [
    'Processos e boas práticas',
    'Decisões',
    'Aprendizados',
    'Ferramentas e acessos',
  ];

  static const List<String> publicos = [
    'Toda a equipe',
    'Equipe de Produto',
    'Equipe de Engenharia',
    'Equipe de Operações',
  ];

  static const OpcaoRevisao revisaoPadrao = OpcaoRevisao(
    rotulo: 'A cada 90 dias',
    dias: 90,
  );

  static const List<OpcaoRevisao> opcoesRevisao = [
    OpcaoRevisao(rotulo: 'A cada 30 dias', dias: 30),
    revisaoPadrao,
    OpcaoRevisao(rotulo: 'A cada 180 dias', dias: 180),
    OpcaoRevisao(rotulo: 'Sem revisão programada'),
  ];

  static const List<String> dicas = [
    'Dê contexto ao assunto',
    'Escreva passos objetivos',
    'Inclua referências',
    'Defina quem pode acessar',
  ];

  /// "Banco" em memória: os registros salvos duram enquanto o app estiver
  /// aberto.
  static final List<RegistroConhecimento> registros = [];

  /// Insere ou atualiza (mesmo id) um registro.
  static void salvar(RegistroConhecimento registro) {
    final i = registros.indexWhere((r) => r.id == registro.id);
    if (i >= 0) {
      registros[i] = registro;
    } else {
      registros.add(registro);
    }
  }
}
