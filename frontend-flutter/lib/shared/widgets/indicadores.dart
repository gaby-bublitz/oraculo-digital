import 'package:flutter/material.dart';

import '../../app/app_theme.dart';
import 'cartao.dart';

/// Um número de destaque com legenda ("24 / Fontes conectadas").
class Indicador {
  const Indicador({required this.valor, required this.rotulo});

  final String valor;
  final String rotulo;
}

/// Linha de cards de indicadores. Em telas estreitas empilha os cards.
class GradeIndicadores extends StatelessWidget {
  const GradeIndicadores({super.key, required this.itens});

  final List<Indicador> itens;

  @override
  Widget build(BuildContext context) {
    final cards = [for (final i in itens) _CardIndicador(indicador: i)];

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 600) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final c in cards) ...[c, const SizedBox(height: 10)],
            ],
          );
        }
        return Row(
          children: [
            for (var i = 0; i < cards.length; i++) ...[
              if (i > 0) const SizedBox(width: 10),
              Expanded(child: cards[i]),
            ],
          ],
        );
      },
    );
  }
}

class _CardIndicador extends StatelessWidget {
  const _CardIndicador({required this.indicador});

  final Indicador indicador;

  @override
  Widget build(BuildContext context) {
    return Cartao(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            indicador.valor,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 14),
          Text(
            indicador.rotulo,
            style: const TextStyle(fontSize: 11, color: AppColors.textoSuave),
          ),
        ],
      ),
    );
  }
}
