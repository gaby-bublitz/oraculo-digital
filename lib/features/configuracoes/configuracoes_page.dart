import 'package:flutter/material.dart';

import '../../app/app_routes.dart';
import '../../app/app_theme.dart';
import '../../shared/widgets/app_shell.dart';
import '../../shared/widgets/cabecalho_pagina.dart';
import '../../shared/widgets/cartao.dart';
import 'configuracoes_contract.dart';
import 'configuracoes_controller.dart';
import 'widgets/preferencias.dart';

/// Tela Configurações / Preferências — rota [AppRoutes.configuracoes].
class ConfiguracoesPage extends StatefulWidget {
  const ConfiguracoesPage({super.key, this.controller});

  /// Permite injetar outra implementação do contrato (ex.: nos testes).
  final ConfiguracoesContract? controller;

  @override
  State<ConfiguracoesPage> createState() => _ConfiguracoesPageState();
}

class _ConfiguracoesPageState extends State<ConfiguracoesPage> {
  late final ConfiguracoesContract _controller =
      widget.controller ?? ConfiguracoesController();
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _controller.carregar();
  }

  @override
  void dispose() {
    if (widget.controller == null) _controller.dispose();
    super.dispose();
  }

  Future<void> _salvar() async {
    final erroNome = _controller.validarNome(_controller.nomeController.text);
    if (erroNome != null) {
      // O nome fica na aba Geral: volta para ela e mostra o erro no campo.
      _controller.selecionarAba(AbaConfiguracao.geral);
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => _formKey.currentState?.validate(),
      );
      AppShell.aviso(context, erroNome);
      return;
    }
    final ok = await _controller.salvar();
    if (ok && mounted) AppShell.aviso(context, 'Alterações salvas');
  }

  void _cancelar() {
    _controller.descartarAlteracoes();
    AppShell.aviso(context, 'Alterações descartadas');
  }

  @override
  Widget build(BuildContext context) {
    // O AppShell fica dentro do builder para o menu lateral mostrar o novo
    // nome do espaço assim que ele é salvo.
    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) {
        final config = _controller.configuracoes;
        return AppShell(
          rotaAtual: AppRoutes.configuracoes,
          titulo: 'Preferências',
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const CabecalhoPagina(
                  rotulo: 'Seu espaço, do seu jeito',
                  titulo: 'Configurações',
                  subtitulo:
                      'Preferências do workspace e controles do Oráculo Digital.',
                ),
                const SizedBox(height: 18),
                _Abas(
                  atual: _controller.aba,
                  onSelecionar: _controller.selecionarAba,
                ),
                const SizedBox(height: 14),
                if (config == null)
                  const Padding(
                    padding: EdgeInsets.all(48),
                    child: Center(
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.preto,
                      ),
                    ),
                  )
                else
                  Cartao(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        switch (_controller.aba) {
                          AbaConfiguracao.geral => _abaGeral(config),
                          AbaConfiguracao.respostas => _abaRespostas(config),
                          AbaConfiguracao.notificacoes => _abaNotificacoes(
                            config,
                          ),
                          AbaConfiguracao.seguranca => _abaSeguranca(config),
                        },
                        const SizedBox(height: 10),
                        _rodape(),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  // ---------- Abas ----------

  Widget _abaGeral(ConfiguracoesEspaco config) {
    final c = _controller;
    const estiloCampo = TextStyle(fontSize: 13, color: AppColors.preto);
    const decoracao = InputDecoration(fillColor: AppColors.fundo);

    final nome = _Campo(
      rotulo: 'Nome do espaço',
      child: TextFormField(
        controller: c.nomeController,
        validator: c.validarNome,
        style: estiloCampo,
        decoration: decoracao,
      ),
    );
    final idioma = _Campo(
      rotulo: 'Idioma',
      child: DropdownButtonFormField<String>(
        // A chave recria o campo quando o valor muda por fora (ex.: Cancelar).
        key: ValueKey(config.idioma),
        initialValue: config.idioma,
        isExpanded: true,
        style: estiloCampo,
        decoration: decoracao,
        items: [
          for (final i in c.idiomas) DropdownMenuItem(value: i, child: Text(i)),
        ],
        onChanged: (v) => c.alterar((x) => x.copyWith(idioma: v)),
      ),
    );

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const _TituloAba('Espaço de trabalho'),
          LayoutBuilder(
            builder: (context, constraints) => constraints.maxWidth < 520
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [nome, const SizedBox(height: 16), idioma],
                  )
                : Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: nome),
                      const SizedBox(width: 14),
                      Expanded(child: idioma),
                    ],
                  ),
          ),
          const SizedBox(height: 16),
          _Campo(
            rotulo: 'Descrição',
            child: TextFormField(
              controller: c.descricaoController,
              style: estiloCampo,
              decoration: decoracao,
            ),
          ),
          const SizedBox(height: 8),
          const LinhaPreferencia(
            titulo: 'Exibir fontes e datas',
            descricao: 'Mostrar referências junto de cada resposta.',
            controle: PilulaFixa(),
          ),
          LinhaPreferencia(
            titulo: 'Sinalizar divergências',
            descricao:
                'Avisar quando as fontes apresentarem informações diferentes.',
            controle: PilulaLigaDesliga(
              valor: config.sinalizarDivergencias,
              onChanged: (v) =>
                  c.alterar((x) => x.copyWith(sinalizarDivergencias: v)),
            ),
          ),
          LinhaPreferencia(
            titulo: 'Revisão de conhecimento',
            descricao: 'Lembrar responsáveis de revisar conteúdos antigos.',
            controle: PilulaEscolha<OpcaoRevisao>(
              valor: config.revisao,
              opcoes: c.opcoesRevisao,
              rotulo: (o) => o.rotulo,
              onChanged: (v) => c.alterar((x) => x.copyWith(revisao: v)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _abaRespostas(ConfiguracoesEspaco config) {
    final c = _controller;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _TituloAba('Como o Oráculo responde'),
        const LinhaPreferencia(
          titulo: 'Nunca inventar respostas',
          descricao:
              'Sem informação nas fontes, o Oráculo avisa em vez de supor.',
          controle: PilulaFixa(),
        ),
        LinhaPreferencia(
          titulo: 'Formato das respostas',
          descricao: 'Como organizar o texto de cada resposta.',
          controle: PilulaEscolha<String>(
            valor: config.formatoResposta,
            opcoes: c.formatosResposta,
            rotulo: (f) => f,
            onChanged: (v) => c.alterar((x) => x.copyWith(formatoResposta: v)),
          ),
        ),
        LinhaPreferencia(
          titulo: 'Fontes por resposta',
          descricao: 'Quantidade máxima de fontes citadas.',
          controle: PilulaEscolha<int>(
            valor: config.maxFontes,
            opcoes: c.opcoesMaxFontes,
            rotulo: (n) => 'Até $n fontes',
            onChanged: (v) => c.alterar((x) => x.copyWith(maxFontes: v)),
          ),
        ),
        LinhaPreferencia(
          titulo: 'Sugerir perguntas relacionadas',
          descricao: 'Mostrar próximas perguntas ao fim de cada resposta.',
          controle: PilulaLigaDesliga(
            valor: config.sugerirPerguntas,
            onChanged: (v) => c.alterar((x) => x.copyWith(sugerirPerguntas: v)),
          ),
        ),
      ],
    );
  }

  Widget _abaNotificacoes(ConfiguracoesEspaco config) {
    final c = _controller;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _TituloAba('Avisos e lembretes'),
        LinhaPreferencia(
          titulo: 'Resumo semanal',
          descricao:
              'Enviar por e-mail as perguntas mais frequentes da semana.',
          controle: PilulaLigaDesliga(
            valor: config.resumoSemanal,
            onChanged: (v) => c.alterar((x) => x.copyWith(resumoSemanal: v)),
          ),
        ),
        LinhaPreferencia(
          titulo: 'Novas divergências',
          descricao: 'Avisar quando fontes passarem a se contradizer.',
          controle: PilulaLigaDesliga(
            valor: config.alertaDivergencias,
            onChanged: (v) =>
                c.alterar((x) => x.copyWith(alertaDivergencias: v)),
          ),
        ),
        LinhaPreferencia(
          titulo: 'Lembretes de revisão',
          descricao:
              'Avisar responsáveis quando um conteúdo precisar de revisão.',
          controle: PilulaLigaDesliga(
            valor: config.lembretesRevisao,
            onChanged: (v) => c.alterar((x) => x.copyWith(lembretesRevisao: v)),
          ),
        ),
        LinhaPreferencia(
          titulo: 'Convites aceitos',
          descricao: 'Avisar quando alguém entrar no espaço.',
          controle: PilulaLigaDesliga(
            valor: config.avisoConvitesAceitos,
            onChanged: (v) =>
                c.alterar((x) => x.copyWith(avisoConvitesAceitos: v)),
          ),
        ),
      ],
    );
  }

  Widget _abaSeguranca(ConfiguracoesEspaco config) {
    final c = _controller;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _TituloAba('Acesso e privacidade'),
        const LinhaPreferencia(
          titulo: 'Respeitar permissões das fontes',
          descricao:
              'Cada pessoa só recebe respostas de fontes que pode acessar.',
          controle: PilulaFixa(),
        ),
        const LinhaPreferencia(
          titulo: 'Registro de auditoria',
          descricao: 'Guardar quem consultou cada fonte e quando.',
          controle: PilulaFixa(),
        ),
        LinhaPreferencia(
          titulo: 'Entrar com Google',
          descricao: 'Permitir login com contas Google corporativas.',
          controle: PilulaLigaDesliga(
            valor: config.loginGoogle,
            onChanged: (v) => c.alterar((x) => x.copyWith(loginGoogle: v)),
          ),
        ),
        LinhaPreferencia(
          titulo: 'Encerrar sessão após',
          descricao: 'Tempo sem uso até pedir login de novo.',
          controle: PilulaEscolha<String>(
            valor: config.expiracaoSessao,
            opcoes: c.opcoesExpiracaoSessao,
            rotulo: (e) => e,
            onChanged: (v) => c.alterar((x) => x.copyWith(expiracaoSessao: v)),
          ),
        ),
      ],
    );
  }

  Widget _rodape() {
    final c = _controller;
    final podeAgir = c.temAlteracoes && !c.salvando;
    return Row(
      children: [
        Expanded(
          child: Text(
            c.temAlteracoes
                ? 'Alterações não salvas · serão aplicadas a todo o espaço.'
                : 'Alterações aplicadas a todo o espaço.',
            style: const TextStyle(fontSize: 11, color: AppColors.textoSuave),
          ),
        ),
        const SizedBox(width: 12),
        OutlinedButton(
          onPressed: podeAgir ? _cancelar : null,
          style: OutlinedButton.styleFrom(
            minimumSize: const Size(0, 40),
            padding: const EdgeInsets.symmetric(horizontal: 16),
          ),
          child: const Text('Cancelar'),
        ),
        const SizedBox(width: 10),
        FilledButton(
          onPressed: podeAgir ? _salvar : null,
          style: FilledButton.styleFrom(
            minimumSize: const Size(0, 40),
            padding: const EdgeInsets.symmetric(horizontal: 16),
          ),
          child: c.salvando
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : const Text('Salvar alterações'),
        ),
      ],
    );
  }
}

