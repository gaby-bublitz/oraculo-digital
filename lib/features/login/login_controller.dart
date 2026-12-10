import 'package:flutter/widgets.dart';

import 'login_contract.dart';

/// Implementação do [LoginContract].
///
/// Ainda não há backend: [entrar] e [entrarComGoogle] simulam a chamada.
/// Troque o corpo desses métodos pela integração real.
class LoginController extends ChangeNotifier implements LoginContract {
  @override
  final TextEditingController emailController = TextEditingController();
  @override
  final TextEditingController senhaController = TextEditingController();

  bool _carregando = false;
  bool _senhaOculta = true;
  bool _lembrarDeMim = false;
  String? _mensagemErro;

  @override
  bool get carregando => _carregando;
  @override
  bool get senhaOculta => _senhaOculta;
  @override
  bool get lembrarDeMim => _lembrarDeMim;
  @override
  String? get mensagemErro => _mensagemErro;

  static final RegExp _emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  @override
  String? validarEmail(String? valor) {
    final email = valor?.trim() ?? '';
    if (email.isEmpty) return 'Digite seu e-mail';
    if (!_emailRegex.hasMatch(email)) return 'Digite um e-mail válido';
    return null;
  }

  @override
  String? validarSenha(String? valor) {
    if (valor == null || valor.isEmpty) return 'Digite sua senha';
    if (valor.length < 8) return 'A senha deve conter pelo menos 8 caracteres';
    return null;
  }

  @override
  void alternarSenhaOculta() {
    _senhaOculta = !_senhaOculta;
    notifyListeners();
  }

  @override
  void alterarLembrarDeMim(bool valor) {
    _lembrarDeMim = valor;
    notifyListeners();
  }

  @override
  Future<bool> entrar() async {
    if (validarEmail(emailController.text) != null ||
        validarSenha(senhaController.text) != null) {
      return false;
    }
    return _autenticar(() async {
      // TODO: chamar a API de autenticação.
      await Future<void>.delayed(const Duration(milliseconds: 700));
      return true;
    });
  }

  @override
  Future<bool> entrarComGoogle() {
    return _autenticar(() async {
      // TODO: integrar o login com Google.
      await Future<void>.delayed(const Duration(milliseconds: 700));
      return true;
    });
  }

  Future<bool> _autenticar(Future<bool> Function() chamada) async {
    _carregando = true;
    _mensagemErro = null;
    notifyListeners();
    try {
      final ok = await chamada();
      if (!ok) _mensagemErro = 'Email ou senha inválidos';
      return ok;
    } catch (_) {
      _mensagemErro = 'Não foi possível entrar. Tente novamente.';
      return false;
    } finally {
      _carregando = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    emailController.dispose();
    senhaController.dispose();
    super.dispose();
  }
}
