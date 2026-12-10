import 'package:frontend_flutter/app/app.dart';
import 'package:frontend_flutter/app/app_theme.dart';
import 'package:frontend_flutter/features/inicio/inicio_contract.dart';
import 'package:frontend_flutter/features/login/login_controller.dart';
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

    // Sair volta para o login.
    await tester.tap(find.byTooltip('Sair'));
    await tester.pumpAndSettle();
    expect(find.text('Bem-vindo de volta'), findsOneWidget);
  });
}
