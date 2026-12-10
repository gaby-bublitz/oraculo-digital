import 'package:flutter/material.dart';

import 'app_routes.dart';
import 'app_theme.dart';

class OraculoApp extends StatelessWidget {
  const OraculoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Oráculo Digital',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      initialRoute: AppRoutes.initial,
      routes: AppRoutes.routes,
      onGenerateInitialRoutes: AppRoutes.onGenerateInitialRoutes,
      onUnknownRoute: AppRoutes.onUnknownRoute,
    );
  }
}
