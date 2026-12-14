import 'package:flutter/widgets.dart';

import '../../data/mock/mock_config.dart';
import '../../data/mock/mock_configuracoes.dart';
import '../../data/mock/mock_sessao.dart';
import '../../shared/navigation/app_menu.dart';
import 'configuracoes_contract.dart';

/// Implementação do [ConfiguracoesContract]. Salva em [MockConfiguracoes].
class ConfiguracoesController extends ChangeNotifier
    implements ConfiguracoesContract {
  ConfiguracoesController() {
    nomeController.addListener(_sincronizarTextos);
    descricaoController.addListener(_sincronizarTextos);
  }

  @override
  final List<String> idiomas = MockConfiguracoes.idiomas;
  @override
  final List<OpcaoRevisao> opcoesRevisao = MockConfiguracoes.opcoesRevisao;
  @override
  final List<String> formatosResposta = MockConfiguracoes.formatosResposta;
  @override
  final List<int> opcoesMaxFontes = MockConfiguracoes.opcoesMaxFontes;
  @override
  final List<String> opcoesExpiracaoSessao =
      MockConfiguracoes.opcoesExpiracaoSessao;

  @override
  final TextEditingController nomeController = TextEditingController();
  @override
  final TextEditingController descricaoController = TextEditingController();

  ConfiguracoesEspaco? _salvas;
  ConfiguracoesEspaco? _atual;
  AbaConfiguracao _aba = AbaConfiguracao.geral;
  bool _carregando = false;
  bool _salvando = false;
  bool _descartado = false;

  /// Evita tratar como edição o texto que o próprio controller escreve.
  bool _preenchendoTextos = false;

  @override
  bool get carregando => _carregando;
  @override
  bool get salvando => _salvando;
  @override
  AbaConfiguracao get aba => _aba;
  @override
  ConfiguracoesEspaco? get configuracoes => _atual;
  @override
  bool get temAlteracoes => _atual != null && _atual != _salvas;

  @override
  String? validarNome(String? valor) {
    final nome = valor?.trim() ?? '';
    if (nome.isEmpty) return 'Dê um nome ao espaço';
    if (nome.length < 3) return 'Use pelo menos 3 caracteres';
    return null;
  }

  @override
  Future<void> carregar() async {
    _carregando = true;
    notifyListeners();

    // TODO: trocar o mock pela API.
    await Future<void>.delayed(MockConfig.latencia);
    if (_descartado) return;

    _salvas = MockConfiguracoes.salvas;
    _atual = _salvas;
    _preencherTextos(_salvas!);
    _carregando = false;
    notifyListeners();
  }

  @override
  void selecionarAba(AbaConfiguracao aba) {
    _aba = aba;
    notifyListeners();
  }

  @override
  void alterar(
    ConfiguracoesEspaco Function(ConfiguracoesEspaco atual) mudanca,
  ) {
    final atual = _atual;
    if (atual == null) return;
    _atual = mudanca(atual);
    notifyListeners();
  }

  @override
  Future<bool> salvar() async {
    final atual = _atual;
    if (atual == null || _salvando || !temAlteracoes) return false;
    if (validarNome(nomeController.text) != null) return false;

    _salvando = true;
    notifyListeners();

    // TODO: enviar para a API.
    await Future<void>.delayed(MockConfig.latencia);
    if (_descartado) return false;

    final salvas = atual.copyWith(
      nome: atual.nome.trim(),
      descricao: atual.descricao.trim(),
    );
    MockConfiguracoes.salvas = salvas;
    // O nome do espaço aparece no rodapé do menu lateral.
    MockSessao.workspace = Workspace(
      nome: salvas.nome,
      ambiente: MockSessao.workspace.ambiente,
    );

    _salvas = salvas;
    _atual = salvas;
    _preencherTextos(salvas);
    _salvando = false;
    notifyListeners();
    return true;
  }

  @override
  void descartarAlteracoes() {
    final salvas = _salvas;
    if (salvas == null) return;
    _atual = salvas;
    _preencherTextos(salvas);
    notifyListeners();
  }

  void _preencherTextos(ConfiguracoesEspaco c) {
    _preenchendoTextos = true;
    nomeController.text = c.nome;
    descricaoController.text = c.descricao;
    _preenchendoTextos = false;
  }

  void _sincronizarTextos() {
    final atual = _atual;
    if (_preenchendoTextos || atual == null) return;
    final novo = atual.copyWith(
      nome: nomeController.text,
      descricao: descricaoController.text,
    );
    if (novo == atual) return;
    _atual = novo;
    notifyListeners();
  }

  @override
  void dispose() {
    _descartado = true;
    nomeController.dispose();
    descricaoController.dispose();
    super.dispose();
  }
}
