import 'package:flutter/widgets.dart';

/// Contrato da tela de Login (rota `/login`).
///
/// A [LoginPage] só conhece este contrato: qualquer implementação
/// (a real, que chama a API, ou uma falsa nos testes) pode ser injetada.
abstract interface class LoginContract implements Listenable {
  // ---------- Estado ----------
  TextEditingController get emailController;
  TextEditingController get senhaController;

  /// Login em andamento (desabilita os botões e mostra o carregamento).
  bool get carregando;

  /// Se a senha está escondida no campo.
  bool get senhaOculta;

  bool get lembrarDeMim;

  /// Erro vindo da autenticação (não de validação de campo).
  String? get mensagemErro;

  // ---------- Validação ----------
  String? validarEmail(String? valor);
  String? validarSenha(String? valor);

  // ---------- Ações ----------
  void alternarSenhaOculta();
  void alterarLembrarDeMim(bool valor);

  /// Autentica com email e senha. Retorna `true` se deu certo.
  Future<bool> entrar();

  /// Autentica com a conta Google. Retorna `true` se deu certo.
  Future<bool> entrarComGoogle();

  void dispose();
}
