import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import '../../data/api/oraculo_api.dart';
import '../../shared/utils/formatadores.dart';

import '../../app/app_routes.dart';
import '../../app/app_theme.dart';
import '../../shared/models/tipo_fonte.dart';
import '../../shared/widgets/app_shell.dart';
import '../../shared/widgets/cabecalho_pagina.dart';
import '../../shared/widgets/cartao.dart';
import '../../shared/widgets/indicadores.dart';
import '../../shared/widgets/tabela_simples.dart';
import 'fontes_contract.dart';
import 'fontes_controller.dart';

/// Tela Biblioteca de fontes — rota [AppRoutes.fontes].
class FontesPage extends StatefulWidget {
  const FontesPage({super.key, this.controller});

  /// Permite injetar outra implementação do contrato (ex.: nos testes).
  final FontesContract? controller;

  @override
  State<FontesPage> createState() => _FontesPageState();
}

class _FontesPageState extends State<FontesPage> {
  late final FontesContract _controller =
      widget.controller ?? FontesController();
  final _buscaController = TextEditingController();
  bool _buscando = false;
  bool _enviando = false;

  @override
  void initState() {
    super.initState();
    _controller.carregar();
  }

  @override
  void dispose() {
    _buscaController.dispose();
    if (widget.controller == null) _controller.dispose();
    super.dispose();
  }

  void _alternarBusca() {
    setState(() => _buscando = !_buscando);
    if (!_buscando) {
      _buscaController.clear();
      _controller.buscar('');
    }
  }

