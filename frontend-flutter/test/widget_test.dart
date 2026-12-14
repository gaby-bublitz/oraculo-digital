import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:frontend_flutter/data/api/oraculo_api.dart';
import 'package:frontend_flutter/app/app.dart';
import 'package:frontend_flutter/app/app_theme.dart';
import 'package:frontend_flutter/data/mock/mock_configuracoes.dart';
import 'package:frontend_flutter/data/mock/mock_perguntar.dart';
import 'package:frontend_flutter/data/mock/mock_sessao.dart';
import 'package:frontend_flutter/features/configuracoes/configuracoes_controller.dart';
import 'package:frontend_flutter/features/equipe/equipe_contract.dart';
import 'package:frontend_flutter/features/equipe/equipe_controller.dart';
import 'package:frontend_flutter/features/fontes/fontes_controller.dart';
import 'package:frontend_flutter/features/inicio/inicio_contract.dart';
import 'package:frontend_flutter/features/login/login_controller.dart';
import 'package:frontend_flutter/features/perguntar/perguntar_contract.dart';
import 'package:frontend_flutter/features/perguntar/perguntar_controller.dart';
import 'package:frontend_flutter/features/registrar/registrar_controller.dart';
import 'package:frontend_flutter/shared/models/tipo_fonte.dart';
import 'package:frontend_flutter/shared/navigation/app_menu.dart';
import 'package:frontend_flutter/shared/utils/formatadores.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  setUpAll(() => AppTheme.usarGoogleFonts = false);
  final api = OraculoApi.instance;
  final source = <String, dynamic>{
    'source_id': 'test-source',
    'source_version_id': 'test-version',
    'title': 'Manual de acesso',
    'type': 'document',
    'date': '2026-12-01',
    'visibility': 'internal',
    'active': true,
    'status': 'completed',
    'current': true,
    'locator': 'Texto',
  };
  setUp(() {
    api.logout();
    api.clientForTests = MockClient((request) async {
      http.Response json(Object data, [int status = 200]) => http.Response(
        jsonEncode(data),
        status,
        headers: {'content-type': 'application/json; charset=utf-8'},
      );
      final path = request.url.path;
      if (path == '/api/auth/login') {
        final payload = jsonDecode(request.body) as Map;
        if (payload['password'] != '12345678')
          return json({'error': 'invalid'}, 401);
        return json({'accessToken': 'token-de-teste'});
      }
      if (request.headers['authorization'] != 'Bearer token-de-teste')
        return json({}, 401);
      if (path == '/api/sources') return json([source]);
      if (path == '/api/knowledge')
        return json({...source, 'type': 'experience'}, 201);
      if (path == '/api/chat/ask') {
        final question = (jsonDecode(request.body) as Map)['question']
            .toString();
        if (question.contains('divergência'))
          return json({
            'status': 'conflict',
            'answer': 'Fontes divergem',
            'sources': [source],
            'divergences': ['Prazos diferentes'],
          });
        if (question.contains('sem resposta'))
          return json({
            'status': 'insufficient_evidence',
            'answer': 'Sem evidência',
            'sources': [],
          });
        if (question.contains('timeout')) return json({}, 504);
        return json({
          'status': 'answered',
          'answer': 'Abra um chamado de acesso.',
          'sources': [source],
          'divergences': [],
        });
      }
      return json({}, 404);
    });
  });
  tearDown(() {
    api.clientForTests?.close();
    api.clientForTests = null;
    api.logout();
  });
  Future<void> autenticar() async {
    await api.login('teste@empresa.com', '12345678');
  }

  group('LoginController (LoginContract)', () {
    final c = LoginController();

    test('valida email', () {
      expect(c.validarEmail(''), 'Digite seu e-mail');
      expect(c.validarEmail('abc'), 'Digite um e-mail válido');
      expect(c.validarEmail('voce@empresa.com'), isNull);
    });

    test('valida senha', () {
      expect(c.validarSenha(''), 'Digite sua senha');
      expect(c.validarSenha('1234567'), isNotNull);
      expect(c.validarSenha('12345678'), isNull);
    });

    test('alterna visibilidade da senha', () {
      expect(c.senhaOculta, isTrue);
      c.alternarSenhaOculta();
      expect(c.senhaOculta, isFalse);
    });
  });

  group('formatadores', () {
    test('números e datas', () {
      const r = ResumoConhecimento(
        trechosIndexados: 12400,
        fontesDisponiveis: 0.98,
        perguntasRespondidasMes: 342,
      );
      expect(r.trechosIndexadosFormatado, '12,4 mil');
      expect(r.fontesDisponiveisFormatado, '98%');
      expect(formatarMilhar(12400), '12.400');
      expect(formatarData(DateTime(2026, 8, 5)), '05 ago. 2026');
    });

    test('tempo relativo', () {
      final agora = DateTime(2026, 12, 9, 12);
      String ha(Duration d) =>
          formatarTempoRelativo(agora.subtract(d), agora: agora);
      expect(ha(const Duration(seconds: 10)), 'Agora');
      expect(ha(const Duration(minutes: 3)), 'Há 3 min');
      expect(ha(const Duration(hours: 1)), 'Há 1 h');
      expect(ha(const Duration(days: 2)), 'Há 2 dias');
    });
  });

  group('PerguntarController (PerguntarContract)', () {
    test('mock escolhe o tipo de resposta por palavra-chave', () {
      final release = MockPerguntar.responder('Como publicar uma nova versão?');
      expect(release, isA<RespostaComFontes>());
      expect((release as RespostaComFontes).passos, hasLength(4));

      final ferias = MockPerguntar.responder('Como solicitar FÉRIAS?');
      expect((ferias as RespostaComFontes).introducao, contains('férias'));

      final remoto = MockPerguntar.responder(
        'Quantos dias posso trabalhar remotamente?',
      );
      expect(remoto, isA<RespostaDivergente>());
      expect(
        (remoto as RespostaDivergente).fontes.map((f) => f.trecho),
        everyElement(isNotNull),
      );

      // Sem palavra-chave: não inventa, responde que não encontrou.
      final semResposta = MockPerguntar.responder(
        'Qual ferramenta será usada no próximo semestre?',
      );
      expect(semResposta, isA<RespostaNaoEncontrada>());
      expect(
        (semResposta as RespostaNaoEncontrada).sugestoes,
        SugestaoResposta.values,
      );
    });

    test('histórico começa vazio, sem mock', () async {
      final c = PerguntarController();
      await c.iniciar();
      expect(c.conversa, isEmpty);
      c.dispose();
    });
    test('consulta autenticada com fontes e data', () async {
      await autenticar();
      final c = PerguntarController();
      await c.perguntar('Como pedir acesso?');
      final resposta = c.conversa.single.resposta as RespostaComFontes;
      expect(resposta.introducao, contains('acesso'));
      expect(resposta.fontes.single.titulo, 'Manual de acesso');
      expect(resposta.fontes.single.localizador, 'Texto');
      c.dispose();
    });
    test('divergência, falta de evidências e erro não são simulados', () async {
      await autenticar();
      final c = PerguntarController();
      await c.perguntar('divergência');
      expect(c.conversa.last.resposta, isA<RespostaDivergente>());
      await c.solicitarRevisao(c.conversa.last.id);
      expect(c.conversa.last.revisaoSolicitada, isFalse);
      await c.perguntar('sem resposta');
      expect(c.conversa.last.resposta, isA<RespostaNaoEncontrada>());
      await c.perguntar('timeout');
      expect(
        (c.conversa.last.resposta as RespostaNaoEncontrada).titulo,
        contains('Não foi possível'),
      );
      expect(c.enviando, isFalse);
      c.dispose();
    });
    test('mensagem vazia não é enviada', () async {
      final c = PerguntarController();
      expect(await c.enviarMensagem(), isFalse);
      expect(c.conversa, isEmpty);
      c.dispose();
    });
  });

  group('ConfiguracoesController (ConfiguracoesContract)', () {
    setUp(() {
      MockConfiguracoes.salvas = MockConfiguracoes.padrao;
    });
    tearDown(() {
      MockConfiguracoes.salvas = MockConfiguracoes.padrao;
      MockSessao.workspace = const Workspace(
        nome: 'Equipe Produto',
        ambiente: 'Ambiente de demonstração',
      );
    });

    test('alterar marca mudanças e cancelar desfaz', () async {
      final c = ConfiguracoesController();
      await c.carregar();
      expect(c.temAlteracoes, isFalse);

      c.alterar((x) => x.copyWith(loginGoogle: false));
      c.nomeController.text = 'Equipe Nova';
      expect(c.temAlteracoes, isTrue);
      expect(c.configuracoes!.nome, 'Equipe Nova');

      c.descartarAlteracoes();
      expect(c.temAlteracoes, isFalse);
      expect(c.nomeController.text, 'Equipe Produto');
      expect(c.configuracoes!.loginGoogle, isTrue);
    });

    test('salvar valida o nome e atualiza o workspace do menu', () async {
      final c = ConfiguracoesController();
      await c.carregar();

      c.nomeController.text = '  ';
      expect(await c.salvar(), isFalse);

      c.nomeController.text = '  Equipe Plataforma ';
      expect(await c.salvar(), isTrue);
      expect(c.temAlteracoes, isFalse);
      expect(MockConfiguracoes.salvas.nome, 'Equipe Plataforma');
      expect(MockSessao.workspace.nome, 'Equipe Plataforma');
    });
  });

  group('FontesController (API)', () {
    test('carrega e filtra fontes reais do contrato HTTP', () async {
      await autenticar();
      final c = FontesController();
      await c.carregar();
      expect(c.erro, isNull);
      expect(c.totalFontes, 1);
      expect(c.fontes.single.nome, 'Manual de acesso');
      c.filtrarPorTipo(TipoFonte.email);
      expect(c.fontes, isEmpty);
      c.dispose();
    });
  });
  group('RegistrarController (API)', () {
    test('valida e publica uma experiência', () async {
      await autenticar();
      final c = RegistrarController();
      expect(await c.publicar(), isNull);
      c.tituloController.text = 'Como fazer deploy';
      c.conhecimentoController.text = 'Abra a PR e aguarde os testes.';
      final registro = await c.publicar();
      expect(registro!.id, 'test-source');
      expect(registro.statusApi, 'completed');
      expect(c.tituloController.text, isEmpty);
      c.dispose();
    });
  });
  test('login inválido não cria sessão; logout limpa o token', () async {
    final c = LoginController();
    c.emailController.text = 'teste@empresa.com';
    c.senhaController.text = 'senha-incorreta';
    expect(await c.entrar(), isFalse);
    expect(api.autenticado, isFalse);
    c.senhaController.text = '12345678';
    expect(await c.entrar(), isTrue);
    expect(api.autenticado, isTrue);
    api.logout();
    expect(api.autenticado, isFalse);
    c.dispose();
  });

  group('EquipeController (EquipeContract)', () {
    test('carrega e convida uma pessoa', () async {
      final c = EquipeController();
      await c.carregar();
      expect(c.membros, hasLength(5));
      expect(c.resumo!.pessoasNoEspaco, 12);

      expect(c.validarEmailConvite('x'), 'Digite um e-mail válido');
      expect(
        c.validarEmailConvite('INTEGRANTE01@empresa.com'),
        'Essa pessoa já faz parte do espaço',
      );

      final ok = await c.convidar(
        email: 'nova@empresa.com',
        grupo: 'Engenharia',
        papel: PapelMembro.editor,
      );
      expect(ok, isTrue);
      expect(c.membros.last.situacao, SituacaoMembro.conviteEnviado);
      expect(c.resumo!.pessoasNoEspaco, 13);
      expect(c.resumo!.convitesPendentes, 3);
    });
  });

  testWidgets('login -> pergunta -> fontes -> sair com HTTP de teste', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1400, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const OraculoApp());
    expect(find.text('Bem-vindo de volta'), findsOneWidget);
    await tester.enterText(
      find.byType(TextFormField).at(0),
      'teste@empresa.com',
    );
    await tester.enterText(find.byType(TextFormField).at(1), '12345678');
    await tester.tap(find.text('Entrar   →'));
    await tester.pumpAndSettle();
    expect(find.text('Visão geral'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Como pedir acesso?');
    await tester.testTextInput.receiveAction(TextInputAction.send);
    await tester.pumpAndSettle();
    expect(find.text('Manual de acesso'), findsOneWidget);
    await tester.tap(find.text('Fontes'));
    await tester.pumpAndSettle();
    expect(find.text('Biblioteca de fontes'), findsOneWidget);
    expect(find.text('Manual de acesso'), findsOneWidget);
    await tester.tap(find.byTooltip('Sair'));
    await tester.pumpAndSettle();
    expect(find.text('Bem-vindo de volta'), findsOneWidget);
    expect(api.autenticado, isFalse);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