class _Abas extends StatelessWidget {
  const _Abas({required this.atual, required this.onSelecionar});

  final AbaConfiguracao atual;
  final ValueChanged<AbaConfiguracao> onSelecionar;

  @override
  Widget build(BuildContext context) {
    const tamanho = Size(0, 40);
    const espaco = EdgeInsets.symmetric(horizontal: 16);
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final aba in AbaConfiguracao.values)
          aba == atual
              ? FilledButton(
                  onPressed: () => onSelecionar(aba),
                  style: FilledButton.styleFrom(
                    minimumSize: tamanho,
                    padding: espaco,
                  ),
                  child: Text(aba.rotulo),
                )
              : OutlinedButton(
                  onPressed: () => onSelecionar(aba),
                  style: OutlinedButton.styleFrom(
                    minimumSize: tamanho,
                    padding: espaco,
                  ),
                  child: Text(aba.rotulo),
                ),
      ],
    );
  }
}

class _TituloAba extends StatelessWidget {
  const _TituloAba(this.texto);

  final String texto;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Text(
        texto,
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
      ),
    );
  }
}

class _Campo extends StatelessWidget {
  const _Campo({required this.rotulo, required this.child});

  final String rotulo;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          rotulo,
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 8),
        child,
      ],
    );
  }
}
