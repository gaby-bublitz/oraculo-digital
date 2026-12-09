import 'package:material_ui/material_ui.dart';

void main() {
  runApp(const MyApp());
}

const _ink = Color(0xFF0A0A0A);
const _paper = Color(0xFFF5F5F3);
const _muted = Color(0xFF777774);
const _line = Color(0x14000000);
const _pageViews = [
  _PageInfo(_Page.home, 'Início', 'Visão geral', Icons.home_outlined),
  _PageInfo(
    _Page.ask,
    'Perguntar',
    'Perguntar ao Oráculo',
    Icons.auto_awesome_outlined,
  ),
  _PageInfo(
    _Page.sources,
    'Fontes',
    'Central de fontes',
    Icons.storage_outlined,
  ),
  _PageInfo(
    _Page.capture,
    'Registrar',
    'Registrar conhecimento',
    Icons.add_outlined,
  ),
  _PageInfo(_Page.team, 'Equipe', 'Equipe e acessos', Icons.people_outline),
];

enum _Page { home, ask, sources, capture, team }

class _PageInfo {
  const _PageInfo(this.page, this.label, this.title, this.icon);

  final _Page page;
  final String label;
  final String title;
  final IconData icon;
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Oráculo Digital',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: _paper,
        colorScheme: ColorScheme.fromSeed(
          seedColor: _ink,
          brightness: Brightness.light,
          primary: _ink,
          surface: Colors.white,
        ),
        textTheme: const TextTheme(
          bodyMedium: TextStyle(color: _ink, fontSize: 13),
          bodySmall: TextStyle(color: _muted, fontSize: 11),
          titleMedium: TextStyle(color: _ink, fontWeight: FontWeight.w600),
        ),
        dividerColor: _line,
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: const Color(0xFFF7F7F5),
          hintStyle: const TextStyle(color: Color(0x59000000), fontSize: 13),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 13,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0x1A000000)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0x66000000)),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Colors.redAccent),
          ),
          focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Colors.redAccent),
          ),
        ),
      ),
      home: const _AppEntry(),
    );
  }
}

class _AppEntry extends StatefulWidget {
  const _AppEntry();

  @override
  State<_AppEntry> createState() => _AppEntryState();
}

class _AppEntryState extends State<_AppEntry> {
  bool _demoOpened = false;

  @override
  Widget build(BuildContext context) {
    if (_demoOpened) return const _OraculoShell();
    return _LoginPage(onOpenDemo: () => setState(() => _demoOpened = true));
  }
}

class _LoginPage extends StatefulWidget {
  const _LoginPage({required this.onOpenDemo});

  final VoidCallback onOpenDemo;

