import 'package:flutter/material.dart';

import '../../app/app_theme.dart';

/// Tabela de texto sem bordas: primeira coluna em destaque, demais em cinza.
///
/// Em larguras < 560 px mostra só as [colunasCompactas] primeiras colunas.
class TabelaSimples extends StatelessWidget {
  const TabelaSimples({
    super.key,
    required this.colunas,
    required this.linhas,
    this.textoVazio = 'Nada encontrado.',
    this.colunasCompactas = 2,
  });

  final List<String> colunas;
  final List<List<String>> linhas;
  final String textoVazio;
  final int colunasCompactas;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final compacto = constraints.maxWidth < 560;
        List<String> visiveis(List<String> celulas) =>
            compacto ? celulas.take(colunasCompactas).toList() : celulas;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _Linha(celulas: visiveis(colunas), cabecalho: true),
            if (linhas.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 24),
                child: Text(
                  textoVazio,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textoSuave,
                  ),
                ),
              ),
            for (final linha in linhas) _Linha(celulas: visiveis(linha)),
          ],
        );
      },
    );
  }
}

class _Linha extends StatelessWidget {
  const _Linha({required this.celulas, this.cabecalho = false});

  final List<String> celulas;
  final bool cabecalho;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: cabecalho ? 6 : 14),
      child: Row(
        children: [
          for (var i = 0; i < celulas.length; i++)
            Expanded(
              child: Text(
                celulas[i],
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: cabecalho ? 10 : 12,
                  color: cabecalho || i > 0
                      ? AppColors.textoSuave
                      : AppColors.preto,
                  fontWeight: !cabecalho && i == 0
                      ? FontWeight.w500
                      : FontWeight.w400,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
