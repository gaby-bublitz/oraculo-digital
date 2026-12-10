import '../../features/equipe/equipe_contract.dart';

/// Dados mockados da tela Pessoas e acesso (perfis fictícios).
abstract final class MockEquipe {
  static const List<String> grupos = ['Produto', 'Engenharia', 'Operações'];

  static const ResumoEquipe resumo = ResumoEquipe(
    pessoasNoEspaco: 12,
    gruposDeAcesso: 3,
    convitesPendentes: 2,
  );

  static const List<Membro> membros = [
    Membro(
      id: 'integrante-01',
      nome: 'Integrante 01',
      email: 'integrante01@empresa.com',
      grupo: 'Produto',
      papel: PapelMembro.administrador,
      situacao: SituacaoMembro.ativo,
    ),
    Membro(
      id: 'integrante-02',
      nome: 'Integrante 02',
      email: 'integrante02@empresa.com',
      grupo: 'Engenharia',
      papel: PapelMembro.editor,
      situacao: SituacaoMembro.ativo,
    ),
    Membro(
      id: 'integrante-03',
      nome: 'Integrante 03',
      email: 'integrante03@empresa.com',
      grupo: 'Engenharia',
      papel: PapelMembro.membro,
      situacao: SituacaoMembro.ativo,
    ),
    Membro(
      id: 'integrante-04',
      nome: 'Integrante 04',
      email: 'integrante04@empresa.com',
      grupo: 'Operações',
      papel: PapelMembro.membro,
      situacao: SituacaoMembro.ativo,
    ),
    Membro(
      id: 'integrante-05',
      nome: 'Integrante 05',
      email: 'integrante05@empresa.com',
      grupo: 'Produto',
      papel: PapelMembro.membro,
      situacao: SituacaoMembro.conviteEnviado,
    ),
  ];
}
