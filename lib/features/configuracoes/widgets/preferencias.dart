import 'package:flutter/material.dart';

import '../../../app/app_theme.dart';

/// Linha de preferência: título e descrição à esquerda, controle à direita.
class LinhaPreferencia extends StatelessWidget {
  const LinhaPreferencia({
    super.key,
    required this.titulo,
    required this.descricao,
    required this.controle,
  });

  final String titulo;
  final String descricao;
  final Widget controle;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  titulo,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  descricao,
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.textoSuave,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          controle,
        ],
      ),
    );
  }
}

/// "Sempre ativo": preferência que protege as respostas e não pode mudar.
class PilulaFixa extends StatelessWidget {
  const PilulaFixa({super.key, this.rotulo = 'Sempre ativo'});

  final String rotulo;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: 'Não pode ser desativado',
      child: _Pilula(
        destaque: true,
        children: [
          const Icon(Icons.lock_outline, size: 11, color: Color(0xFF555555)),
          const SizedBox(width: 5),
          Text(rotulo),
        ],
      ),
    );
  }
}

/// Pílula que alterna entre "Ativado" e "Desativado" ao clicar.
class PilulaLigaDesliga extends StatelessWidget {
  const PilulaLigaDesliga({
    super.key,
    required this.valor,
    required this.onChanged,
  });

  final bool valor;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      toggled: valor,
      child: Tooltip(
        message: valor ? 'Clique para desativar' : 'Clique para ativar',
        child: _Pilula(
          destaque: valor,
          onTap: () => onChanged(!valor),
          children: [
            Icon(
              valor ? Icons.check : Icons.close,
              size: 11,
              color: valor
                  ? const Color(0xFF555555)
                  : AppColors.textoSecundario,
            ),
            const SizedBox(width: 5),
            Text(valor ? 'Ativado' : 'Desativado'),
          ],
        ),
      ),
    );
  }
}

/// Pílula que abre um menu para escolher entre [opcoes].
class PilulaEscolha<T> extends StatelessWidget {
  const PilulaEscolha({
    super.key,
    required this.valor,
    required this.opcoes,
    required this.rotulo,
    required this.onChanged,
  });

  final T valor;
  final List<T> opcoes;
  final String Function(T) rotulo;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    return MenuAnchor(
      builder: (context, menu, _) => _Pilula(
        destaque: true,
        onTap: () => menu.isOpen ? menu.close() : menu.open(),
        children: [
          Text(rotulo(valor)),
          const SizedBox(width: 2),
          const Icon(Icons.expand_more, size: 14, color: Color(0xFF555555)),
        ],
      ),
      menuChildren: [
        for (final opcao in opcoes)
          MenuItemButton(
            onPressed: () => onChanged(opcao),
            leadingIcon: opcao == valor
                ? const Icon(Icons.check, size: 16)
                : const SizedBox(width: 16),
            child: Text(rotulo(opcao), style: const TextStyle(fontSize: 13)),
          ),
      ],
    );
  }
}

class _Pilula extends StatelessWidget {
  const _Pilula({required this.children, required this.destaque, this.onTap});

  final List<Widget> children;

  /// Fundo cinza (ativo) ou contorno (inativo).
  final bool destaque;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final forma = StadiumBorder(
      side: destaque
          ? BorderSide.none
          : const BorderSide(color: AppColors.borda),
    );
    return Material(
      color: destaque ? const Color(0xFFEFEFEF) : Colors.white,
      shape: forma,
      child: InkWell(
        customBorder: forma,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: DefaultTextStyle.merge(
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w500,
              color: destaque
                  ? const Color(0xFF555555)
                  : AppColors.textoSecundario,
            ),
            child: Row(mainAxisSize: MainAxisSize.min, children: children),
          ),
        ),
      ),
    );
  }
}
