import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../app/app_routes.dart';
import '../../app/app_theme.dart';
import 'login_contract.dart';
import 'login_controller.dart';
import 'widgets/orbit_sphere.dart';

/// Tela de Login — rota [AppRoutes.login].
class LoginPage extends StatefulWidget {
  const LoginPage({super.key, this.controller});

  /// Permite injetar outra implementação do contrato (ex.: nos testes).
  final LoginContract? controller;

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  late final LoginContract _controller = widget.controller ?? LoginController();
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    // Só descarta o controller que a própria tela criou.
    if (widget.controller == null) _controller.dispose();
    super.dispose();
  }

  Future<void> _entrar() async {
    if (!_formKey.currentState!.validate()) return;
    final ok = await _controller.entrar();
    if (ok && mounted) _irParaInicio();
  }

  Future<void> _entrarComGoogle() async {
    final ok = await _controller.entrarComGoogle();
    if (ok && mounted) _irParaInicio();
  }

  void _irParaInicio() {
    Navigator.pushReplacementNamed(context, AppRoutes.inicio);
  }

  void _emBreve(String recurso) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text('$recurso: em breve')));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: LayoutBuilder(
        builder: (context, constraints) {
          final largo = constraints.maxWidth >= 900;
          return Row(
            children: [
              if (largo) const Expanded(flex: 45, child: _PainelMarca()),
              Expanded(
                flex: 55,
                child: Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(32),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 322),
                      child: ListenableBuilder(
                        listenable: _controller,
                        builder: (context, _) => _formulario(),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _formulario() {
    final c = _controller;
    const rotulo = TextStyle(fontSize: 12, fontWeight: FontWeight.w500);

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Bem-vindo de volta', style: AppTheme.serif(fontSize: 30)),
          const SizedBox(height: 6),
          const Text(
            'Entre para continuar',
            style: TextStyle(fontSize: 12, color: AppColors.textoSecundario),
          ),
          const SizedBox(height: 28),
          const Text('Email corporativo', style: rotulo),
          const SizedBox(height: 8),
          TextFormField(
            controller: c.emailController,
            validator: c.validarEmail,
            keyboardType: TextInputType.emailAddress,
            autofillHints: const [AutofillHints.email],
            textInputAction: TextInputAction.next,
            style: const TextStyle(fontSize: 13),
            decoration: const InputDecoration(hintText: 'voce@empresa.com'),
          ),
          const SizedBox(height: 16),
          const Text('Senha', style: rotulo),
          const SizedBox(height: 8),
          TextFormField(
            controller: c.senhaController,
            validator: c.validarSenha,
            obscureText: c.senhaOculta,
            autofillHints: const [AutofillHints.password],
            onFieldSubmitted: (_) => _entrar(),
            style: const TextStyle(fontSize: 13),
            decoration: InputDecoration(
              suffixIcon: IconButton(
                tooltip: c.senhaOculta ? 'Mostrar senha' : 'Esconder senha',
                iconSize: 18,
                icon: Icon(
                  c.senhaOculta
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                ),
                onPressed: c.alternarSenhaOculta,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              SizedBox(
                width: 18,
                height: 18,
                child: Checkbox(
                  value: c.lembrarDeMim,
                  onChanged: (v) => c.alterarLembrarDeMim(v ?? false),
                  side: const BorderSide(color: AppColors.textoSuave),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: GestureDetector(
                  onTap: () => c.alterarLembrarDeMim(!c.lembrarDeMim),
                  child: const Text(
                    'Lembrar de mim',
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 12),
                  ),
                ),
              ),
              TextButton(
                onPressed: () => _emBreve('Recuperar senha'),
                child: const Text('Esqueceu a senha?'),
              ),
            ],
          ),
          if (c.mensagemErro != null) ...[
            const SizedBox(height: 16),
            Text(
              c.mensagemErro!,
              style: TextStyle(fontSize: 12, color: Colors.red.shade700),
            ),
          ],
          const SizedBox(height: 22),
          FilledButton(
            onPressed: c.carregando ? null : _entrar,
            child: c.carregando
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Text('Entrar   →'),
          ),
          const SizedBox(height: 24),
          const Row(
            children: [
              Expanded(child: Divider(color: AppColors.borda)),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 12),
                child: Text(
                  'ou continue com',
                  style: TextStyle(
                    fontSize: 11,
                    color: AppColors.textoSecundario,
                  ),
                ),
              ),
              Expanded(child: Divider(color: AppColors.borda)),
            ],
          ),
          const SizedBox(height: 12),
          OutlinedButton(
            onPressed: c.carregando ? null : _entrarComGoogle,
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(44),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'G',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                ),
                SizedBox(width: 10),
                Text('Continuar com Google'),
              ],
            ),
          ),
          const SizedBox(height: 28),
          Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              const Text(
                'Não tem conta? ',
                style: TextStyle(
                  fontSize: 12,
                  color: AppColors.textoSecundario,
                ),
              ),
              TextButton(
                onPressed: () => _emBreve('Solicitar acesso'),
                child: const Text('Solicitar acesso'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Painel preto da esquerda com a marca.
class _PainelMarca extends StatelessWidget {
  const _PainelMarca();

  @override
  Widget build(BuildContext context) {
    const branco = Colors.white;
    return Container(
      color: AppColors.preto,
      padding: const EdgeInsets.fromLTRB(48, 32, 48, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Text('{ }', style: TextStyle(color: branco, fontSize: 15)),
              SizedBox(width: 10),
              Text(
                'Oráculo Digital',
                style: TextStyle(
                  color: branco,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          Expanded(
            child: LayoutBuilder(
              builder: (context, box) {
                final tamanho = math.min(
                  math.min(box.maxWidth / 1.1, box.maxHeight),
                  330.0,
                );
                return Align(
                  alignment: Alignment.centerLeft,
                  child: OrbitSphere(size: tamanho),
                );
              },
            ),
          ),
          Text(
            'Pergunte.\nO Oráculo encontra.',
            style: AppTheme.serif(fontSize: 48, color: branco, height: 1.05),
          ),
          const SizedBox(height: 22),
          const SizedBox(
            width: 240,
            child: Text(
              'Respostas confiáveis, com fontes, datas e permissões respeitadas.',
              style: TextStyle(
                color: Color(0xFF9A9A9A),
                fontSize: 11,
                height: 1.7,
              ),
            ),
          ),
          const SizedBox(height: 96),
          const Text(
            '© 2026 Oráculo Digital',
            style: TextStyle(color: Color(0xFF8A8A8A), fontSize: 10),
          ),
        ],
      ),
    );
  }
}
