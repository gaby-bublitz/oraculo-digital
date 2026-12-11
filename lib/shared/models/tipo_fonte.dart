/// Tipos de fonte de conhecimento (usado em Perguntar e Fontes).
enum TipoFonte {
  documento('Documento'),
  conversa('Conversa'),
  email('E-mail'),
  experiencia('Experiência');

  const TipoFonte(this.rotulo);

  final String rotulo;
}