  Future<void> _upload() async {
    if (_enviando) return;
    setState(() => _enviando = true);
    try {
      final picked = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'docx', 'txt', 'md'],
        withData: true,
      );
      if (picked == null || !mounted) return;
      final file = picked.files.single;
      if (file.bytes == null || file.size == 0)
        throw const FormatException('Arquivo vazio ou inacessível');
      final dados = await showDialog<Map<String, String>>(
        context: context,
        builder: (_) => _UploadDialog(filename: file.name),
      );
      if (dados == null || !mounted) return;
      final response = await OraculoApi.instance.upload(
        bytes: file.bytes!,
        filename: file.name,
        title: dados['title']!,
        sourceDate: dados['date']!,
        sourceType: dados['type']!,
        visibility: 'internal',
      );
      if (!mounted) return;
      final status = response is Map ? response['status'] : null;
      AppShell.aviso(
        context,
        'Fonte recebida. Status: ${status ?? "não informado"}',
      );
      await _controller.carregar();
    } catch (e) {
      if (mounted)
        AppShell.aviso(
          context,
          'Falha no envio: $e. Confira a biblioteca antes de tentar novamente.',
        );
    } finally {
      if (mounted) setState(() => _enviando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppShell(
      rotaAtual: AppRoutes.fontes,
      titulo: 'Biblioteca de fontes',
      child: ListenableBuilder(
        listenable: _controller,
        builder: (context, _) {
          final resumo = _controller.resumo;
          return SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                CabecalhoPagina(
                  rotulo: 'Sua base de conhecimento',
                  titulo: 'Fontes conectadas',
                  subtitulo:
                      'Documentos, conversas e e-mails. Tudo no mesmo lugar.',
                  acao: FilledButton(
                    onPressed: _enviando ? null : _upload,
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(0, 40),
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                    ),
                    child: Text(
                      _enviando
                          ? 'Enviando e indexando...'
                          : '+ Conectar fonte',
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                if (_controller.erro != null) ...[
                  Text('Não foi possível carregar: ${_controller.erro}'),
                  TextButton(
                    onPressed: _controller.carregar,
                    child: const Text('Tentar novamente'),
                  ),
                ] else if (resumo == null)
                  const Padding(
                    padding: EdgeInsets.all(48),
                    child: Center(
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.preto,
                      ),
                    ),
                  )
                else ...[
                  GradeIndicadores(
                    itens: [
                      Indicador(
                        valor: '${resumo.fontesConectadas}',
                        rotulo: 'Fontes conectadas',
                      ),
                      Indicador(
                        valor: '—',
                        rotulo: 'Trechos (sem métrica na API)',
                      ),
                      Indicador(
                        valor: resumo.ultimaSincronizacaoFormatada(),
                        rotulo: 'Última consulta',
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  _TabelaFontes(
                    fontes: _controller.fontes,
                    totalFontes: _controller.totalFontes,
                    filtroTipo: _controller.filtroTipo,
                    onFiltrar: _controller.filtrarPorTipo,
                    buscando: _buscando,
                    buscaController: _buscaController,
                    onBuscar: _controller.buscar,
                    onAlternarBusca: _alternarBusca,
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}

class _TabelaFontes extends StatelessWidget {
  const _TabelaFontes({
    required this.fontes,
    required this.totalFontes,
    required this.filtroTipo,
    required this.onFiltrar,
    required this.buscando,
    required this.buscaController,
    required this.onBuscar,
    required this.onAlternarBusca,
  });

  final List<FonteConhecimento> fontes;
  final int totalFontes;
  final TipoFonte? filtroTipo;
  final ValueChanged<TipoFonte?> onFiltrar;
  final bool buscando;
  final TextEditingController buscaController;
  final ValueChanged<String> onBuscar;
  final VoidCallback onAlternarBusca;

  @override
  Widget build(BuildContext context) {
    final estiloBotao = OutlinedButton.styleFrom(
      minimumSize: const Size(0, 40),
      padding: const EdgeInsets.symmetric(horizontal: 14),
    );

    return Cartao(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            runSpacing: 10,
            children: [
              const Text(
                'Todas as fontes',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  if (buscando)
                    SizedBox(
                      width: 220,
                      child: TextField(
                        controller: buscaController,
                        autofocus: true,
                        onChanged: onBuscar,
                        style: const TextStyle(fontSize: 12),
                        decoration: const InputDecoration(
                          hintText: 'Nome da fonte',
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 12,
                          ),
                        ),
                      ),
                    ),
                  MenuAnchor(
                    builder: (context, menu, _) => OutlinedButton(
                      onPressed: () => menu.isOpen ? menu.close() : menu.open(),
                      style: estiloBotao,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(filtroTipo?.rotulo ?? 'Todos os tipos'),
                          const SizedBox(width: 4),
                          const Icon(Icons.expand_more, size: 16),
                        ],
                      ),
                    ),
                    menuChildren: [
                      MenuItemButton(
                        onPressed: () => onFiltrar(null),
                        child: const Text('Todos os tipos'),
                      ),
                      for (final tipo in TipoFonte.values)
                        MenuItemButton(
                          onPressed: () => onFiltrar(tipo),
                          child: Text(tipo.rotulo),
                        ),
                    ],
                  ),
                  OutlinedButton(
                    onPressed: onAlternarBusca,
                    style: estiloBotao,
                    child: Text(buscando ? 'Fechar busca' : 'Buscar fonte'),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 18),
          TabelaSimples(
            colunas: const [
              'Nome da fonte',
              'Tipo',
              'Data da fonte',
              'Acesso',
              'Status',
            ],
            textoVazio: 'Nenhuma fonte encontrada.',
            linhas: [
              for (final f in fontes)
                [
                  f.nome,
                  f.tipo.rotulo,
                  formatarData(f.ultimaSincronizacao),
                  f.acesso,
                  f.status,
                ],
            ],
          ),
          const SizedBox(height: 12),
          Text(
            '${fontes.length} de $totalFontes fontes · '
            'Fontes retornadas pela API',
            style: const TextStyle(fontSize: 11, color: AppColors.textoSuave),
          ),
        ],
      ),
    );
  }
}

class _UploadDialog extends StatefulWidget {
  const _UploadDialog({required this.filename});
  final String filename;
  @override
  State<_UploadDialog> createState() => _UploadDialogState();
}

class _UploadDialogState extends State<_UploadDialog> {
  late final TextEditingController title = TextEditingController(
    text: widget.filename,
  );
  final date = TextEditingController(
    text: DateTime.now().toIso8601String().substring(0, 10),
  );
  String type = 'document';
  String? error;
  @override
  void dispose() {
    title.dispose();
    date.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Conectar fonte real'),
    content: SizedBox(
      width: 400,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: title,
            decoration: const InputDecoration(labelText: 'Título'),
          ),
          TextField(
            controller: date,
            decoration: const InputDecoration(
              labelText: 'Data da fonte (AAAA-MM-DD)',
            ),
          ),
          DropdownButtonFormField<String>(
            initialValue: type,
            items: const [
              DropdownMenuItem(value: 'document', child: Text('Documento')),
              DropdownMenuItem(
                value: 'whatsapp',
                child: Text('Conversa exportada'),
              ),
              DropdownMenuItem(value: 'email', child: Text('E-mail exportado')),
            ],
            onChanged: (v) => setState(() => type = v ?? 'document'),
          ),
          const Text(
            'Visibilidade: interna. Não envie material confidencial. A API aplica as permissões.',
          ),
          if (error != null)
            Text(error!, style: const TextStyle(color: Colors.red)),
        ],
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancelar'),
      ),
      FilledButton(
        onPressed: () {
          final d = DateTime.tryParse(date.text.trim());
          if (title.text.trim().isEmpty ||
              title.text.trim().length > 255 ||
              d == null ||
              d.toIso8601String().substring(0, 10) != date.text.trim()) {
            setState(() => error = 'Informe título válido e data AAAA-MM-DD.');
            return;
          }
          Navigator.pop(context, {
            'title': title.text.trim(),
            'date': date.text.trim(),
            'type': type,
          });
        },
        child: const Text('Enviar'),
      ),
    ],
  );
}
