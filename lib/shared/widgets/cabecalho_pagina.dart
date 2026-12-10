import 'package:flutter/material.dart';

import '../../app/app_theme.dart';

/// Cabeçalho das telas internas: rótulo pequeno, título grande e subtítulo,
/// com uma ação opcional à direita.
class CabecalhoPagina extends StatelessWidget {
  const CabecalhoPagina({
    super.key,
    required this.rotulo,
    required this.titulo,
    required this.subtitulo,
    this.acao,
  });

  final String rotulo;
  final String titulo;
  final String subtitulo;
  final Widget? acao;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                rotulo.toUpperCase(),
                style: const TextStyle(
                  fontSize: 10,
                  color: AppColors.textoSuave,
                  letterSpacing: 0.4,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                titulo,
                style: const TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.w600,
                  height: 1.2,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                subtitulo,
                style: const TextStyle(
                  fontSize: 13,
                  color: AppColors.textoSuave,
                ),
              ),
            ],
          ),
        ),
        if (acao != null) ...[const SizedBox(width: 16), acao!],
      ],
    );
  }
}
