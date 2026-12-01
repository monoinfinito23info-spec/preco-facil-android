class DocumentoLegal {
  final String id;
  final String titulo;
  final String referencia;
  final String descricao;
  final List<String> conteudo;
  final String fonte;
  final String assetPath;

  const DocumentoLegal({
    required this.id,
    required this.titulo,
    required this.referencia,
    required this.descricao,
    required this.conteudo,
    required this.fonte,
    required this.assetPath,
  });
}
