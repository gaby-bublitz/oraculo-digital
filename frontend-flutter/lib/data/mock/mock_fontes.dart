import '../../features/fontes/fontes_contract.dart';
import '../../shared/models/tipo_fonte.dart';

/// Dados mockados da Biblioteca de fontes.
abstract final class MockFontes {
  /// Total conectado no workspace (o perfil só vê parte delas).
  static const int fontesConectadas = 24;
  static const int trechosDisponiveis = 12400;

  /// Fontes que o perfil de demonstração pode ver. As datas são relativas a
  /// [agora] para a tela sempre mostrar "Há 3 min", "Há 1 h" etc.
  static List<FonteConhecimento> fontesPermitidas({DateTime? agora}) {
    final base = agora ?? DateTime.now();
    DateTime ha(Duration d) => base.subtract(d);

    return [
      FonteConhecimento(
        id: 'manual-colaborador',
        nome: 'Manual do colaborador',
        tipo: TipoFonte.documento,
        ultimaSincronizacao: ha(const Duration(minutes: 3)),
        acesso: 'Toda a equipe',
      ),
      FonteConhecimento(
        id: 'canal-engenharia',
        nome: 'Canal #engenharia',
        tipo: TipoFonte.conversa,
        ultimaSincronizacao: ha(const Duration(minutes: 5)),
        acesso: 'Engenharia',
      ),
      FonteConhecimento(
        id: 'comunicados-internos',
        nome: 'Comunicados internos',
        tipo: TipoFonte.email,
        ultimaSincronizacao: ha(const Duration(minutes: 12)),
        acesso: 'Toda a equipe',
      ),
      FonteConhecimento(
        id: 'guia-publicacao',
        nome: 'Guia de publicação',
        tipo: TipoFonte.documento,
        ultimaSincronizacao: ha(const Duration(minutes: 8)),
        acesso: 'Engenharia',
      ),
      FonteConhecimento(
        id: 'politicas-empresa',
        nome: 'Políticas da empresa',
        tipo: TipoFonte.documento,
        ultimaSincronizacao: ha(const Duration(hours: 1)),
        acesso: 'Toda a equipe',
      ),
    ];
  }

  static ResumoFontes resumo({DateTime? agora}) => ResumoFontes(
    fontesConectadas: fontesConectadas,
    trechosDisponiveis: trechosDisponiveis,
    ultimaSincronizacao: (agora ?? DateTime.now()).subtract(
      const Duration(minutes: 3),
    ),
  );
}
