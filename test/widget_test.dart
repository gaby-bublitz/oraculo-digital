import 'package:frontend_flutter/app/app.dart';
import 'package:frontend_flutter/app/app_theme.dart';
import 'package:frontend_flutter/data/mock/mock_configuracoes.dart';
import 'package:frontend_flutter/data/mock/mock_perguntar.dart';
import 'package:frontend_flutter/data/mock/mock_registrar.dart';
import 'package:frontend_flutter/data/mock/mock_sessao.dart';
import 'package:frontend_flutter/features/configuracoes/configuracoes_controller.dart';
import 'package:frontend_flutter/features/equipe/equipe_contract.dart';
import 'package:frontend_flutter/features/equipe/equipe_controller.dart';
import 'package:frontend_flutter/features/fontes/fontes_controller.dart';
import 'package:frontend_flutter/features/inicio/inicio_contract.dart';
import 'package:frontend_flutter/features/login/login_controller.dart';
import 'package:frontend_flutter/features/perguntar/perguntar_contract.dart';
import 'package:frontend_flutter/features/perguntar/perguntar_controller.dart';
import 'package:frontend_flutter/features/registrar/registrar_contract.dart';
import 'package:frontend_flutter/features/registrar/registrar_controller.dart';
import 'package:frontend_flutter/shared/models/tipo_fonte.dart';
import 'package:frontend_flutter/shared/navigation/app_menu.dart';
import 'package:frontend_flutter/shared/utils/formatadores.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  setUpAll(() => AppTheme.usarGoogleFonts = false);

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

    test('divergência: solicitar revisão uma única vez', () async {
      final c = PerguntarController();
      await c.iniciar(perguntaInicial: 'Posso fazer home office?');
      final troca = c.conversa.single;
      expect(troca.resposta, isA<RespostaDivergente>());

      await c.solicitarRevisao(troca.id);
      expect(c.conversa.single.revisaoSolicitada, isTrue);
    });

    test('reformular copia a pergunta e nova pergunta limpa o campo', () async {
      final c = PerguntarController();
      await c.iniciar(perguntaInicial: 'Pergunta sem resposta');
      c.reformular(c.conversa.single.id);
      expect(c.mensagemController.text, 'Pergunta sem resposta');
      c.novaPergunta();
      expect(c.mensagemController.text, isEmpty);
    });

    test('sem pergunta inicial carrega o histórico', () async {
      final c = PerguntarController();
      await c.iniciar();
      expect(c.conversa, hasLength(1));
      expect(c.conversa.first.aguardandoResposta, isFalse);
    });

    test('pergunta, recebe resposta e avalia', () async {
      final c = PerguntarController();
      await c.iniciar(perguntaInicial: 'Como pedir acesso ao sistema?');
      expect(c.conversa, hasLength(1));
      final troca = c.conversa.single;
      expect(
        (troca.resposta! as RespostaComFontes).introducao,
        contains('acesso'),
      );

      c.avaliar(troca.id, Avaliacao.util);
      expect(c.conversa.single.avaliacao, Avaliacao.util);
      c.avaliar(troca.id, Avaliacao.util); // tocar de novo desfaz
      expect(c.conversa.single.avaliacao, isNull);
    });

    test('mensagem vazia não é enviada', () async {
      final c = PerguntarController();
      c.mensagemController.text = '   ';
      expect(await c.enviarMensagem(), isFalse);
      expect(c.conversa, isEmpty);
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

  group('FontesController (FontesContract)', () {
    test('carrega, filtra por tipo e busca', () async {
      final c = FontesController();
      await c.carregar();
      expect(c.totalFontes, 24);
      expect(c.fontes, hasLength(5));

      c.filtrarPorTipo(TipoFonte.documento);
      expect(c.fontes, hasLength(3));

      c.buscar('politicas'); // sem acento também encontra
      expect(c.fontes.single.nome, 'Políticas da empresa');

      c.filtrarPorTipo(null);
      c.buscar('');
      expect(c.fontes, hasLength(5));
    });
  });

  group('RegistrarController (RegistrarContract)', () {
    test('valida os campos', () {
      final c = RegistrarController();
      expect(c.validarTitulo(''), isNotNull);
      expect(c.validarTitulo('Deploy'), isNull);
      expect(c.validarCategoria(null), isNotNull);
      expect(c.validarConhecimento('curto'), isNotNull);
      expect(c.validarPublico(null), isNotNull);
      expect(c.revisao?.dias, 90); // revisão padrão
    });

    test('rascunho exige só o título e reaproveita o mesmo registro', () async {
      final c = RegistrarController();
      expect(await c.salvarRascunho(), isNull);

      c.tituloController.text = 'Como fazer deploy';
      final primeiro = await c.salvarRascunho();
      final segundo = await c.salvarRascunho();
      expect(primeiro!.status, StatusRegistro.rascunho);
      expect(segundo!.id, primeiro.id);
      expect(c.rascunhoSalvoEm, isNotNull);
    });

    test('publicar exige tudo, salva e limpa o formulário', () async {
      final c = RegistrarController();
      c.tituloController.text = 'Como fazer deploy';
      expect(await c.publicar(), isNull);

      c.selecionarCategoria(c.categorias.first);
      c.selecionarPublico(c.publicos.first);
      c.conhecimentoController.text = '1. Abra a PR. 2. Aguarde os testes.';
      final registro = await c.publicar();

      expect(registro!.status, StatusRegistro.publicado);
      expect(MockRegistrar.registros.map((r) => r.id), contains(registro.id));
      expect(c.tituloController.text, isEmpty);
      expect(c.categoria, isNull);
    });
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

  testWidgets('fluxo completo: login -> telas internas -> sair', (
    tester,
  ) async {
    // Alta o suficiente para a conversa inteira caber sem rolar.
    tester.view.physicalSize = const Size(1400, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const OraculoApp());
    expect(find.text('Bem-vindo de volta'), findsOneWidget);

    // Campos vazios: mostra validação e não navega.
    await tester.tap(find.text('Entrar   →'));
    await tester.pump();
    expect(find.text('Digite seu e-mail'), findsOneWidget);

    await tester.enterText(
      find.byType(TextFormField).at(0),
      'voce@empresa.com',
    );
    await tester.enterText(find.byType(TextFormField).at(1), '12345678');
    await tester.tap(find.text('Entrar   →'));
    await tester.pumpAndSettle();
    expect(find.text('Visão geral'), findsOneWidget);
    expect(find.text('12,4 mil'), findsOneWidget);

    // Pergunta feita na Início chega na tela Perguntar como argumento.
    await tester.enterText(find.byType(TextField), 'Como solicitar férias?');
    await tester.testTextInput.receiveAction(TextInputAction.send);
    await tester.pumpAndSettle();
    expect(find.text('Perguntar ao Oráculo'), findsOneWidget);
    expect(find.text('Como solicitar férias?'), findsOneWidget);
    expect(find.text('Manual do colaborador'), findsOneWidget);

    // Menu lateral -> Fontes.
    await tester.tap(find.text('Fontes'));
    await tester.pumpAndSettle();
    expect(find.text('Biblioteca de fontes'), findsOneWidget);
    expect(find.text('Canal #engenharia'), findsOneWidget);
    expect(find.text('12.400'), findsOneWidget);
    expect(find.textContaining('5 de 24 fontes'), findsOneWidget);

    // Menu lateral -> Registrar: publicar vazio mostra validação.
    await tester.tap(find.text('Registrar'));
    await tester.pumpAndSettle();
    expect(find.text('Compartilhar conhecimento'), findsOneWidget);
    await tester.tap(find.text('Publicar conhecimento'));
    await tester.pump();
    expect(find.text('Dê um título ao registro'), findsOneWidget);
    expect(find.text('Escolha uma categoria'), findsOneWidget);

    // Menu lateral -> Equipe: convida uma pessoa pelo diálogo.
    await tester.tap(find.text('Equipe'));
    await tester.pumpAndSettle();
    expect(find.text('Pessoas e acesso'), findsOneWidget);
    expect(find.text('Integrante 01'), findsOneWidget);
    await tester.tap(find.text('+ Convidar pessoa'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), 'nova@empresa.com');
    await tester.tap(find.text('Enviar convite'));
    await tester.pumpAndSettle();
    expect(find.text('nova@empresa.com'), findsOneWidget); // linha na tabela
    expect(find.text('13'), findsOneWidget); // pessoas no espaço

    // Pergunta com fontes divergentes (feita pela Início).
    await tester.tap(find.text('Início'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byType(TextField),
      'Quantos dias posso trabalhar remotamente?',
    );
    await tester.testTextInput.receiveAction(TextInputAction.send);
    await tester.pumpAndSettle();
    expect(find.text('Nem toda fonte diz a mesma coisa.'), findsOneWidget);
    expect(find.text('Até 2 dias remotos por semana.'), findsOneWidget);
    expect(find.text('Até 3 dias remotos por semana.'), findsOneWidget);
    await tester.tap(find.text('Solicitar revisão'));
    await tester.pumpAndSettle();
    expect(find.text('Revisão solicitada ✓'), findsOneWidget);

    // Pergunta sem resposta nas fontes.
    const duvida = 'Qual ferramenta será usada no próximo semestre?';
    await tester.enterText(find.byType(TextField), duvida);
    await tester.testTextInput.receiveAction(TextInputAction.send);
    await tester.pumpAndSettle();
    expect(find.text('Transparência também é uma resposta.'), findsOneWidget);
    expect(find.text('Ainda não encontrei essa informação.'), findsOneWidget);

    // "Registrar esta dúvida" abre Registrar com a pergunta como título.
    await tester.tap(find.text('Registrar esta dúvida'));
    await tester.pumpAndSettle();
    expect(find.text('Compartilhar conhecimento'), findsOneWidget);
    expect(find.widgetWithText(TextFormField, duvida), findsOneWidget);

    // Configurações: muda uma preferência e salva.
    await tester.tap(find.text('Configurações'));
    await tester.pumpAndSettle();
    expect(find.text('Preferências'), findsOneWidget);
    expect(find.text('Espaço de trabalho'), findsOneWidget);
    await tester.tap(find.text('Ativado')); // Sinalizar divergências
    await tester.pump();
    expect(find.text('Desativado'), findsOneWidget);
    await tester.tap(find.text('Salvar alterações'));
    await tester.pumpAndSettle();
    expect(find.text('Alterações salvas'), findsOneWidget);
    await tester.tap(find.text('Segurança'));
    await tester.pump();
    expect(find.text('Entrar com Google'), findsOneWidget);

    // Sair volta para o login.
    await tester.tap(find.byTooltip('Sair'));
    await tester.pumpAndSettle();
    expect(find.text('Bem-vindo de volta'), findsOneWidget);
  });
}