  @override
  State<_LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<_LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _rememberMe = false;
  bool _hidePassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  String? _validateEmail(String? value) {
    final email = value?.trim() ?? '';
    if (email.isEmpty) return 'Informe seu e-mail.';
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
      return 'Digite um e-mail válido.';
    }
    return null;
  }

  String? _validatePassword(String? value) {
    if (value == null || value.isEmpty) return 'Informe sua senha.';
    return null;
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final openDemo = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Acesso de demonstração'),
        content: const Text(
          'O projeto ainda não está ligado a um serviço de autenticação. '
          'Continuar abre apenas a demonstração; seu e-mail e sua senha '
          'não serão enviados nem verificados.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Voltar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Abrir demonstração'),
          ),
        ],
      ),
    );
    if (openDemo == true && mounted) widget.onOpenDemo();
  }

  void _showInfo(String title, String message) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Entendi'),
          ),
        ],
      ),
    );
  }

  Widget _buildLoginForm({required bool compact}) {
    final formWidth = compact ? 390.0 : 360.0;
    return Center(
      child: SingleChildScrollView(
        padding: EdgeInsets.symmetric(
          horizontal: compact ? 28 : 40,
          vertical: compact ? 28 : 40,
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: formWidth),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Bem-vindo de volta',
                  textAlign: compact ? TextAlign.center : TextAlign.left,
                  style: TextStyle(
                    fontFamily: 'Georgia',
                    fontSize: compact ? 27 : 29,
                    fontWeight: FontWeight.w400,
                    letterSpacing: -.7,
                    color: _ink,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Entre para continuar',
                  textAlign: compact ? TextAlign.center : TextAlign.left,
                  style: const TextStyle(fontSize: 12, color: _muted),
                ),
                const SizedBox(height: 30),
                const _LoginFieldLabel('Email corporativo'),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _emailController,
                  validator: _validateEmail,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  autofillHints: const [
                    AutofillHints.username,
                    AutofillHints.email,
                  ],
                  decoration: const InputDecoration(
                    hintText: 'voce@empresa.com',
                    prefixIcon: Icon(Icons.mail_outline, size: 17),
                    prefixIconColor: Color(0x66000000),
                  ),
                ),
                const SizedBox(height: 19),
                const _LoginFieldLabel('Senha'),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _passwordController,
                  validator: _validatePassword,
                  obscureText: _hidePassword,
                  textInputAction: TextInputAction.done,
                  autofillHints: const [AutofillHints.password],
                  onFieldSubmitted: (_) => _submit(),
                  decoration: InputDecoration(
                    hintText: 'Digite sua senha',
                    prefixIcon: const Icon(Icons.lock_outline, size: 17),
                    prefixIconColor: const Color(0x66000000),
                    suffixIcon: IconButton(
                      tooltip: _hidePassword
                          ? 'Mostrar senha'
                          : 'Ocultar senha',
                      onPressed: () =>
                          setState(() => _hidePassword = !_hidePassword),
                      icon: Icon(
                        _hidePassword
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                        size: 17,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  runSpacing: 4,
                  children: [
                    SizedBox(
                      height: 34,
                      child: InkWell(
                        onTap: () => setState(() => _rememberMe = !_rememberMe),
                        borderRadius: BorderRadius.circular(4),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SizedBox(
                              width: 30,
                              height: 34,
                              child: Checkbox(
                                value: _rememberMe,
                                onChanged: (value) => setState(
                                  () => _rememberMe = value ?? false,
                                ),
                                visualDensity: VisualDensity.compact,
                                side: const BorderSide(
                                  color: Color(0x55000000),
                                ),
                              ),
                            ),
                            const Text(
                              'Lembrar de mim',
                              style: TextStyle(fontSize: 11, color: _muted),
                            ),
                          ],
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: () => _showInfo(
                        'Recuperar senha',
                        'A recuperação de senha ainda não está conectada. '
                            'Peça ajuda ao administrador da sua equipe.',
                      ),
                      style: TextButton.styleFrom(
                        foregroundColor: _ink,
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        minimumSize: const Size(0, 34),
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: const Text(
                        'Esqueceu a senha?',
                        style: TextStyle(fontSize: 11),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 15),
                SizedBox(
                  height: 46,
                  child: FilledButton(
                    onPressed: _submit,
                    style: FilledButton.styleFrom(
                      backgroundColor: Colors.black,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(9),
                      ),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Entrar',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        SizedBox(width: 8),
                        Icon(Icons.arrow_forward, size: 15),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 21),
                const _LoginDivider(),
                const SizedBox(height: 18),
                SizedBox(
                  height: 44,
                  child: OutlinedButton.icon(
                    onPressed: () => _showInfo(
                      'Entrar com Google',
                      'O acesso pelo Google ainda não está configurado.',
                    ),
                    icon: const Text(
                      'G',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    label: const Text(
                      'Continuar com Google',
                      style: TextStyle(fontSize: 12),
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: _ink,
                      side: const BorderSide(color: Color(0x1A000000)),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(9),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Wrap(
                  alignment: WrapAlignment.center,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    const Text(
                      'Não tem conta? ',
                      style: TextStyle(fontSize: 11, color: _muted),
                    ),
                    TextButton(
                      onPressed: () => _showInfo(
                        'Solicitar acesso',
                        'Peça a um administrador da sua equipe para '
                            'convidar você para o Oráculo Digital.',
                      ),
                      style: TextButton.styleFrom(
                        foregroundColor: _ink,
                        padding: const EdgeInsets.symmetric(horizontal: 2),
                        minimumSize: const Size(0, 32),
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: const Text(
                        'Solicitar acesso',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF202020),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final compact =
              constraints.maxWidth < 760 || constraints.maxHeight < 620;
          final frameWidth = (constraints.maxWidth - (compact ? 20 : 80)).clamp(
            280.0,
            1240.0,
          );
          final availableHeight = constraints.maxHeight - (compact ? 20 : 112);
          final frameHeight = availableHeight.clamp(320.0, 820.0);
          return Center(
            child: Container(
              width: frameWidth,
              height: frameHeight,
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                color: const Color(0xFF292929),
                border: Border.all(color: const Color(0xFF444444)),
                borderRadius: BorderRadius.circular(11),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x33000000),
                    blurRadius: 28,
                    offset: Offset(0, 12),
                  ),
                ],
              ),
              child: Column(
                children: [
                  const _LoginWindowBar(),
                  Expanded(
                    child: compact
                        ? Column(
                            children: [
                              SizedBox(
                                height: constraints.maxHeight < 620 ? 190 : 220,
                                child: const _LoginBrandPanel(compact: true),
                              ),
                              Expanded(
                                child: ColoredBox(
                                  color: Colors.white,
                                  child: _buildLoginForm(compact: true),
                                ),
                              ),
                            ],
                          )
                        : Row(
                            children: [
                              const Expanded(
                                flex: 45,
                                child: _LoginBrandPanel(),
                              ),
                              Expanded(
                                flex: 55,
                                child: ColoredBox(
                                  color: Colors.white,
                                  child: _buildLoginForm(compact: false),
                                ),
                              ),
                            ],
                          ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _LoginWindowBar extends StatelessWidget {
  const _LoginWindowBar();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 28,
      padding: const EdgeInsets.symmetric(horizontal: 9),
      color: const Color(0xFF292929),
      child: const Row(
        children: [
          Icon(Icons.data_object, size: 13, color: Color(0xFFCCCCCC)),
          SizedBox(width: 5),
          Text(
            'Oráculo Digital',
            style: TextStyle(color: Color(0xFFCCCCCC), fontSize: 10),
          ),
          Spacer(),
          Icon(Icons.check_box_outline_blank, size: 13, color: Colors.white),
        ],
      ),
    );
  }
}

class _LoginBrandPanel extends StatelessWidget {
  const _LoginBrandPanel({this.compact = false});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final horizontalPadding = compact ? 22.0 : 34.0;
        return Container(
          color: Colors.black,
          padding: EdgeInsets.symmetric(
            horizontal: horizontalPadding,
            vertical: compact ? 16 : 24,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    '{}',
                    style: TextStyle(
                      color: Color(0xFF8BB8FF),
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      letterSpacing: -2,
                    ),
                  ),
                  const SizedBox(width: 7),
                  const Text(
                    'Oráculo Digital',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              if (!compact) ...[
                const Spacer(),
                Center(
                  child: SizedBox(
                    width: 290,
                    height: 250,
                    child: CustomPaint(
                      painter: const _LoginOrbitalPainter(),
                      child: const Center(
                        child: Text(
                          'O',
                          style: TextStyle(
                            color: Colors.white,
                            fontFamily: 'Georgia',
                            fontSize: 80,
                            height: 1,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const Spacer(),
                Text(
                  'Pergunte.\nO Oráculo encontra.',
                  style: TextStyle(
                    color: Colors.white,
                    fontFamily: 'Georgia',
                    fontSize: constraints.maxWidth < 390 ? 31 : 37,
                    height: .98,
                    letterSpacing: -1.3,
                  ),
                ),
                const SizedBox(height: 14),
                const Text(
                  'Consulte documentos e informações da sua equipe em um só lugar.',
                  style: TextStyle(
                    color: Color(0xFFAAAAAA),
                    fontSize: 11,
                    height: 1.7,
                  ),
                ),
                const Spacer(),
                const Text(
                  '© 2026 Oráculo Digital',
                  style: TextStyle(color: Color(0xFF999999), fontSize: 9),
                ),
              ] else ...[
                const Spacer(),
                Row(
                  children: [
                    SizedBox(
                      width: 130,
                      height: 112,
                      child: CustomPaint(
                        painter: const _LoginOrbitalPainter(),
                        child: const Center(
                          child: Text(
                            'O',
                            style: TextStyle(
                              color: Colors.white,
                              fontFamily: 'Georgia',
                              fontSize: 43,
                              height: 1,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    const Expanded(
                      child: Text(
                        'Pergunte.\nO Oráculo encontra.',
                        style: TextStyle(
                          color: Colors.white,
                          fontFamily: 'Georgia',
                          fontSize: 25,
                          height: 1.02,
                          letterSpacing: -.8,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _LoginOrbitalPainter extends CustomPainter {
  const _LoginOrbitalPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final sphereDiameter = size.shortestSide * .67;
    final sphereRect = Rect.fromCircle(
      center: center,
      radius: sphereDiameter / 2,
    );

    void drawOrbit(double angle, double opacity) {
      canvas.save();
      canvas.translate(center.dx, center.dy);
      canvas.rotate(angle);
      final paint = Paint()
        ..color = Colors.white.withValues(alpha: opacity)
        ..style = PaintingStyle.stroke
        ..strokeWidth = .65;
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset.zero,
          width: size.width * .96,
          height: size.height * .38,
        ),
        paint,
      );
      canvas.restore();
    }

    drawOrbit(-.43, .48);
    drawOrbit(.53, .25);
    canvas.drawCircle(
      center,
      sphereDiameter / 2,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(-.36, -.44),
          radius: .85,
          colors: [
            Color(0xFFFFFFFF),
            Color(0xFFBDBDBD),
            Color(0xFF505050),
            Color(0xFF050505),
          ],
          stops: [0, .22, .62, 1],
        ).createShader(sphereRect),
    );
    drawOrbit(-.43, .42);
  }

  @override
  bool shouldRepaint(covariant _LoginOrbitalPainter oldDelegate) => false;
}

class _LoginFieldLabel extends StatelessWidget {
  const _LoginFieldLabel(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: const TextStyle(
        color: _ink,
        fontSize: 11,
        fontWeight: FontWeight.w600,
      ),
    );
  }
}

class _LoginDivider extends StatelessWidget {
  const _LoginDivider();

  @override
  Widget build(BuildContext context) {
    return const Row(
      children: [
        Expanded(child: Divider(height: 1)),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 12),
          child: Text(
            'ou continue com',
            style: TextStyle(color: _muted, fontSize: 10),
          ),
        ),
        Expanded(child: Divider(height: 1)),
      ],
    );
  }
}

class _OraculoShell extends StatefulWidget {
  const _OraculoShell();

  @override
  State<_OraculoShell> createState() => _OraculoShellState();
}

class _OraculoShellState extends State<_OraculoShell> {
  final _scaffoldKey = GlobalKey<ScaffoldState>();
  _Page _page = _Page.home;

  void _navigate(_Page page) {
    setState(() => _page = page);
    if (_scaffoldKey.currentState?.isDrawerOpen ?? false) {
      _scaffoldKey.currentState?.closeDrawer();
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Widget _pageContent() {
    return switch (_page) {
      _Page.home => _HomePage(navigate: _navigate),
      _Page.ask => const _AskPage(),
      _Page.sources => _SourcesPage(showMessage: _showMessage),
      _Page.capture => const _CapturePage(),
      _Page.team => const _TeamPage(),
    };
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final desktop = width >= 1024;
    final current = _pageViews.firstWhere((item) => item.page == _page);

    return Scaffold(
      key: _scaffoldKey,
      drawer: desktop
          ? null
          : Drawer(
              width: 220,
              backgroundColor: _ink,
              child: SafeArea(
                child: _Sidebar(
                  page: _page,
                  onNavigate: _navigate,
                  onSettings: () => _showMessage(
                    'As preferências da conta ainda não estão disponíveis.',
                  ),
                ),
              ),
            ),
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(56),
        child: _Topbar(
          title: current.title,
          showMenu: !desktop,
          onHelp: () =>
              _showMessage('A central de ajuda estará disponível em breve.'),
        ),
      ),
      body: Row(
        children: [
          if (desktop)
            SizedBox(
              width: width >= 1280 ? 220 : 88,
              child: _Sidebar(
                page: _page,
                compact: width < 1280,
                onNavigate: _navigate,
                onSettings: () => _showMessage(
                  'As preferências da conta ainda não estão disponíveis.',
                ),
              ),
            ),
          Expanded(
            child: ColoredBox(color: _paper, child: _pageContent()),
          ),
        ],
      ),
    );
  }
}

class _Sidebar extends StatelessWidget {
  const _Sidebar({
    required this.page,
    required this.onNavigate,
    required this.onSettings,
    this.compact = false,
  });

  final _Page page;
  final ValueChanged<_Page> onNavigate;
  final VoidCallback onSettings;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: _ink,
      child: Column(
        children: [
          SizedBox(
            height: 82,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: compact ? 25 : 20),
              child: Align(
                alignment: compact ? Alignment.center : Alignment.centerLeft,
                child: compact
                    ? Container(
                        width: 34,
                        height: 34,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(9),
                        ),
                        child: const Text(
                          '{}',
                          style: TextStyle(
                            fontFamily: 'Georgia',
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            letterSpacing: -2,
                          ),
                        ),
                      )
                    : Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Image.asset(
                            'assets/deployers-logo-horizontal.jpg',
                            width: 142,
                            height: 35,
                            fit: BoxFit.contain,
                          ),
                          const SizedBox(height: 3),
                          const Text(
                            'ORÁCULO DIGITAL',
                            style: TextStyle(
                              color: Color(0x73FFFFFF),
                              fontSize: 7,
                              letterSpacing: 1.1,
                            ),
                          ),
                        ],
                      ),
              ),
            ),
          ),
          const Divider(height: 1, color: Color(0x1AFFFFFF)),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 20),
              child: Column(
                children: [
                  for (var index = 0; index < _pageViews.length; index++)
                    _NavButton(
                      label: _pageViews[index].label,
                      number: (index + 1).toString().padLeft(2, '0'),
                      icon: _pageViews[index].icon,
                      active: page == _pageViews[index].page,
                      compact: compact,
                      onPressed: () => onNavigate(_pageViews[index].page),
                    ),
                ],
              ),
            ),
          ),
          const Divider(height: 1, color: Color(0x1AFFFFFF)),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                _NavButton(
                  label: 'Configurações',
                  number: '06',
                  icon: Icons.settings_outlined,
                  compact: compact,
                  onPressed: onSettings,
                ),
                const SizedBox(height: 12),
                if (!compact)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.fromLTRB(2, 8, 2, 4),
                    child: const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'WORKSPACE',
                          style: TextStyle(
                            color: Color(0x73FFFFFF),
                            fontSize: 8,
                            letterSpacing: 1,
                          ),
                        ),
                        SizedBox(height: 10),
                        Text(
                          'Equipe Produto',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Ambiente de demonstração',
                          style: TextStyle(
                            color: Color(0x73FFFFFF),
                            fontSize: 9,
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  const _Avatar(label: 'MF', inverse: true, size: 32),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _NavButton extends StatelessWidget {
  const _NavButton({
    required this.label,
    required this.icon,
    required this.onPressed,
    this.number,
    this.active = false,
    this.compact = false,
  });

  final String label;
  final IconData icon;
  final VoidCallback onPressed;
  final String? number;
  final bool active;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final color = active ? _ink : Colors.white.withValues(alpha: .48);
    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: Tooltip(
        message: compact ? label : '',
        child: SizedBox(
          height: 44,
          width: double.infinity,
          child: TextButton(
            onPressed: onPressed,
            style: TextButton.styleFrom(
              foregroundColor: color,
              backgroundColor: active ? Colors.white : Colors.transparent,
              padding: EdgeInsets.symmetric(horizontal: compact ? 0 : 13),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              alignment: compact ? Alignment.center : Alignment.centerLeft,
            ),
            child: Row(
              mainAxisAlignment: compact
                  ? MainAxisAlignment.center
                  : MainAxisAlignment.start,
              children: [
                if (compact)
                  Icon(icon, size: 20)
                else ...[
                  if (number != null) ...[
                    SizedBox(
                      width: 22,
                      child: Text(
                        number!,
                        style: TextStyle(
                          color: active
                              ? _ink
                              : Colors.white.withValues(alpha: .4),
                          fontSize: 8,
                        ),
                      ),
                    ),
                    const SizedBox(width: 4),
                  ],
                  Expanded(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 12),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Topbar extends StatelessWidget {
  const _Topbar({
    required this.title,
    required this.showMenu,
    required this.onHelp,
  });

  final String title;
  final bool showMenu;
  final VoidCallback onHelp;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    return Container(
      decoration: const BoxDecoration(
        color: Color(0xE6F5F5F3),
        border: Border(bottom: BorderSide(color: _line)),
      ),
      padding: EdgeInsets.symmetric(horizontal: width >= 768 ? 24 : 14),
      child: Row(
        children: [
          if (showMenu) ...[
            Builder(
              builder: (context) => IconButton(
                tooltip: 'Abrir menu',
                onPressed: () => Scaffold.of(context).openDrawer(),
                icon: const Icon(Icons.menu, size: 19),
                style: IconButton.styleFrom(
                  backgroundColor: Colors.white,
                  side: const BorderSide(color: Color(0x1A000000)),
                  fixedSize: const Size(38, 38),
                ),
              ),
            ),
            const SizedBox(width: 10),
          ],
          Expanded(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                letterSpacing: -.3,
              ),
            ),
          ),
          if (width >= 768) ...[
            Container(
              width: width < 920 ? 180 : 220,
              height: 34,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(color: const Color(0x14000000)),
                borderRadius: BorderRadius.circular(9),
              ),
              child: const Row(
                children: [
                  Icon(Icons.search, size: 16, color: _muted),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Buscar em tudo...',
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 11, color: Color(0x73000000)),
                    ),
                  ),
                  Text('⌘ K', style: TextStyle(fontSize: 9, color: _muted)),
                ],
              ),
            ),
            const SizedBox(width: 7),
          ],
          if (width >= 768)
            OutlinedButton(
              onPressed: onHelp,
              style: OutlinedButton.styleFrom(
                foregroundColor: _ink,
                backgroundColor: Colors.white,
                minimumSize: const Size(58, 34),
                padding: const EdgeInsets.symmetric(horizontal: 12),
                side: const BorderSide(color: Color(0x14000000)),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(9),
                ),
              ),
              child: const Text('Ajuda', style: TextStyle(fontSize: 10)),
            )
          else
            IconButton(
              tooltip: 'Ajuda',
              onPressed: onHelp,
              icon: const Icon(Icons.help_outline, size: 18),
              style: IconButton.styleFrom(
                backgroundColor: Colors.white,
                side: const BorderSide(color: Color(0x1A000000)),
                fixedSize: const Size(36, 36),
              ),
            ),
        ],
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar({required this.label, this.size = 32, this.inverse = false});

  final String label;
  final double size;
  final bool inverse;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: inverse ? Colors.white : _ink,
      ),
      child: Text(
        label,
        style: TextStyle(
          color: inverse ? _ink : Colors.white,
          fontSize: size <= 32 ? 10 : 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _PageBody extends StatelessWidget {
  const _PageBody({required this.child, this.padding});

  final Widget child;
  final EdgeInsets? padding;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    return SingleChildScrollView(
      padding:
          padding ??
          EdgeInsets.fromLTRB(
            width >= 768 ? 32 : 18,
            width >= 768 ? 32 : 24,
            width >= 768 ? 32 : 18,
            60,
          ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1400),
          child: child,
        ),
      ),
    );
  }
}

class _Panel extends StatelessWidget {
  const _Panel({required this.child, this.padding});

  final Widget child;
  final EdgeInsets? padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: _line),
        borderRadius: BorderRadius.circular(20),
      ),
      child: child,
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text, {this.color = const Color(0x6B000000)});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Text(
      text.toUpperCase(),
      style: TextStyle(
        color: color,
        fontSize: 9,
        letterSpacing: 1.5,
        fontWeight: FontWeight.w700,
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.label, this.online = true});

  final String label;
  final bool online;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFFF7F7F5),
        border: Border.all(color: _line),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: online ? _ink : const Color(0x66000000),
              boxShadow: online
                  ? [
                      BoxShadow(
                        color: _ink.withValues(alpha: .12),
                        blurRadius: 0,
                        spreadRadius: 3,
                      ),
                    ]
                  : null,
            ),
          ),
          const SizedBox(width: 7),
          Text(label, style: const TextStyle(color: _muted, fontSize: 9)),
        ],
      ),
    );
  }
}

class _PrimaryButton extends StatelessWidget {
  const _PrimaryButton({
    required this.label,
    required this.onPressed,
    this.icon = Icons.arrow_forward,
    this.inverted = false,
  });

  final String label;
  final VoidCallback onPressed;
  final IconData? icon;
  final bool inverted;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 42,
      child: ElevatedButton.icon(
        onPressed: onPressed,
        icon: Icon(icon, size: 15),
        label: Text(
          label,
          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
        ),
        style: ElevatedButton.styleFrom(
          foregroundColor: inverted ? Colors.white : _ink,
          backgroundColor: inverted ? _ink : Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(color: inverted ? _ink : const Color(0x1A000000)),
          ),
        ),
      ),
    );
  }
}

class _HomePage extends StatelessWidget {
  const _HomePage({required this.navigate});

  final ValueChanged<_Page> navigate;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    return _PageBody(
      padding: EdgeInsets.fromLTRB(
        width >= 768 ? 16 : 18,
        width >= 768 ? 16 : 24,
        width >= 768 ? 16 : 18,
        40,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _HeroPanel(navigate: navigate, narrow: width < 1100),
          const SizedBox(height: 14),
          LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth < 900) {
                return Column(
                  children: [
                    _QuestionStarter(navigate: navigate),
                    const SizedBox(height: 14),
                    const _OverviewCard(),
                  ],
                );
              }
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 7,
                    child: _QuestionStarter(navigate: navigate),
                  ),
                  const SizedBox(width: 14),
                  const Expanded(flex: 3, child: _OverviewCard()),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _HeroPanel extends StatelessWidget {
  const _HeroPanel({required this.navigate, required this.narrow});

  final ValueChanged<_Page> navigate;
  final bool narrow;

  @override
  Widget build(BuildContext context) {
    final height = narrow ? 390.0 : 270.0;
    return ClipRRect(
      borderRadius: BorderRadius.circular(15),
      child: SizedBox(
        height: height,
        child: Stack(
          children: [
            const Positioned.fill(
              child: ColoredBox(color: Color(0xFF090909)),
            ),
            Positioned(
              right: narrow ? -110 : 28,
              top: narrow ? 66 : -5,
              child: Opacity(
                opacity: narrow ? .48 : .95,
                child: _Orb(size: narrow ? 310 : 255),
              ),
            ),
            Padding(
              padding: EdgeInsets.all(narrow ? 24 : 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const _SectionLabel(
                        'Conhecimento, sem ruído',
                        color: Color(0xA6FFFFFF),
                      ),
                      SizedBox(height: narrow ? 20 : 13),
                      Text.rich(
                        TextSpan(
                          children: [
                            const TextSpan(text: 'Pergunte.\n'),
                            TextSpan(
                              text: 'O Oráculo\n',
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: .72),
                              ),
                            ),
                            const TextSpan(text: 'encontra.'),
                          ],
                        ),
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: narrow ? 39 : 38,
                          height: .98,
                          fontWeight: FontWeight.w500,
                          letterSpacing: -1.6,
                        ),
                      ),
                    ],
                  ),
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 18,
                    runSpacing: 12,
                    children: [
                      SizedBox(
                        width: narrow ? 260 : 400,
                        child: const Text(
                          'Respostas confiáveis, com fontes, datas e permissões respeitadas. Todo o conhecimento da empresa em uma única conversa.',
                          style: TextStyle(
                            color: Color(0xA6FFFFFF),
                            fontSize: 10,
                            height: 1.55,
                          ),
                        ),
                      ),
                      _PrimaryButton(
                        label: 'Fazer uma pergunta',
                        onPressed: () => navigate(_Page.ask),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Orb extends StatelessWidget {
  const _Orb({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: size * .96,
            height: size * .96,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white.withValues(alpha: .14)),
            ),
          ),
          Container(
            width: size * .82,
            height: size * .82,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white.withValues(alpha: .16)),
            ),
          ),
          Container(
            width: size * .70,
            height: size * .70,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const RadialGradient(
                center: Alignment(-.35, -.48),
                radius: .85,
                colors: [
                  Colors.white,
                  Color(0xFFCFCFCF),
                  Color(0xFF343434),
                  Color(0xFF050505),
                ],
                stops: [0, .13, .52, .9],
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.white.withValues(alpha: .08),
                  blurRadius: 40,
                  spreadRadius: 4,
                ),
                const BoxShadow(
                  color: Colors.black,
                  blurRadius: 28,
                  spreadRadius: -10,
                  offset: Offset(20, 20),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _QuestionStarter extends StatelessWidget {
  const _QuestionStarter({required this.navigate});

  final ValueChanged<_Page> navigate;

  @override
  Widget build(BuildContext context) {
    return _Panel(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _SectionLabel('Comece por aqui'),
          const SizedBox(height: 7),
          const Text(
            'O que você precisa saber?',
            style: TextStyle(
              fontSize: 18,
              letterSpacing: -.5,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            'Sua pergunta',
            style: TextStyle(
              color: Color(0x99000000),
              fontSize: 10,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 7),
          InkWell(
            onTap: () => navigate(_Page.ask),
            borderRadius: BorderRadius.circular(9),
            child: Container(
              width: double.infinity,
              height: 42,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              alignment: Alignment.centerLeft,
              decoration: BoxDecoration(
                color: const Color(0xFFF7F7F5),
                border: Border.all(color: const Color(0x1A000000)),
                borderRadius: BorderRadius.circular(9),
              ),
              child: const Text(
                'Pergunte sobre processos, projetos ou decisões...',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: Color(0x70000000), fontSize: 10),
              ),
            ),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: () => navigate(_Page.ask),
            icon: const Icon(Icons.arrow_forward, size: 12),
            label: const Text(
              'Como publicar uma nova versão?',
              style: TextStyle(fontSize: 10),
            ),
            style: OutlinedButton.styleFrom(
              foregroundColor: _ink,
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 8),
              minimumSize: const Size(0, 30),
              side: const BorderSide(color: Color(0x1A000000)),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _OverviewCard extends StatelessWidget {
  const _OverviewCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _ink,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _SectionLabel('Visão real', color: Color(0x73FFFFFF)),
          const SizedBox(height: 10),
          const Text(
            '12,4 mil',
            style: TextStyle(
              color: Colors.white,
              fontSize: 23,
              height: 1,
              letterSpacing: -.7,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 7),
          const Text(
            'Trechos indexados',
            style: TextStyle(color: Color(0x99FFFFFF), fontSize: 9),
          ),
          const SizedBox(height: 11),
          const Text(
            '98% de fontes disponíveis',
            style: TextStyle(color: Colors.white, fontSize: 10),
          ),
          const SizedBox(height: 8),
          const Text(
            '342 perguntas respondidas neste mês',
            style: TextStyle(color: Color(0x99FFFFFF), fontSize: 8),
          ),
        ],
      ),
    );
  }
}

class _AskPage extends StatefulWidget {
  const _AskPage();

  @override
  State<_AskPage> createState() => _AskPageState();
}

class _AskPageState extends State<_AskPage> {
  final _inputController = TextEditingController();
  String _question =
      'Qual foi a decisão mais recente sobre o processo de deploy?';

  @override
  void dispose() {
    _inputController.dispose();
    super.dispose();
  }

  void _submit() {
    final value = _inputController.text.trim();
    if (value.isEmpty) return;
    setState(() {
      _question = value;
      _inputController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    return _PageBody(
      padding: EdgeInsets.fromLTRB(
        width >= 768 ? 32 : 16,
        20,
        width >= 768 ? 32 : 16,
        36,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _SectionLabel('Conversa atual'),
                    SizedBox(height: 5),
                    Text(
                      'Operações & Produto',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w500,
                        letterSpacing: -.5,
                      ),
                    ),
                  ],
                ),
              ),
              OutlinedButton.icon(
                onPressed: () => setState(
                  () => _question = 'Qual foi a decisão mais recente sobre o processo de deploy?',
                ),
                icon: const Icon(Icons.add, size: 14),
                label: const Text(
                  'Nova conversa',
                  style: TextStyle(fontSize: 10),
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: _ink,
                  backgroundColor: Colors.white,
                  side: const BorderSide(color: _line),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth < 900) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _ConversationCard(
                      question: _question,
                      controller: _inputController,
                      onSubmit: _submit,
                      minHeight: 620,
                    ),
                    const SizedBox(height: 16),
                    const _AnswerDetails(),
                  ],
                );
              }
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: _ConversationCard(
                      question: _question,
                      controller: _inputController,
                      onSubmit: _submit,
                      minHeight: 620,
                    ),
                  ),
                  const SizedBox(width: 20),
                  const SizedBox(width: 290, child: _AnswerDetails()),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _ConversationCard extends StatelessWidget {
  const _ConversationCard({
    required this.question,
    required this.controller,
    required this.onSubmit,
    required this.minHeight,
  });

  final String question;
  final TextEditingController controller;
  final VoidCallback onSubmit;
  final double minHeight;

  @override
  Widget build(BuildContext context) {
    return _Panel(
      child: SizedBox(
        height: minHeight,
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Align(
                      alignment: Alignment.centerRight,
                      child: Container(
                        constraints: const BoxConstraints(maxWidth: 520),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 13,
                        ),
                        decoration: const BoxDecoration(
                          color: _ink,
                          borderRadius: BorderRadius.only(
                            topLeft: Radius.circular(18),
                            topRight: Radius.circular(18),
                            bottomLeft: Radius.circular(18),
                            bottomRight: Radius.circular(4),
                          ),
                        ),
                        child: Text(
                          question,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            height: 1.8,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 26),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const _Avatar(label: 'O', size: 32),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(19),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFEEEEEB),
                                  borderRadius: BorderRadius.circular(
                                    18,
                                  ).copyWith(topLeft: const Radius.circular(4)),
                                ),
                                child: const _AnswerContent(),
                              ),
                              const SizedBox(height: 12),
                              Wrap(
                                spacing: 7,
                                runSpacing: 7,
                                children: [
                                  _SourceChip(
                                    number: '1',
                                    label: 'Política de Deploy v3',
                                  ),
                                  _SourceChip(
                                    number: '2',
                                    label: 'Reunião Engenharia — 18 nov.',
                                  ),
                                  _SourceChip(
                                    number: '3',
                                    label: 'Canal #releases',
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: TextField(
                          controller: controller,
                          minLines: 1,
                          maxLines: 4,
                          onSubmitted: (_) => onSubmit(),
                          decoration: InputDecoration(
                            hintText: 'Pergunte algo ao Oráculo...',
                            fillColor: const Color(0xFFF7F7F5),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 11,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                              borderSide: const BorderSide(color: _line),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      IconButton(
                        tooltip: 'Enviar pergunta',
                        onPressed: onSubmit,
                        icon: const Icon(Icons.send, size: 17),
                        style: IconButton.styleFrom(
                          foregroundColor: Colors.white,
                          backgroundColor: _ink,
                          fixedSize: const Size(42, 42),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Esta é uma resposta de exemplo. Consulte as fontes antes de tomar uma decisão.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 9, color: Color(0x59000000)),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AnswerContent extends StatelessWidget {
  const _AnswerContent();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Row(
          children: [
            Icon(Icons.auto_awesome_outlined, size: 13, color: _muted),
            SizedBox(width: 7),
            Text(
              'RESPOSTA DO ORÁCULO',
              style: TextStyle(
                color: _muted,
                fontSize: 9,
                letterSpacing: 1.1,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: 15),
        const Text(
          'A decisão mais recente é manter o fluxo de deploy contínuo para homologação, mas exigir uma janela aprovada para produção. Desde 18 de novembro, toda publicação em produção precisa ter:',
          style: TextStyle(fontSize: 12, height: 1.8, color: Color(0xC7000000)),
        ),
        const SizedBox(height: 12),
        for (final item in [
          'Checklist de segurança concluído',
          'Aprovação de uma pessoa de Engenharia',
          'Plano de reversão documentado',
        ])
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.check, size: 15),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    item,
                    style: const TextStyle(
                      fontSize: 12,
                      height: 1.5,
                      color: Color(0xB3000000),
                    ),
                  ),
                ),
              ],
            ),
          ),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(color: const Color(0x1A000000)),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.warning_amber_outlined, size: 15),
                  SizedBox(width: 7),
                  Text(
                    'Encontrei uma divergência',
                    style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
              Padding(
                padding: EdgeInsets.only(left: 22, top: 5),
                child: Text(
                  'Um documento antigo ainda menciona aprovação manual em homologação. Considerei a decisão mais recente.',
                  style: TextStyle(fontSize: 10, height: 1.5, color: _muted),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SourceChip extends StatelessWidget {
  const _SourceChip({required this.number, required this.label});

  final String number;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: const Color(0x17000000)),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 15,
            height: 15,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: _ink,
              shape: BoxShape.circle,
            ),
            child: Text(
              number,
              style: const TextStyle(color: Colors.white, fontSize: 8),
            ),
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(color: Color(0x99000000), fontSize: 9),
          ),
          const SizedBox(width: 3),
          const Icon(Icons.chevron_right, size: 12, color: _muted),
        ],
      ),
    );
  }
}

class _AnswerDetails extends StatelessWidget {
  const _AnswerDetails();

  @override
  Widget build(BuildContext context) {
    return _Panel(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _SectionLabel('Nesta resposta'),
          const SizedBox(height: 20),
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Confiança', style: TextStyle(color: _muted, fontSize: 11)),
              Text(
                '94%',
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: const LinearProgressIndicator(
              value: .94,
              minHeight: 6,
              backgroundColor: Color(0x14000000),
              color: _ink,
            ),
          ),
          const SizedBox(height: 18),
          const _DetailItem(
            icon: Icons.shield_outlined,
            title: 'Acesso verificado',
            subtitle: '3 fontes permitidas',
          ),
          const _DetailItem(
            icon: Icons.access_time,
            title: 'Atualidade',
            subtitle: 'Última fonte: 2 dias',
          ),
          const _DetailItem(
            icon: Icons.warning_amber_outlined,
            title: 'Divergência',
            subtitle: '1 item para revisar',
            last: true,
          ),
        ],
      ),
    );
  }
}

class _DetailItem extends StatelessWidget {
  const _DetailItem({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.last = false,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool last;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.only(top: 14, bottom: 3),
      margin: const EdgeInsets.only(top: 12),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: _line)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 17),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: const TextStyle(fontSize: 9, color: _muted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

const _sources = [
  _SourceData(
    Icons.description_outlined,
    'Documentos',
    '248 arquivos',
    'Notion, Drive e PDFs',
    'Sincronizado',
    Color(0xFFFFFFFF),
  ),
  _SourceData(
    Icons.forum_outlined,
    'Conversas',
    '1.842 tópicos',
    'Slack e Microsoft Teams',
    'Sincronizado',
    Color(0xFFE9E9E9),
  ),
  _SourceData(
    Icons.mail_outline,
    'E-mails',
    '6.410 mensagens',
    'Caixas compartilhadas',
    'Atualizando',
    Color(0xFFD3D3D3),
  ),
  _SourceData(
    Icons.menu_book_outlined,
    'Conhecimento interno',
    '86 registros',
    'Experiência da equipe',
    'Sincronizado',
    Color(0xFFBDBDBD),
  ),
];

class _SourceData {
  const _SourceData(
    this.icon,
    this.title,
    this.count,
    this.detail,
    this.status,
    this.iconColor,
  );

  final IconData icon;
  final String title;
  final String count;
  final String detail;
  final String status;
  final Color iconColor;
}

class _SourcesPage extends StatefulWidget {
  const _SourcesPage({required this.showMessage});

  final ValueChanged<String> showMessage;

  @override
  State<_SourcesPage> createState() => _SourcesPageState();
}

class _SourcesPageState extends State<_SourcesPage> {
  bool _connected = false;

  @override
  Widget build(BuildContext context) {
    const headerTitle = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionLabel('Base de conhecimento'),
        SizedBox(height: 8),
        Text(
          'Fontes conectadas',
          style: TextStyle(
            fontSize: 38,
            letterSpacing: -2,
            fontWeight: FontWeight.w500,
          ),
        ),
        SizedBox(height: 10),
        Text(
          'Veja o que está conectado e quando os dados foram atualizados.',
          style: TextStyle(color: _muted, fontSize: 12),
        ),
      ],
    );
    return _PageBody(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              final button = _PrimaryButton(
                label: 'Conectar nova fonte',
                icon: Icons.add,
                onPressed: () {
                  setState(() => _connected = true);
                },
              );
              if (constraints.maxWidth < 650) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [headerTitle, const SizedBox(height: 14), button],
                );
              }
              return Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  const Expanded(child: headerTitle),
                  const SizedBox(width: 12),
                  button,
                ],
              );
            },
          ),
          if (_connected)
            Container(
              margin: const EdgeInsets.only(top: 20),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: _ink,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Row(
                children: [
                  Icon(Icons.check, color: Colors.white, size: 16),
                  SizedBox(width: 9),
                  Expanded(
                    child: Text(
                      'Fonte adicionada. A sincronização ainda não está configurada.',
                      style: TextStyle(color: Colors.white, fontSize: 11),
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 28),
          LayoutBuilder(
            builder: (context, constraints) {
              final columns = constraints.maxWidth >= 800 ? 2 : 1;
              return GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _sources.length,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: columns,
                  mainAxisSpacing: 16,
                  crossAxisSpacing: 16,
                  mainAxisExtent: 220,
                ),
                itemBuilder: (context, index) =>
                    _SourceCard(data: _sources[index]),
              );
            },
          ),
          const SizedBox(height: 20),
          LayoutBuilder(
            builder: (context, constraints) {
              final activity = _ActivityCard(showMessage: widget.showMessage);
              final permissions = _PermissionsCard(
                showMessage: widget.showMessage,
              );
              if (constraints.maxWidth < 850) {
                return Column(
                  children: [activity, const SizedBox(height: 18), permissions],
                );
              }
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 6, child: activity),
                  const SizedBox(width: 20),
                  Expanded(flex: 4, child: permissions),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _SourceCard extends StatelessWidget {
  const _SourceCard({required this.data});

  final _SourceData data;

  @override
  Widget build(BuildContext context) {
    return _Panel(
      padding: const EdgeInsets.all(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: data.iconColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(data.icon, size: 21),
              ),
              _StatusPill(
                label: data.status,
                online: data.status == 'Sincronizado',
              ),
            ],
          ),
          const Spacer(),
          Text(
            data.title,
            style: const TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.w500,
              letterSpacing: -.5,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            data.detail,
            style: const TextStyle(fontSize: 10, color: _muted),
          ),
          const SizedBox(height: 13),
          const Divider(height: 1),
          const SizedBox(height: 11),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                data.count,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
              TextButton.icon(
                onPressed: () {
                  showDialog<void>(
                    context: context,
                    builder: (dialogContext) => AlertDialog(
                      title: Text(data.title),
                      content: Text(
                        'Há ${data.count} nesta fonte. '
                        '${data.status == 'Sincronizado' ? 'A última sincronização foi concluída.' : 'Uma sincronização está em andamento.'}',
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.of(dialogContext).pop(),
                          child: const Text('Fechar'),
                        ),
                      ],
                    ),
                  );
                },
                iconAlignment: IconAlignment.end,
                icon: const Icon(Icons.arrow_forward, size: 12),
                label: const Text(
                  'Ver detalhes',
                  style: TextStyle(fontSize: 10),
                ),
                style: TextButton.styleFrom(
                  foregroundColor: _muted,
                  padding: EdgeInsets.zero,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ActivityCard extends StatelessWidget {
  const _ActivityCard({required this.showMessage});

  final ValueChanged<String> showMessage;

  @override
  Widget build(BuildContext context) {
    const activities = [
      ('Drive da Empresa — 32 alterações', '2 min'),
      ('Canal #produto — 18 novas mensagens', '9 min'),
      ('Base Notion — 4 páginas atualizadas', '16 min'),
    ];
    return _Panel(
      padding: const EdgeInsets.all(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _SectionLabel('Atividade'),
                    SizedBox(height: 7),
                    Text(
                      'Sincronizações recentes',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              const Text(
                'Últimas 24 horas',
                style: TextStyle(color: Color(0x59000000), fontSize: 9),
              ),
            ],
          ),
          const SizedBox(height: 16),
          for (final activity in activities)
            InkWell(
              onTap: () =>
                  showMessage('Sincronização concluída: ${activity.$1}'),
              borderRadius: BorderRadius.circular(12),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 5),
                child: Row(
                  children: [
                    const _IconCircle(
                      icon: Icons.check,
                      inverse: true,
                      size: 28,
                    ),
                    const SizedBox(width: 11),
                    Expanded(
                      child: Text(
                        activity.$1,
                        style: const TextStyle(fontSize: 10),
                      ),
                    ),
                    Text(
                      activity.$2,
                      style: const TextStyle(
                        color: Color(0x59000000),
                        fontSize: 9,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _PermissionsCard extends StatelessWidget {
  const _PermissionsCard({required this.showMessage});

  final ValueChanged<String> showMessage;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: _ink,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.verified_user_outlined,
            size: 24,
            color: Colors.white,
          ),
          const SizedBox(height: 24),
          const Text(
            'Permissões preservadas.',
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 11),
          const Text(
            'As permissões definem quais documentos e conversas cada pessoa pode consultar.',
            style: TextStyle(
              color: Color(0x80FFFFFF),
              fontSize: 11,
              height: 1.8,
            ),
          ),
          const SizedBox(height: 20),
          TextButton.icon(
            onPressed: () =>
                showMessage('Os acessos exibidos aqui são apenas de exemplo.'),
            iconAlignment: IconAlignment.end,
            icon: const Icon(Icons.arrow_forward, size: 14),
            label: const Text(
              'Revisar acessos',
              style: TextStyle(fontSize: 11),
            ),
            style: TextButton.styleFrom(
              foregroundColor: Colors.white,
              padding: EdgeInsets.zero,
            ),
          ),
        ],
      ),
    );
  }
}

class _CapturePage extends StatefulWidget {
  const _CapturePage();

  @override
  State<_CapturePage> createState() => _CapturePageState();
}

class _CapturePageState extends State<_CapturePage> {
  final _formKey = GlobalKey<FormState>();
  bool _saved = false;
  String _area = 'Engenharia';
  String _visibility = 'Toda a empresa';

  @override
  Widget build(BuildContext context) {
    return _PageBody(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 920),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 11,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: const Color(0x0D000000),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.menu_book_outlined, size: 13, color: _muted),
                    SizedBox(width: 7),
                    Text(
                      'CONHECIMENTO HUMANO',
                      style: TextStyle(
                        color: _muted,
                        fontSize: 9,
                        letterSpacing: 1,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              const Text(
                'Compartilhe o que você aprendeu.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 42,
                  letterSpacing: -2.3,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 10),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: Text(
                  'Registre como você resolveu um problema ou descreva um processo que possa ajudar a equipe.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: _muted, fontSize: 12, height: 1.8),
                ),
              ),
              const SizedBox(height: 32),
              _Panel(
                padding: const EdgeInsets.all(26),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _FormField(
                        label: 'Título do conhecimento',
                        hint: 'Ex.: Como diagnosticar falhas no ambiente de produção',
                        validator: _required,
                      ),
                      const SizedBox(height: 20),
                      _FormField(
                        label: 'Conte o que você sabe',
                        hint: 'Conte o contexto, as etapas que funcionaram e o que deve ser evitado...',
                        minLines: 5,
                        maxLines: 8,
                        validator: _required,
                      ),
                      const SizedBox(height: 20),
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final fields = [
                            _DropdownField(
                              label: 'Área',
                              value: _area,
                              values: const [
                                'Engenharia',
                                'Produto',
                                'Operações',
                                'Comercial',
                              ],
                              onChanged: (value) =>
                                  setState(() => _area = value),
                            ),
                            _DropdownField(
                              label: 'Visibilidade',
                              value: _visibility,
                              values: const [
                                'Toda a empresa',
                                'Apenas minha área',
                                'Pessoas específicas',
                              ],
                              onChanged: (value) =>
                                  setState(() => _visibility = value),
                            ),
                          ];
                          if (constraints.maxWidth < 560) {
                            return Column(
                              children: [
                                fields[0],
                                const SizedBox(height: 18),
                                fields[1],
                              ],
                            );
                          }
                          return Row(
                            children: [
                              Expanded(child: fields[0]),
                              const SizedBox(width: 20),
                              Expanded(child: fields[1]),
                            ],
                          );
                        },
                      ),
                      const SizedBox(height: 20),
                      const _FormField(
                        label: 'Pessoas que podem validar',
                        hint: 'Buscar por nome ou e-mail',
                      ),
                      const SizedBox(height: 24),
                      const Divider(height: 1),
                      const SizedBox(height: 18),
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final text = const Text(
                            'Depois de publicado, o registro poderá ser consultado pela equipe e mostrará quem o escreveu.',
                            style: TextStyle(
                              color: _muted,
                              fontSize: 9,
                              height: 1.6,
                            ),
                          );
                          final button = _PrimaryButton(
                            label: 'Publicar conhecimento',
                            icon: Icons.arrow_forward,
                            onPressed: () {
                              if (_formKey.currentState?.validate() ?? false) {
                                setState(() => _saved = true);
                              }
                            },
                          );
                          if (constraints.maxWidth < 480) {
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                text,
                                const SizedBox(height: 14),
                                button,
                              ],
                            );
                          }
                          return Row(
                            children: [
                              Expanded(child: text),
                              const SizedBox(width: 16),
                              button,
                            ],
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
              if (_saved)
                Container(
                  margin: const EdgeInsets.only(top: 16),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: _ink,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Row(
                    children: [
                      _Avatar(label: '✓', size: 28, inverse: true),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Registro pronto para publicar.',
                          style: TextStyle(color: Colors.white, fontSize: 11),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  String? _required(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Este campo é obrigatório.';
    }
    return null;
  }
}

class _FormField extends StatelessWidget {
  const _FormField({
    required this.label,
    required this.hint,
    this.minLines = 1,
    this.maxLines = 1,
    this.validator,
  });

  final String label;
  final String hint;
  final int minLines;
  final int maxLines;
  final String? Function(String?)? validator;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Text(
            label,
            style: const TextStyle(
              color: Color(0x99000000),
              fontSize: 10,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        TextFormField(
          minLines: minLines,
          maxLines: maxLines,
          validator: validator,
          decoration: InputDecoration(hintText: hint),
        ),
      ],
    );
  }
}

class _DropdownField extends StatelessWidget {
  const _DropdownField({
    required this.label,
    required this.value,
    required this.values,
    required this.onChanged,
  });

  final String label;
  final String value;
  final List<String> values;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Text(
            label,
            style: const TextStyle(
              color: Color(0x99000000),
              fontSize: 10,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        DropdownButtonFormField<String>(
          initialValue: value,
          isExpanded: true,
          decoration: const InputDecoration(),
          items: values
              .map(
                (item) => DropdownMenuItem(
                  value: item,
                  child: Text(item, overflow: TextOverflow.ellipsis),
                ),
              )
              .toList(),
          onChanged: (next) {
            if (next != null) onChanged(next);
          },
        ),
      ],
    );
  }
}

class _TeamPage extends StatefulWidget {
  const _TeamPage();

  @override
  State<_TeamPage> createState() => _TeamPageState();
}

class _TeamPageState extends State<_TeamPage> {
  final _searchController = TextEditingController();

  static const _people = [
    ('Marina Freitas', 'Produto', 'Admin', 'MF'),
    ('Lucas Rocha', 'Engenharia', 'Editor', 'LR'),
    ('Ana Costa', 'Operações', 'Editor', 'AC'),
    ('Rafael Lima', 'Comercial', 'Leitor', 'RL'),
    ('Beatriz Nunes', 'Pessoas', 'Leitor', 'BN'),
  ];

  String _roleFilter = 'Todos';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final query = _searchController.text.toLowerCase();
    final people = _people
        .where(
          (person) =>
              (person.$1.toLowerCase().contains(query) ||
                  person.$2.toLowerCase().contains(query)) &&
              (_roleFilter == 'Todos' || person.$3 == _roleFilter),
        )
        .toList();
    const headerTitle = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionLabel('Acesso e governança'),
        SizedBox(height: 8),
        Text(
          'Equipe',
          style: TextStyle(
            fontSize: 38,
            letterSpacing: -2,
            fontWeight: FontWeight.w500,
          ),
        ),
        SizedBox(height: 10),
        Text(
          'Controle quem pode consultar, registrar e gerenciar conhecimento.',
          style: TextStyle(color: _muted, fontSize: 12),
        ),
      ],
    );
    return _PageBody(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              final button = _PrimaryButton(
                label: 'Convidar pessoa',
                icon: Icons.add,
                inverted: true,
                onPressed: () {
                  ScaffoldMessenger.of(context)
                    ..hideCurrentSnackBar()
                    ..showSnackBar(
                      const SnackBar(
                        content: Text(
                          'O envio de convites ainda não está configurado.',
                        ),
                      ),
                    );
                },
              );
              if (constraints.maxWidth < 600) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [headerTitle, SizedBox(height: 14), button],
                );
              }
              return Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(child: headerTitle),
                  SizedBox(width: 12),
                  button,
                ],
              );
            },
          ),
          const SizedBox(height: 28),
          _Panel(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: [
                      const Icon(Icons.search, size: 16, color: _muted),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextField(
                          controller: _searchController,
                          onChanged: (_) => setState(() {}),
                          decoration: const InputDecoration(
                            hintText: 'Buscar na equipe...',
                            border: InputBorder.none,
                            filled: false,
                            contentPadding: EdgeInsets.zero,
                          ),
                          style: const TextStyle(fontSize: 11),
                        ),
                      ),
                      PopupMenuButton<String>(
                        tooltip: 'Filtrar por permissão',
                        initialValue: _roleFilter,
                        onSelected: (role) =>
                            setState(() => _roleFilter = role),
                        itemBuilder: (context) => [
                          for (final role in [
                            'Todos',
                            'Admin',
                            'Editor',
                            'Leitor',
                          ])
                            PopupMenuItem(
                              value: role,
                              child: Text(
                                role == 'Todos' ? 'Todas as permissões' : role,
                              ),
                            ),
                        ],
                        child: Container(
                          height: 34,
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            border: Border.all(color: _line),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.filter_list, size: 14),
                              const SizedBox(width: 6),
                              Text(
                                _roleFilter == 'Todos'
                                    ? 'Filtrar'
                                    : _roleFilter,
                                style: const TextStyle(fontSize: 10),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: SizedBox(
                    width: 730,
                    child: Column(
                      children: [
                        const _TeamTableHeader(),
                        for (final person in people)
                          _TeamRow(
                            name: person.$1,
                            area: person.$2,
                            role: person.$3,
                            initials: person.$4,
                          ),
                        if (people.isEmpty)
                          const Padding(
                            padding: EdgeInsets.all(28),
                            child: Text(
                              'Nenhuma pessoa encontrada.',
                              style: TextStyle(color: _muted, fontSize: 12),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TeamTableHeader extends StatelessWidget {
  const _TeamTableHeader();

  @override
  Widget build(BuildContext context) {
    const columns = ['Pessoa', 'Área', 'Permissão', 'Status', ''];
    const widths = [235.0, 145.0, 145.0, 130.0, 75.0];
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: _line)),
      ),
      child: Row(
        children: [
          for (var index = 0; index < columns.length; index++)
            SizedBox(
              width: widths[index],
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                child: Text(
                  columns[index].toUpperCase(),
                  style: const TextStyle(
                    color: Color(0x59000000),
                    fontSize: 9,
                    letterSpacing: 1,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _TeamRow extends StatelessWidget {
  const _TeamRow({
    required this.name,
    required this.area,
    required this.role,
    required this.initials,
  });

  final String name;
  final String area;
  final String role;
  final String initials;

  @override
  Widget build(BuildContext context) {
    const widths = [235.0, 145.0, 145.0, 130.0, 75.0];
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 13),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: _line)),
      ),
      child: Row(
        children: [
          SizedBox(
            width: widths[0],
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: Row(
                children: [
                  _Avatar(label: initials, size: 32),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      name,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SizedBox(
            width: widths[1],
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: Text(
                area,
                style: const TextStyle(color: _muted, fontSize: 11),
              ),
            ),
          ),
          SizedBox(
            width: widths[2],
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0x0D000000),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(role, style: const TextStyle(fontSize: 9)),
                ),
              ),
            ),
          ),
          SizedBox(
            width: widths[3],
            child: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 18),
              child: Row(
                children: [
                  _Dot(color: _ink, size: 6),
                  SizedBox(width: 8),
                  Text('Ativo', style: TextStyle(fontSize: 10)),
                ],
              ),
            ),
          ),
          SizedBox(
            width: widths[4],
            child: IconButton(
              tooltip: 'Mais opções para $name',
              onPressed: () {
                showDialog<void>(
                  context: context,
                  builder: (dialogContext) => AlertDialog(
                    title: Text(name),
                    content: Text(
                      'Área: $area\nPermissão: $role\nStatus: Ativo',
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.of(dialogContext).pop(),
                        child: const Text('Fechar'),
                      ),
                    ],
                  ),
                );
              },
              icon: const Icon(Icons.more_horiz, size: 19),
              color: _muted,
            ),
          ),
        ],
      ),
    );
  }
}

class _IconCircle extends StatelessWidget {
  const _IconCircle({required this.icon, this.inverse = false, this.size = 36});

  final IconData icon;
  final bool inverse;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: inverse ? _ink : Colors.white,
        shape: BoxShape.circle,
      ),
      child: Icon(icon, size: size * .43, color: inverse ? Colors.white : _ink),
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot({required this.color, this.size = 6});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(shape: BoxShape.circle, color: color),
    );
  }
}
