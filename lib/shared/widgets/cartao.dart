import 'package:flutter/material.dart';

import '../../app/app_theme.dart';

/// Cartão arredondado das telas internas (branco ou preto).
class Cartao extends StatelessWidget {
  const Cartao({
    super.key,
    required this.child,
    this.escuro = false,
    this.padding = const EdgeInsets.all(22),
  });

  final Widget child;
  final bool escuro;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: escuro ? AppColors.pretoCard : Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: child,
    );
  }
}
