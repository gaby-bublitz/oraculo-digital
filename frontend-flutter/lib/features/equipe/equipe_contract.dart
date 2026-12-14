import 'package:flutter/widgets.dart';

enum PapelMembro {
  administrador('Administrador'),
  editor('Editor'),
  membro('Membro');

  const PapelMembro(this.rotulo);

  final String rotulo;
}

enum SituacaoMembro {
  ativo('Ativo'),
  conviteEnviado('Convite enviado');

  const SituacaoMembro(this.rotulo);

  final String rotulo;
}

/// Uma pessoa do espaço de trabalho.
class Membro {
  const Membro({
    required this.id,
    required this.nome,
    required this.email,
    required this.grupo,
    required this.papel,
    required this.situacao,
  });

  final String id;

  /// Nome exibido (perfil fictício na demonstração).
  final String nome;
  final String email;
  final String grupo;
  final PapelMembro papel;
  final SituacaoMembro situacao;
}

/// Números do topo da tela.
class ResumoEquipe {
  const ResumoEquipe({
    required this.pessoasNoEspaco,
    required this.gruposDeAcesso,
    required this.convitesPendentes,
  });

  final int pessoasNoEspaco;
  final int gruposDeAcesso;
  final int convitesPendentes;

  ResumoEquipe copyWith({int? pessoasNoEspaco, int? convitesPendentes}) =>
      ResumoEquipe(
        pessoasNoEspaco: pessoasNoEspaco ?? this.pessoasNoEspaco,
        gruposDeAcesso: gruposDeAcesso,
        convitesPendentes: convitesPendentes ?? this.convitesPendentes,
      );
}

/// Contrato da tela Pessoas e acesso (rota `/equipe`).
abstract interface class EquipeContract implements Listenable {
  // ---------- Estado ----------
  bool get carregando;

  /// `null` até carregar.
  ResumoEquipe? get resumo;
  List<Membro> get membros;

  /// Grupos de acesso disponíveis para convite.
  List<String> get grupos;

  // ---------- Validação ----------
  /// Valida o e-mail do convite (formato e se a pessoa já está no espaço).
  String? validarEmailConvite(String? valor);

  // ---------- Ações ----------
  Future<void> carregar();

  /// Convida uma pessoa. Retorna `false` se o e-mail for inválido.
  Future<bool> convidar({
    required String email,
    required String grupo,
    required PapelMembro papel,
  });

  void dispose();
}
