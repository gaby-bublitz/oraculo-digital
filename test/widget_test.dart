import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:frontend_flutter/main.dart';

Future<void> _openDemo(WidgetTester tester) async {
  await tester.enterText(
    find.byType(TextFormField).at(0),
    'pessoa@empresa.com',
  );
  await tester.enterText(find.byType(TextFormField).at(1), 'senha-de-teste');
  await tester.tap(find.text('Entrar'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Abrir demonstração'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('shows the sign-in form on a mobile-sized screen', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    expect(find.text('Bem-vindo de volta'), findsOneWidget);
    expect(find.text('Oráculo Digital'), findsNWidgets(2));
    expect(
      tester.widget<EditableText>(find.byType(EditableText).at(1)).obscureText,
      isTrue,
    );

    await tester.tap(find.byTooltip('Mostrar senha'));
    await tester.pumpAndSettle();
    expect(
      tester.widget<EditableText>(find.byType(EditableText).at(1)).obscureText,
      isFalse,
    );
  });

  testWidgets('validates sign-in and opens the demo dashboard', (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    expect(find.text('Bem-vindo de volta'), findsOneWidget);
    expect(find.text('Email corporativo'), findsOneWidget);

    await tester.tap(find.text('Entrar'));
    await tester.pumpAndSettle();
    expect(find.text('Informe seu e-mail.'), findsOneWidget);
    expect(find.text('Informe sua senha.'), findsOneWidget);

    await tester.enterText(
      find.byType(TextFormField).at(0),
      'pessoa@empresa.com',
    );
    await tester.enterText(find.byType(TextFormField).at(1), 'senha-de-teste');
    await tester.tap(find.text('Entrar'));
    await tester.pumpAndSettle();
    expect(find.text('Acesso de demonstração'), findsOneWidget);

    await tester.tap(find.text('Abrir demonstração'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Pergunte.'), findsOneWidget);
    expect(find.text('O que você precisa saber?'), findsOneWidget);

    await tester.tap(find.text('Fazer uma pergunta'));
    await tester.pumpAndSettle();

    expect(find.text('Operações & Produto'), findsOneWidget);
    expect(find.text('RESPOSTA DO ORÁCULO'), findsOneWidget);
  });

  testWidgets('publishes knowledge only after required fields are filled', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();
    await _openDemo(tester);

    await tester.tap(find.text('Registrar').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Publicar conhecimento'));
    await tester.pumpAndSettle();

    expect(find.text('Este campo é obrigatório.'), findsNWidgets(2));
    expect(find.text('Registro pronto para publicar.'), findsNothing);

    await tester.enterText(
      find.byType(TextFormField).at(0),
      'Diagnóstico de produção',
    );
    await tester.enterText(
      find.byType(TextFormField).at(1),
      'Verifique os logs e compare a última versão publicada.',
    );
    await tester.ensureVisible(find.text('Publicar conhecimento'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Publicar conhecimento'));
    await tester.pumpAndSettle();

    expect(find.text('Registro pronto para publicar.'), findsOneWidget);
  });

  testWidgets('connects a source and filters the team list', (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();
    await _openDemo(tester);

    await tester.tap(find.text('Fontes').first);
    await tester.pumpAndSettle();
    expect(find.text('Fontes conectadas'), findsOneWidget);

    await tester.tap(find.text('Conectar nova fonte'));
    await tester.pumpAndSettle();
    expect(
      find.text(
        'Fonte adicionada. A sincronização ainda não está configurada.',
      ),
      findsOneWidget,
    );

    await tester.tap(find.text('Equipe').first);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'Lucas');
    await tester.pumpAndSettle();

    expect(find.text('Lucas Rocha'), findsOneWidget);
    expect(find.text('Ana Costa'), findsNothing);
  });
}
