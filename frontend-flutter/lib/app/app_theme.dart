import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

abstract final class AppColors {
  static const Color preto = Color(0xFF000000);
  static const Color pretoCard = Color(0xFF0A0A0A);
  static const Color fundo = Color(0xFFF4F4F4);
  static const Color branco = Color(0xFFFFFFFF);
  static const Color borda = Color(0xFFE6E6E6);
  static const Color textoSecundario = Color(0xFF8A8A8A);
  static const Color textoSuave = Color(0xFF6B6B6B);
}

abstract final class AppTheme {
  /// Desligue nos testes para não buscar fontes na rede.
  static bool usarGoogleFonts = true;

  /// Fonte serifada usada nos títulos.
  static TextStyle serif({
    double fontSize = 16,
    Color color = AppColors.preto,
    double? height,
  }) {
    final base = TextStyle(fontSize: fontSize, color: color, height: height);
    return usarGoogleFonts
        ? GoogleFonts.instrumentSerif(textStyle: base)
        : base;
  }

  static ThemeData light() {
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.preto,
        primary: AppColors.preto,
        onPrimary: AppColors.branco,
        surface: AppColors.branco,
      ),
      scaffoldBackgroundColor: AppColors.branco,
    );

    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: const BorderSide(color: AppColors.borda),
    );

    return base.copyWith(
      pageTransitionsTheme: PageTransitionsTheme(
        builders: {
          for (final plataforma in TargetPlatform.values)
            plataforma: const _TransicaoFade(),
        },
      ),
      textTheme: usarGoogleFonts
          ? GoogleFonts.interTextTheme(base.textTheme)
          : base.textTheme,
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.branco,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 15,
        ),
        hintStyle: const TextStyle(
          color: AppColors.textoSecundario,
          fontSize: 13,
        ),
        border: border,
        enabledBorder: border,
        focusedBorder: border.copyWith(
          borderSide: const BorderSide(color: AppColors.preto, width: 1.2),
        ),
        errorBorder: border.copyWith(
          borderSide: BorderSide(color: Colors.red.shade400),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.preto,
          foregroundColor: AppColors.branco,
          minimumSize: const Size.fromHeight(44),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          textStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.preto,
          backgroundColor: AppColors.branco,
          side: const BorderSide(color: AppColors.borda),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          textStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.preto,
          padding: EdgeInsets.zero,
          minimumSize: Size.zero,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          textStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
        ),
      ),
    );
  }
}

/// Troca de tela com fade simples (o menu lateral não "pula" entre rotas).
class _TransicaoFade extends PageTransitionsBuilder {
  const _TransicaoFade();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    return FadeTransition(opacity: animation, child: child);
  }
}
